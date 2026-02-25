//
//  ShopView.swift
//  GamesOnAPlaneApp
//
//  Buy decorations for your earth scene with stars. Each item has an emoji and price.
//

import SwiftUI

// MARK: - Shop item (earth scene unlockable)

struct ShopItem: Identifiable {
    let id: String
    let name: String
    let emoji: String
    let price: Int
}

// MARK: - Catalog

private let shopCatalog: [ShopItem] = [
    ShopItem(id: "clouds", name: "Clouds", emoji: "☁️", price: 5),
    ShopItem(id: "moon", name: "Moon", emoji: "🌙", price: 10),
    ShopItem(id: "sun", name: "Sun", emoji: "☀️", price: 15),
    ShopItem(id: "shooting_star", name: "Shooting star", emoji: "💫", price: 8),
    ShopItem(id: "satellite", name: "Satellite", emoji: "🛰️", price: 25),
    ShopItem(id: "rocket", name: "Rocket", emoji: "🚀", price: 20),
    ShopItem(id: "ufo", name: "UFO", emoji: "🛸", price: 30),
    ShopItem(id: "stars", name: "Starfield", emoji: "✨", price: 12),
    ShopItem(id: "rainbow", name: "Rainbow", emoji: "🌈", price: 18),
    ShopItem(id: "aurora", name: "Aurora", emoji: "🌌", price: 22),
]

// MARK: - Shop view

struct ShopView: View {
    @AppStorage("starBalance") private var starBalance: Int = 0
    @AppStorage("shopUnlockedIds") private var unlockedIdsString: String = ""

    private var unlockedIds: Set<String> {
        Set(unlockedIdsString.split(separator: ",").map(String.init).filter { !$0.isEmpty })
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Text("Decorate your Earth")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.secondary)
                    .padding(.top, 20)
                    .padding(.bottom, 8)

                Text("Spend ⭐ to unlock items for your home scene")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)

                LazyVStack(spacing: 0) {
                    ForEach(shopCatalog) { item in
                        shopRow(item: item)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
        .background(Color(.systemGroupedBackground))
    }

    private func shopRow(item: ShopItem) -> some View {
        let isUnlocked = unlockedIds.contains(item.id)
        let canAfford = starBalance >= item.price

        return HStack(spacing: 14) {
            Text(item.emoji)
                .font(.system(size: 36))
                .frame(width: 44, height: 44, alignment: .center)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.primary)
                Text(isUnlocked ? "Owned" : "\(item.price) ⭐")
                    .font(.system(size: 14))
                    .foregroundColor(isUnlocked ? .secondary : .orange)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.green)
            } else {
                Button {
                    purchase(item)
                } label: {
                    Text("Buy")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(canAfford ? Color.blue : Color.gray))
                }
                .disabled(!canAfford)
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .padding(.bottom, 8)
    }

    private func purchase(_ item: ShopItem) {
        guard starBalance >= item.price, !unlockedIds.contains(item.id) else { return }
        starBalance -= item.price
        var set = unlockedIds
        set.insert(item.id)
        unlockedIdsString = set.sorted().joined(separator: ",")
    }
}

#Preview {
    ShopView()
}
