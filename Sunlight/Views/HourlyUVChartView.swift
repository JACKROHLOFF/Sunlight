import SwiftUI

// MARK: - Chart Reading (pre-merged data point)

struct ChartReading: Identifiable {
    let date: Date
    let uvIndex: Double
    let kind: Kind

    enum Kind {
        case historical  // solid line, solid fill
        case live        // the "now" point
        case forecast    // dashed line, light fill
    }

    var id: Date { date }
    var isActual: Bool { kind != .forecast }
    var category: UVCategory { UVCategory(uvIndex: uvIndex) }
}

// MARK: - Interpolated selection result

private struct InterpolatedSample {
    let uvIndex: Double
    let date: Date
    let kind: ChartReading.Kind
    var category: UVCategory { UVCategory(uvIndex: uvIndex) }
}

private struct InterpolatedReading {
    let sample: InterpolatedSample
    let uvIndex: Double
    let date: Date
    let position: CGPoint
    let kind: ChartReading.Kind
    var category: UVCategory { UVCategory(uvIndex: uvIndex) }
}

private struct CurveSample {
    let domainX: Double
    let uvIndex: Double
    let point: CGPoint
}

private struct AxisLabelItem: Identifiable {
    let date: Date
    let x: CGFloat
    let isActive: Bool

    var id: TimeInterval { date.timeIntervalSince1970 }
}

private struct PCHIPInterpolator {
    private let xValues: [Double]
    private let yValues: [Double]
    private let slopes: [Double]

    init?(xValues: [Double], yValues: [Double]) {
        guard xValues.count == yValues.count, xValues.count >= 2 else { return nil }
        self.xValues = xValues
        self.yValues = yValues
        self.slopes = Self.computeSlopes(xValues: xValues, yValues: yValues)
    }

    func value(at x: Double) -> Double {
        let clampedX = min(max(x, xValues[0]), xValues[xValues.count - 1])
        let interval = intervalIndex(for: clampedX)
        let startX = xValues[interval]
        let endX = xValues[interval + 1]
        let width = endX - startX
        guard width > 0 else { return yValues[interval] }

        let t = (clampedX - startX) / width
        let h00 = (2 * t * t * t) - (3 * t * t) + 1
        let h10 = (t * t * t) - (2 * t * t) + t
        let h01 = (-2 * t * t * t) + (3 * t * t)
        let h11 = (t * t * t) - (t * t)

        return (h00 * yValues[interval])
            + (h10 * width * slopes[interval])
            + (h01 * yValues[interval + 1])
            + (h11 * width * slopes[interval + 1])
    }

    private func intervalIndex(for x: Double) -> Int {
        for index in 0..<(xValues.count - 1) where x <= xValues[index + 1] {
            return index
        }
        return xValues.count - 2
    }

    private static func computeSlopes(xValues: [Double], yValues: [Double]) -> [Double] {
        let pointCount = xValues.count
        if pointCount == 2 {
            let slope = (yValues[1] - yValues[0]) / (xValues[1] - xValues[0])
            return [slope, slope]
        }

        let intervalWidths = zip(xValues, xValues.dropFirst()).map { current, next in
            next - current
        }
        let secants = zip(yValues, yValues.dropFirst()).enumerated().map { index, pair in
            (pair.1 - pair.0) / intervalWidths[index]
        }

        var slopes = Array(repeating: 0.0, count: pointCount)
        slopes[0] = endpointSlope(
            currentWidth: intervalWidths[0],
            adjacentWidth: intervalWidths[1],
            currentSecant: secants[0],
            adjacentSecant: secants[1]
        )
        slopes[pointCount - 1] = endpointSlope(
            currentWidth: intervalWidths[pointCount - 2],
            adjacentWidth: intervalWidths[pointCount - 3],
            currentSecant: secants[pointCount - 2],
            adjacentSecant: secants[pointCount - 3]
        )

        if pointCount > 2 {
            for index in 1..<(pointCount - 1) {
                let leftSecant = secants[index - 1]
                let rightSecant = secants[index]

                if leftSecant == 0 || rightSecant == 0 || !haveSameSign(leftSecant, rightSecant) {
                    slopes[index] = 0
                    continue
                }

                let leftWidth = intervalWidths[index - 1]
                let rightWidth = intervalWidths[index]
                let w1 = (2 * rightWidth) + leftWidth
                let w2 = rightWidth + (2 * leftWidth)
                slopes[index] = (w1 + w2) / ((w1 / leftSecant) + (w2 / rightSecant))
            }
        }

        return slopes
    }

