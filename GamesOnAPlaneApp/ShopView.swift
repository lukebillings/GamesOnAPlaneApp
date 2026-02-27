//
//  ShopView.swift
//  GamesOnAPlaneApp
//
//  Buy USDZ decorations for the Earth scene. When owned, toggle visibility on the home page.
//

import SwiftUI

// MARK: - Shop view

struct ShopView: View {
    @AppStorage("starBalance") private var starBalance: Int = 0
    /// Comma-separated: all orbiter ids unlocked for testing by default
    @AppStorage("shopUnlockedIds") private var unlockedIdsString: String = "cloud,moon,satellite,sun,ufo"
    /// Comma-separated: which orbiters are visible orbiting Earth (toggle on/off)
    @AppStorage("orbiterVisibleIds") private var visibleIdsString: String = "cloud,moon,satellite,sun,ufo"

    private var unlockedIds: Set<String> {
        Set(unlockedIdsString.split(separator: ",").map(String.init).filter { !$0.isEmpty })
    }

    private var visibleIds: Set<String> {
        Set(visibleIdsString.split(separator: ",").map(String.init).filter { !$0.isEmpty })
    }

    private func visibleBinding(visibleIdsString: Binding<String>, id: String) -> Binding<Bool> {
        Binding(
            get: {
                Set(visibleIdsString.wrappedValue.split(separator: ",").map(String.init).filter { !$0.isEmpty }).contains(id)
            },
            set: { newValue in
                var set = Set(visibleIdsString.wrappedValue.split(separator: ",").map(String.init).filter { !$0.isEmpty })
                if newValue { set.insert(id) } else { set.remove(id) }
                visibleIdsString.wrappedValue = set.sorted().joined(separator: ",")
            }
        )
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Text("Decorate your Earth")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.secondary)
                    .padding(.top, 20)
                    .padding(.bottom, 8)

                Text("Buy items to orbit Earth on the home screen. Toggle them on or off below.")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)

                Button {
                    let allIds = EarthOrbiters.all.map(\.id).sorted().joined(separator: ",")
                    unlockedIdsString = allIds
                    visibleIdsString = allIds
                } label: {
                    Label("Unlock all items", systemImage: "lock.open.fill")
                        .font(.system(size: 15, weight: .medium))
                }
                .padding(.bottom, 20)

                LazyVStack(spacing: 16) {
                    ForEach(EarthOrbiters.all) { item in
                        ShopCard(
                            item: item,
                            isUnlocked: unlockedIds.contains(item.id),
                            canAfford: starBalance >= item.price,
                            isVisible: visibleIds.contains(item.id),
                            onToggleVisible: {
                                var vis = visibleIds
                                if vis.contains(item.id) { vis.remove(item.id) } else { vis.insert(item.id) }
                                visibleIdsString = vis.sorted().joined(separator: ",")
                            },
                            onPurchase: { purchase(item) }
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
        .background(Color(.systemGroupedBackground))
    }

    private func purchase(_ item: EarthOrbiterItem) {
        guard starBalance >= item.price, !unlockedIds.contains(item.id) else { return }
        starBalance -= item.price
        var set = unlockedIds
        set.insert(item.id)
        unlockedIdsString = Set(set).sorted().joined(separator: ",")
        // Also turn on visibility when first bought
        var vis = visibleIds
        vis.insert(item.id)
        visibleIdsString = vis.sorted().joined(separator: ",")
    }
}

// MARK: - Today-style portrait shop card

private struct ShopCard: View {
    let item: EarthOrbiterItem
    let isUnlocked: Bool
    let canAfford: Bool
    let isVisible: Bool
    let onToggleVisible: () -> Void
    let onPurchase: () -> Void

    private static let heroHeight: CGFloat = 140
    private static let cornerRadius: CGFloat = 20
    private static let footerHeight: CGFloat = 56

    var body: some View {
        cardContent
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: Self.cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Self.cornerRadius)
                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
            .contentShape(Rectangle())
            .onTapGesture {
                if !isUnlocked && canAfford { onPurchase() }
            }
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Hero: large emoji on gradient
            ZStack {
                shopHeroGradient
                Text(item.emoji)
                    .font(.system(size: 72))
            }
            .frame(height: Self.heroHeight)
            .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 8) {
                Text(item.name)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.primary)
                Text(isUnlocked ? "Orbiting your Earth on the home screen" : "\(item.price) ⭐ to unlock")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(isUnlocked ? .secondary : .orange)
                if isUnlocked {
                    HStack {
                        Text("Show orbiting Earth")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                        Spacer()
                        Toggle("", isOn: Binding(get: { isVisible }, set: { _ in onToggleVisible() }))
                            .labelsHidden()
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 12)

            // Footer: emoji icon + Buy / Owned
            HStack(spacing: 12) {
                Text(item.emoji)
                    .font(.system(size: 28))
                    .frame(width: 44, height: 44)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.primary.opacity(0.08)))
                Text(isUnlocked ? "Owned" : "Buy")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(isUnlocked ? .secondary : (canAfford ? .blue : .gray))
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .frame(height: Self.footerHeight)
            .background(Color(.tertiarySystemGroupedBackground))
        }
    }

    private var shopHeroGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.25, green: 0.35, blue: 0.5),
                Color(red: 0.15, green: 0.22, blue: 0.35)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

#Preview {
    ShopView()
}
