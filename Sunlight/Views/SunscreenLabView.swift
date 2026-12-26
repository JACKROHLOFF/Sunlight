import SwiftUI

struct SunscreenLabView: View {
    @Namespace private var labMotion
    @State private var labMode: LabExperienceMode = .sandbox
    @State private var activeStation: LabStation = .ticket
    @State private var activeTab: LabSandboxTab = .blueprint

    // Blueprint state
    @State private var selectedFamily: LabFormulaFamily = .globalChemical
    @State private var selectedSPF = 50
    @State private var selectedFinish: LabFinish = .invisible
    @State private var selectedWaterResistance: LabWaterResistance = .resistant80
    @State private var selectedConcern: LabConcern = .pigment
    @State private var selectedFilters: Set<LabFilterKey> = [.dhhb, .ethylhexylTriazone, .bemotrizinol, .diethylhexylButamidoTriazone]

    // Orders state
    @State private var currentOrder: LabCustomerOrder = SunscreenLibrary.generateRandomOrder()
    @State private var ordersServed = 0
    @State private var bestServe = 0
    @State private var lastServeScore: LabServeScore?

    // Shelf
    @State private var showShelf = false
    @State private var selectedCatalogScope: LabCatalogScope = .all

    // MARK: - Computed

    private var uvbCount: Int { selectedFilters.filter(\.supportsUVB).count }
    private var uvaCount: Int { selectedFilters.filter(\.supportsUVA).count }
    private var longUVACount: Int { selectedFilters.filter(\.supportsLongUVA).count }

    private var burnScore: Int {
        var s = selectedSPF >= 70 ? 50 : selectedSPF >= 50 ? 42 : selectedSPF >= 40 ? 36 : 28
        s += min(uvbCount * 8, 30)
        if selectedWaterResistance == .resistant80 { s += 12 } else if selectedWaterResistance == .resistant40 { s += 6 }
        return min(s, 100)
    }
    private var pigmentScore: Int {
        var s = min(longUVACount * 18, 54)
        s += selectedConcern == .pigment ? 10 : 0
        s += selectedSPF >= 50 ? 8 : 4
        s += selectedFilters.contains(.mexoryl400) ? 12 : 0
        s += selectedFamily == .globalChemical || selectedFamily == .hybrid ? 8 : 0
        return min(s, 100)
    }
    private var photoagingScore: Int {
        var s = min(uvaCount * 12, 48)
        s += selectedFilters.contains(.bemotrizinol) ? 10 : 0
        s += selectedFilters.contains(.bisoctrizole) ? 10 : 0
        s += selectedFilters.contains(.zincOxide) ? 8 : 0
        s += selectedFilters.contains(.avobenzone) || selectedFilters.contains(.dhhb) ? 8 : 0
        s += selectedWaterResistance == .everyday ? 0 : 6
        return min(s, 100)
    }

    private var topMatches: [LabBrandFormula] {
        SunscreenLibrary.labCatalog.sorted { similarityScore(for: $0) > similarityScore(for: $1) }.prefix(4).map { $0 }
    }

    private var liveOrderScore: LabServeScore { evaluate(order: currentOrder) }

