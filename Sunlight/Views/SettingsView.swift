import SwiftUI

struct SettingsView: View {
    @Bindable var viewModel: HomeViewModel
    @Environment(\.dismiss) private var dismiss

    private let capri = Color(red: 0.00, green: 0.79, blue: 0.99)

    var body: some View {
        NavigationStack {
            ZStack {
                ZStack {
                    LinearGradient(
                        colors: UVCategory.interpolatedBackground(for: viewModel.currentUV),
                        startPoint: .top,
                        endPoint: .bottom
                    )

                    RadialGradient(
                        colors: [Color.white.opacity(0.50), Color.clear],
                        center: .init(x: 0.5, y: 0.0),
                        startRadius: 10,
                        endRadius: 400
                    )
                }
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 14) {
                        profileSection
                        notificationSection
                        aboutSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.light, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(capri)
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private var profileSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Skin Profile", systemImage: "person.crop.circle.fill")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 10) {
                Text("Skin Type")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.tertiary)

                ForEach(FitzpatrickSkinType.allCases) { type in
                    Button {
                        viewModel.selectedSkinType = type
                    } label: {
                        HStack(spacing: 12) {
                            Text(type.emoji)
                                .font(.system(size: 22))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(type.title)
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.primary)

                                Text(type.description)
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            if viewModel.selectedSkinType == type {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundStyle(capri)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                }
            }

            Divider().overlay(Color.primary.opacity(0.08))

            VStack(alignment: .leading, spacing: 8) {
                Text("Default SPF")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.tertiary)

                Stepper(value: $viewModel.spfLevel, in: 1...100) {
                    Text("SPF \(viewModel.spfLevel)")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(.primary)
                }
                .tint(capri)
            }
        }
        .glassCard()
    }

    private var notificationSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Notifications", systemImage: "bell.badge.fill")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.notificationStatusText)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(.primary)

                    Text(viewModel.notificationsAuthorized
                         ? "Tanning session reminders are enabled."
                         : "Enable to get session end reminders.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if !viewModel.notificationsAuthorized {
                    Button("Enable") {
                        Task { await viewModel.requestNotificationPermission() }
                    }
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(capri, in: Capsule())
                    .foregroundStyle(.white)
                }
            }
        }
        .glassCard()
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("About", systemImage: "info.circle.fill")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)

            HStack {
                Text("Sunlight")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)
                Spacer()
                Text("v1.0")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.tertiary)
            }

            Text("UV data provided for informational purposes. Always follow dermatologist guidance for sun safety.")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .glassCard()
    }
}
