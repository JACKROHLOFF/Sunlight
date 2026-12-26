import SwiftUI

// MARK: - Sunscreen Data Library

enum SunscreenLibrary {
    static let usChemicalFilters: [FilterCardModel] = [
        .init(name: "Avobenzone", alias: "Classic U.S. UVA filter", coverage: "UVA",
              role: "Handles the long-UVA side that matters for tanning, pigment, and photoaging.",
              strength: "One of the main ways U.S. chemical formulas reach meaningful UVA coverage.",
              watchout: "Can be less photostable on its own — brands often stabilize it with other filters.",
              marketNote: "Common in broad-spectrum U.S. sunscreens, often paired with octocrylene.",
              tint: Color(red: 0.00, green: 0.79, blue: 0.99)),
        .init(name: "Octocrylene", alias: "UVB and formula stabilizer", coverage: "UVB + boost",
              role: "Adds UVB protection and helps support the overall resilience of the filter blend.",
              strength: "Formulators use it to improve wear and help stabilize avobenzone-heavy systems.",
              watchout: "More of a team player than a one-ingredient coverage solution.",
              marketNote: "Very common in U.S. chemical sunscreens.",
              tint: Color(red: 0.00, green: 0.79, blue: 0.99)),
        .init(name: "Octinoxate", alias: "UVB-focused filter", coverage: "UVB",
              role: "Targets the burn-heavy UVB side and can help formulas hit higher SPF numbers.",
              strength: "Often contributes lighter, more elegant textures than thick mineral-only builds.",
              watchout: "Needs other filters beside it for true broad-spectrum performance.",
              marketNote: "Still familiar in many U.S. and global formulas.",
              tint: Color(red: 0.00, green: 0.79, blue: 0.99)),
        .init(name: "Octisalate", alias: "SPF booster", coverage: "UVB",
              role: "Helps push UVB protection upward rather than carrying a whole sunscreen on its own.",
              strength: "Useful when a formula needs extra SPF support without becoming too heavy.",
              watchout: "Think of it as a supporting actor, not the full broad-spectrum story.",
              marketNote: "Frequently shows up beside avobenzone in U.S. blends.",
              tint: Color(red: 0.00, green: 0.79, blue: 0.99)),
        .init(name: "Homosalate", alias: "Another UVB helper", coverage: "UVB",
              role: "Adds SPF support and is traditionally used to help fill out chemical filter systems.",
              strength: "Can improve the feel and flexibility of a blend when paired well.",
              watchout: "Does not solve UVA coverage by itself.",
              marketNote: "More familiar in U.S. and legacy formulas.",
              tint: Color(red: 0.00, green: 0.79, blue: 0.99)),
        .init(name: "Oxybenzone", alias: "Broad-coverage legacy filter", coverage: "UVA + UVB",
              role: "Covers across UVA and UVB and historically helped brands reach broad-spectrum claims.",
              strength: "Offers wider coverage than many single-role filters.",
              watchout: "One of the most debated legacy filters — some brands and shoppers avoid it.",
              marketNote: "Many newer formulas market themselves around avoiding it.",
              tint: Color(red: 0.00, green: 0.79, blue: 0.99))
    ]

