import SwiftUI
import UIKit

struct UVTabView: View {
    @Bindable var viewModel: HomeViewModel
    @Environment(\.openURL) private var openURL
    @State private var selectedRange: ForecastWindow = .twelveHours

    private var calendar: Calendar { .autoupdatingCurrent }

    private var currentHourStart: Date {
        calendar.dateInterval(of: .hour, for: viewModel.now)?.start ?? viewModel.now
    }

    private var forecastPeakDate: Date? {
        guard let uvData = viewModel.uvData else { return nil }

        let forecast = uvData.hourlyForecast
        let todayForecast = forecast.filter {
            calendar.isDate($0.date, equalTo: viewModel.now, toGranularity: .day)
        }

        if let todayPeak = todayForecast.max(by: { $0.uvIndex < $1.uvIndex }), todayPeak.uvIndex > 0.2 {
            return todayPeak.date
        }

        let upcomingForecast = forecast.filter { $0.date >= currentHourStart && $0.uvIndex > 0.2 }
        let groupedByDay = Dictionary(grouping: upcomingForecast) {
            calendar.startOfDay(for: $0.date)
        }

        if let nextDay = groupedByDay.keys.sorted().first,
           let nextDayPeak = groupedByDay[nextDay]?.max(by: { $0.uvIndex < $1.uvIndex }) {
            return nextDayPeak.date
        }

        return forecast.max(by: { $0.uvIndex < $1.uvIndex })?.date
    }

    private var chartWindow: ClosedRange<Date> {
        switch selectedRange {
        case .sixHours:
            let windowStart = calendar.date(byAdding: .hour, value: -3, to: currentHourStart) ?? currentHourStart
            let windowEnd = calendar.date(byAdding: .hour, value: 3, to: currentHourStart) ?? currentHourStart
            return windowStart...windowEnd

        case .twelveHours:
            let centerDate = forecastPeakDate ?? currentHourStart
            let windowStart = calendar.date(byAdding: .hour, value: -6, to: centerDate) ?? centerDate
            let windowEnd = calendar.date(byAdding: .hour, value: 6, to: centerDate) ?? centerDate
            return windowStart...windowEnd
        }
    }

    private var axisLabelDates: [Date] {
        let start = chartWindow.lowerBound

        switch selectedRange {
        case .sixHours:
            return [0, 2, 4, 6].compactMap {
                calendar.date(byAdding: .hour, value: $0, to: start)
            }

        case .twelveHours:
            return [0, 3, 6, 9, 12].compactMap {
                calendar.date(byAdding: .hour, value: $0, to: start)
            }
        }
    }

    /// Build the combined chart timeline from three sources:
    /// 1. Historical readings (hourly from OpenWeather time machine) → tagged .historical
    /// 2. Current live UV → tagged .live
    /// 3. Forecast readings (future hours) → tagged .forecast
    private var chartReadings: [ChartReading] {
        var readings: [ChartReading] = []
        var seenDates = Set<TimeInterval>()

        // 1. Historical readings — OpenWeather gives hourly history, so treat these as hourly anchors.
        for reading in viewModel.historicalReadings.sorted(by: { $0.date < $1.date }) {
            // Include any historical reading strictly before RIGHT NOW
            if reading.date < viewModel.now {
                let key = reading.date.timeIntervalSince1970.rounded()
                if !seenDates.contains(key) {
                    seenDates.insert(key)
                    readings.append(.init(date: reading.date, uvIndex: reading.uvIndex, kind: .historical))
                }
            }
        }

        // 2. Live reading at the exact current time (not the start of the hour)
        readings.append(.init(date: viewModel.now, uvIndex: viewModel.currentUV, kind: .live))

        // 3. Forecast readings (future hours)
        let hourKey: (Date) -> Date = { date in
            self.calendar.dateInterval(of: .hour, for: date)?.start ?? date
        }
        var seenForecastHours = Set<TimeInterval>()
        for reading in viewModel.uvData?.hourlyForecast ?? [] {
            let key = hourKey(reading.date).timeIntervalSince1970
            // Only add forecast points that are in the future
            if key > viewModel.now.timeIntervalSince1970 && !seenForecastHours.contains(key) {
                seenForecastHours.insert(key)
                readings.append(.init(date: reading.date, uvIndex: reading.uvIndex, kind: .forecast))
            }
        }

        readings.sort(by: { $0.date < $1.date })

        return readings.filter { $0.date >= chartWindow.lowerBound && $0.date <= chartWindow.upperBound }
    }

