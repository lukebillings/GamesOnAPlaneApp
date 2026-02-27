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
        guard UserDefaults.standard.object(forKey: "soundEffectsEnabled") as? Bool ?? true else { return }
        AudioServicesPlaySystemSound(1104)
    }

    /// Play when the level is completed.
    static func playLevelComplete() {
        guard UserDefaults.standard.object(forKey: "soundEffectsEnabled") as? Bool ?? true else { return }
        AudioServicesPlaySystemSound(1025)
    }

    /// Haptic when user selects a piece in the tray.
    static func pieceSelected() {
        guard UserDefaults.standard.object(forKey: "hapticFeedbackEnabled") as? Bool ?? true else { return }
        let gen = UISelectionFeedbackGenerator()
        gen.prepare()
        gen.selectionChanged()
    }

    /// Haptic when a piece is dropped into place on the grid.
    static func pieceDropped() {
        guard UserDefaults.standard.object(forKey: "hapticFeedbackEnabled") as? Bool ?? true else { return }
        let gen = UIImpactFeedbackGenerator(style: .medium)
        gen.prepare()
        gen.impactOccurred()
    }
}
