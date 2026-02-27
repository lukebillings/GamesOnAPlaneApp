//
//  GamesView.swift
//  GamesOnAPlaneApp
//
//  Lists games with name and place on each card.
//

import SwiftUI

struct GamesView: View {
    private let games = GameRegistry.allGames
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @AppStorage("luggageSortLevelUnlocked") private var luggageLevelUnlocked: Int = 1
    @AppStorage("lostAndFoundLevelUnlocked") private var lostAndFoundLevelUnlocked: Int = 1
    @AppStorage("destinationDashLevelUnlocked") private var destinationDashLevelUnlocked: Int = 1
    @AppStorage("runwayPuzzleLevelUnlocked") private var runwayPuzzleLevelUnlocked: Int = 1
    @AppStorage("luggageSortStarsTotal") private var luggageStarsTotal: Int = 0
    @AppStorage("lostAndFoundStarsTotal") private var lostAndFoundStarsTotal: Int = 0
    @AppStorage("destinationDashStarsTotal") private var destinationDashStarsTotal: Int = 0
    @AppStorage("runwayPuzzleStarsTotal") private var runwayPuzzleStarsTotal: Int = 0
    @AppStorage("cloudCanvasStarsTotal") private var cloudCanvasStarsTotal: Int = 0

    var body: some View {
        VStack(spacing: 0) {
            Text("Games")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
                .padding(.bottom, 16)

            ScrollView {
                LazyVGrid(columns: gameGridColumns, spacing: 16) {
                    ForEach(games) { game in
                        if let kind = game.gameKind {
                            NavigationLink(destination: gameDestination(kind)) {
                                GameCard(
                                    gameKind: kind,
                                    name: game.name,
                                    gameType: game.gameType,
                                    subtitle: game.subtitle,
                                    mascotExplanation: GameRegistry.mascotExplanation(for: kind),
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
                                gameKind: nil,
                                name: game.name,
                                gameType: game.gameType,
                                subtitle: game.subtitle,
                                mascotExplanation: nil,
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
        .background(Color(uiColor: .systemBackground))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
    }

    /// On iPad (regular width) use 2 columns so cards don't stretch; on iPhone use 1 column.
    private var gameGridColumns: [GridItem] {
        if horizontalSizeClass == .regular {
            return [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)]
        }
        return [GridItem(.flexible())]
    }

    private func levelsCompleted(for kind: GameKind) -> Int? {
        switch kind {
        case .luggageSort: return max(0, luggageLevelUnlocked - 1)
        case .runwayPuzzle: return max(0, runwayPuzzleLevelUnlocked - 1)
        case .lostAndFound: return max(0, lostAndFoundLevelUnlocked - 1)
        case .destinationDash: return max(0, destinationDashLevelUnlocked - 1)
        case .cloudCanvas: return nil // no levels, time-based stars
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
        case .cloudCanvas: return cloudCanvasStarsTotal
        }
    }

    private func maxPossibleStars(for kind: GameKind) -> Int? {
        switch kind {
        case .luggageSort: return LuggageSortLevel.maxPossibleStars
        case .runwayPuzzle: return RunwayPuzzleLevel.maxPossibleStars
        case .lostAndFound: return LostAndFoundLevel.maxPossibleStars
        case .destinationDash: return DestinationDashLevel.maxPossibleStars
        case .cloudCanvas: return 100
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

// MARK: - Today-style portrait game card (App Store Today style)

private struct GameCard: View {
    private static let cardPadding: CGFloat = 0
    private static let heroHeight: CGFloat = 168
    private static let cornerRadius: CGFloat = 20
    private static let footerHeight: CGFloat = 56

    var gameKind: GameKind?
    let name: String
    let gameType: String
    let subtitle: String
    var mascotExplanation: String?
    let place: String
    let icon: String
    var estimatedTimeToComplete: String?
    var levelsCompleted: Int?
    var totalLevels: Int?
    var starsEarned: Int?
    var maxPossibleStars: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Large hero image area (game-themed)
            GameCardHeroView(gameKind: gameKind, icon: icon)
                .frame(height: Self.heroHeight)
                .frame(maxWidth: .infinity)
                .clipped()

            VStack(alignment: .leading, spacing: 10) {
                // Title + badge
                HStack(alignment: .center, spacing: 8) {
                    Text(name)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.primary)
                    Text(gameType)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.primary.opacity(0.1)))
                }

                // Subtitle (mascot message or plain)
                Text(mascotExplanation ?? subtitle)
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .truncationMode(.tail)

                // Stats: place (red pin), time (colorful clock), stars (yellow star), levels
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 14) {
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 13))
                                .foregroundColor(.red)
                            Text(place)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        if let time = estimatedTimeToComplete {
                            HStack(spacing: 4) {
                                Image(systemName: "clock.fill")
                                    .font(.system(size: 13))
                                    .foregroundStyle(LinearGradient(colors: [.orange, .pink, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                                Text(time)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.secondary)
                            }
                        }
                        if let earned = starsEarned, let maxStars = maxPossibleStars, maxStars > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 13))
                                    .foregroundColor(.yellow)
                                Text("\(earned)/\(maxStars)")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.secondary)
                            }
                        }
                        if let completed = levelsCompleted, let total = totalLevels, total > 0 {
                            Text("Levels \(completed)/\(total)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                    }
                    if let earned = starsEarned, let maxStars = maxPossibleStars, maxStars > 0 {
                        HStack(spacing: 8) {
                            Text("Stars")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                            ProgressView(value: Double(min(earned, maxStars)), total: Double(maxStars))
                                .tint(.green)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 12)

            // Footer: "Play" (like App Store Get button)
            HStack(spacing: 12) {
                Text("Play")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.blue)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .frame(height: Self.footerHeight)
            .background(Color(.secondarySystemGroupedBackground))
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: Self.cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Self.cornerRadius)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
    }
}

// MARK: - Hero area (game-themed visual, no image assets)

private struct GameCardHeroView: View {
    let gameKind: GameKind?
    let icon: String

    var body: some View {
        ZStack {
            heroGradient
            heroContent
        }
    }

    private static let cornerRadius: CGFloat = 20

    private var heroGradient: some View {
        let (top, bottom) = gradientColors
        return LinearGradient(
            colors: [top, bottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var gradientColors: (Color, Color) {
        switch gameKind {
        case .luggageSort: return (Color(red: 0.4, green: 0.78, blue: 0.45), Color(red: 0.28, green: 0.62, blue: 0.35))
        case .runwayPuzzle: return (Color(red: 1.0, green: 0.88, blue: 0.35), Color(red: 0.92, green: 0.75, blue: 0.25))
        case .lostAndFound: return (Color(red: 0.6, green: 0.5, blue: 0.65), Color(red: 0.45, green: 0.38, blue: 0.55))
        case .destinationDash: return (Color(red: 0.9, green: 0.4, blue: 0.35), Color(red: 0.75, green: 0.3, blue: 0.3))
        case .cloudCanvas: return (Color(red: 0.6, green: 0.78, blue: 1.0), Color(red: 0.45, green: 0.65, blue: 0.95))
        case .none: return (Color(red: 0.5, green: 0.55, blue: 0.65), Color(red: 0.4, green: 0.45, blue: 0.55))
        }
    }

    private var heroContent: some View {
        ZStack {
            Circle().fill(.white.opacity(0.3)).frame(width: 120, height: 120)
            Text(icon).font(.system(size: 64))
        }
    }
}

#Preview {
    GamesView()
}
