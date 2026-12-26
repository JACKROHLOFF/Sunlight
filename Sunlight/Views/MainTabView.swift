import SwiftUI

struct MainTabView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var viewModel = HomeViewModel()
    @State private var selectedTab: AppTab = .uv
    @State private var showSettings = false

    private let accentCapri = Color(red: 0.00, green: 0.79, blue: 0.99)

    var body: some View {
        @Bindable var viewModel = viewModel

        ZStack {
            TabView(selection: $selectedTab) {
                Tab("UV", systemImage: "sun.max.fill", value: .uv) {
                    tabBackground {
                        UVTabView(viewModel: viewModel)
                    }
                }

                Tab("Tanning", systemImage: "timer", value: .tanning) {
                    tabBackground {
                        TanningTabView(viewModel: viewModel)
                    }
                }

                Tab("Sunscreen", systemImage: "drop.fill", value: .sunscreen) {
                    tabBackground {
                        SunscreenTabView()
                    }
                }
            }
            .tabViewStyle(.tabBarOnly)
            .tint(accentCapri)
        }
        .preferredColorScheme(.light)
        .task {
            await viewModel.loadIfNeeded()
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            Task {
                await viewModel.refresh()
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(viewModel: viewModel)
        }
        .overlay(alignment: .topTrailing) {
            settingsButton
        }
        .overlay(alignment: .topTrailing) {
            if viewModel.isLoading {
                ProgressView()
                    .padding(10)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.top, 54)
                    .padding(.trailing, 16)
            }
        }
    }

    // MARK: - Tab Background

    private func tabBackground<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ZStack {
            backgroundGradient(for: viewModel.currentUV)
                .ignoresSafeArea()

            content()
        }
    }

    // MARK: - Settings Button

    private var settingsButton: some View {
        Button {
            showSettings = true
        } label: {
            Image(systemName: "gearshape.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.secondary)
                .padding(9)
                .background(.ultraThinMaterial, in: Circle())
                .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
        }
        .padding(.top, 8)
        .padding(.trailing, 60)
    }

    // MARK: - Background

    private func backgroundGradient(for uvIndex: Double) -> some View {
        let colors = UVCategory.interpolatedBackground(for: uvIndex)

        return ZStack {
            LinearGradient(
                colors: colors,
                startPoint: .top,
                endPoint: .bottom
            )

            RadialGradient(
                colors: [
                    Color.white.opacity(0.45),
                    Color.clear
                ],
                center: .init(x: 0.5, y: 0.0),
                startRadius: 10,
                endRadius: 400
            )

            RadialGradient(
                colors: [
                    Color(red: 1.00, green: 0.92, blue: 0.31).opacity(0.08 * min(uvIndex / 10.0, 1)),
                    Color.clear
                ],
                center: .init(x: 0.5, y: 1.0),
                startRadius: 10,
                endRadius: 300
            )
        }
        .animation(.easeInOut(duration: 1.2), value: uvIndex)
    }
}

// MARK: - Tab Definition

enum AppTab: String, CaseIterable {
    case uv, tanning, sunscreen
}

#Preview {
    MainTabView()
}