    static let globalFilters: [FilterCardModel] = [
        .init(name: "Bemotrizinol", alias: "Tinosorb S", coverage: "UVA + UVB",
              role: "High-performance broad-spectrum filter often used in lighter-feeling, high-protection formulas outside the U.S.",
              strength: "Valued for broad coverage and strong photostability.",
              watchout: "Availability changes by market; U.S. rules have historically lagged.",
              marketNote: "Flagship example of the wider filter toolbox in EU and Asian-market sunscreens.",
              tint: Color(red: 0.98, green: 0.73, blue: 0.29)),
        .init(name: "Bisoctrizole", alias: "Tinosorb M", coverage: "Broad spectrum",
              role: "Helps cover UVA and UVB with a hybrid profile for strong broad-spectrum protection.",
              strength: "Chosen when a formulator wants serious coverage without relying only on older filters.",
              watchout: "Texture and visual finish depend on the total formula.",
              marketNote: "More common in non-U.S. formulas.",
              tint: Color(red: 0.98, green: 0.73, blue: 0.29)),
        .init(name: "DHHB", alias: "Uvinul A Plus", coverage: "UVA",
              role: "Specializes in UVA coverage, especially for pigmentation and photoaging.",
              strength: "Creates stronger UVA profiles without leaning only on avobenzone.",
              watchout: "Usually part of a broader blend.",
              marketNote: "Common in elegant global formulas that emphasize UVA performance.",
              tint: Color(red: 0.98, green: 0.73, blue: 0.29)),
        .init(name: "Ethylhexyl Triazone", alias: "Uvinul T 150", coverage: "UVB",
              role: "A powerful UVB filter used to drive high SPF levels efficiently.",
              strength: "Helps formulas reach ambitious SPF targets without heavy filter load.",
              watchout: "Mainly a UVB specialist — needs strong UVA teammates.",
              marketNote: "A staple in many high-SPF non-U.S. sunscreen blends.",
              tint: Color(red: 0.98, green: 0.73, blue: 0.29)),
        .init(name: "Ecamsule", alias: "Mexoryl SX", coverage: "UVA",
              role: "Built for UVA protection and associated with photoaging-focused formulas.",
              strength: "Gave brands a cleaner UVA story before the U.S. filter list expanded.",
              watchout: "Usually in specific regional or brand ecosystems.",
              marketNote: "Part of the 'Mexoryl' family in global sunscreen conversations.",
              tint: Color(red: 0.98, green: 0.73, blue: 0.29)),
        .init(name: "Drometrizole Trisiloxane", alias: "Mexoryl XL", coverage: "UVA + UVB",
              role: "Offers broad support across the spectrum for photostable blends.",
              strength: "Helpful for higher protection with a smoother finish.",
              watchout: "Availability depends heavily on regional rules.",
              marketNote: "Non-U.S. shelves can offer more filter combinations.",
              tint: Color(red: 0.98, green: 0.73, blue: 0.29))
    ]

    static let mineralFilters: [FilterCardModel] = [
        .init(name: "Zinc Oxide", alias: "Mineral broad-spectrum anchor", coverage: "UVA + UVB",
              role: "The most complete single mineral filter — a favorite for sensitive-skin shoppers.",
              strength: "Can carry broad-spectrum protection with a shorter active-ingredient list.",
              watchout: "Higher zinc loads can feel thicker or leave visible cast.",
              marketNote: "Easiest first stop for reactive skin or minimal ingredient preferences.",
              tint: Color(red: 0.36, green: 0.78, blue: 0.67)),
        .init(name: "Titanium Dioxide", alias: "Mineral UVB plus shorter UVA", coverage: "UVB + some UVA",
              role: "Strong for UVB and shorter UVA coverage, often paired with zinc oxide.",
              strength: "Can make mineral formulas feel softer and more wearable.",
              watchout: "On its own, usually not enough for the broadest UVA story.",
              marketNote: "Common in mineral blends and tinted products.",
              tint: Color(red: 0.36, green: 0.78, blue: 0.67))
    ]

    static let spfProfiles: [SPFProfile] = [
        .init(value: 15, headline: "Useful, but easy to underplay.", detail: "SPF 15 can be enough for short, incidental exposure, but leaves less margin for application misses.", realityCheck: "A tiny amount of SPF 50 can underperform a generous layer of SPF 30."),
        .init(value: 30, headline: "The everyday sweet spot.", detail: "SPF 30 balances strong UVB protection with textures many people will actually wear every day.", realityCheck: "Broad Spectrum matters here; SPF 30 alone doesn't fully describe UVA protection."),
        .init(value: 50, headline: "More margin, not a free pass.", detail: "SPF 50 buys extra forgiveness for uneven application, outdoor time, and high-UV days.", realityCheck: "Higher SPF doesn't mean you can skip shade, hats, or reapplication."),
        .init(value: 100, headline: "A cushion for edge cases.", detail: "Very high SPF is often chosen for intense exposure, melasma-prone routines, or people who under-apply.", realityCheck: "Gains compress at the top — texture, UVA coverage, and wear habits still decide outcome.")
    ]

    static let paProfiles: [PAProfile] = [
        .init(rating: .pa1, headline: "Entry-level UVA claim", detail: "PA+ signals UVA protection, but it's the gentlest grade in the system.", bestUse: "Best for lower-intensity days."),
        .init(rating: .pa2, headline: "Noticeably stronger UVA support", detail: "PA++ is a solid middle step, often enough for casual daily wear.", bestUse: "Good for ordinary errands and commuting."),
        .init(rating: .pa3, headline: "High UVA protection", detail: "PA+++ is where many serious daily-use sunscreens land.", bestUse: "Strong default for pigmentation-prone skin and bright days."),
        .init(rating: .pa4, headline: "Very high UVA protection", detail: "PA++++ is the top common grade for harder outdoor use.", bestUse: "Maximum reassurance a PA label can communicate.")
    ]

    // MARK: - Lab Catalog

