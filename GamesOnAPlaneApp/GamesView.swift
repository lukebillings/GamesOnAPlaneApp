//
//  GamesView.swift
//  GamesOnAPlaneApp
//
//  Lists games with name and place on each card.
//

import SwiftUI

struct GameItem: Identifiable {
    let id = UUID()
    let name: String
    let subtitle: String
    let place: String
}

struct GamesView: View {
    private let games: [GameItem] = [
        GameItem(name: "Luggage Sort", subtitle: "Help sort different size luggage onto the plane", place: "London"),
        // Add more games here as needed
    ]

    var body: some View {
        VStack(spacing: 0) {
            Text("Games")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
                .padding(.bottom, 16)

            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(games) { game in
                        GameCard(name: game.name, subtitle: game.subtitle, place: game.place)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 100)
            }
        }
        .background(Color.white)
    }
}

private struct GameCard: View {
    let name: String
    let subtitle: String
    let place: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 10) {
                Text("💼")
                    .font(.system(size: 26))
                VStack(alignment: .leading, spacing: 4) {
                    Text(name)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.primary)
                    Text(subtitle)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.secondary)
                    HStack(spacing: 6) {
                        Text("📍")
                            .font(.system(size: 16))
                        Text(place)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
        }
    }
}

#Preview {
    GamesView()
}
