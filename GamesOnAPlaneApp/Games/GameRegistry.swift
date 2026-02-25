//
//  GameRegistry.swift
//  GamesOnAPlaneApp
//
//  Central list of games and routing. Add a new game by adding a case and its view.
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
    /// If non-nil, tapping the card navigates to this game.
    let gameKind: GameKind?
}

// MARK: - Game routing (for navigation and game screen)

enum GameKind: String, CaseIterable, Identifiable, Hashable {
    case luggageSort = "Luggage Sort"
    case cloudCanvas = "Cloud Canvas"
    case destinationDash = "Destination Dash"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .luggageSort: return "Fit all the luggage into the plane hold!"
        case .cloudCanvas: return "Free draw with colors, brushes & pencils"
        case .destinationDash: return "Save the sushi before it falls!"
        }
    }

    var startMessage: String {
        switch self {
        case .luggageSort: return "Pack the hold—fit every piece!"
        case .cloudCanvas: return "Time to create something beautiful!"
        case .destinationDash: return "We need your help! Save the sushi!"
        }
    }
}

// MARK: - Registry

enum GameRegistry {
    /// All games shown on the Games list. Only entries with non-nil `gameKind` are tappable.
    static let allGames: [GameItem] = [
        GameItem(
            id: "luggage-sort",
            name: "Luggage Sort",
            gameType: "Block sorting",
            subtitle: "Fit different shaped luggage into the plane hold",
            place: "London",
            icon: "💼",
            gameKind: .luggageSort
        ),
        GameItem(
            id: "sky-high-match",
            name: "Sky High Match",
            gameType: "Memory",
            subtitle: "Match pairs of sky-themed symbols",
            place: "Paris",
            icon: "🃏",
            gameKind: nil
        ),
        GameItem(
            id: "pilots-puzzle",
            name: "Pilot's Puzzle",
            gameType: "Sliding tiles",
            subtitle: "Piece together the view!",
            place: "New York",
            icon: "🧩",
            gameKind: nil
        ),
        GameItem(
            id: "destination-dash",
            name: "Destination Dash",
            gameType: "Catch",
            subtitle: "Save the sushi (and apples!) before they fall!",
            place: "Tokyo",
            icon: "🍣",
            gameKind: .destinationDash
        ),
        GameItem(
            id: "cloud-canvas",
            name: "Cloud Canvas",
            gameType: "Drawing",
            subtitle: "Free draw with colors, brushes & pencils",
            place: "Sydney",
            icon: "🎨",
            gameKind: .cloudCanvas
        ),
    ]
}