    static let labCatalog: [LabBrandFormula] = [
        .init(brand: "EltaMD", product: "UV Clear SPF 46", market: .us, family: .hybrid, spfLabel: "SPF 46", spfValue: 46, paLabel: nil, waterResistance: .everyday, finish: .natural, filters: [.octinoxate, .zincOxide], concerns: [.acne, .sensitivity, .pigment], textureNote: "Lightweight acne-prone staple with a mineral anchor.", signature: "Closest to hybrid daily formulas wanting calm, low-cast skin."),
        .init(brand: "La Roche-Posay", product: "Anthelios Melt-In Milk SPF 60", market: .us, family: .usChemical, spfLabel: "SPF 60", spfValue: 60, paLabel: nil, waterResistance: .resistant80, finish: .velvet, filters: [.avobenzone, .homosalate, .octisalate, .octocrylene], concerns: [.outdoor, .sensitivity], textureNote: "Classic U.S. broad-spectrum body-first brief.", signature: "Sport-forward, U.S.-drugstore compatible."),
        .init(brand: "Neutrogena", product: "Ultra Sheer Dry-Touch SPF 70", market: .us, family: .usChemical, spfLabel: "SPF 70", spfValue: 70, paLabel: nil, waterResistance: .resistant80, finish: .matte, filters: [.avobenzone, .homosalate, .octisalate, .octocrylene], concerns: [.outdoor], textureNote: "High-SPF dry-touch U.S. profile.", signature: "High SPF, matte slip, older-school U.S. actives."),
        .init(brand: "Supergoop!", product: "Unseen Sunscreen SPF 50", market: .us, family: .usChemical, spfLabel: "SPF 50", spfValue: 50, paLabel: nil, waterResistance: .everyday, finish: .invisible, filters: [.avobenzone, .homosalate, .octisalate, .octocrylene], concerns: [.acne], textureNote: "Invisible primer-like gel for texture elegance.", signature: "Slip, blur, and zero cast from a U.S. filter deck."),
        .init(brand: "Beauty of Joseon", product: "Relief Sun SPF50+ PA++++", market: .international, family: .globalChemical, spfLabel: "SPF 50+", spfValue: 50, paLabel: "PA++++", waterResistance: .everyday, finish: .dewy, filters: [.dhhb, .ethylhexylTriazone, .bisoctrizole, .diethylhexylButamidoTriazone], concerns: [.dryness, .pigment], textureNote: "Modern Korean daily formula with strong UVA signaling.", signature: "Elegant global UVA-forward chemistry."),
        .init(brand: "Biore", product: "UV Aqua Rich Watery Essence SPF50+", market: .international, family: .globalChemical, spfLabel: "SPF 50+", spfValue: 50, paLabel: "PA++++", waterResistance: .resistant80, finish: .invisible, filters: [.octinoxate, .dhhb, .ethylhexylTriazone, .bemotrizinol], concerns: [.acne, .pigment], textureNote: "Cult watery essence: high protection, fast dry-down.", signature: "Invisible, fast, globally photostable."),
        .init(brand: "ANESSA", product: "Perfect UV Skincare Milk SPF50+", market: .international, family: .hybrid, spfLabel: "SPF 50+", spfValue: 50, paLabel: "PA++++", waterResistance: .resistant80, finish: .matte, filters: [.zincOxide, .titaniumDioxide, .octocrylene, .octisalate, .homosalate, .dhhb, .polysilicone15, .bemotrizinol, .ethylhexylTriazone], concerns: [.outdoor, .pigment], textureNote: "Highly engineered Japanese milk with hybrid protection.", signature: "Technical outdoor milk with broad coverage and serious wear."),
        .init(brand: "La Roche-Posay", product: "Anthelios UVMune 400 SPF50+", market: .international, family: .globalChemical, spfLabel: "SPF 50+", spfValue: 50, paLabel: nil, waterResistance: .everyday, finish: .invisible, filters: [.bemotrizinol, .octisalate, .ethylhexylTriazone, .avobenzone, .mexoryl400, .dhhb, .drometrizoleTrisiloxane, .ecamsule], concerns: [.pigment], textureNote: "European ultra-UVA brief built around the UVMune stack.", signature: "Prioritizes pigment and photoaging defense."),
        .init(brand: "ISDIN", product: "Fusion Water MAGIC SPF 50", market: .international, family: .globalChemical, spfLabel: "SPF 50", spfValue: 50, paLabel: nil, waterResistance: .everyday, finish: .natural, filters: [.octisalate, .ethylhexylTriazone, .bemotrizinol, .avobenzone, .ensulizole], concerns: [.acne, .pigment], textureNote: "Lightweight European fluid with a modern filter deck.", signature: "Clean fluid textures with more than a minimal UVA story.")
    ]