    private var peakReading: ChartReading? {
        chartReadings.max(by: { $0.uvIndex < $1.uvIndex })
    }

    private var chartSummaryText: String {
        guard !chartReadings.isEmpty else {
            return "Forecast details appear once UV data finishes loading."
        }

        let protectiveReadings = chartReadings.filter { $0.uvIndex >= 3 }
        if let first = protectiveReadings.first, let last = protectiveReadings.last {
            let start = first.date.formatted(.dateTime.hour(.defaultDigits(amPM: .abbreviated)))
            let end = last.date.formatted(.dateTime.hour(.defaultDigits(amPM: .abbreviated)))
            return "Sun protection recommended from \(start) to \(end)."
        }

        if let peakReading, peakReading.uvIndex > 0.2 {
            return "UV stays present but mostly below the moderate band."
        }

        return "UV remains minimal throughout this window."
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                heroCard

                // Window picker
                windowPicker

                HourlyUVChartView(
                    readings: chartReadings,
                    axisLabelDates: axisLabelDates,
                    rangeLabel: selectedRange.chartTitle,
                    summaryText: chartSummaryText
                )

                // Forecast quick metrics
                forecastMetricsRow

                sunTrackCard

                if let errorState = viewModel.errorState {
                    ErrorCardView(errorState: errorState, openURL: openURL)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 100)
        }
        .refreshable {
            await viewModel.refresh()
        }
    }

    // MARK: - Hero Card

    private var heroCard: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 10) {
                Label {
                    Text(viewModel.locationLabel)
                } icon: {
                    Image(systemName: "location.fill")
                }
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)

                Text(viewModel.currentCategory.rawValue)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)

                Text(viewModel.currentCategory.summary)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            CurrentUVOrb(
                uvIndex: viewModel.currentUV,
                maxUV: max(viewModel.maxUV, 1),
                category: viewModel.currentCategory
            )
        }
        .glassCard(cornerRadius: 28, padding: 18)
    }

    // MARK: - Window Picker

    private var windowPicker: some View {
        HStack(spacing: 8) {
            ForEach(ForecastWindow.allCases) { window in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        selectedRange = window
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(window.shortLabel)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)

                        Text(window.caption)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(.secondary)
                            .opacity(selectedRange == window ? 0.9 : 0.6)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .glassSegment(
                    selected: selectedRange == window,
                    tint: viewModel.currentCategory.accentColors.last ?? .orange,
                    cornerRadius: 16
                )
            }
        }
    }

    // MARK: - Forecast Quick Metrics

    private var forecastMetricsRow: some View {
        HStack(spacing: 10) {
            quickMetric(
                icon: "sunrise.fill",
                title: "Sunrise",
                value: viewModel.uvData?.sunrise.formatted(date: .omitted, time: .shortened) ?? "--"
            )

            quickMetric(
                icon: "sun.max.fill",
                title: "Peak",
                value: peakReading.map {
                    $0.date.formatted(.dateTime.hour(.defaultDigits(amPM: .abbreviated)))
                } ?? "--"
            )

            quickMetric(
                icon: "sunset.fill",
                title: "Sunset",
                value: viewModel.uvData?.sunset.formatted(date: .omitted, time: .shortened) ?? "--"
            )
        }
    }

    private func quickMetric(icon: String, title: String, value: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(.tertiary)

            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)

            Text(title)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
        .glassCardCompact(cornerRadius: 16, padding: 10)
    }

    // MARK: - Sun Track

    private var sunTrackCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Label("Sun Track", systemImage: "sun.horizon.fill")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)

                Spacer()

                Text(daylightStatusText)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .glassButton(selected: true, tint: .yellow)
            }

            GeometryReader { proxy in
                let size = proxy.size
                let point = sunPoint(in: size, progress: viewModel.sunProgress)

                ZStack {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.16),
                                    Color.white.opacity(0.03)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                    // Horizon line
                    Path { path in
                        path.move(to: CGPoint(x: 16, y: size.height - 14))
                        path.addLine(to: CGPoint(x: size.width - 16, y: size.height - 14))
                    }
                    .stroke(.white.opacity(0.18), lineWidth: 0.8)

                    // Dashed arc
                    SunArcShape()
                        .stroke(.white.opacity(0.16), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 8)

                    // Progress arc
                    SunArcShape()
                        .trim(from: 0, to: viewModel.sunProgress)
                        .stroke(
                            LinearGradient(
                                colors: viewModel.currentCategory.accentColors,
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
                        )
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 8)

                    // Sun marker
                    Circle()
                        .fill(Color(red: 1.00, green: 0.92, blue: 0.31))
                        .frame(width: 14, height: 14)
                        .shadow(color: Color(red: 1.00, green: 0.92, blue: 0.31).opacity(0.50), radius: 10)
                        .position(point)
                }
            }
            .frame(height: 110)

            // Sunrise / Noon / Sunset
            HStack {
                sunTimeLabel(time: viewModel.uvData?.sunrise, label: "Sunrise")
                Spacer()
                sunTimeLabel(time: viewModel.uvData?.solarNoon, label: "Solar Noon")
                Spacer()
                sunTimeLabel(time: viewModel.uvData?.sunset, label: "Sunset")
            }
        }
        .glassCard(cornerRadius: 26, padding: 16)
    }

    private func sunTimeLabel(time: Date?, label: String) -> some View {
        VStack(spacing: 3) {
            Text(time?.formatted(date: .omitted, time: .shortened) ?? "--")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)

            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.tertiary)
        }
    }

    private var daylightStatusText: String {
        guard let uvData = viewModel.uvData else {
            return "Loading…"
        }

        let remaining = uvData.sunset.timeIntervalSince(viewModel.now)
        guard remaining > 0 else {
            return "Sunset passed"
        }

        let hours = Int(remaining) / 3600
        let minutes = (Int(remaining) % 3600) / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m left"
        }

        return "\(minutes)m left"
    }

    private func sunPoint(in size: CGSize, progress: Double) -> CGPoint {
        let inset: CGFloat = 30
        let radius = min((size.width - inset * 2) / 2, size.height - 26)
        let center = CGPoint(x: size.width / 2, y: size.height - 14)
        let angle = Double.pi - (progress * Double.pi)

        return CGPoint(
            x: center.x + CGFloat(cos(angle)) * radius,
            y: center.y - CGFloat(sin(angle)) * radius
        )
    }
}

// MARK: - Forecast Window

private enum ForecastWindow: Int, CaseIterable, Identifiable {
    case sixHours = 6
    case twelveHours = 12

    var id: Int { rawValue }

    var hourCount: Int { rawValue }

    var shortLabel: String {
        switch self {
        case .sixHours:
            return "6H"
        case .twelveHours:
            return "12H"
        }
    }

    var caption: String {
        switch self {
        case .sixHours:
            return "Focused"
        case .twelveHours:
            return "Full Ridge"
        }
    }

    var chartTitle: String {
        switch self {
        case .sixHours:
            return "6-Hour Ridge"
        case .twelveHours:
            return "12-Hour Ridge"
        }
    }
}
