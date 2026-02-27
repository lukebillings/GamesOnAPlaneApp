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
        "Mexico City": (19.43, -99.13),
        "Paris": (48.9, 2.4),
        "Tokyo": (35.7, 139.7),
        "Sydney": (-33.9, 151.2),
    ]

    /// Latitude and longitude for a game's place, if known. Use this for the globe so dots match the games list.
    static func coordinates(forPlace place: String) -> (latitude: Double, longitude: Double)? {
        placeCoordinates[place]
    }

    /// Message the mascot says in the explanation area (personalised, first-person tone).
    static func mascotExplanation(for kind: GameKind) -> String {
        switch kind {
        case .luggageSort: return "Gate’s closing here in London—I need your help! The hold has to be packed before takeoff. Can you fit every bag and odd-shaped case so we don’t leave anything behind?"
        case .runwayPuzzle: return "We’re stuck! Mexico City’s tarmac is jammed and I can’t reach the runway. Slide the other planes out of the way so I can get through and take off—please!"
        case .lostAndFound: return "Oh no—after we landed in Paris, baggage claim is a total mess! Help me out: memorize where everything is, then find the matching pairs so we can reunite every lost item."
        case .destinationDash: return "Meal service to Tokyo has gone sideways and sushi and fruit are sliding off the trays! I really need you to catch every piece before it hits the floor. Ready?"
        case .cloudCanvas: return "We’re cruising toward Sydney with nothing but sky outside. I thought you might like to paint the view, doodle, or draw whatever you imagine—your canvas, your adventure!"
        }
    }

    /// Short instruction the mascot says at the top of a level (what to do).
    static func levelInstruction(for kind: GameKind) -> String {
        switch kind {
        case .luggageSort: return "Drag pieces onto the grid, or tap to select then tap a cell. Tap a piece to rotate!"
        case .runwayPuzzle: return "Tap a plane, then tap a direction to slide it. Get me to the exit!"
        case .lostAndFound: return "Memorize where each item is, then find the matching pairs!"
        case .destinationDash: return "Catch every piece before it hits the floor—don't miss any!"
        case .cloudCanvas: return "Paint, doodle, or draw whatever you like!"
        }
    }

    /// All games shown on the Games list. Subtitles tell the story/background for each game.
    static let allGames: [GameItem] = [
        GameItem(
            id: "luggage-sort",
            name: "Luggage Sort",
            gameType: "Block sorting",
            subtitle: "Gate’s closing at London—the hold must be packed before takeoff. Fit every bag and odd-shaped case so nothing gets left behind!",
            place: "London",
            icon: "💼",
            estimatedTimeToComplete: "~2 hr",
            gameKind: .luggageSort
        ),
        GameItem(
            id: "runway-puzzle",
            name: "Runway Puzzle",
            gameType: "Sliding puzzle",
            subtitle: "Mexico City’s tarmac is jammed and our plane is stuck. Slide the other planes out of the way so the target can reach the runway and take off!",
            place: "Mexico City",
            icon: "🛩️",
            estimatedTimeToComplete: "~2 hr",
            gameKind: .runwayPuzzle
        ),
        GameItem(
            id: "lost-and-found",
            name: "Lost and Found",
            gameType: "Memory",
            subtitle: "After landing in Paris, baggage claim is a mess. Memorize the grid, then find the matching pairs to reunite every lost item!",
            place: "Paris",
            icon: "🔍",
            estimatedTimeToComplete: "~1 hr",
            gameKind: .lostAndFound
        ),
        GameItem(
            id: "destination-dash",
            name: "Destination Dash",
            gameType: "Catch",
            subtitle: "Meal service to Tokyo has gone wrong—sushi and fruit are sliding off the trays! Catch every piece before it hits the floor.",
            place: "Tokyo",
            icon: "🍣",
            estimatedTimeToComplete: "~45 min",
            gameKind: .destinationDash
        ),
        GameItem(
            id: "cloud-canvas",
            name: "Cloud Canvas",
            gameType: "Drawing",
            subtitle: "Cruising above the clouds toward Sydney with nothing but sky outside. Paint the view, doodle, or draw whatever you imagine—your canvas, your adventure.",
            place: "Sydney",
            icon: "🎨",
            estimatedTimeToComplete: nil,
            gameKind: .cloudCanvas
        ),
    ]
}
