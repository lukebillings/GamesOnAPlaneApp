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
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 12) {
                Text(icon)
                    .font(.system(size: 32))
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .center, spacing: 8) {
                        Text(name)
                            .font(.system(size: 18, weight: .bold))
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

            HStack(spacing: 4) {
                Text("📍 \(place)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                if estimatedTimeToComplete != nil || (starsEarned != nil && maxPossibleStars != nil) {
                    Text("·")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary.opacity(0.6))
                }
                if let time = estimatedTimeToComplete {
                    Text("Estimated time to complete ~\(time)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
                if let earned = starsEarned, let maxStars = maxPossibleStars, maxStars > 0 {
                    if estimatedTimeToComplete != nil { Text("·").font(.system(size: 12)).foregroundColor(.secondary.opacity(0.6)) }
                    Text("\(earned)/\(maxStars) ⭐")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)
                }
            }

            if let completed = levelsCompleted, let total = totalLevels, total > 0 {
                HStack(spacing: 8) {
                    Text("Levels \(completed)/\(total)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                    ProgressView(value: Double(min(completed, total)), total: Double(total))
                        .tint(.green)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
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
