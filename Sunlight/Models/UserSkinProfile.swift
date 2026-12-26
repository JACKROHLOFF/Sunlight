import Foundation

enum FitzpatrickSkinType: Int, CaseIterable, Identifiable, Codable, Sendable {
    case i = 1
    case ii
    case iii
    case iv
    case v
    case vi

    var id: Int { rawValue }

    var shortLabel: String {
        switch self {
        case .i: return "I"
        case .ii: return "II"
        case .iii: return "III"
        case .iv: return "IV"
        case .v: return "V"
        case .vi: return "VI"
        }
    }

    var title: String {
        "Type \(shortLabel)"
    }

    var description: String {
        switch self {
        case .i:
            return "Very fair skin, light eyes, burns very easily, rarely tans"
        case .ii:
            return "Fair skin, burns easily, tans minimally"
        case .iii:
            return "Medium skin, sometimes burns, tans gradually"
        case .iv:
            return "Olive skin, rarely burns, tans easily"
        case .v:
            return "Brown skin, very rarely burns, tans darkly"
        case .vi:
            return "Deeply pigmented skin, never burns"
        }
    }

    var emoji: String {
        switch self {
        case .i: return "🏻"
        case .ii: return "🏻"
        case .iii: return "🏼"
        case .iv: return "🏽"
        case .v: return "🏾"
        case .vi: return "🏿"
        }
    }

    /// Minimal Erythemal Dose in J/m² — the UV energy needed to produce first redness.
    var minimalErythemalDose: Double {
        switch self {
        case .i: return 200
        case .ii: return 250
        case .iii: return 350
        case .iv: return 450
        case .v: return 600
        case .vi: return 1_000
        }
    }
}

struct UserSkinProfile: Equatable, Codable, Sendable {
    var skinType: FitzpatrickSkinType
    var spfLevel: Int

    init(skinType: FitzpatrickSkinType = .iii, spfLevel: Int = 30) {
        self.skinType = skinType
        self.spfLevel = min(max(spfLevel, 1), 100)
    }

    var normalizedSPF: Int {
        min(max(spfLevel, 1), 100)
    }

    /// Conservative estimate using Fitzpatrick MED and a softened SPF multiplier.
    func safeExposureMinutes(at uvIndex: Double) -> Int {
        guard uvIndex > 0.2 else { return 480 }

        let erythemalIrradiance = uvIndex * 0.025
        let unprotectedSeconds = skinType.minimalErythemalDose / erythemalIrradiance
        let protectedMinutes = (unprotectedSeconds / 60) * sunscreenProtectionMultiplier

        return Int(protectedMinutes.rounded(.down)).clamped(to: 5...480)
    }

    func reminderDelay(at uvIndex: Double) -> TimeInterval {
        let reminderMinutes = min(safeExposureMinutes(at: uvIndex), 120)
        return TimeInterval(reminderMinutes * 60)
    }

    private var sunscreenProtectionMultiplier: Double {
        guard normalizedSPF > 1 else { return 1 }
        return min(1 + log2(Double(normalizedSPF)) * 0.9, 6.0)
    }
}

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
