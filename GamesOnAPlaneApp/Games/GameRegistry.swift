//
//  GameRegistry.swift
//  GamesOnAPlaneApp
//
//  Central list of games and routing. Add a new game by adding a case and its view.
//  Content: no alcohol or pork-based items in game content or icons.
//

import SwiftUI

// MARK: - Game list (for Games screen cards)

struct GameItem: Identifiable {
    let id: String
    let name: String
    let gameType: String
    let subtitle: String
    let place: String
    let icon: String
    /// Estimated time to complete (e.g. "~2 hr", "~45 min"). Nil for open-ended games.
    let estimatedTimeToComplete: String?
    /// If non-nil, tapping the card navigates to this game.
    let gameKind: GameKind?
}

// MARK: - Game routing (for navigation and game screen)

enum GameKind: String, CaseIterable, Identifiable, Hashable {
    case luggageSort = "Luggage Sort"
    case runwayPuzzle = "Runway Puzzle"
    case cloudCanvas = "Cloud Canvas"
    case destinationDash = "Destination Dash"
    case lostAndFound = "Lost and Found"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .luggageSort: return "Fit all the luggage into the plane hold!"
        case .runwayPuzzle: return "Slide planes so the target reaches the exit!"
        case .cloudCanvas: return "Free draw with colors, brushes & pencils"
        case .destinationDash: return "Save the sushi before it falls!"
        case .lostAndFound: return "Find the items!"
        }
    }

    var startMessage: String {
        switch self {
        case .luggageSort: return "Pack the hold—fit every piece!"
        case .runwayPuzzle: return "Clear the runway—slide planes to the exit!"
        case .cloudCanvas: return "Time to create something beautiful!"
        case .destinationDash: return "We need your help! Save the sushi!"
        case .lostAndFound: return "Memorize the grid, then find the pairs!"
        }
    }
}

// MARK: - Registry

enum GameRegistry {
    /// Coordinates for each place listed in the games (used for Earth globe pins). Single source of truth for locations.
    private static let placeCoordinates: [String: (latitude: Double, longitude: Double)] = [
        "London": (51.5, -0.1),
        "Dubai": (25.2, 55.3),
        "Paris": (48.9, 2.4),
        "Tokyo": (35.7, 139.7),
        "Sydney": (-33.9, 151.2),
    ]

    /// Latitude and longitude for a game's place, if known. Use this for the globe so dots match the games list.
    static func coordinates(forPlace place: String) -> (latitude: Double, longitude: Double)? {
        placeCoordinates[place]
    }

    /// All games shown on the Games list. Only entries with non-nil `gameKind` are tappable.
    static let allGames: [GameItem] = [
        GameItem(
            id: "luggage-sort",
            name: "Luggage Sort",
            gameType: "Block sorting",
            subtitle: "Fit different shaped luggage into the plane hold",
            place: "London",
            icon: "💼",
            estimatedTimeToComplete: "~2 hr",
            gameKind: .luggageSort
        ),
        GameItem(
            id: "runway-puzzle",
            name: "Runway Puzzle",
            gameType: "Sliding puzzle",
            subtitle: "Slide planes so the target plane reaches the exit",
            place: "Dubai",
            icon: "🛩️",
            estimatedTimeToComplete: "~2 hr",
            gameKind: .runwayPuzzle
        ),
        GameItem(
            id: "lost-and-found",
            name: "Lost and Found",
            gameType: "Memory",
            subtitle: "Find the items! Match French-themed pairs.",
            place: "Paris",
            icon: "🔍",
            estimatedTimeToComplete: "~1 hr",
            gameKind: .lostAndFound
        ),
        GameItem(
            id: "destination-dash",
            name: "Destination Dash",
            gameType: "Catch",
            subtitle: "Save the sushi (and apples!) before they fall!",
            place: "Tokyo",
            icon: "🍣",
            estimatedTimeToComplete: "~45 min",
            gameKind: .destinationDash
        ),
        GameItem(
            id: "cloud-canvas",
            name: "Cloud Canvas",
            gameType: "Drawing",
            subtitle: "Free draw with colors, brushes & pencils",
            place: "Sydney",
            icon: "🎨",
            estimatedTimeToComplete: nil,
            gameKind: .cloudCanvas
        ),
    ]
}
