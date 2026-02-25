//
//  GameRouterView.swift
//  GamesOnAPlaneApp
//
//  Routes to the 5 mini-games with a consistent header (plane + message).
//

import SwiftUI

enum GameKind: String, CaseIterable, Identifiable, Hashable {
    case skyHighMatch = "Sky High Match"
    case pilotsPuzzle = "Pilot's Puzzle"
    case destinationDash = "Destination Dash"
    case cloudCanvas = "Cloud Canvas"
    case flightPathFinder = "Flight Path Finder"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .skyHighMatch: return "Match the pairs in the clouds!"
        case .pilotsPuzzle: return "Piece together the view!"
        case .destinationDash: return "Catch the flying souvenirs!"
        case .cloudCanvas: return "Paint the sky!"
        case .flightPathFinder: return "Guide the plane to the destination!"
        }
    }

    var startMessage: String {
        switch self {
        case .skyHighMatch: return PlaneMessages.gameStart.randomElement()! + " Match the pairs!"
        case .pilotsPuzzle: return "Let's solve this puzzle together!"
        case .destinationDash: return "Get ready to catch!"
        case .cloudCanvas: return "Time to create something beautiful!"
        case .flightPathFinder: return "You're the navigator! Lead the way!"
        }
    }
}

struct GameRouterView: View {
    let game: GameKind
    @Environment(\.dismiss) private var dismiss
    @State private var currentMessage: String = ""

    var body: some View {
        ZStack {
            backgroundGradient

            VStack(spacing: 0) {
                header
                gameContent
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { currentMessage = game.startMessage }
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [AppTheme.skyGradientTop, AppTheme.skyGradientBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private var header: some View {
        VStack(spacing: 8) {
            AirplaneCharacterView(size: 70, showMessage: currentMessage, messageBubble: true)
            Text(game.rawValue)
                .font(AppFont.chalkboard(22, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
        }
        .padding(.vertical, 12)
    }

    @ViewBuilder
    private var gameContent: some View {
        switch game {
        case .skyHighMatch:
            SkyHighMatchView(onMessage: { currentMessage = $0 })
        case .pilotsPuzzle:
            PilotsPuzzleView(onMessage: { currentMessage = $0 })
        case .destinationDash:
            DestinationDashView(onMessage: { currentMessage = $0 })
        case .cloudCanvas:
            CloudCanvasView(onMessage: { currentMessage = $0 })
        case .flightPathFinder:
            FlightPathFinderView(onMessage: { currentMessage = $0 })
        }
    }
}
