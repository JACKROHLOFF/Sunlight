import SwiftUI

struct UVGaugeView: View {
    let uvIndex: Double
    let maxUV: Double
    let category: UVCategory

    private var normalizedCurrent: Double {
        min(max(uvIndex / 12, 0), 1)
    }

    private var normalizedMax: Double {
        min(max(maxUV / 12, 0), 1)
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Label("UV Index", systemImage: category.systemImage)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)

                Spacer()

                Text("Max \(maxUV.formatted(.number.precision(.fractionLength(1))))")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.tertiary)
            }

            ZStack {
                // Background ring
                Circle()
                    .stroke(.black.opacity(0.06), lineWidth: 20)

                // Progress ring
                Circle()
                    .trim(from: 0, to: normalizedCurrent)
                    .stroke(
                        AngularGradient(colors: category.accentColors, center: .center),
                        style: StrokeStyle(lineWidth: 20, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                // Max marker
                Circle()
                    .trim(from: max(normalizedMax - 0.01, 0), to: normalizedMax)
                    .stroke(.primary.opacity(0.25), style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                // Center text
                VStack(spacing: 6) {
                    Text(uvIndex.formatted(.number.precision(.fractionLength(1))))
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)

                    Text(category.rawValue.uppercased())
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .kerning(1.2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(1, contentMode: .fit)
            .padding(8)
        }
        .glassCard()
    }
}

// MARK: - Theme Colors

extension UVCategory {

    // Accent colors matched to the standard UV index scale
    var accentColors: [Color] {
        switch self {
        case .low:
            // Green (UV 1-2)
            return [Color(red: 0.30, green: 0.69, blue: 0.31), Color(red: 0.40, green: 0.78, blue: 0.38)]
        case .moderate:
            // Yellow (UV 3-5)
            return [Color(red: 0.96, green: 0.83, blue: 0.15), Color(red: 0.98, green: 0.73, blue: 0.29)]
        case .high:
            // Orange (UV 6-7)
            return [Color(red: 0.98, green: 0.65, blue: 0.15), Color(red: 0.96, green: 0.49, blue: 0.12)]
        case .veryHigh:
            // Red (UV 8-10)
            return [Color(red: 0.90, green: 0.30, blue: 0.24), Color(red: 0.80, green: 0.20, blue: 0.18)]
        case .extreme:
            // Purple (UV 11+)
            return [Color(red: 0.58, green: 0.22, blue: 0.64), Color(red: 0.44, green: 0.18, blue: 0.52)]
        }
    }

    /// Color for a specific UV value — used for per-point chart coloring
    static func colorForUV(_ uv: Double) -> Color {
        // Green (0.30, 0.69, 0.31) → Yellow (0.96, 0.83, 0.15) → Orange → Red → Purple
        switch uv {
        case ..<2:
            // Solid green
            let t = max(uv, 0) / 2
            return Color(
                red: 0.24 + t * (0.34 - 0.24),
                green: 0.62 + t * (0.72 - 0.62),
                blue: 0.28 + t * (0.35 - 0.28)
            )
        case 2..<4:
            // Green → Yellow (smooth blend over UV 2-4)
            let t = (uv - 2) / 2
            return Color(
                red: 0.34 + t * (0.96 - 0.34),
                green: 0.72 + t * (0.83 - 0.72),
                blue: 0.35 + t * (0.15 - 0.35)
            )
        case 4..<6:
            // Yellow → Orange
            let t = (uv - 4) / 2
            return Color(
                red: 0.96 + t * (0.96 - 0.96),
                green: 0.83 + t * (0.49 - 0.83),
                blue: 0.15 + t * (0.12 - 0.15)
            )
        case 6..<8:
            // Orange → Red
            let t = (uv - 6) / 2
            return Color(
                red: 0.96 + t * (0.85 - 0.96),
                green: 0.49 + t * (0.22 - 0.49),
                blue: 0.12 + t * (0.16 - 0.12)
            )
        case 8..<11:
            // Red
            let t = (uv - 8) / 3
            return Color(
                red: 0.85 + t * (0.72 - 0.85),
                green: 0.22 + t * (0.20 - 0.22),
                blue: 0.16 + t * (0.32 - 0.16)
            )
        default:
            // Red → Purple (10+)
            let t = min((uv - 10) / 3, 1)
            return Color(
                red: 0.80 + t * (0.52 - 0.80),
                green: 0.20 + t * (0.18 - 0.20),
                blue: 0.18 + t * (0.58 - 0.18)
            )
        }
    }

    // Fallback background
    var backgroundColors: [Color] {
        Self.interpolatedBackground(for: 2)
    }

    /// Background gradient driven by UV index.
    /// Yellow starts ~4-5, orange ~6-7, red ~8-10, purple hints at 11+.
    static func interpolatedBackground(for uvIndex: Double) -> [Color] {
        // Piecewise interpolation for a gentler, more accurate progression
        let clamped = max(uvIndex, 0)

        let topColor: (Double, Double, Double)
        let botColor: (Double, Double, Double)

        if clamped < 3 {
            // UV 0-3: Cool light blue
            let t = clamped / 3
            topColor = (
                0.69 + t * (0.78 - 0.69),
                0.90 + t * (0.92 - 0.90),
                0.98 + t * (0.88 - 0.98)
            )
            botColor = (
                0.62 + t * (0.72 - 0.62),
                0.86 + t * (0.89 - 0.86),
                0.97 + t * (0.85 - 0.97)
            )
        } else if clamped < 6 {
            // UV 3-6: Blue → warm yellow/gold
            let t = (clamped - 3) / 3
            topColor = (
                0.78 + t * (0.97 - 0.78),
                0.92 + t * (0.90 - 0.92),
                0.88 + t * (0.62 - 0.88)
            )
            botColor = (
                0.72 + t * (0.94 - 0.72),
                0.89 + t * (0.84 - 0.89),
                0.85 + t * (0.48 - 0.85)
            )
        } else if clamped < 9 {
            // UV 6-9: Gold → warm orange/red
            let t = (clamped - 6) / 3
            topColor = (
                0.97 + t * (0.95 - 0.97),
                0.90 + t * (0.72 - 0.90),
                0.62 + t * (0.52 - 0.62)
            )
            botColor = (
                0.94 + t * (0.88 - 0.94),
                0.84 + t * (0.62 - 0.84),
                0.48 + t * (0.44 - 0.48)
            )
        } else {
            // UV 9+: Orange/red → purple tint
            let t = min((clamped - 9) / 4, 1)
            topColor = (
                0.95 + t * (0.82 - 0.95),
                0.72 + t * (0.58 - 0.72),
                0.52 + t * (0.68 - 0.52)
            )
            botColor = (
                0.88 + t * (0.72 - 0.88),
                0.62 + t * (0.46 - 0.62),
                0.44 + t * (0.62 - 0.44)
            )
        }

        return [
            Color(red: topColor.0, green: topColor.1, blue: topColor.2),
            Color(red: botColor.0, green: botColor.1, blue: botColor.2)
        ]
    }
}
