import CoreLocation
import Foundation

protocol UVDataServicing {
    func fetchUVData(for coordinate: CLLocationCoordinate2D) async throws -> UVData
}

enum UVDataServiceError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case apiError(statusCode: Int, message: String)
    case missingDailyForecast
    case missingSunEvents

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Add your OpenWeather key to Sunlight/OpenWeatherKey.txt, then build again."
        case .invalidResponse:
            return "The weather provider returned an invalid response."
        case let .apiError(statusCode, message):
            return "OpenWeather request failed (\(statusCode)): \(message)"
        case .missingDailyForecast:
            return "OpenWeather did not return a daily forecast for this location."
        case .missingSunEvents:
            return "OpenWeather did not return sunrise and sunset times for this location."
        }
    }
}

final class UVDataService: UVDataServicing {
    private struct OpenWeatherTimeMachineResponse: Decodable {
        struct Reading: Decodable {
            let date: Date
            let uvi: Double

            private enum CodingKeys: String, CodingKey {
                case date = "dt"
                case uvi
            }
        }

        let data: [Reading]
    }

    private struct OpenWeatherErrorResponse: Decodable {
        let cod: String?
        let message: String?
    }

    private enum Constants {
        /// Your own key, from OpenWeatherKey.txt. Git ignores that file.
        static let apiKey: String? = {
            guard let url = Bundle.main.url(forResource: "OpenWeatherKey", withExtension: "txt"),
                  let text = try? String(contentsOf: url, encoding: .utf8) else { return nil }
            let key = text.trimmingCharacters(in: .whitespacesAndNewlines)
            return key.isEmpty ? nil : key
        }()
        static let maximumCacheAge: TimeInterval = 30 * 60
        static let cacheRetention: TimeInterval = 18 * 60 * 60
        static let cacheDistanceMeters: CLLocationDistance = 1_000
        static let baseURL = "https://api.openweathermap.org/data/3.0/onecall"
        static let timeMachineURL = "https://api.openweathermap.org/data/3.0/onecall/timemachine"
        static let historicalHourCount = 12
    }

    private let urlSession: URLSession
    private let cacheStore: OpenWeatherCacheStore

    init(
        urlSession: URLSession = .shared,
        cacheStore: OpenWeatherCacheStore = OpenWeatherCacheStore(retentionWindow: Constants.cacheRetention)
    ) {
        self.urlSession = urlSession
        self.cacheStore = cacheStore
    }

    func fetchUVData(for coordinate: CLLocationCoordinate2D) async throws -> UVData {
        if let snapshot = try await cacheStore.latestSnapshot(
            near: coordinate,
            maximumDistance: Constants.cacheDistanceMeters
        ), Date().timeIntervalSince(snapshot.fetchedAt) <= Constants.maximumCacheAge {
            return try await buildUVData(from: snapshot.responseData, coordinate: coordinate)
        }

        do {
            let responseData = try await fetchLatestResponseData(for: coordinate)
            try await cacheStore.store(responseData: responseData, for: coordinate, fetchedAt: .now)
            return try await buildUVData(from: responseData, coordinate: coordinate)
        } catch {
            if let snapshot = try await cacheStore.latestSnapshot(
                near: coordinate,
                maximumDistance: Constants.cacheDistanceMeters
            ) {
                return try await buildUVData(from: snapshot.responseData, coordinate: coordinate)
            }

            throw error
        }
    }

    private func fetchLatestResponseData(for coordinate: CLLocationCoordinate2D) async throws -> Data {
        guard let apiKey = Constants.apiKey else {
            throw UVDataServiceError.missingAPIKey
        }

        guard var components = URLComponents(string: Constants.baseURL) else {
            throw UVDataServiceError.invalidResponse
        }

        components.queryItems = [
            URLQueryItem(name: "lat", value: String(coordinate.latitude)),
            URLQueryItem(name: "lon", value: String(coordinate.longitude)),
            URLQueryItem(name: "appid", value: apiKey),
            URLQueryItem(name: "units", value: "imperial"),
            URLQueryItem(name: "lang", value: "en")
        ]

        guard let url = components.url else {
            throw UVDataServiceError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        request.cachePolicy = .reloadIgnoringLocalCacheData

        let (data, response) = try await urlSession.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw UVDataServiceError.invalidResponse
        }

        guard 200..<300 ~= httpResponse.statusCode else {
            let apiError = try? JSONDecoder().decode(OpenWeatherErrorResponse.self, from: data)
            throw UVDataServiceError.apiError(
                statusCode: httpResponse.statusCode,
                message: apiError?.message ?? HTTPURLResponse.localizedString(forStatusCode: httpResponse.statusCode)
            )
        }

        return data
    }

