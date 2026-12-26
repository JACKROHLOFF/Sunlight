import SwiftUI

// MARK: - Filter Atlas Models

enum FilterFamily: CaseIterable {
    case usChemical, globalChemical, mineral

    var title: String {
        switch self {
        case .usChemical: "U.S. Chemical"
        case .globalChemical: "Global Filters"
        case .mineral: "Mineral"
        }
    }

    var subtitle: String {
        switch self {
        case .usChemical: "Shorter domestic roster"
        case .globalChemical: "Modern overseas options"
        case .mineral: "Zinc and titanium"
        }
    }

    var tint: Color {
        switch self {
        case .usChemical: Color(red: 0.00, green: 0.79, blue: 0.99)
        case .globalChemical: Color(red: 0.98, green: 0.73, blue: 0.29)
        case .mineral: Color(red: 0.36, green: 0.78, blue: 0.67)
        }
    }
}

enum PARating: CaseIterable {
    case pa1, pa2, pa3, pa4
    var label: String {
        switch self {
        case .pa1: "PA+"
        case .pa2: "PA++"
        case .pa3: "PA+++"
        case .pa4: "PA++++"
        }
    }
}

struct FilterCardModel: Identifiable {
    let name: String
    let alias: String
    let coverage: String
    let role: String
    let strength: String
    let watchout: String
    let marketNote: String
    let tint: Color
    var id: String { name }
}

struct SPFProfile {
    let value: Int
    let headline: String
    let detail: String
    let realityCheck: String
}

struct PAProfile {
    let rating: PARating
    let headline: String
    let detail: String
    let bestUse: String
}

// MARK: - Lab Models

enum LabExperienceMode: CaseIterable {
    case sandbox, orders
    var title: String {
        switch self { case .sandbox: "Sandbox"; case .orders: "Orders" }
    }
    var subtitle: String {
        switch self { case .sandbox: "Free build"; case .orders: "Customer briefs" }
    }
    var tint: Color {
        switch self {
        case .sandbox: Color(red: 0.24, green: 0.60, blue: 0.94)
        case .orders: Color(red: 0.97, green: 0.55, blue: 0.48)
        }
    }
}

enum LabStation: CaseIterable {
    case ticket, blend, filters, serve
    var title: String {
        switch self { case .ticket: "Ticket"; case .blend: "Blend"; case .filters: "Filters"; case .serve: "Serve" }
    }
    var icon: String {
        switch self {
        case .ticket: "list.bullet.rectangle.portrait.fill"
        case .blend: "wand.and.stars.inverse"
        case .filters: "slider.horizontal.3"
        case .serve: "shippingbox.and.arrow.backward.fill"
        }
    }
}

enum LabFormulaFamily: CaseIterable {
    case usChemical, globalChemical, hybrid, mineral
    var title: String {
        switch self { case .usChemical: "U.S. Chemical"; case .globalChemical: "Global Chemical"; case .hybrid: "Hybrid"; case .mineral: "Mineral" }
    }
    var subtitle: String {
        switch self { case .usChemical: "Legacy U.S. actives"; case .globalChemical: "Modern global filters"; case .hybrid: "Mineral + organic mix"; case .mineral: "Zinc / titanium only" }
    }
    var tint: Color {
        switch self {
        case .usChemical: Color(red: 0.00, green: 0.79, blue: 0.99)
        case .globalChemical: Color(red: 0.98, green: 0.73, blue: 0.29)
        case .hybrid: Color(red: 0.97, green: 0.55, blue: 0.48)
        case .mineral: Color(red: 0.36, green: 0.78, blue: 0.67)
        }
    }
    var starterBlend: Set<LabFilterKey> {
        switch self {
        case .usChemical: [.avobenzone, .octocrylene, .octisalate, .homosalate]
        case .globalChemical: [.dhhb, .ethylhexylTriazone, .bemotrizinol, .diethylhexylButamidoTriazone]
        case .hybrid: [.zincOxide, .octinoxate, .octocrylene, .dhhb]
        case .mineral: [.zincOxide, .titaniumDioxide]
        }
    }
}

enum LabFinish: CaseIterable {
    case invisible, natural, dewy, matte, velvet
    var title: String {
        switch self { case .invisible: "Invisible"; case .natural: "Natural"; case .dewy: "Dewy"; case .matte: "Matte"; case .velvet: "Velvet" }
    }
    var tint: Color {
        switch self {
        case .invisible: Color(red: 0.24, green: 0.60, blue: 0.94)
        case .natural: Color(red: 0.69, green: 0.67, blue: 0.58)
        case .dewy: Color(red: 0.94, green: 0.62, blue: 0.72)
        case .matte: Color(red: 0.34, green: 0.34, blue: 0.38)
        case .velvet: Color(red: 0.67, green: 0.54, blue: 0.78)
        }
    }
}