    // MARK: - Randomized Order Generator

    private static let namePool = [
        ("Maya", "briefcase.fill"), ("Jordan", "figure.surfing"), ("Ari", "sparkles"),
        ("Noah", "leaf.fill"), ("Sofia", "drop.fill"), ("Theo", "figure.hiking"),
        ("Luna", "moon.fill"), ("Kai", "water.waves"), ("Mia", "sun.max.fill"),
        ("Ravi", "bolt.fill"), ("Isla", "cloud.sun.fill"), ("Zara", "star.fill"),
        ("Leo", "flame.fill"), ("Nia", "heart.fill"), ("Finn", "wind"),
        ("Yuki", "snowflake"), ("Dara", "globe.americas.fill"), ("Emi", "camera.macro"),
        ("Luca", "bicycle"), ("Priya", "cup.and.saucer.fill"), ("Omar", "airplane"),
        ("Sage", "leaf.arrow.circlepath"), ("Iris", "eyedropper.halffull"),
        ("Dante", "mountain.2.fill"), ("Freya", "wand.and.stars"),
        ("Rio", "figure.pool.swim"), ("Ada", "book.fill"), ("Niko", "gamecontroller.fill"),
        ("Cleo", "paintbrush.fill"), ("Amir", "map.fill"), ("Wren", "bird.fill"),
        ("Jude", "headphones"), ("Lila", "theatermask.and.paintbrush.fill"),
        ("Max", "figure.run"), ("Elle", "handbag.fill")
    ]

    private static let vibePool = [
        "Window-heavy office commuter", "Long beach weekend", "Makeup-first city day",
        "Reactive-skin minimalist", "Dry-skin daily wearer", "All-day trail hiker",
        "Festival weekend warrior", "Tropical vacation planner", "Morning runner",
        "Outdoor wedding guest", "Ski trip packing", "Post-procedure recovery",
        "School drop-off dash", "Rooftop brunch regular", "Garden weekend project"
    ]

    private static let tintPool: [Color] = [
        Color(red: 0.79, green: 0.65, blue: 0.94), Color(red: 0.98, green: 0.73, blue: 0.29),
        Color(red: 0.97, green: 0.55, blue: 0.48), Color(red: 0.36, green: 0.78, blue: 0.67),
        Color(red: 0.94, green: 0.62, blue: 0.72), Color(red: 0.24, green: 0.60, blue: 0.94),
        Color(red: 0.58, green: 0.82, blue: 0.56), Color(red: 0.92, green: 0.50, blue: 0.62)
    ]

    private static let notePool = [
        "I sit by a giant window and hate heavy sunscreen.", "I'm surfing, sweating, and reapplying in wind.",
        "I need a primer-like finish under makeup.", "My skin gets angry fast — I can tolerate some cast.",
        "I want something that feels more like skincare.", "Give me maximum burn margin and durable wear.",
        "I need something that won't pill under moisture.", "Quick application — I only have 30 seconds.",
        "I want zero white cast, period.", "Protection is priority one — elegance is secondary.",
        "I need something reef-safe for snorkeling.", "Light enough to forget I'm wearing it.",
        "My melasma flares at the slightest UV slip.", "Strong enough for altitude UV exposure.",
        "I sweat a lot even when it's not hot."
    ]

    static func generateRandomOrder() -> LabCustomerOrder {
        let (name, icon) = namePool.randomElement()!
        let vibe = vibePool.randomElement()!
        let tint = tintPool.randomElement()!
        let family = LabFormulaFamily.allCases.randomElement()!
        let targetSPF = [30, 40, 50, 50, 50, 60, 70].randomElement()!
        let finish = LabFinish.allCases.randomElement()!
        let waterResistance = LabWaterResistance.allCases.randomElement()!
        let concern = LabConcern.allCases.randomElement()!
        let note = notePool.randomElement()!

        let mustHaveCount = Int.random(in: 1...2)
        let mustHaveFilters = Set(LabFilterKey.allCases.shuffled().prefix(mustHaveCount))
        let avoidCount = Int.random(in: 0...1)
        let avoidFilters = Set(LabFilterKey.allCases.filter { !mustHaveFilters.contains($0) }.shuffled().prefix(avoidCount))

        return LabCustomerOrder(
            name: name, icon: icon, vibe: vibe, tint: tint,
            family: family, targetSPF: targetSPF, finish: finish,
            waterResistance: waterResistance, concern: concern,
            mustHaveFilters: mustHaveFilters, avoidFilters: avoidFilters, note: note
        )
    }
}
