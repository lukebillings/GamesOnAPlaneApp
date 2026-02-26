//
//  GamesView.swift
//  GamesOnAPlaneApp
//
//  Lists games with name and place on each card.
//

import SwiftUI

struct GamesView: View {
    private let games = GameRegistry.allGames
    @AppStorage("luggageSortLevelUnlocked") private var luggageLevelUnlocked: Int = 1
    @AppStorage("lostAndFoundLevelUnlocked") private var lostAndFoundLevelUnlocked: Int = 1
    @AppStorage("destinationDashLevelUnlocked") private var destinationDashLevelUnlocked: Int = 1
    @AppStorage("runwayPuzzleLevelUnlocked") private var runwayPuzzleLevelUnlocked: Int = 1
    @AppStorage("luggageSortStarsTotal") private var luggageStarsTotal: Int = 0
    @AppStorage("lostAndFoundStarsTotal") private var lostAndFoundStarsTotal: Int = 0
    @AppStorage("destinationDashStarsTotal") private var destinationDashStarsTotal: Int = 0
    @AppStorage("runwayPuzzleStarsTotal") private var runwayPuzzleStarsTotal: Int = 0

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
                        if let kind = game.gameKind {
                            NavigationLink(destination: gameDestination(kind)) {
                                GameCard(
                                    name: game.name,
                                    gameType: game.gameType,
                                    subtitle: game.subtitle,
                                    place: game.place,
                                    icon: game.icon,
                                    estimatedTimeToComplete: game.estimatedTimeToComplete,
                                    levelsCompleted: levelsCompleted(for: kind),
                                    totalLevels: totalLevels(for: kind),
                                    starsEarned: starsEarned(for: kind),
                                    maxPossibleStars: maxPossibleStars(for: kind)
                                )
                            }
                            .buttonStyle(.plain)
                        } else {
                            GameCard(
                                name: game.name,
                                gameType: game.gameType,
                                subtitle: game.subtitle,
                                place: game.place,
                                icon: game.icon,
                                estimatedTimeToComplete: game.estimatedTimeToComplete,
                                levelsCompleted: nil,
                                totalLevels: nil,
                                starsEarned: nil,
                                maxPossibleStars: nil
                            )
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 100)
            }
        }
        .background(Color.white)
        .toolbar(.hidden, for: .navigationBar)
    }

    private func levelsCompleted(for kind: GameKind) -> Int? {
        switch kind {
        case .luggageSort: return max(0, luggageLevelUnlocked - 1)
        case .runwayPuzzle: return max(0, runwayPuzzleLevelUnlocked - 1)
        case .lostAndFound: return max(0, lostAndFoundLevelUnlocked - 1)
        case .destinationDash: return max(0, destinationDashLevelUnlocked - 1)
        case .cloudCanvas: return nil
        }
    }

    private func totalLevels(for kind: GameKind) -> Int? {
        switch kind {
        case .luggageSort: return LuggageSortLevel.totalLevels
        case .runwayPuzzle: return RunwayPuzzleLevel.totalLevels
        case .lostAndFound: return LostAndFoundLevel.totalLevels
        case .destinationDash: return DestinationDashLevel.totalLevels
        case .cloudCanvas: return nil
        }
    }

    private func starsEarned(for kind: GameKind) -> Int? {
        switch kind {
        case .luggageSort: return luggageStarsTotal
        case .runwayPuzzle: return runwayPuzzleStarsTotal
        case .lostAndFound: return lostAndFoundStarsTotal
        case .destinationDash: return destinationDashStarsTotal
        case .cloudCanvas: return nil
        }
    }

    private func maxPossibleStars(for kind: GameKind) -> Int? {
        switch kind {
        case .luggageSort: return LuggageSortLevel.maxPossibleStars
        case .runwayPuzzle: return RunwayPuzzleLevel.maxPossibleStars
        case .lostAndFound: return LostAndFoundLevel.maxPossibleStars
        case .destinationDash: return DestinationDashLevel.maxPossibleStars
        case .cloudCanvas: return nil
        }
    }

    @ViewBuilder
    private func gameDestination(_ kind: GameKind) -> some View {
        switch kind {
        case .luggageSort:
            LuggageSortView()
        case .runwayPuzzle:
            RunwayPuzzleView()
        case .cloudCanvas:
            CloudCanvasView()
        case .destinationDash:
            DestinationDashView()
        case .lostAndFound:
            LostAndFoundView()
        }
    }
}

private struct GameCard: View {
    private static let cardPadding: CGFloat = 16
    private static let iconSize: CGFloat = 40
    private static let minCardHeight: CGFloat = 140

    let name: String
    let gameType: String
    let subtitle: String
    let place: String
    let icon: String
    var estimatedTimeToComplete: String?
    var levelsCompleted: Int?
    var totalLevels: Int?
    var starsEarned: Int?
    var maxPossibleStars: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Row 1: game icon + title + badge
            HStack(alignment: .center, spacing: 12) {
                Text(icon)
                    .font(.system(size: 28))
                    .frame(width: Self.iconSize, height: Self.iconSize, alignment: .center)
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .center, spacing: 8) {
                        Text(name)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.primary)
                        Text(gameType)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.primary.opacity(0.08)))
                    }
                    Text(subtitle)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }

            // Row 2: place, time (icon + value), stars — consistent layout
            HStack(spacing: 12) {
                Label(place, systemImage: "mappin")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                if let time = estimatedTimeToComplete {
                    Label(time, systemImage: "clock.fill")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
                if let earned = starsEarned, let maxStars = maxPossibleStars, maxStars > 0 {
                    Label("\(earned)/\(maxStars)", systemImage: "star.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)
                }
                Spacer(minLength: 0)
            }

            // Row 3: levels + progress (fixed height so cards align)
            Group {
                if let completed = levelsCompleted, let total = totalLevels, total > 0 {
                    HStack(spacing: 8) {
                        Text("Levels \(completed)/\(total)")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                        ProgressView(value: Double(min(completed, total)), total: Double(total))
                            .tint(.green)
                    }
                } else {
                    Color.clear.frame(height: 0)
                }
            }
            .frame(height: 20)
        }
        .frame(maxWidth: .infinity, minHeight: Self.minCardHeight, alignment: .leading)
        .padding(Self.cardPadding)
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