enum LabWaterResistance: CaseIterable {
    case everyday, resistant40, resistant80
    var title: String {
        switch self { case .everyday: "Daily"; case .resistant40: "40 Min"; case .resistant80: "80 Min" }
    }
    var tint: Color {
        switch self {
        case .everyday: Color(red: 0.53, green: 0.66, blue: 0.76)
        case .resistant40: Color(red: 0.26, green: 0.64, blue: 0.89)
        case .resistant80: Color(red: 0.02, green: 0.43, blue: 0.78)
        }
    }
}

enum LabConcern: CaseIterable {
    case pigment, sensitivity, acne, outdoor, dryness
    var title: String {
        switch self { case .pigment: "Pigment"; case .sensitivity: "Sensitive"; case .acne: "Acne-Prone"; case .outdoor: "Outdoor"; case .dryness: "Dryness" }
    }
    var tint: Color {
        switch self {
        case .pigment: Color(red: 0.79, green: 0.65, blue: 0.94)
        case .sensitivity: Color(red: 0.36, green: 0.78, blue: 0.67)
        case .acne: Color(red: 0.00, green: 0.79, blue: 0.99)
        case .outdoor: Color(red: 0.98, green: 0.73, blue: 0.29)
        case .dryness: Color(red: 0.97, green: 0.55, blue: 0.48)
        }
    }
}

enum LabCatalogScope: CaseIterable {
    case all, us, international
    var title: String {
        switch self { case .all: "All"; case .us: "U.S."; case .international: "International" }
    }
    var tint: Color {
        switch self {
        case .all: Color.black.opacity(0.82)
        case .us: Color(red: 0.00, green: 0.79, blue: 0.99)
        case .international: Color(red: 0.98, green: 0.73, blue: 0.29)
        }
    }
}

enum LabMarket {
    case us, international
    var title: String { switch self { case .us: "U.S."; case .international: "International" } }
    var tint: Color {
        switch self {
        case .us: Color(red: 0.00, green: 0.79, blue: 0.99)
        case .international: Color(red: 0.98, green: 0.73, blue: 0.29)
        }
    }
}

enum LabFilterGroup: CaseIterable {
    case us, global, mineral, support
    var title: String {
        switch self { case .us: "U.S. Filters"; case .global: "Global / Next-Gen"; case .mineral: "Mineral"; case .support: "Support" }
    }
    var filters: [LabFilterKey] {
        switch self {
        case .us: [.avobenzone, .octocrylene, .octinoxate, .octisalate, .homosalate, .oxybenzone]
        case .global: [.bemotrizinol, .bisoctrizole, .dhhb, .ethylhexylTriazone, .diethylhexylButamidoTriazone, .ecamsule, .drometrizoleTrisiloxane, .mexoryl400]
        case .mineral: [.zincOxide, .titaniumDioxide]
        case .support: [.ensulizole, .polysilicone15]
        }
    }
}

enum LabFilterKey: CaseIterable, Hashable {
    case avobenzone, octocrylene, octinoxate, octisalate, homosalate, oxybenzone
    case zincOxide, titaniumDioxide
    case bemotrizinol, bisoctrizole, dhhb, ethylhexylTriazone, diethylhexylButamidoTriazone
    case ecamsule, drometrizoleTrisiloxane, mexoryl400
    case ensulizole, polysilicone15

