//
//  LostAndFoundModels.swift
//  GamesOnAPlaneApp
//
//  Level definitions and card model for Lost and Found.
//

import Foundation
import SwiftUI

// MARK: - French theme symbols (pairs)
// No alcohol or pork-based items.

let lostAndFoundSymbols: [String] = ["🥐", "🧀", "🥖", "🗼", "🍎", "🎭", "🇫🇷", "☕", "🦊", "🍞", "🧁", "🎪", "⛵", "🌻", "🎷", "🛍️", "📚", "🎬"]

// MARK: - Card model

struct LostAndFoundCard: Identifiable {
    let id: UUID
    let symbol: String
    var isRevealed: Bool
    var isMatched: Bool
}

// MARK: - Level

struct LostAndFoundLevel: Identifiable {
    let id: Int
    let rows: Int
    let columns: Int
    var pairCount: Int { (rows * columns) / 2 }
    let stars: Int

    static let totalLevels = 50

    static func level(_ n: Int) -> LostAndFoundLevel? {
        guard n >= 1, n <= totalLevels else { return nil }
        let stars: Int = n <= 16 ? 1 : (n <= 33 ? 2 : 3)
        let config = levelConfig(for: n)
        return LostAndFoundLevel(id: n, rows: config.rows, columns: config.columns, stars: stars)
    }

    private static func levelConfig(for n: Int) -> (rows: Int, columns: Int) {
        let configs: [(Int, Int)] = [
            (2, 3), (2, 4), (2, 5), (3, 4), (2, 6), (3, 4), (3, 4), (4, 4),
            (3, 6), (4, 4), (2, 8), (3, 6), (4, 4), (4, 5), (3, 8), (4, 6),
            (4, 4), (3, 6), (4, 5), (4, 6), (5, 4), (4, 6), (3, 8), (5, 6),
            (4, 6), (5, 6), (4, 7), (5, 6), (4, 8), (5, 6), (6, 5), (5, 6),
            (4, 8), (6, 5), (6, 6), (5, 8), (6, 6), (5, 8), (6, 6), (6, 7),
            (5, 10), (6, 8), (6, 8), (7, 6), (6, 8), (7, 8), (6, 10), (8, 6),
            (7, 8), (8, 8)
        ]
        let idx = min((n - 1), configs.count - 1)
        let (r, col) = configs[idx]
        if (r * col) % 2 != 0 { return (2, 4) }
        return (r, col)
    }

    static var allLevels: [LostAndFoundLevel] {
        (1...totalLevels).compactMap { level($0) }
    }

    /// Total stars if every level is completed with max stars.
    static var maxPossibleStars: Int {
        allLevels.reduce(0) { $0 + $1.stars }
    }
}
