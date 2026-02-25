//
//  LiquidMenuBar.swift
//  GamesOnAPlaneApp
//

import SwiftUI

enum LiquidMenuTab: String, CaseIterable {
    case home = "Home"
    case games = "Games"
    case settings = "Settings"
    case options = "Options"

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .games: return "gamecontroller.fill"
        case .settings: return "gearshape.fill"
        case .options: return "slider.horizontal.3"
        }
    }

    var index: Int {
        LiquidMenuTab.allCases.firstIndex(of: self) ?? 0
    }
}

struct LiquidMenuBar: View {
    @Binding var selectedTab: LiquidMenuTab

    private let tabCount = LiquidMenuTab.allCases.count

    var body: some View {
        GeometryReader { geo in
            let tabWidth = geo.size.width / CGFloat(tabCount)
            let xOffset = tabWidth * CGFloat(selectedTab.index)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.white.opacity(0.4))
                    .overlay {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.6), .white.opacity(0.1)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .blur(radius: 2)
                            .opacity(0.5)
                    }
                    .overlay {
                        Capsule()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.white.opacity(0.8), .white.opacity(0.15)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
                    .shadow(color: .white.opacity(0.25), radius: 8)
                    .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                    .frame(width: tabWidth - 8, height: geo.size.height - 8)
                    .offset(x: xOffset + 4, y: 0)
                    .animation(.spring(response: 0.45, dampingFraction: 0.65, blendDuration: 0.25), value: selectedTab)

                HStack(spacing: 0) {
                    ForEach(LiquidMenuTab.allCases, id: \.self) { tab in
                        Button {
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
        .frame(height: 64)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay {
                    Capsule()
                        .strokeBorder(
                            LinearGradient(
                                colors: [.white.opacity(0.5), .white.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
                .shadow(color: .black.opacity(0.1), radius: 16, x: 0, y: 6)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }
}

private struct LiquidPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

#Preview {
    ZStack {
        LinearGradient(colors: [.blue.opacity(0.4), .purple.opacity(0.3)], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
        VStack {
            Spacer()
            LiquidMenuBar(selectedTab: .constant(.home))
        }
    }
}