    private static func endpointSlope(
        currentWidth: Double,
        adjacentWidth: Double,
        currentSecant: Double,
        adjacentSecant: Double
    ) -> Double {
        guard currentSecant != 0 else { return 0 }

        let rawSlope = (((2 * currentWidth) + adjacentWidth) * currentSecant
            - (currentWidth * adjacentSecant))
            / (currentWidth + adjacentWidth)

        if !haveSameSign(rawSlope, currentSecant) {
            return 0
        }

        if !haveSameSign(currentSecant, adjacentSecant), abs(rawSlope) > abs(3 * currentSecant) {
            return 3 * currentSecant
        }

        return rawSlope
    }

    private static func haveSameSign(_ lhs: Double, _ rhs: Double) -> Bool {
        (lhs > 0 && rhs > 0) || (lhs < 0 && rhs < 0)
    }
}

// MARK: - Chart View

struct HourlyUVChartView: View {
    let readings: [ChartReading]
    let axisLabelDates: [Date]
    let rangeLabel: String
    let summaryText: String

    /// Tracks the raw x position for smooth sliding. nil = no active drag.
    @State private var dragX: CGFloat?

    private let chartMaxValue: Double = 12

    private var liveIndex: Int? {
        readings.firstIndex(where: { $0.kind == .live })
    }

    /// The last index that is actual (historical or live)
    private var actualEndIndex: Int? {
        readings.lastIndex(where: \.isActual)
    }

    private var domainStart: Double {
        readings.first?.date.timeIntervalSinceReferenceDate ?? 0
    }

    private var domainValues: [Double] {
        readings.map { $0.date.timeIntervalSinceReferenceDate - domainStart }
    }

    private var maxDomainX: Double {
        domainValues.last ?? 0
    }

    private var displayUVValues: [Double] {
        smoothedDisplayUVValues()
    }

    private var interpolator: PCHIPInterpolator? {
        PCHIPInterpolator(
            xValues: domainValues,
            yValues: displayUVValues
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header — rendered from interpolated value
            chartHeader

            if readings.isEmpty {
                Text("Forecast loads after location and UV data arrive.")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 20)
            } else {
                chartBody

                Text(summaryText)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .glassCard(cornerRadius: 28, padding: 18)
        .animation(.easeInOut(duration: 0.35), value: readings.map(\.uvIndex))
        .onChange(of: readings.map(\.id)) { _, _ in
            dragX = nil
        }
    }

    // MARK: - Header (uses interpolated values)

    private var chartHeader: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                Label(rangeLabel, systemImage: "mountain.2.fill")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)

                // We compute the display reading once here for the header
                // The actual interpolation happens inside GeometryReader in chartBody
                // For the header, we fall back to live or peak reading
                let displayReading = headerReading

                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(displayReading.uvIndex.formatted(.number.precision(.fractionLength(1))))
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                        .contentTransition(.numericText())