    var title: String {
        switch self {
        case .avobenzone: "Avobenzone"; case .octocrylene: "Octocrylene"; case .octinoxate: "Octinoxate"
        case .octisalate: "Octisalate"; case .homosalate: "Homosalate"; case .oxybenzone: "Oxybenzone"
        case .zincOxide: "Zinc Oxide"; case .titaniumDioxide: "Titanium Dioxide"
        case .bemotrizinol: "BEMT / Tinosorb S"; case .bisoctrizole: "MBBT / Tinosorb M"
        case .dhhb: "DHHB / Uvinul A Plus"; case .ethylhexylTriazone: "EHT / Uvinul T 150"
        case .diethylhexylButamidoTriazone: "Iscotrizinol"
        case .ecamsule: "Ecamsule / Mexoryl SX"; case .drometrizoleTrisiloxane: "Mexoryl XL"
        case .mexoryl400: "Mexoryl 400"; case .ensulizole: "Ensulizole"; case .polysilicone15: "Polysilicone-15"
        }
    }
    var shortRole: String {
        switch self {
        case .avobenzone: "Long-UVA anchor"; case .octocrylene: "UVB + stability"; case .octinoxate: "UVB booster"
        case .octisalate: "SPF support"; case .homosalate: "UVB support"; case .oxybenzone: "Legacy broad filter"
        case .zincOxide: "Mineral broad cover"; case .titaniumDioxide: "Mineral UVB support"
        case .bemotrizinol: "Photostable broad"; case .bisoctrizole: "Broad hybrid shield"
        case .dhhb: "Strong UVA specialist"; case .ethylhexylTriazone: "High-efficiency UVB"
        case .diethylhexylButamidoTriazone: "High SPF booster"
        case .ecamsule: "UVA / Mexoryl line"; case .drometrizoleTrisiloxane: "Broad Mexoryl support"
        case .mexoryl400: "Ultra-long UVA"; case .ensulizole: "Water-soluble UVB"; case .polysilicone15: "UVB + elegance"
        }
    }
    var tint: Color {
        switch self {
        case .zincOxide, .titaniumDioxide: Color(red: 0.36, green: 0.78, blue: 0.67)
        case .bemotrizinol, .bisoctrizole, .dhhb, .ethylhexylTriazone, .diethylhexylButamidoTriazone, .ecamsule, .drometrizoleTrisiloxane, .mexoryl400: Color(red: 0.98, green: 0.73, blue: 0.29)
        case .ensulizole, .polysilicone15: Color(red: 0.97, green: 0.55, blue: 0.48)
        default: Color(red: 0.00, green: 0.79, blue: 0.99)
        }
    }
    var supportsUVA: Bool {
        switch self {
        case .avobenzone, .oxybenzone, .zincOxide, .titaniumDioxide, .bemotrizinol, .bisoctrizole, .dhhb, .ecamsule, .drometrizoleTrisiloxane, .mexoryl400: true
        default: false
        }
    }
    var supportsLongUVA: Bool {
        switch self {
        case .avobenzone, .zincOxide, .bemotrizinol, .bisoctrizole, .dhhb, .ecamsule, .drometrizoleTrisiloxane, .mexoryl400: true
        default: false
        }
    }
    var supportsUVB: Bool {
        switch self {
        case .octocrylene, .octinoxate, .octisalate, .homosalate, .oxybenzone, .zincOxide, .titaniumDioxide, .bemotrizinol, .bisoctrizole, .ethylhexylTriazone, .diethylhexylButamidoTriazone, .drometrizoleTrisiloxane, .ensulizole, .polysilicone15: true
        default: false
        }
    }
}

struct LabBrandFormula: Identifiable {
    let brand: String; let product: String; let market: LabMarket; let family: LabFormulaFamily
    let spfLabel: String; let spfValue: Int; let paLabel: String?
    let waterResistance: LabWaterResistance; let finish: LabFinish
    let filters: Set<LabFilterKey>; let concerns: [LabConcern]
    let textureNote: String; let signature: String
    var id: String { "\(brand)-\(product)" }
    var brandProduct: String { "\(brand) \(product)" }
    var filterLine: String {
        LabFilterKey.allCases.filter { filters.contains($0) }.map(\.title).joined(separator: " + ")
    }
}

struct LabServeScore {
    let briefFit: Int; let filterFit: Int; let wearFit: Int; let total: Int
    let verdict: String; let note: String; let retailAnalog: String
    var tint: Color {
        switch total {
        case 90...: Color(red: 0.36, green: 0.78, blue: 0.67)
        case 75...: Color(red: 0.24, green: 0.60, blue: 0.94)
        case 55...: Color(red: 0.98, green: 0.73, blue: 0.29)
        default: Color(red: 0.97, green: 0.55, blue: 0.48)
        }
    }
}

struct LabCustomerOrder: Identifiable {
    let name: String; let icon: String; let vibe: String; let tint: Color
    let family: LabFormulaFamily; let targetSPF: Int; let finish: LabFinish
    let waterResistance: LabWaterResistance; let concern: LabConcern
    let mustHaveFilters: Set<LabFilterKey>; let avoidFilters: Set<LabFilterKey>; let note: String
    var id: String { name + vibe }
    var mustHaveSummary: String { summary(for: mustHaveFilters, fallback: "No strict must-have") }
    var avoidSummary: String { summary(for: avoidFilters, fallback: "Nothing off-limits") }
    private func summary(for filters: Set<LabFilterKey>, fallback: String) -> String {
        guard !filters.isEmpty else { return fallback }
        return LabFilterKey.allCases.filter { filters.contains($0) }.map(\.title).joined(separator: ", ")
    }
}
