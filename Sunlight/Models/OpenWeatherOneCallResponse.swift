import Foundation

struct OpenWeatherOneCallResponse: Decodable, Sendable {
    struct WeatherCondition: Decodable, Sendable {
        let id: Int
        let main: String
        let description: String
        let icon: String
    }

    struct PrecipitationVolume: Decodable, Sendable {
        let oneHour: Double?

        private enum CodingKeys: String, CodingKey {
            case oneHour = "1h"
        }
    }

    struct Current: Decodable, Sendable {
        let date: Date
        let sunrise: Date?
        let sunset: Date?
        let temperature: Double
        let feelsLike: Double
        let pressure: Int
        let humidity: Int
        let dewPoint: Double
        let uvi: Double
        let clouds: Int
        let visibility: Int?
        let windSpeed: Double
        let windDegrees: Int
        let windGust: Double?
        let weather: [WeatherCondition]
        let rain: PrecipitationVolume?
        let snow: PrecipitationVolume?

        private enum CodingKeys: String, CodingKey {
            case date = "dt"
            case sunrise
            case sunset
            case temperature = "temp"
            case feelsLike = "feels_like"
            case pressure
            case humidity
            case dewPoint = "dew_point"
            case uvi
            case clouds
            case visibility
            case windSpeed = "wind_speed"
            case windDegrees = "wind_deg"
            case windGust = "wind_gust"
            case weather
            case rain
            case snow
        }
    }

    struct Minute: Decodable, Sendable {
        let date: Date
        let precipitation: Double

        private enum CodingKeys: String, CodingKey {
            case date = "dt"
            case precipitation
        }
    }

    struct Hour: Decodable, Sendable {
        let date: Date
        let temperature: Double
        let feelsLike: Double
        let pressure: Int
        let humidity: Int
        let dewPoint: Double
        let uvi: Double
        let clouds: Int
        let visibility: Int?
        let windSpeed: Double
        let windDegrees: Int
        let windGust: Double?
        let weather: [WeatherCondition]
        let probabilityOfPrecipitation: Double?
        let rain: PrecipitationVolume?
        let snow: PrecipitationVolume?

        private enum CodingKeys: String, CodingKey {
            case date = "dt"
            case temperature = "temp"
            case feelsLike = "feels_like"
            case pressure
            case humidity
            case dewPoint = "dew_point"
            case uvi
            case clouds
            case visibility
            case windSpeed = "wind_speed"
            case windDegrees = "wind_deg"
            case windGust = "wind_gust"
            case weather
            case probabilityOfPrecipitation = "pop"
            case rain
            case snow
        }
    }

    struct DailyTemperature: Decodable, Sendable {
        let day: Double
        let min: Double
        let max: Double
        let night: Double
        let evening: Double
        let morning: Double

        private enum CodingKeys: String, CodingKey {
            case day
            case min
            case max
            case night
            case evening = "eve"
            case morning = "morn"
        }
    }

    struct DailyFeelsLike: Decodable, Sendable {
        let day: Double
        let night: Double
        let evening: Double
        let morning: Double

        private enum CodingKeys: String, CodingKey {
            case day
            case night
            case evening = "eve"
            case morning = "morn"
        }
    }

    struct Day: Decodable, Sendable {
        let date: Date
        let sunrise: Date?
        let sunset: Date?
        let moonrise: Date?
        let moonset: Date?
        let moonPhase: Double?
        let summary: String?
        let temperature: DailyTemperature
        let feelsLike: DailyFeelsLike?
        let pressure: Int
        let humidity: Int
        let dewPoint: Double
        let windSpeed: Double
        let windDegrees: Int
        let windGust: Double?
        let weather: [WeatherCondition]
        let clouds: Int
        let probabilityOfPrecipitation: Double?
        let rain: Double?
        let snow: Double?
        let uvi: Double

        private enum CodingKeys: String, CodingKey {
            case date = "dt"
            case sunrise
            case sunset
            case moonrise
            case moonset
            case moonPhase = "moon_phase"
            case summary
            case temperature = "temp"
            case feelsLike = "feels_like"
            case pressure
            case humidity
            case dewPoint = "dew_point"
            case windSpeed = "wind_speed"
            case windDegrees = "wind_deg"
            case windGust = "wind_gust"
            case weather
            case clouds
            case probabilityOfPrecipitation = "pop"
            case rain
            case snow
            case uvi
        }
    }

    struct Alert: Decodable, Sendable {
        let senderName: String?
        let event: String
        let start: Date
        let end: Date
        let description: String
        let tags: [String]?

        private enum CodingKeys: String, CodingKey {
            case senderName = "sender_name"
            case event
            case start
            case end
            case description
            case tags
        }
    }

    let lat: Double
    let lon: Double
    let timezone: String
    let timezoneOffset: Int
    let current: Current
    let minutely: [Minute]?
    let hourly: [Hour]
    let daily: [Day]
    let alerts: [Alert]?

    private enum CodingKeys: String, CodingKey {
        case lat
        case lon
        case timezone
        case timezoneOffset = "timezone_offset"
        case current
        case minutely
        case hourly
        case daily
        case alerts
    }
}

extension OpenWeatherOneCallResponse {
    static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return decoder
    }()
}