                    Text(displayReading.category.rawValue)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 6) {
                    Text(displayReading.date.formatted(.dateTime.hour(.defaultDigits(amPM: .abbreviated))))
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.tertiary)

                    if displayReading.kind == .live && dragX == nil {
                        Text("LIVE")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(red: 0.34, green: 0.82, blue: 0.43), in: Capsule())
                    } else if displayReading.kind == .forecast {
                        Text("FORECAST")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(.tertiary)
                    }
                }
            }

            Spacer(minLength: 0)
        }
    }

    /// For the header text — when no drag is active, show live; when dragging, approximate
    private var headerReading: InterpolatedSample {
        if let dragX, let interpolated = interpolatedSample(atFraction: dragX) {
            return interpolated
        }

        if let liveIndex, readings.indices.contains(liveIndex) {
            return interpolatedSample(atIndex: liveIndex)
        }

        if let peakReading = readings.max(by: { $0.uvIndex < $1.uvIndex }) {
            return interpolatedSample(for: peakReading)
        }

        return InterpolatedSample(uvIndex: 0, date: .now, kind: .live)
    }

    // MARK: - Chart Body

    private var chartBody: some View {
        GeometryReader { proxy in
            let plotHeight = max(proxy.size.height - 32, 160)
            let size = CGSize(width: proxy.size.width, height: plotHeight)
            let anchorPoints = chartPoints(in: size)
            let actualCurvePoints = actualCurvePoints(in: size)
            let forecastCurvePoints = forecastCurvePoints(in: size)

            // Compute interpolated marker position
            let marker: InterpolatedReading? = {
                if let dragX {
                    return interpolateAt(fraction: dragX, in: size)
                }
                if let liveIndex, anchorPoints.indices.contains(liveIndex) {
                    return InterpolatedReading(
                        sample: interpolatedSample(atIndex: liveIndex),
                        uvIndex: displayUVValues[safe: liveIndex] ?? readings[liveIndex].uvIndex,
                        date: readings[liveIndex].date,
                        position: anchorPoints[liveIndex],
                        kind: .live
                    )
                }
                return nil
            }()

            VStack(spacing: 10) {
                ZStack {
                    plotBackground(size: size)

                    // Solid historical fill
                    if let solidArea = solidAreaPath(for: actualCurvePoints, in: size) {
                        solidArea.fill(
                            LinearGradient(
                                colors: fillColorsForData,
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }

                    // Light forecast fill
                    if let forecastArea = forecastAreaPath(for: forecastCurvePoints, in: size) {
                        forecastArea.fill(
                            LinearGradient(
                                colors: fillColorsForData.map { $0.opacity(0.25) } + [.clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }

                    // Per-segment colored lines (actual = solid, forecast = dashed)
                    segmentedLines(actualCurvePoints: actualCurvePoints, forecastCurvePoints: forecastCurvePoints)

                    // "Now" divider
                    if let liveIndex, let livePoint = anchorPoints[safe: liveIndex] {
                        Path { path in
                            path.move(to: CGPoint(x: livePoint.x, y: 0))
                            path.addLine(to: CGPoint(x: livePoint.x, y: size.height))
                        }
                        .stroke(.white.opacity(0.30), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    }

                    // Active marker: full-height vertical line + dot
                    if let marker {
                        // Full-height vertical line (top to bottom)
                        Path { path in
                            path.move(to: CGPoint(x: marker.position.x, y: 0))
                            path.addLine(to: CGPoint(x: marker.position.x, y: size.height))
                        }
                        .stroke(
                            Color.black.opacity(0.18),
                            style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
                        )

                        // Dot
                        Circle()
                            .fill(.white)
                            .frame(width: 16, height: 16)
                            .shadow(color: .black.opacity(0.15), radius: 8)
                            .overlay {
                                Circle().stroke(.black.opacity(0.10), lineWidth: 1)
                            }
                            .position(marker.position)
                    }
                }
                .frame(height: plotHeight)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let chartWidth = max(size.width - 16, 1)
                            let fraction = (value.location.x - 8) / chartWidth
                            dragX = min(max(fraction, 0), 1)
                        }
                        .onEnded { _ in
                            dragX = nil
                        }
                )

                axisLabels(in: size)
            }
        }
        .frame(height: 250)
    }

    // MARK: - Smooth Interpolation

    /// Given a fraction [0…1] across the chart width, evaluate the shape-preserving cubic curve.
    private func interpolateAt(fraction: CGFloat, in size: CGSize) -> InterpolatedReading? {
        guard let sample = interpolatedSample(atFraction: fraction) else { return nil }
        let domainX = domainX(for: fraction)

        return InterpolatedReading(
            sample: sample,
            uvIndex: sample.uvIndex,
            date: sample.date,
            position: CGPoint(
                x: xPosition(for: domainX, in: size.width),
                y: yPosition(for: sample.uvIndex, in: size.height)
            ),
            kind: sample.kind
        )
    }

    private func interpolatedSample(atFraction fraction: CGFloat) -> InterpolatedSample? {
        interpolatedSample(atDomainX: domainX(for: fraction))
    }

    private func interpolatedSample(atDomainX domainX: Double) -> InterpolatedSample? {
        guard !readings.isEmpty else { return nil }
        guard readings.count > 1 else { return readings.first.map(interpolatedSample(for:)) }

        let clampedDomainX = min(max(domainX, 0), maxDomainX)
        let (leftIndex, rightIndex, t) = bracketedSegment(for: clampedDomainX)

        if leftIndex == rightIndex {
            return interpolatedSample(atIndex: leftIndex)
        }

        let interpolatedUV = interpolatedUV(atDomainX: clampedDomainX)
        let leftDate = readings[leftIndex].date
        let rightDate = readings[rightIndex].date
        let interpolatedTime = leftDate.timeIntervalSince1970
            + (t * (rightDate.timeIntervalSince1970 - leftDate.timeIntervalSince1970))
        let kind = t < 0.5 ? readings[leftIndex].kind : readings[rightIndex].kind

        return InterpolatedSample(
            uvIndex: max(interpolatedUV, 0),
            date: Date(timeIntervalSince1970: interpolatedTime),
            kind: kind
        )
    }

    private func interpolatedUV(atDomainX domainX: Double) -> Double {
        let clampedDomainX = min(max(domainX, 0), maxDomainX)

        if let interpolator {
            return max(interpolator.value(at: clampedDomainX), 0)
        }

        guard readings.count > 1 else {
            return max(displayUVValues.first ?? readings.first?.uvIndex ?? 0, 0)
        }

        let (leftIndex, rightIndex, t) = bracketedSegment(for: clampedDomainX)
        let leftUV = displayUVValues[safe: leftIndex] ?? readings[leftIndex].uvIndex
        let rightUV = displayUVValues[safe: rightIndex] ?? readings[rightIndex].uvIndex
        return max(leftUV + (t * (rightUV - leftUV)), 0)
    }

    private func domainX(for fraction: CGFloat) -> Double {
        let clampedFraction = min(max(fraction, 0), 1)
        return Double(clampedFraction) * maxDomainX
    }

    private func xPosition(for domainX: Double, in width: CGFloat) -> CGFloat {
        let usableWidth = max(width - 16, 1)
        let maxDomainForPosition = max(maxDomainX, 1)
        return 8 + (CGFloat(domainX / maxDomainForPosition) * usableWidth)
    }

    private func bracketedSegment(for domainX: Double) -> (leftIndex: Int, rightIndex: Int, t: Double) {
        guard domainValues.count > 1 else { return (0, 0, 0) }

        if domainX <= domainValues[0] {
            return (0, 0, 0)
        }

        if domainX >= domainValues[domainValues.count - 1] {
            let lastIndex = domainValues.count - 1
            return (lastIndex, lastIndex, 0)
        }

        for index in 0..<(domainValues.count - 1) {
            let leftDomain = domainValues[index]
            let rightDomain = domainValues[index + 1]

            if domainX <= rightDomain {
                let width = rightDomain - leftDomain
                let t = width > 0 ? (domainX - leftDomain) / width : 0
                return (index, index + 1, t)
            }
        }

        let lastIndex = domainValues.count - 1
        return (lastIndex, lastIndex, 0)
    }

    private func sampledCurvePoints(from startDomainX: Double, to endDomainX: Double, in size: CGSize) -> [CurveSample] {
        guard !readings.isEmpty, startDomainX <= endDomainX else { return [] }

        guard readings.count > 1 else {
            let onlyDomain = min(max(startDomainX, 0), maxDomainX)
            let onlyUV = interpolatedUV(atDomainX: onlyDomain)
            return [
                CurveSample(
                    domainX: onlyDomain,
                    uvIndex: onlyUV,
                    point: CGPoint(
                        x: xPosition(for: onlyDomain, in: size.width),
                        y: yPosition(for: onlyUV, in: size.height)
                    )
                )
            ]
        }

        let startSegment = bracketedSegment(for: startDomainX).leftIndex
        let endSegment = bracketedSegment(for: endDomainX).leftIndex
        var samples: [CurveSample] = []

        for segmentIndex in startSegment...endSegment {
            let segmentStart = max(startDomainX, domainValues[segmentIndex])
            let nextIndex = min(segmentIndex + 1, domainValues.count - 1)
            let segmentEnd = min(endDomainX, domainValues[nextIndex])
            guard segmentEnd > segmentStart else { continue }

            for sampleIndex in 0..<16 {
                let progress = Double(sampleIndex) / 16.0
                let domainX = segmentStart + ((segmentEnd - segmentStart) * progress)
                let uvIndex = interpolatedUV(atDomainX: domainX)
                samples.append(
                    CurveSample(
                        domainX: domainX,
                        uvIndex: uvIndex,
                        point: CGPoint(
                            x: xPosition(for: domainX, in: size.width),
                            y: yPosition(for: uvIndex, in: size.height)
                        )
                    )
                )
            }
        }

        let finalDomainX = min(max(endDomainX, 0), maxDomainX)
        let finalUV = interpolatedUV(atDomainX: finalDomainX)
        samples.append(
            CurveSample(
                domainX: finalDomainX,
                uvIndex: finalUV,
                point: CGPoint(
                    x: xPosition(for: finalDomainX, in: size.width),
                    y: yPosition(for: finalUV, in: size.height)
                )
            )
        )

        return samples
    }

    private func actualCurvePoints(in size: CGSize) -> [CurveSample] {
        guard let actualEndIndex else { return [] }
        return sampledCurvePoints(from: 0, to: domainValues[actualEndIndex], in: size)
    }

    private func forecastCurvePoints(in size: CGSize) -> [CurveSample] {
        guard !readings.isEmpty else { return [] }

        guard let actualEndIndex else {
            return sampledCurvePoints(from: 0, to: maxDomainX, in: size)
        }

        guard actualEndIndex < readings.count - 1 else { return [] }
        return sampledCurvePoints(from: domainValues[actualEndIndex], to: maxDomainX, in: size)
    }

    // MARK: - Plot Background

    private func plotBackground(size: CGSize) -> some View {
        ZStack(alignment: .leading) {
            ForEach([3.0, 6.0, 8.0, 11.0], id: \.self) { threshold in
                let y = yPosition(for: threshold, in: size.height)
                Path { path in
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: size.width, y: y))
                }
                .stroke(.white.opacity(0.10), style: StrokeStyle(lineWidth: 0.5, dash: [4, 6]))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.08))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 0.5)
        }
    }

    // MARK: - Axis Labels

    private func axisLabels(in size: CGSize) -> some View {
        let items = axisLabelItems(in: size)

        return ZStack(alignment: .topLeading) {
            ForEach(items) { item in
                Text(item.date.formatted(.dateTime.hour(.defaultDigits(amPM: .abbreviated))))
                    .font(.system(size: 11, weight: item.isActive ? .bold : .medium, design: .rounded))
                    .foregroundStyle(item.isActive ? .primary : .tertiary)
                    .frame(width: 54)
                    .offset(
                        x: min(max(item.x - 27, 0), max(size.width - 54, 0)),
                        y: 0
                    )
            }
        }
        .frame(height: 18)
    }

    private func axisLabelItems(in size: CGSize) -> [AxisLabelItem] {
        guard !readings.isEmpty else { return [] }

        let labels = resolvedAxisLabelDates
        let liveDate = liveIndex.flatMap { readings[safe: $0]?.date }
        return labels.map { date in
            let domainX = max(date.timeIntervalSinceReferenceDate - domainStart, 0)
            let isActive = dragX == nil && (liveDate.map { $0 == date } ?? false)
            return AxisLabelItem(
                date: date,
                x: xPosition(for: domainX, in: size.width),
                isActive: isActive
            )
        }
    }

    private var resolvedAxisLabelDates: [Date] {
        guard let firstDate = readings.first?.date, let lastDate = readings.last?.date else { return [] }

        let requestedDates = axisLabelDates
            .filter { $0 >= firstDate && $0 <= lastDate }
            .uniquedByHour()

        if !requestedDates.isEmpty {
            return requestedDates
        }

        let totalDuration = lastDate.timeIntervalSince(firstDate)
        guard totalDuration > 0 else { return [firstDate] }

        return [
            firstDate,
            firstDate.addingTimeInterval(totalDuration / 2),
            lastDate
        ].uniquedByHour()
    }

    // MARK: - Colors

    /// UV-intensity-matched fill gradient (top = highest UV color, bottom = clear)
    private var fillColorsForData: [Color] {
        let maxUV = displayUVValues.max() ?? readings.map(\.uvIndex).max() ?? 6
        return [
            UVCategory.colorForUV(maxUV).opacity(0.50),
            UVCategory.colorForUV(maxUV * 0.65).opacity(0.35),
            UVCategory.colorForUV(maxUV * 0.3).opacity(0.18),
            Color.clear
        ]
    }

    /// Actual samples are stroked segment-by-segment to keep the UV-matched coloring.
    /// Forecast samples are stroked as a single dashed path so the dash rhythm stays clean.
    private func segmentedLines(actualCurvePoints: [CurveSample], forecastCurvePoints: [CurveSample]) -> some View {
        return Canvas { context, canvasSize in
            for (start, end) in zip(actualCurvePoints, actualCurvePoints.dropFirst()) {
                let midUV = (start.uvIndex + end.uvIndex) / 2
                let color = UVCategory.colorForUV(midUV)

                var path = Path()
                path.move(to: start.point)
                path.addLine(to: end.point)

                context.stroke(
                    path,
                    with: .color(color),
                    style: StrokeStyle(
                        lineWidth: 4.5,
                        lineCap: .round,
                        lineJoin: .round
                    )
                )
            }

            guard let first = forecastCurvePoints.first, forecastCurvePoints.count > 1 else { return }

            let gradientColors = gradientColors(for: forecastCurvePoints)
            var forecastPath = Path()
            forecastPath.move(to: first.point)
            for sample in forecastCurvePoints.dropFirst() {
                forecastPath.addLine(to: sample.point)
            }

            context.stroke(
                forecastPath,
                with: .linearGradient(
                    Gradient(colors: gradientColors),
                    startPoint: CGPoint(x: first.point.x, y: 0),
                    endPoint: CGPoint(x: forecastCurvePoints.last?.point.x ?? first.point.x, y: 0)
                ),
                style: StrokeStyle(
                    lineWidth: 3.5,
                    lineCap: .round,
                    lineJoin: .round,
                    dash: [8, 6]
                )
            )
        }
    }

    private func gradientColors(for samples: [CurveSample]) -> [Color] {
        guard !samples.isEmpty else { return [.orange] }
        let stops = min(4, max(samples.count, 2))
        return (0..<stops).map { stopIndex in
            let progress = stops == 1 ? 0.0 : Double(stopIndex) / Double(stops - 1)
            let sampleIndex = min(
                Int((progress * Double(samples.count - 1)).rounded()),
                samples.count - 1
            )
            return UVCategory.colorForUV(samples[sampleIndex].uvIndex)
        }
    }

    // MARK: - Point Calculations

    private func chartPoints(in size: CGSize) -> [CGPoint] {
        guard !readings.isEmpty else { return [] }
        return readings.enumerated().map { index, reading in
            CGPoint(
                x: xPosition(for: domainValues[safe: index] ?? 0, in: size.width),
                y: yPosition(for: displayUVValues[safe: index] ?? reading.uvIndex, in: size.height)
            )
        }
    }

    private func interpolatedSample(atIndex index: Int) -> InterpolatedSample {
        let reading = readings[index]
        return InterpolatedSample(
            uvIndex: displayUVValues[safe: index] ?? reading.uvIndex,
            date: reading.date,
            kind: reading.kind
        )
    }

    private func interpolatedSample(for reading: ChartReading) -> InterpolatedSample {
        guard let index = readings.firstIndex(where: { $0.id == reading.id }) else {
            return InterpolatedSample(uvIndex: reading.uvIndex, date: reading.date, kind: reading.kind)
        }
        return interpolatedSample(atIndex: index)
    }

    private func smoothedDisplayUVValues() -> [Double] {
        let rawValues = readings.map(\.uvIndex)
        let historicalIndices = readings.indices.filter { readings[$0].kind == .historical }

        guard historicalIndices.count >= 2 else { return rawValues }

        var smoothedValues = rawValues

        for index in historicalIndices {
            // OpenWeather historical UV is hourly, so use a display-only smoothing pass
            // across nearby timeline points to soften staircase edges.
            let lowerBound = max(readings.startIndex, index - 2)
            let upperBound = min(readings.endIndex - 1, index + 2)
            let neighborhoodIndices = Array(lowerBound...upperBound)

            let weightedComponents = neighborhoodIndices.map { neighborIndex -> (value: Double, weight: Double) in
                let distance = abs(neighborIndex - index)
                let baseWeight: Double

                switch distance {
                case 0:
                    baseWeight = 5
                case 1:
                    baseWeight = 3
                default:
                    baseWeight = 1
                }

                let kindWeight: Double
                switch readings[neighborIndex].kind {
                case .historical:
                    kindWeight = 1.0
                case .live:
                    kindWeight = 1.15
                case .forecast:
                    kindWeight = 0.85
                }

                return (rawValues[neighborIndex], baseWeight * kindWeight)
            }

            let weightedSum = weightedComponents.reduce(0.0) { $0 + ($1.value * $1.weight) }
            let totalWeight = weightedComponents.reduce(0.0) { $0 + $1.weight }
            guard totalWeight > 0 else { continue }

            let averagedValue = weightedSum / totalWeight
            smoothedValues[index] = max((rawValues[index] * 0.2) + (averagedValue * 0.8), 0)
        }

        return smoothedValues
    }

    private func yPosition(for value: Double, in height: CGFloat) -> CGFloat {
        let normalized = min(max(value / chartMaxValue, 0), 1)
        return height - (CGFloat(normalized) * height)
    }

    // MARK: - Area Fills

    private func solidAreaPath(for samples: [CurveSample], in size: CGSize) -> Path? {
        guard let first = samples.first, let last = samples.last, samples.count > 1 else { return nil }
        var path = Path()
        path.move(to: CGPoint(x: first.point.x, y: size.height))
        path.addLine(to: first.point)
        for sample in samples.dropFirst() {
            path.addLine(to: sample.point)
        }
        path.addLine(to: CGPoint(x: last.point.x, y: size.height))
        path.closeSubpath()
        return path
    }

    private func forecastAreaPath(for samples: [CurveSample], in size: CGSize) -> Path? {
        guard let first = samples.first, let last = samples.last, samples.count > 1 else { return nil }
        var path = Path()
        path.move(to: CGPoint(x: first.point.x, y: size.height))
        path.addLine(to: first.point)
        for sample in samples.dropFirst() {
            path.addLine(to: sample.point)
        }
        path.addLine(to: CGPoint(x: last.point.x, y: size.height))
        path.closeSubpath()
        return path
    }
}

private extension ChartReading {
    var interpolatedSample: InterpolatedSample {
        InterpolatedSample(uvIndex: uvIndex, date: date, kind: kind)
    }
}

private extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index]
            : nil
    }
}

private extension Array where Element == Date {
    func uniquedByHour() -> [Date] {
        var seenHours = Set<TimeInterval>()
        return filter { date in
            let key = date.timeIntervalSince1970.rounded(.towardZero) / 3600
            return seenHours.insert(key).inserted
        }
    }
}