    var body: some View {
        ZStack {
            Color.clear.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    // Compact mode switch
                    modeSwitcher

                    if labMode == .sandbox {
                        sandboxContent
                    } else {
                        ordersContent
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 100)
            }
        }
        .navigationTitle("Sunscreen Lab")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showShelf = true } label: {
                    Label("Shelf", systemImage: "books.vertical.fill")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                }
            }
        }
        .sheet(isPresented: $showShelf) { shelfSheet }
        .animation(.spring(response: 0.40, dampingFraction: 0.86), value: labMode)
        .animation(.spring(response: 0.40, dampingFraction: 0.86), value: activeStation)
        .animation(.spring(response: 0.40, dampingFraction: 0.86), value: activeTab)
        .animation(.spring(response: 0.40, dampingFraction: 0.86), value: selectedFilters)
    }

    // MARK: - Mode Switcher

    private var modeSwitcher: some View {
        HStack(spacing: 8) {
            ForEach(LabExperienceMode.allCases, id: \.self) { mode in
                Button {
                    withAnimation { labMode = mode }
                    if mode == .orders { currentOrder = SunscreenLibrary.generateRandomOrder(); prepareForOrder(currentOrder) }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: mode == .sandbox ? "flask.fill" : "person.2.fill")
                            .font(.system(size: 13, weight: .semibold))
                        Text(mode.title)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .glassSegment(selected: labMode == mode, tint: mode.tint, cornerRadius: 14)
            }
        }
    }

    // MARK: - Sandbox Content

    @ViewBuilder
    private var sandboxContent: some View {
        // Tab bar for sandbox sections
        HStack(spacing: 6) {
            ForEach(LabSandboxTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation { activeTab = tab }
                } label: {
                    Text(tab.title)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .glassButton(selected: activeTab == tab, tint: selectedFamily.tint)
            }
        }

        Group {
            switch activeTab {
            case .blueprint: blueprintSection
            case .filters: filtersSection
            case .coverage: coverageSection
            case .matches: matchesSection
            }
        }
        .id(activeTab)
        .transition(.opacity.combined(with: .scale(scale: 0.98)))
    }

    // MARK: - Blueprint Section

    private var blueprintSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("\(selectedFamily.title) · \(selectedFinish.title)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                Spacer()
                Button("Reset") {
                    withAnimation { resetBlueprint() }
                }
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)
            }

            choiceStrip(title: "Family") {
                ForEach(LabFormulaFamily.allCases, id: \.self) { f in
                    pillButton(f.title, selected: selectedFamily == f, tint: f.tint) { selectedFamily = f }
                }
            }

            choiceStrip(title: "SPF") {
                ForEach([30, 40, 50, 60, 70], id: \.self) { spf in
                    pillButton("SPF \(spf)", selected: selectedSPF == spf, tint: .black.opacity(0.78)) { selectedSPF = spf }
                }
            }

            choiceStrip(title: "Finish") {
                ForEach(LabFinish.allCases, id: \.self) { f in
                    pillButton(f.title, selected: selectedFinish == f, tint: f.tint) { selectedFinish = f }
                }
            }

            choiceStrip(title: "Wear") {
                ForEach(LabWaterResistance.allCases, id: \.self) { w in
                    pillButton(w.title, selected: selectedWaterResistance == w, tint: w.tint) { selectedWaterResistance = w }
                }
            }

            choiceStrip(title: "Goal") {
                ForEach(LabConcern.allCases, id: \.self) { c in
                    pillButton(c.title, selected: selectedConcern == c, tint: c.tint) { selectedConcern = c }
                }
            }

            // Active filters summary
            Text("\(selectedFilters.count) active filters · \(uvaCount) UVA · \(uvbCount) UVB")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .glassCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Filters Section (compact tag cloud)

    private var filtersSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Filter Deck")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                Spacer()
                Button("Starter") {
                    withAnimation { selectedFilters = selectedFamily.starterBlend }
                }
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.75), in: Capsule())
            }

            ForEach(LabFilterGroup.allCases, id: \.self) { group in
                VStack(alignment: .leading, spacing: 8) {
                    Text(group.title)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)

                    FlowLayout(spacing: 6) {
                        ForEach(group.filters, id: \.self) { filter in
                            Button {
                                withAnimation { toggle(filter) }
                            } label: {
                                HStack(spacing: 4) {
                                    if selectedFilters.contains(filter) {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 9, weight: .bold))
                                    }
                                    Text(filter.title)
                                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                                }
                                .foregroundStyle(.primary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(
                                    Capsule().fill(selectedFilters.contains(filter) ? filter.tint.opacity(0.85) : .white.opacity(0.25))
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .glassCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Coverage Section (inline bars)

    private var coverageSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Damage Defense")
                .font(.system(size: 18, weight: .bold, design: .rounded))

            HStack(spacing: 10) {
                scoreBar(title: "Burn", score: burnScore, tint: Color(red: 0.98, green: 0.56, blue: 0.42))
                scoreBar(title: "Pigment", score: pigmentScore, tint: Color(red: 0.77, green: 0.63, blue: 0.91))
                scoreBar(title: "Aging", score: photoagingScore, tint: Color(red: 0.32, green: 0.68, blue: 0.92))
            }

            VStack(spacing: 8) {
                spectrumRow(title: "UVA", wavelength: "315–400 nm", detail: "Longer-wave — main pigment and photoaging driver.")
                spectrumRow(title: "UVB", wavelength: "280–315 nm", detail: "Main sunburn and direct DNA stress driver.")
            }
        }
        .glassCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Matches Section

    private var matchesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Closest Shelf Matches")
                .font(.system(size: 18, weight: .bold, design: .rounded))

            ForEach(topMatches) { formula in
                Button { load(formula) } label: {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(formula.brand)
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundStyle(.secondary)
                            Text(formula.product)
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer()
                        Text("\(similarityScore(for: formula))%")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(formula.market.tint)
                    }
                    .glassCardCompact(cornerRadius: 14, padding: 12)
                }
                .buttonStyle(.plain)
            }
        }
        .glassCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Orders Content

    @ViewBuilder
    private var ordersContent: some View {
        // Customer card
        orderDeskCard

        // Station rail
        HStack(spacing: 6) {
            ForEach(LabStation.allCases, id: \.self) { station in
                Button {
                    withAnimation { activeStation = station }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: station.icon)
                            .font(.system(size: 13, weight: .semibold))
                        Text(station.title)
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .glassSegment(selected: activeStation == station, tint: currentOrder.tint, cornerRadius: 14)
            }
        }

        // Station content
        Group {
            switch activeStation {
            case .ticket: orderTicketCard
            case .blend: blueprintSection
            case .filters: filtersSection
            case .serve: serveStationCard
            }
        }
        .id(activeStation)
        .transition(.opacity.combined(with: .scale(scale: 0.98)))

        coverageSection
    }

    // MARK: - Order Desk

    private var orderDeskCard: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(
                    LinearGradient(colors: [currentOrder.tint.opacity(0.90), currentOrder.tint.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                Image(systemName: currentOrder.icon).font(.system(size: 20, weight: .bold)).foregroundStyle(.white)
            }
            .frame(width: 46, height: 46)

            VStack(alignment: .leading, spacing: 2) {
                Text(currentOrder.name).font(.system(size: 18, weight: .bold, design: .rounded))
                Text(currentOrder.vibe).font(.system(size: 12, weight: .medium, design: .rounded)).foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(liveOrderScore.total)%").font(.system(size: 20, weight: .bold, design: .rounded)).foregroundStyle(liveOrderScore.tint)
                Text("Served: \(ordersServed)").font(.system(size: 11, weight: .medium, design: .rounded)).foregroundStyle(.tertiary)
            }
        }
        .glassCard(cornerRadius: 22, padding: 14)
    }

    // MARK: - Order Ticket

    private var orderTicketCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(currentOrder.note)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
                .italic()

            VStack(spacing: 6) {
                orderLine("Family", currentOrder.family.title)
                orderLine("SPF", "SPF \(currentOrder.targetSPF)")
                orderLine("Finish", currentOrder.finish.title)
                orderLine("Wear", currentOrder.waterResistance.title)
                orderLine("Goal", currentOrder.concern.title)
                orderLine("Must have", currentOrder.mustHaveSummary)
                orderLine("Avoid", currentOrder.avoidSummary)
            }

            Button("Start Blending →") {
                withAnimation { activeStation = .blend }
            }
            .font(.system(size: 14, weight: .semibold, design: .rounded))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(currentOrder.tint, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .glassCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Serve Station

    private var serveStationCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                scoreBar(title: "Brief", score: liveOrderScore.briefFit, tint: Color(red: 0.97, green: 0.55, blue: 0.48))
                scoreBar(title: "Filters", score: liveOrderScore.filterFit, tint: Color(red: 0.98, green: 0.73, blue: 0.29))
                scoreBar(title: "Wear", score: liveOrderScore.wearFit, tint: Color(red: 0.24, green: 0.60, blue: 0.94))
            }

            Text("\(liveOrderScore.total)% · \(liveOrderScore.verdict)")
                .font(.system(size: 16, weight: .bold, design: .rounded))

            Text(liveOrderScore.note)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)

            if let last = lastServeScore {
                Text("Last served: \(last.total)%")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(last.tint)
            }

            HStack(spacing: 10) {
                Button("Serve") {
                    withAnimation { completeCurrentOrder() }
                }
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.white).frame(maxWidth: .infinity).padding(.vertical, 12)
                .background(currentOrder.tint, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                Button("Next") {
                    withAnimation { advanceOrder() }
                }
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary).frame(maxWidth: .infinity).padding(.vertical, 12)
                .background(.white.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .glassCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Shelf Sheet

    private var shelfSheet: some View {
        NavigationStack {
            ZStack {
                Color.clear.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        HStack(spacing: 6) {
                            ForEach(LabCatalogScope.allCases, id: \.self) { scope in
                                Button { selectedCatalogScope = scope } label: {
                                    Text(scope.title).font(.system(size: 12, weight: .bold, design: .rounded)).foregroundStyle(.primary).frame(maxWidth: .infinity)
                                }.buttonStyle(.plain).glassButton(selected: selectedCatalogScope == scope, tint: scope.tint)
                            }
                        }

                        let catalog = selectedCatalogScope == .all ? SunscreenLibrary.labCatalog :
                            selectedCatalogScope == .us ? SunscreenLibrary.labCatalog.filter { $0.market == .us } :
                            SunscreenLibrary.labCatalog.filter { $0.market == .international }

                        ForEach(catalog) { formula in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(formula.brand).font(.system(size: 11, weight: .bold, design: .rounded)).foregroundStyle(.secondary)
                                        Text(formula.product).font(.system(size: 15, weight: .bold, design: .rounded))
                                    }
                                    Spacer()
                                    Text(formula.market.title).font(.system(size: 10, weight: .bold, design: .rounded)).foregroundStyle(formula.market.tint)
                                }
                                Text(formula.filterLine).font(.system(size: 12, weight: .medium, design: .rounded)).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .glassCardCompact(cornerRadius: 16, padding: 12)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Shelf Atlas")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { showShelf = false }.fontWeight(.semibold)
                }
            }
        }
    }

    // MARK: - Reusable Components

    private func choiceStrip<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 11, weight: .bold, design: .rounded)).foregroundStyle(.tertiary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) { content() }
            }
        }
    }

    private func pillButton(_ title: String, selected: Bool, tint: Color, action: @escaping () -> Void) -> some View {
        Button { withAnimation(.spring(response: 0.35, dampingFraction: 0.84)) { action() } } label: {
            Text(title).font(.system(size: 12, weight: .semibold, design: .rounded)).foregroundStyle(.primary)
        }
        .buttonStyle(.plain)
        .glassButton(selected: selected, tint: tint)
    }

    private func scoreBar(title: String, score: Int, tint: Color) -> some View {
        VStack(spacing: 5) {
            Text("\(score)").font(.system(size: 20, weight: .bold, design: .rounded)).foregroundStyle(.primary)
            Text(title).font(.system(size: 10, weight: .bold, design: .rounded)).foregroundStyle(.secondary)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.25))
                    Capsule().fill(LinearGradient(colors: [tint.opacity(0.90), tint.opacity(0.50)], startPoint: .leading, endPoint: .trailing))
                        .frame(width: proxy.size.width * CGFloat(score) / 100)
                        .animation(.spring(response: 0.5, dampingFraction: 0.82), value: score)
                }
            }
            .frame(height: 6)
        }
        .frame(maxWidth: .infinity)
        .glassCardCompact(cornerRadius: 14, padding: 10)
    }

    private func spectrumRow(title: String, wavelength: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(title).font(.system(size: 13, weight: .bold, design: .rounded)).frame(width: 30, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(wavelength).font(.system(size: 11, weight: .bold, design: .rounded)).foregroundStyle(.secondary)
                Text(detail).font(.system(size: 12, weight: .medium, design: .rounded)).foregroundStyle(.secondary)
            }
        }
    }

    private func orderLine(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(label).font(.system(size: 11, weight: .bold, design: .rounded)).foregroundStyle(.secondary).frame(width: 70, alignment: .leading)
            Text(value).font(.system(size: 13, weight: .medium, design: .rounded)).foregroundStyle(.primary.opacity(0.82))
            Spacer(minLength: 0)
        }
    }

    // MARK: - Logic

    private func toggle(_ filter: LabFilterKey) {
        if selectedFilters.contains(filter) { selectedFilters.remove(filter) } else { selectedFilters.insert(filter) }
    }

    private func resetBlueprint() {
        selectedFamily = .globalChemical; selectedSPF = 50; selectedFinish = .invisible
        selectedWaterResistance = .resistant80; selectedConcern = .pigment
        selectedFilters = LabFormulaFamily.globalChemical.starterBlend
    }

    private func load(_ formula: LabBrandFormula) {
        selectedFamily = formula.family; selectedSPF = formula.spfValue; selectedFinish = formula.finish
        selectedWaterResistance = formula.waterResistance; selectedConcern = formula.concerns.first ?? .pigment
        selectedFilters = formula.filters
    }

    private func prepareForOrder(_ order: LabCustomerOrder) {
        activeStation = .ticket; lastServeScore = nil
        selectedFamily = order.family; selectedSPF = max(30, order.targetSPF - 10)
        selectedFinish = .natural; selectedWaterResistance = .everyday
        selectedConcern = order.concern; selectedFilters = order.family.starterBlend
    }

    private func completeCurrentOrder() {
        let score = evaluate(order: currentOrder)
        lastServeScore = score; ordersServed += 1; bestServe = max(bestServe, score.total)
    }

    private func advanceOrder() {
        currentOrder = SunscreenLibrary.generateRandomOrder()
        prepareForOrder(currentOrder)
    }

    private func similarityScore(for formula: LabBrandFormula) -> Int {
        let fi = Double(selectedFilters.intersection(formula.filters).count)
        let fu = Double(selectedFilters.union(formula.filters).count)
        let filterScore = fu == 0 ? 0 : (fi / fu) * 48
        let familyScore: Double = formula.family == selectedFamily ? 14 : (selectedFamily == .hybrid ? 8 : 0)
        let spfScore = max(0, 14 - Double(abs(formula.spfValue - selectedSPF)) * 0.45)
        let finishScore: Double = formula.finish == selectedFinish ? 10 : 3
        let waterScore: Double = formula.waterResistance == selectedWaterResistance ? 8 : (formula.waterResistance != .everyday && selectedWaterResistance != .everyday ? 4 : 0)
        let concernScore: Double = formula.concerns.contains(selectedConcern) ? 6 : 0
        return Int(min(filterScore + familyScore + spfScore + finishScore + waterScore + concernScore, 100).rounded())
    }

    private func evaluate(order: LabCustomerOrder) -> LabServeScore {
        let familyFit = order.family == selectedFamily ? 22 : (order.family == .hybrid && selectedFamily != .mineral ? 14 : 4)
        let spfFit = max(0, 18 - abs(order.targetSPF - selectedSPF))
        let finishFit = selectedFinish == order.finish ? 14 : 4
        let waterFit = selectedWaterResistance == order.waterResistance ? 12 : (selectedWaterResistance != .everyday && order.waterResistance != .everyday ? 6 : 0)
        let concernFit = selectedConcern == order.concern ? 10 : 4
        let mustHit: Int = order.mustHaveFilters.isEmpty ? 16 : Int((Double(selectedFilters.intersection(order.mustHaveFilters).count) / Double(order.mustHaveFilters.count) * 16).rounded())
        let avoidPenalty = selectedFilters.intersection(order.avoidFilters).count * 8
        let damageBonus: Int = {
            switch order.concern {
            case .pigment: min(longUVACount * 4, 10)
            case .outdoor: min(uvbCount * 3, 10)
            case .sensitivity: selectedFamily == .mineral || selectedFamily == .hybrid ? 8 : 2
            case .acne: selectedFinish == .invisible || selectedFinish == .matte ? 8 : 3
            case .dryness: selectedFinish == .dewy || selectedFinish == .natural ? 8 : 3
            }
        }()
        let total = max(0, min(familyFit + spfFit + finishFit + waterFit + concernFit + mustHit + damageBonus - avoidPenalty, 100))
        let verdict: String = total >= 90 ? "Counter favorite" : total >= 75 ? "Strong fit" : total >= 55 ? "Almost there" : "Needs work"
        let note = !selectedFilters.intersection(order.avoidFilters).isEmpty ? "An avoid filter slipped into the deck." : "Balance looks believable."
        return LabServeScore(briefFit: min(familyFit + spfFit + concernFit, 100), filterFit: min(mustHit + damageBonus, 100), wearFit: min(finishFit + waterFit + max(0, 12 - avoidPenalty), 100), total: total, verdict: verdict, note: note, retailAnalog: topMatches.first?.brandProduct ?? "No strong analog")
    }
}

// MARK: - Sandbox Tab Enum

private enum LabSandboxTab: CaseIterable {
    case blueprint, filters, coverage, matches
    var title: String {
        switch self { case .blueprint: "Blueprint"; case .filters: "Filters"; case .coverage: "Coverage"; case .matches: "Matches" }
    }
}

// MARK: - Flow Layout (tag cloud)

struct FlowLayout: Layout {
    var spacing: CGFloat = 6
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = flowLayout(proposal: proposal, subviews: subviews)
        return result.size
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = flowLayout(proposal: ProposedViewSize(width: bounds.width, height: bounds.height), subviews: subviews)
        for (index, offset) in result.offsets.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + offset.x, y: bounds.minY + offset.y), proposal: .unspecified)
        }
    }
    private func flowLayout(proposal: ProposedViewSize, subviews: Subviews) -> (offsets: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var offsets: [CGPoint] = []
        var x: CGFloat = 0; var y: CGFloat = 0; var rowHeight: CGFloat = 0; var maxX: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 { x = 0; y += rowHeight + spacing; rowHeight = 0 }
            offsets.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x)
        }
        return (offsets, CGSize(width: maxX, height: y + rowHeight))
    }
}
