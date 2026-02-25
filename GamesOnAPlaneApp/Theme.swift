//
//  Theme.swift
//  GamesOnAPlaneApp
//
//  Modern deep-space color scheme: midnight navy, electric blue, warm amber.
//  Font: SF Pro Rounded (built-in iOS — no registration needed).
//

import SwiftUI

// MARK: - Font
enum AppFont {
    // SF Pro Rounded — modern, clean, built-in on iOS
    static func rounded(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
    // Keep backward-compat name so every call site still compiles
    static func chalkboard(_ size: CGFloat, weight: OldWeight = .regular) -> Font {
        switch weight {
        case .bold:    return .system(size: size, weight: .bold,     design: .rounded)
        case .semibold: return .system(size: size, weight: .semibold, design: .rounded)
        default:       return .system(size: size, weight: .regular,  design: .rounded)
        }
    }
    enum OldWeight { case regular, semibold, bold }
}

// MARK: - Colors
enum AppTheme {
    // Background — deep midnight navy
    static let spaceDark     = Color(red: 0.04, green: 0.07, blue: 0.20)
    static let spaceDeep     = Color(red: 0.07, green: 0.14, blue: 0.30)
    static let spaceMid      = Color(red: 0.08, green: 0.18, blue: 0.38)

    // Sky / game screens
    static let skyGradientTop    = Color(red: 0.10, green: 0.32, blue: 0.65)
    static let skyGradientBottom = Color(red: 0.22, green: 0.52, blue: 0.82)
    static let skyGradientTopDark    = spaceDark
    static let skyGradientBottomDark = spaceDeep

    // Accents
    static let electricBlue  = Color(red: 0.30, green: 0.76, blue: 0.97)  // bright cyan-blue
    static let amber         = Color(red: 1.00, green: 0.70, blue: 0.25)  // warm gold
    static let coral         = Color(red: 1.00, green: 0.42, blue: 0.30)  // action / danger

    // Plane character (keep legacy names for AirplaneCharacterView)
    static let planeOrange   = amber
    static let planeBlue     = electricBlue
    static let engineBlue    = Color(red: 0.20, green: 0.55, blue: 0.85)
    static let skyBlue       = electricBlue
    static let skyBlueLight  = Color(red: 0.65, green: 0.90, blue: 1.00)

    // Character warmth
    static let cheekPink     = Color(red: 1.00, green: 0.72, blue: 0.76)
    static let mouthPink     = Color(red: 1.00, green: 0.50, blue: 0.55)

    // Environment
    static let cloudWhite    = Color.white
    static let groundGreen   = Color(red: 0.22, green: 0.65, blue: 0.35)
    static let groundGreenDark = Color(red: 0.16, green: 0.50, blue: 0.26)

    // Cards / glass
    static let glassLight    = Color.white.opacity(0.10)
    static let glassBorder   = Color.white.opacity(0.22)
    static let cardBackground = Color.white.opacity(0.92)
    static let shadowColor   = Color.black.opacity(0.35)

    // Text
    static let textPrimary   = Color.white
    static let textSecondary = Color.white.opacity(0.65)
    static let textDark      = Color(red: 0.10, green: 0.14, blue: 0.24)
}

// MARK: - Positive messages
enum PlaneMessages {
    static let greetings = [
        "You're doing great!",
        "Adventure awaits!",
        "Let's have some fun!",
        "You're a star pilot!",
        "Ready for takeoff?",
        "Sky's the limit!",
        "You've got this!",
        "What a wonderful day!"
    ]
    static let gameStart = [
        "Here we go!", "Let's play!", "You're going to love this!", "Get set, go!", "Fun ahead!"
    ]
    static let encouragement = [
        "Nice try!", "Almost there!", "Keep going!", "You're so close!", "Great thinking!", "Wow!", "Amazing!"
    ]
    static let success = [
        "You did it!", "Incredible!", "You're a champion!", "Hooray!", "So proud of you!", "Fantastic!"
    ]
}
