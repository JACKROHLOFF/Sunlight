import SwiftUI

// MARK: - Glass Card Modifier
// Apple-style light frosted card with subtle shadow depth.
// On iOS 26+: native glass effect. On older: ultraThinMaterial + soft shadow.

struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 22
    var padding: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .modifier(GlassBackground(cornerRadius: cornerRadius))
    }
}

struct GlassCardCompact: ViewModifier {
    var cornerRadius: CGFloat = 16
    var padding: CGFloat = 12

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .modifier(GlassBackground(cornerRadius: cornerRadius))
    }
}

// MARK: - Background layer

private struct GlassBackground: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        if #available(iOS 26.0, *) {
            content
                .background(.ultraThinMaterial, in: shape)
                .glassEffect(.regular.interactive(), in: .rect(cornerRadius: cornerRadius))
                .shadow(color: .black.opacity(0.05), radius: 10, y: 3)
        } else {
            content
                .background {
                    shape
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.05), radius: 10, y: 3)
                }
                .overlay {
                    shape
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.7), .white.opacity(0.25)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 0.5
                        )
                }
        }
    }
}

// MARK: - Glass Button Modifier

struct GlassButtonModifier: ViewModifier {
    var isSelected: Bool = false
    var tint: Color = .white
    var cornerRadius: CGFloat = 100 // capsule by default

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background {
                if #available(iOS 26.0, *) {
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            if isSelected {
                                Capsule().fill(tint.opacity(0.14))
                            }
                        }
                        .glassEffect(.regular.interactive(), in: Capsule())
                        .overlay {
                            Capsule().strokeBorder(.white.opacity(isSelected ? 0.50 : 0.22), lineWidth: 0.6)
                        }
                        .shadow(color: .black.opacity(0.04), radius: 8, y: 3)
                } else {
                    Capsule()
                        .fill(isSelected ? .white.opacity(0.35) : .white.opacity(0.20))
                        .overlay {
                            if isSelected {
                                Capsule().fill(tint.opacity(0.12))
                            }
                        }
                        .overlay {
                            Capsule().strokeBorder(.white.opacity(isSelected ? 0.45 : 0.20), lineWidth: 0.6)
                        }
                }
            }
    }
}

// MARK: - Glass Segment Modifier (rectangular pills for pickers)

struct GlassSegmentModifier: ViewModifier {
    var isSelected: Bool = false
    var tint: Color = .white
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        content
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background {
                if #available(iOS 26.0, *) {
                    shape
                        .fill(.ultraThinMaterial)
                        .overlay {
                            if isSelected {
                                shape.fill(tint.opacity(0.14))
                            }
                        }
                        .glassEffect(.regular.interactive(), in: shape)
                        .overlay {
                            shape.strokeBorder(.white.opacity(isSelected ? 0.50 : 0.20), lineWidth: 0.6)
                        }
                        .shadow(color: .black.opacity(0.04), radius: 8, y: 3)
                } else {
                    shape
                        .fill(isSelected ? .white.opacity(0.35) : .white.opacity(0.18))
                        .overlay {
                            if isSelected {
                                shape.fill(tint.opacity(0.12))
                            }
                        }
                        .overlay {
                            shape.strokeBorder(.white.opacity(isSelected ? 0.45 : 0.18), lineWidth: 0.6)
                        }
                }
            }
    }
}

// MARK: - Convenience Extensions

extension View {
    func glassCard(cornerRadius: CGFloat = 22, padding: CGFloat = 18) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius, padding: padding))
    }

    func glassCardCompact(cornerRadius: CGFloat = 16, padding: CGFloat = 12) -> some View {
        modifier(GlassCardCompact(cornerRadius: cornerRadius, padding: padding))
    }

    func glassButton(selected: Bool = false, tint: Color = .white) -> some View {
        modifier(GlassButtonModifier(isSelected: selected, tint: tint))
    }

    func glassSegment(selected: Bool = false, tint: Color = .white, cornerRadius: CGFloat = 16) -> some View {
        modifier(GlassSegmentModifier(isSelected: selected, tint: tint, cornerRadius: cornerRadius))
    }
}
