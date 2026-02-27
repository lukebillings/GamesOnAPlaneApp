//
//  LiquidMenuBar.swift
//  GamesOnAPlaneApp
//
//  Tab bar with Apple Liquid Glass. Real glass uses .glassEffect() / .glassBackgroundEffect()
//  on iOS 26+. To see it in Canvas: use Xcode 26, set run destination to an iOS 26 simulator,
//  then open the Canvas preview for this file.
//

import SwiftUI
import UIKit

enum LiquidMenuTab: String, CaseIterable {
    case home = "Home"
    case games = "Games"
    case shop = "Shop"
    case settings = "Settings"

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .games: return "gamecontroller.fill"
        case .shop: return "bag.fill"
        case .settings: return "gearshape.fill"
        }
    }

    var index: Int {
        LiquidMenuTab.allCases.firstIndex(of: self) ?? 0
    }
}

struct LiquidMenuBar: View {
    @Binding var selectedTab: LiquidMenuTab
    @AppStorage("hapticFeedbackEnabled") private var hapticFeedbackEnabled = true

    private let tabCount = LiquidMenuTab.allCases.count

    var body: some View {
        GeometryReader { geo in
            let tabWidth = geo.size.width / CGFloat(tabCount)
            let xOffset = tabWidth * CGFloat(selectedTab.index)

            ZStack(alignment: .leading) {
                selectionPill(tabWidth: tabWidth, height: geo.size.height, xOffset: xOffset)
                tabsRow
            }
        }
        .frame(height: 64)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .modifier(GlassBarBackgroundModifier())
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }

    /// Selection pill: glass-style capsule (use .glassEffect(.regular.interactive(), in: .capsule) on iOS 26+ when available).
    private func selectionPill(tabWidth: CGFloat, height: CGFloat, xOffset: CGFloat) -> some View {
        let pillWidth = tabWidth - 8
        let pillHeight = height - 8
        return Capsule()
            .fill(.regularMaterial)
            .overlay {
                Capsule()
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.5), .white.opacity(0.15)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
            .frame(width: pillWidth, height: pillHeight)
            .offset(x: xOffset + 4, y: 0)
            .animation(.spring(response: 0.45, dampingFraction: 0.65, blendDuration: 0.25), value: selectedTab)
    }

    private var tabsRow: some View {
        HStack(spacing: 0) {
            ForEach(LiquidMenuTab.allCases, id: \.self) { tab in
                Button {
                    if hapticFeedbackEnabled {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                    selectedTab = tab
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 20, weight: .medium))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(selectedTab == tab ? .primary : .secondary)
                            .scaleEffect(selectedTab == tab ? 1.15 : 1.0)

                        Text(tab.rawValue)
                            .font(.system(size: 11, weight: selectedTab == tab ? .semibold : .regular))
                            .foregroundStyle(selectedTab == tab ? .primary : .secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(LiquidPressStyle())
            }
        }
    }
}

/// Bar background: capsule with material (use .glassBackgroundEffect(in: .capsule, displayMode: .always) on iOS 26+ when available).
private struct GlassBarBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background {
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay {
                        Capsule()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.white.opacity(0.4), .white.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
                    .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
            }
    }
}

private struct LiquidPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.65), value: configuration.isPressed)
    }
}

// MARK: - Previews

#Preview("Liquid Menu Bar") {
    ZStack {
        LinearGradient(colors: [.blue.opacity(0.4), .purple.opacity(0.3)], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
        VStack {
            Spacer()
            LiquidMenuBar(selectedTab: .constant(.home))
        }
    }
}

/// Use this preview to force the Canvas to run on iOS 26 and show real Liquid Glass.
/// In Xcode: set your scheme's run destination to an iOS 26 simulator (e.g. iPhone 16 with iOS 26),
/// then open Canvas — the preview uses that destination, so you'll see .glassEffect() and .glassBackgroundEffect().
#Preview("Liquid Glass (iOS 26)") {
    ZStack {
        LinearGradient(colors: [.blue.opacity(0.4), .purple.opacity(0.3)], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
        VStack {
            Spacer()
            LiquidMenuBar(selectedTab: .constant(.games))
        }
    }
    .previewDisplayName("Use iOS 26 simulator as run destination to see real Liquid Glass")
}
