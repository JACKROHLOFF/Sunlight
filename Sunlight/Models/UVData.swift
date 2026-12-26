import Foundation

struct UVData: Equatable, Sendable {
    struct HourlyReading: Identifiable, Equatable, Sendable {
        let date: Date
        let uvIndex: Double

        var id: Date { date }
        var category: UVCategory { UVCategory(uvIndex: uvIndex) }
    }

    let generatedAt: Date
    let latitude: Double
    let longitude: Double
    let currentUV: Double
    let maxUV: Double
    let historicalReadings: [HourlyReading]
    let hourlyForecast: [HourlyReading]
    let sunrise: Date
    let solarNoon: Date
    let sunset: Date

    var currentCategory: UVCategory {
        UVCategory(uvIndex: currentUV)
    }

    func next12Hours(from date: Date = .now) -> [HourlyReading] {
        let calendar = Calendar.autoupdatingCurrent
        let startOfHour = calendar.dateInterval(of: .hour, for: date)?.start ?? date

        return Array(
            hourlyForecast
                .filter { $0.date >= startOfHour }
                .prefix(12)
        )
    }

    func peakCenteredWindow(hoursAroundPeak: Int = 6) -> [HourlyReading] {
        guard !hourlyForecast.isEmpty else { return [] }
        guard let peakIndex = hourlyForecast.indices.max(by: { hourlyForecast[$0].uvIndex < hourlyForecast[$1].uvIndex }) else {
            return []
        }

        let lowerBound = max(hourlyForecast.startIndex, peakIndex - hoursAroundPeak)
        let upperBound = min(hourlyForecast.index(before: hourlyForecast.endIndex), peakIndex + hoursAroundPeak)

        return Array(hourlyForecast[lowerBound...upperBound])
    }

    func sunProgress(at date: Date = .now) -> Double {
        guard date > sunrise else { return 0 }
        guard date < sunset else { return 1 }

        let duration = sunset.timeIntervalSince(sunrise)
        guard duration > 0 else { return 0 }

        let elapsed = date.timeIntervalSince(sunrise)
        return min(max(elapsed / duration, 0), 1)
    }
}

enum UVCategory: String, CaseIterable, Identifiable, Sendable {
    case low = "Low"
    case moderate = "Moderate"
    case high = "High"
    case veryHigh = "Very High"
    case extreme = "Extreme"

    var id: String { rawValue }

    init(uvIndex: Double) {
        switch uvIndex {
        case ..<3:
            self = .low
        case ..<6:
            self = .moderate
        case ..<8:
            self = .high
        case ..<11:
            self = .veryHigh
        default:
            self = .extreme
        }
    }

    var summary: String {
        switch self {
        case .low:
            return "Comfortable daylight. Baseline protection is usually enough."
        case .moderate:
            return "Noticeable UV. Sunglasses, SPF, and shade breaks matter."
        case .high:
            return "Fast exposure window. Plan shorter sessions and reapply sunscreen."
        case .veryHigh:
            return "Skin stress builds quickly. Prioritize shade and protective clothing."
        case .extreme:
            return "Direct sun can become unsafe very quickly. Keep sessions brief."
        }
    }

    var systemImage: String {
        switch self {
        case .low:
            return "sun.min"
        case .moderate:
            return "sun.max"
        case .high:
            return "sun.max.circle"
        case .veryHigh:
            return "sun.max.trianglebadge.exclamationmark"
        case .extreme:
            return "sun.max.circle.fill"
        }
    }
}