    private func buildUVData(from data: Data, coordinate: CLLocationCoordinate2D) async throws -> UVData {
        let response = try OpenWeatherOneCallResponse.decoder.decode(OpenWeatherOneCallResponse.self, from: data)
        let historicalReadings = (try? await fetchHistoricalReadings(for: coordinate, referenceDate: response.current.date)) ?? []
        return try mapResponse(response, historicalReadings: historicalReadings)
    }

    private func mapResponse(_ response: OpenWeatherOneCallResponse, historicalReadings: [UVData.HourlyReading]) throws -> UVData {
        guard let today = response.daily.first else {
            throw UVDataServiceError.missingDailyForecast
        }

        let sunrise = response.current.sunrise ?? today.sunrise
        let sunset = response.current.sunset ?? today.sunset

        guard let sunrise, let sunset else {
            throw UVDataServiceError.missingSunEvents
        }

        let solarNoon = sunrise.addingTimeInterval(sunset.timeIntervalSince(sunrise) / 2)
        let hourlyForecast = response.hourly.map {
            UVData.HourlyReading(date: $0.date, uvIndex: $0.uvi)
        }
        let currentUV = response.current.uvi
        let maxUV = max(
            currentUV,
            hourlyForecast.map(\.uvIndex).max() ?? currentUV,
            today.uvi
        )

        return UVData(
            generatedAt: response.current.date,
            latitude: response.lat,
            longitude: response.lon,
            currentUV: currentUV,
            maxUV: maxUV,
            historicalReadings: historicalReadings.sorted(by: { $0.date < $1.date }),
            hourlyForecast: hourlyForecast,
            sunrise: sunrise,
            solarNoon: solarNoon,
            sunset: sunset
        )
    }

    private func fetchHistoricalReadings(
        for coordinate: CLLocationCoordinate2D,
        referenceDate: Date
    ) async throws -> [UVData.HourlyReading] {
        let calendar = Calendar.autoupdatingCurrent
        let currentHourStart = calendar.dateInterval(of: .hour, for: referenceDate)?.start ?? referenceDate

        // Fetch every 30 minutes for more granular historical curve
        let intervalMinutes = 30
        let totalSlots = (Constants.historicalHourCount * 60) / intervalMinutes

        return try await withThrowingTaskGroup(of: UVData.HourlyReading?.self) { group in
            for slot in 1...totalSlots {
                let minutesBack = slot * intervalMinutes
                guard let slotDate = calendar.date(byAdding: .minute, value: -minutesBack, to: currentHourStart) else {
                    continue
                }

                group.addTask {
                    try await self.fetchHistoricalReading(for: coordinate, at: slotDate)
                }
            }

            var readings: [UVData.HourlyReading] = []
            for try await reading in group {
                if let reading {
                    readings.append(reading)
                }
            }
            return readings
        }
    }

    private func fetchHistoricalReading(
        for coordinate: CLLocationCoordinate2D,
        at date: Date
    ) async throws -> UVData.HourlyReading? {
        guard let apiKey = Constants.apiKey else {
            throw UVDataServiceError.missingAPIKey
        }

        guard var components = URLComponents(string: Constants.timeMachineURL) else {
            throw UVDataServiceError.invalidResponse
        }

        components.queryItems = [
            URLQueryItem(name: "lat", value: String(coordinate.latitude)),
            URLQueryItem(name: "lon", value: String(coordinate.longitude)),
            URLQueryItem(name: "dt", value: String(Int(date.timeIntervalSince1970))),
            URLQueryItem(name: "appid", value: apiKey),
            URLQueryItem(name: "units", value: "imperial"),
            URLQueryItem(name: "lang", value: "en")
        ]

        guard let url = components.url else {
            throw UVDataServiceError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        request.cachePolicy = .reloadIgnoringLocalCacheData

        let (data, response) = try await urlSession.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw UVDataServiceError.invalidResponse
        }

        guard 200..<300 ~= httpResponse.statusCode else {
            return nil
        }

        let historicalResponse = try OpenWeatherOneCallResponse.decoder.decode(OpenWeatherTimeMachineResponse.self, from: data)
        guard let bestReading = historicalResponse.data.min(by: {
            abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date))
        }) else {
            return nil
        }

        return UVData.HourlyReading(date: date, uvIndex: bestReading.uvi)
    }
}
