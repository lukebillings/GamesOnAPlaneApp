//
//  DestinationDashModels.swift
//  GamesOnAPlaneApp
//
//  Level definitions for Destination Dash. Collect sushi; miss one = fail.
//

import Foundation
import SwiftUI

// MARK: - Level

struct DestinationDashLevel: Identifiable {
    let id: Int
    /// Number of sushi to collect to win the level.
    let sushiToCollect: Int
    /// Base fall speed (points per second).
    let baseSpeed: CGFloat
    /// Seconds between spawning another sushi (lower = more at once).
    let spawnInterval: TimeInterval
    /// Stars awarded for completing this level.
    let stars: Int

    static let totalLevels = 50

    static func level(_ n: Int) -> DestinationDashLevel? {
        guard n >= 1, n <= totalLevels else { return nil }
        let stars: Int = n <= 17 ? 1 : (n <= 33 ? 2 : 3)
        let sushiToCollect = 3 + min(n, 25)
        let baseSpeed: CGFloat = 35 + CGFloat(min(n, 45)) * 1.2
        let spawnInterval: TimeInterval = max(0.45, 1.4 - Double(min(n, 40)) * 0.024)
        return DestinationDashLevel(
            id: n,
            sushiToCollect: sushiToCollect,
            baseSpeed: baseSpeed,
            spawnInterval: spawnInterval,
            stars: stars
        )
    }

    static var allLevels: [DestinationDashLevel] {
        (1...totalLevels).compactMap { level($0) }
    }

    /// Total stars if every level is completed with max stars.
    static var maxPossibleStars: Int {
        allLevels.reduce(0) { $0 + $1.stars }
    }
}
