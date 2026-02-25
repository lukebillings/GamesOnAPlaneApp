//
//  LuggageSortSound.swift
//  GamesOnAPlaneApp
//
//  Sound effects and haptics for Luggage Sort.
//

import AudioToolbox
import UIKit

enum LuggageSortSound {
    /// Play when a piece is placed on the grid.
    static func playPiecePlaced() {
        AudioServicesPlaySystemSound(1104)
    }

    /// Play when the level is completed.
    static func playLevelComplete() {
        AudioServicesPlaySystemSound(1025)
    }

    /// Haptic when user selects a piece in the tray.
    static func pieceSelected() {
        let gen = UISelectionFeedbackGenerator()
        gen.prepare()
        gen.selectionChanged()
    }

    /// Haptic when a piece is dropped into place on the grid.
    static func pieceDropped() {
        let gen = UIImpactFeedbackGenerator(style: .medium)
        gen.prepare()
        gen.impactOccurred()
    }
}
