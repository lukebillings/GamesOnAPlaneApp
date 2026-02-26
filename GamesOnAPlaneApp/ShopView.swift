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

                LazyVStack(spacing: 0) {
                    ForEach(EarthOrbiters.all) { item in
                        shopRow(item: item)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
        .background(Color(.systemGroupedBackground))
    }

    private func shopRow(item: EarthOrbiterItem) -> some View {
        let isUnlocked = unlockedIds.contains(item.id)
        let canAfford = starBalance >= item.price
        let isVisibleBinding = visibleBinding(visibleIdsString: $visibleIdsString, id: item.id)

        return VStack(spacing: 0) {
            HStack(spacing: 14) {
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

            if isUnlocked {
                HStack {
                    Text("Show orbiting Earth")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    Spacer()
                    Toggle("", isOn: isVisibleBinding)
                        .labelsHidden()
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .padding(.bottom, 8)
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

#Preview {
    ShopView()
}
