import SwiftUI

// MARK: - Current UV Orb

struct CurrentUVOrb: View {
    let uvIndex: Double
    let maxUV: Double
    let category: UVCategory

    private var progress: Double {
        min(max(uvIndex / 12, 0), 1)
    }

    private var maxMarker: Double {
        min(max(maxUV / 12, 0), 1)
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(.white.opacity(0.18))

            Circle()
                .stroke(.white.opacity(0.18), lineWidth: 14)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(colors: category.accentColors, center: .center),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            Circle()
                .trim(from: max(maxMarker - 0.012, 0), to: maxMarker)
                .stroke(.primary.opacity(0.25), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))

            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.30),
                            Color.white.opacity(0.08)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .padding(22)

            VStack(spacing: 4) {
                Text(uvIndex.formatted(.number.precision(.fractionLength(1))))
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText())

                Text(category.rawValue.uppercased())
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .kerning(0.8)
            }
        }
        .frame(width: 132, height: 132)
        .shadow(color: .white.opacity(0.18), radius: 30)
        .animation(.easeInOut(duration: 0.45), value: progress)
    }
}

// MARK: - Sun Arc Shape

struct SunArcShape: Shape {
    func path(in rect: CGRect) -> Path {
        let radius = min(rect.width / 2, rect.height)
        let center = CGPoint(x: rect.midX, y: rect.maxY)

        var path = Path()
        path.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(180),
            endAngle: .degrees(0),
            clockwise: false
        )
        return path
    }
}

// MARK: - Error Card

struct ErrorCardView: View {
    let errorState: HomeViewModel.ErrorState
    let openURL: OpenURLAction

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(errorState.title, systemImage: "exclamationmark.triangle.fill")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)

            Text(errorState.message)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)

            if errorState.recoveryAction != nil {
                Button("Open Settings") {
                    guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                    openURL(url)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(red: 0.00, green: 0.79, blue: 0.99))
            }
        }
        .glassCard()
    }
}
