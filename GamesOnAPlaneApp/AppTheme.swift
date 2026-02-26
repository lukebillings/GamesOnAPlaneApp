//
//  AppTheme.swift
//  GamesOnAPlaneApp
//
//  Central color palette derived from the app icon: sky-blue gradient, warm orange accents,
//  cloud-white surfaces. Supports light and dark mode.
//

import SwiftUI

enum AppTheme {

    // MARK: - Sky gradient (backgrounds)

    static let skyTop = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.06, green: 0.09, blue: 0.22, alpha: 1)
            : UIColor(red: 0.36, green: 0.72, blue: 0.96, alpha: 1)
    })

    static let skyMid = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.08, green: 0.14, blue: 0.28, alpha: 1)
            : UIColor(red: 0.55, green: 0.82, blue: 0.97, alpha: 1)
    })

    static let skyBottom = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.10, green: 0.18, blue: 0.32, alpha: 1)
            : UIColor(red: 0.72, green: 0.90, blue: 0.98, alpha: 1)
    })

    // MARK: - Accent colors (from the icon's plane)

    static let orange = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 1.00, green: 0.62, blue: 0.18, alpha: 1)
            : UIColor(red: 0.96, green: 0.55, blue: 0.10, alpha: 1)
    })

    static let blue = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.38, green: 0.68, blue: 0.98, alpha: 1)
            : UIColor(red: 0.20, green: 0.55, blue: 0.90, alpha: 1)
    })

    // MARK: - Surface / card colors

    static let card = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.11, green: 0.15, blue: 0.26, alpha: 1)
            : UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.92)
    })

    static let cardSolid = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.11, green: 0.15, blue: 0.26, alpha: 1)
            : UIColor(white: 1.0, alpha: 1)
    })

    static let cardStroke = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(white: 1, alpha: 0.10)
            : UIColor(white: 0, alpha: 0.06)
    })

    // MARK: - Level button colors

    static let levelUnlocked = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.16, green: 0.22, blue: 0.38, alpha: 1)
            : UIColor(white: 1, alpha: 0.95)
    })

    static let levelLocked = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.10, green: 0.14, blue: 0.24, alpha: 0.7)
            : UIColor(white: 1, alpha: 0.45)
    })

    // MARK: - Text helpers

    static let textOnSky = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(white: 0.95, alpha: 1)
            : UIColor(white: 1, alpha: 1)
    })

    static let subtextOnSky = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(white: 0.70, alpha: 1)
            : UIColor(white: 1, alpha: 0.80)
    })

    // MARK: - Reusable gradient views

    static var skyGradient: some View {
        LinearGradient(
            colors: [skyTop, skyMid, skyBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    static var skyGradientLinear: LinearGradient {
        LinearGradient(
            colors: [skyTop, skyMid, skyBottom],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static var orangeGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 1.0, green: 0.62, blue: 0.18),
                Color(red: 0.96, green: 0.45, blue: 0.08)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Themed button styles

struct OrangePillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                Capsule().fill(AppTheme.orangeGradient)
            )
            .shadow(color: AppTheme.orange.opacity(0.35), radius: 8, y: 4)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct BluePillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                Capsule().fill(
                    LinearGradient(
                        colors: [AppTheme.blue, AppTheme.blue.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            )
            .shadow(color: AppTheme.blue.opacity(0.25), radius: 8, y: 4)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Themed level button

struct ThemedLevelButton: View {
    let number: Int
    let stars: Int
    let unlocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text("\(number)")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(unlocked ? .primary : .secondary)
                Text("\(stars) ⭐")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .frame(width: 72, height: 72)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(unlocked ? AppTheme.levelUnlocked : AppTheme.levelLocked)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(
                        unlocked
                            ? AppTheme.orange.opacity(0.4)
                            : AppTheme.cardStroke,
                        lineWidth: unlocked ? 1.5 : 1
                    )
            )
            .shadow(color: unlocked ? AppTheme.orange.opacity(0.15) : .clear, radius: 6, y: 3)
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
    }
}

// MARK: - Themed win overlay

struct ThemedWinOverlay: View {
    let title: String
    let starsEarned: Int
    let onNext: () -> Void
    let onLevels: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 20) {
                Text(title)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                HStack(spacing: 8) {
                    ForEach(0..<starsEarned, id: \.self) { _ in
                        Text("⭐")
                            .font(.system(size: 36))
                    }
                }
                Text("You earned \(starsEarned) star\(starsEarned == 1 ? "" : "s")!")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.secondary)
                HStack(spacing: 16) {
                    Button("Next level", action: onNext)
                        .buttonStyle(OrangePillButtonStyle())
                    Button("Levels", action: onLevels)
                        .buttonStyle(BluePillButtonStyle())
                }
                .padding(.top, 4)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(.regularMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .strokeBorder(AppTheme.cardStroke, lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.2), radius: 24, y: 8)
        }
    }
}
