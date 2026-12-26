import SwiftUI

struct TanningTabView: View {
    @Bindable var viewModel: HomeViewModel

    private let capri = Color(red: 0.00, green: 0.79, blue: 0.99)

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                // Compact header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Tanning")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)

                        Text(viewModel.isSessionActive ? "Session Active" : "Ready to Start")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    if viewModel.isSessionActive {
                        Image(systemName: "timer")
                            .font(.system(size: 28))
                            .foregroundStyle(.secondary)
                            .symbolEffect(.pulse, isActive: true)
                    }
                }
                .padding(.horizontal, 4)
                .padding(.top, 8)

                // Active session countdown
                if viewModel.isSessionActive {
                    activeSessionCard
                }

                // Exposure + profile combined
                profileAndMetricsCard

                // Session button
                sessionButton

                // Notification inline
                notificationRow
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 100)
        }
    }

    // MARK: - Active Session

    private var activeSessionCard: some View {
        VStack(spacing: 10) {
            if let countdown = viewModel.sessionCountdownText {
                Text(countdown)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                    .monospacedDigit()
            }

            Text(viewModel.reminderDescription)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .glassCard(cornerRadius: 24, padding: 20)
    }

    // MARK: - Profile + Metrics Combined

    private var profileAndMetricsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Profile section
            Label("Profile & Exposure", systemImage: "person.fill")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                // Skin Type picker
                VStack(alignment: .leading, spacing: 4) {
                    Text("Skin Type")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(.tertiary)

                    Picker("Skin Type", selection: $viewModel.selectedSkinType) {
                        ForEach(FitzpatrickSkinType.allCases) { type in
                            Text(type.title).tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(capri)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                // SPF
                VStack(alignment: .leading, spacing: 4) {
                    Text("SPF Level")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(.tertiary)

                    Stepper(value: $viewModel.spfLevel, in: 1...100) {
                        Text("SPF \(viewModel.spfLevel)")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.primary)
                    }
                    .tint(capri)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }

            // Exposure metrics inline
            HStack(spacing: 10) {
                metricPill(icon: "sun.max.fill", title: "UV", value: viewModel.currentUV.formatted(.number.precision(.fractionLength(1))))
                metricPill(icon: "shield.lefthalf.filled", title: "Safe", value: "\(viewModel.safeExposureMinutes)m")
                if let burnTime = viewModel.burnTimeMinutes {
                    metricPill(icon: "flame.fill", title: "Burn", value: "\(burnTime)m")
                }
            }

            // Skin type description
            Text(viewModel.selectedSkinType.description)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(.tertiary)
        }
        .glassCard(cornerRadius: 24, padding: 16)
    }

    private func metricPill(icon: String, title: String, value: String) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundStyle(.secondary)

            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)

            Text(title)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
        .glassCardCompact(cornerRadius: 16, padding: 10)
    }

    // MARK: - Session Button

    private var sessionButton: some View {
        Button {
            Task { await viewModel.toggleTanningSession() }
        } label: {
            HStack(spacing: 7) {
                Image(systemName: viewModel.isSessionActive ? "stop.fill" : "play.fill")
                Text(viewModel.isSessionActive ? "End Session" : "Start Session")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                viewModel.isSessionActive
                    ? AnyShapeStyle(Color.red)
                    : AnyShapeStyle(capri),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
            .shadow(color: (viewModel.isSessionActive ? Color.red : capri).opacity(0.25), radius: 10, y: 3)
        }
        .disabled(viewModel.currentUV <= 0.2 && !viewModel.isSessionActive)
        .opacity(viewModel.currentUV <= 0.2 && !viewModel.isSessionActive ? 0.5 : 1.0)
    }

    // MARK: - Notification Row (inline)

    private var notificationRow: some View {
        HStack(spacing: 10) {
            Image(systemName: viewModel.notificationsAuthorized ? "bell.badge.fill" : "bell.slash.fill")
                .font(.system(size: 16))
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 1) {
                Text(viewModel.notificationStatusText)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)

                Text(viewModel.notificationsAuthorized
                     ? "Session reminders enabled."
                     : "Enable for session end alerts.")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.tertiary)
            }

            Spacer()

            if !viewModel.notificationsAuthorized {
                Button("Enable") {
                    Task { await viewModel.requestNotificationPermission() }
                }
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(capri, in: Capsule())
                .foregroundStyle(.white)
            }
        }
        .glassCardCompact(cornerRadius: 16, padding: 12)
    }
}
