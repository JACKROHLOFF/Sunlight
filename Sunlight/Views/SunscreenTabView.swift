import SwiftUI

// MARK: - Sunscreen Tab Landing

struct SunscreenTabView: View {
    private let capri = Color(red: 0.00, green: 0.79, blue: 0.99)
    private let amber = Color(red: 0.98, green: 0.73, blue: 0.29)
    private let coral = Color(red: 0.97, green: 0.55, blue: 0.48)

    var body: some View {
        NavigationStack {
            ZStack {
                Color.clear.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        // Compact hero
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Learn the label before\nyou buy the bottle.")
                                .font(.system(size: 26, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)

                            Text("Chemistry, ratings, and interactive formulation — organized so it stays calm instead of overwhelming.")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .glassCard(cornerRadius: 26, padding: 18)

                        // Navigation cards
                        navCard(
                            title: "Filter Atlas", subtitle: "U.S., global, and mineral filter breakdowns.",
                            icon: "drop.triangle.fill", accent: capri
                        ) { FilterAtlasView() }

                        navCard(
                            title: "Ratings Decoder", subtitle: "SPF, PA grades, broad spectrum, water resistance.",
                            icon: "chart.bar.doc.horizontal.fill", accent: amber
                        ) { RatingsDecoderView() }

                        navCard(
                            title: "Sunscreen Lab", subtitle: "Build formulas, serve customer orders, compare to shelf products.",
                            icon: "flask.fill", accent: coral
                        ) { SunscreenLabView() }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Sunscreen")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func navCard<Destination: View>(title: String, subtitle: String, icon: String, accent: Color, @ViewBuilder destination: () -> Destination) -> some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(0.90), accent.opacity(0.55)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(width: 52, height: 52)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)

                    Text(subtitle)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.tertiary)
            }
            .glassCard(cornerRadius: 22, padding: 16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Filter Atlas

struct FilterAtlasView: View {
    @State private var selectedFamily: FilterFamily = .usChemical

    private var filters: [FilterCardModel] {
        switch selectedFamily {
        case .usChemical: SunscreenLibrary.usChemicalFilters
        case .globalChemical: SunscreenLibrary.globalFilters
        case .mineral: SunscreenLibrary.mineralFilters
        }
    }

    var body: some View {
        ZStack {
            Color.clear.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    // Intro
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Most bottles are really filter blends.")
                            .font(.system(size: 22, weight: .bold, design: .rounded))

                        Text("Chemical filters absorb UV energy; mineral filters reflect and scatter it. Coverage, stability, feel, and whether you'll wear enough — that's what matters.")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassCard(cornerRadius: 24, padding: 18)

                    // Glass segment picker
                    HStack(spacing: 8) {
                        ForEach(FilterFamily.allCases, id: \.self) { family in
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                    selectedFamily = family
                                }
                            } label: {
                                VStack(spacing: 3) {
                                    Text(family.title)
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .foregroundStyle(.primary)
                                    Text(family.subtitle)
                                        .font(.system(size: 10, weight: .medium, design: .rounded))
                                        .foregroundStyle(.secondary)
                                        .opacity(selectedFamily == family ? 0.9 : 0.6)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.plain)
                            .glassSegment(selected: selectedFamily == family, tint: family.tint, cornerRadius: 16)
                        }
                    }

                    ForEach(filters) { filter in
                        filterCard(filter)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 100)
            }
        }
        .navigationTitle("Filter Atlas")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func filterCard(_ filter: FilterCardModel) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(filter.name)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                    Text(filter.alias)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(filter.coverage)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(filter.tint)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(filter.tint.opacity(0.12), in: Capsule())
            }

            storyLine(icon: "sun.max.fill", title: "Role", text: filter.role)
            storyLine(icon: "wand.and.stars", title: "Strength", text: filter.strength)
            storyLine(icon: "eye.fill", title: "Watch", text: filter.watchout)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 22, padding: 16)
    }

    private func storyLine(icon: String, title: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.tertiary)
                .frame(width: 16, height: 16)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
                Text(text)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.primary.opacity(0.82))
            }
        }
    }
}

// MARK: - Ratings Decoder

struct RatingsDecoderView: View {
    @State private var selectedSPF: Int = 30
    @State private var selectedPA: PARating = .pa3

    private var spfProfile: SPFProfile {
        SunscreenLibrary.spfProfiles.first(where: { $0.value == selectedSPF }) ?? SunscreenLibrary.spfProfiles[1]
    }

    private var paProfile: PAProfile {
        SunscreenLibrary.paProfiles.first(where: { $0.rating == selectedPA }) ?? SunscreenLibrary.paProfiles[2]
    }

    var body: some View {
        ZStack {
            Color.clear.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    // Intro
                    VStack(alignment: .leading, spacing: 8) {
                        Text("A high number doesn't tell the whole story.")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                        Text("SPF mainly measures UVB burn protection. Broad Spectrum adds a UVA standard. PA grades give a more explicit UVA signal.")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassCard(cornerRadius: 24, padding: 18)

                    // SPF lens
                    spfCard

                    // PA lens
                    paCard

                    // Quick facts
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Quick Reference", systemImage: "list.bullet")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)

                        factRow(icon: "sun.horizon.fill", title: "Broad Spectrum", detail: "U.S. labeling means the formula met an FDA UVA test in addition to SPF.")
                        factRow(icon: "drop.fill", title: "Water Resistance", detail: "Time-limited: 40 or 80 minutes. No sunscreen is labeled waterproof.")
                        factRow(icon: "wand.and.stars", title: "Best Shortcut", detail: "A comfortable broad-spectrum SPF 30+ you'll actually apply beats a perfect formula you avoid.")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassCard(cornerRadius: 22, padding: 16)
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 100)
            }
        }
        .navigationTitle("Ratings Decoder")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var spfCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SPF Lens")
                .font(.system(size: 16, weight: .bold, design: .rounded))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(SunscreenLibrary.spfProfiles, id: \.value) { profile in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                selectedSPF = profile.value
                            }
                        } label: {
                            Text("SPF \(profile.value)")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                        }
                        .buttonStyle(.plain)
                        .glassButton(selected: selectedSPF == profile.value, tint: Color(red: 0.98, green: 0.73, blue: 0.29))
                    }
                }
            }

            Text(spfProfile.headline)
                .font(.system(size: 18, weight: .bold, design: .rounded))

            Text(spfProfile.detail)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)

            Label(spfProfile.realityCheck, systemImage: "exclamationmark.bubble.fill")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary.opacity(0.78))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 22, padding: 16)
    }

    private var paCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("PA Lens")
                .font(.system(size: 16, weight: .bold, design: .rounded))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(PARating.allCases, id: \.self) { rating in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                selectedPA = rating
                            }
                        } label: {
                            Text(rating.label)
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                        }
                        .buttonStyle(.plain)
                        .glassButton(selected: selectedPA == rating, tint: Color(red: 0.24, green: 0.60, blue: 0.94))
                    }
                }
            }

            Text(paProfile.headline)
                .font(.system(size: 18, weight: .bold, design: .rounded))

            Text(paProfile.detail)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)

            Label(paProfile.bestUse, systemImage: "sun.max.fill")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary.opacity(0.78))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 22, padding: 16)
    }

    private func factRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                Text(detail)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    SunscreenTabView()
}
