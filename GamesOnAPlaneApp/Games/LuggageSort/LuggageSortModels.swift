//
//  LuggageSortModels.swift
//  GamesOnAPlaneApp
//
//  Piece shapes and level definitions for Luggage Sort.
//

import Foundation
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Drag payload (Transferable for drag and drop)

struct DraggedLuggagePiece: Transferable, Codable {
    let id: UUID
    let kind: LuggagePieceKind
    let rotationIndex: Int

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .data)
    }
}

// MARK: - Piece shape (grid of cells, origin top-left)

struct PieceShape: Hashable {
    /// Rows of columns: true = filled cell. Canonical orientation.
    let rows: [[Bool]]

    var width: Int { rows.first?.count ?? 0 }
    var height: Int { rows.count }

    /// All four rotations (0°, 90°, 180°, 270°).
    func rotations() -> [PieceShape] {
        var result: [PieceShape] = [self]
        var current = self
        for _ in 1..<4 {
            current = current.rotated90()
            result.append(current)
        }
        return result
    }

    private func rotated90() -> PieceShape {
        let w = width
        let h = height
        var newRows = [[Bool]](repeating: [Bool](repeating: false, count: h), count: w)
        for r in 0..<h {
            for c in 0..<w where rows[r][c] {
                newRows[c][h - 1 - r] = true
            }
        }
        return PieceShape(rows: newRows)
    }

    /// Cell positions (row, col) for this shape.
    func cells() -> [(Int, Int)] {
        var out: [(Int, Int)] = []
        for r in 0..<height {
            for c in 0..<width where rows[r][c] {
                out.append((r, c))
            }
        }
        return out
    }
}

// MARK: - Predefined shapes

enum LuggagePieceKind: String, CaseIterable, Codable {
    case small   // 1x2
    case square  // 2x2
    case lShape  // L (3 high, 2 wide)
    case line3   // 1x3
    case rect23  // 2x3

    /// Emoji that fits the shape (umbrella=long, suitcase=square, etc.). No alcohol or pork-based items.
    var emoji: String {
        switch self {
        case .small: return "☂️"   // umbrella – 1×2
        case .square: return "🧳"  // suitcase – 2×2
        case .lShape: return "🎒"  // backpack – L
        case .line3: return "🎿"   // skis – 1×3
        case .rect23: return "📦"  // package – 2×3
        }
    }

    var shape: PieceShape {
        switch self {
        case .small: return PieceShape(rows: [[true, true]])
        case .square: return PieceShape(rows: [[true, true], [true, true]])
        case .lShape: return PieceShape(rows: [[true, false], [true, false], [true, true]])
        case .line3: return PieceShape(rows: [[true, true, true]])
        case .rect23: return PieceShape(rows: [[true, true, true], [true, true, true]])
        }
    }
}

// MARK: - Level

struct LuggageSortLevel: Identifiable {
    let id: Int
    let gridSize: Int  // square grid (gridSize x gridSize)
    let pieces: [LuggagePieceKind]  // pieces to place (order doesn't matter)
    /// Stars awarded for completing this level (1–3).
    let stars: Int

    /// Total cells taken by all pieces; must be <= gridSize * gridSize.
    var totalPieceCells: Int {
        pieces.reduce(0) { $0 + $1.shape.rows.flatMap { $0 }.filter { $0 }.count }
    }

    var gridCells: Int { gridSize * gridSize }

    static let totalLevels = 50

    static func level(_ n: Int) -> LuggageSortLevel? {
        guard n >= 1, n <= totalLevels else { return nil }
        let stars: Int = n <= 16 ? 1 : (n <= 33 ? 2 : 3)
        switch n {
        case 1: return LuggageSortLevel(id: 1, gridSize: 3, pieces: [.small, .small, .square], stars: 1)
        case 2: return LuggageSortLevel(id: 2, gridSize: 4, pieces: [.small, .square, .lShape], stars: 1)
        case 3: return LuggageSortLevel(id: 3, gridSize: 4, pieces: [.small, .small, .square, .lShape], stars: 1)
        case 4: return LuggageSortLevel(id: 4, gridSize: 4, pieces: [.small, .square, .square, .lShape], stars: 2)
        case 5: return LuggageSortLevel(id: 5, gridSize: 4, pieces: [.small, .small, .square, .lShape, .lShape], stars: 2)
        case 6: return LuggageSortLevel(id: 6, gridSize: 5, pieces: [.square, .square, .lShape, .lShape, .line3], stars: 2)
        case 7: return LuggageSortLevel(id: 7, gridSize: 5, pieces: [.small, .square, .lShape, .lShape, .line3, .line3], stars: 2)
        case 8: return LuggageSortLevel(id: 8, gridSize: 5, pieces: [.square, .square, .lShape, .lShape, .line3, .rect23], stars: 3)
        case 9: return LuggageSortLevel(id: 9, gridSize: 5, pieces: [.small, .small, .square, .lShape, .lShape, .line3, .rect23], stars: 3)
        case 10: return LuggageSortLevel(id: 10, gridSize: 6, pieces: [.square, .square, .lShape, .lShape, .line3, .line3, .rect23, .rect23], stars: 3)
        default: return Self.generatedLevel(id: n, stars: stars)
        }
    }

    private static let generatedPiecesByGrid: [Int: [[LuggagePieceKind]]] = [
        4: [
            [.small, .small, .square, .lShape],
            [.small, .square, .square, .lShape],
            [.small, .small, .square, .lShape, .lShape],
            [.square, .square, .lShape, .line3],
            [.small, .square, .lShape, .lShape, .line3],
            [.small, .square, .square, .lShape, .line3],
        ],
        5: [
            [.square, .square, .lShape, .lShape, .line3],
            [.small, .square, .lShape, .lShape, .line3, .line3],
            [.square, .square, .lShape, .line3, .rect23],
            [.small, .small, .square, .lShape, .line3, .rect23],
            [.square, .lShape, .lShape, .line3, .line3, .rect23],
            [.small, .square, .square, .lShape, .line3, .rect23],
        ],
        6: [
            [.square, .square, .lShape, .lShape, .line3, .line3, .rect23],
            [.small, .square, .lShape, .lShape, .line3, .rect23, .rect23],
            [.square, .square, .lShape, .line3, .line3, .rect23, .rect23],
            [.small, .small, .square, .lShape, .line3, .rect23, .rect23],
            [.square, .square, .lShape, .lShape, .line3, .line3, .rect23, .rect23],
            [.small, .square, .lShape, .lShape, .line3, .line3, .rect23, .rect23],
        ]
    ]

    private static func generatedLevel(id: Int, stars: Int) -> LuggageSortLevel? {
        let gridSize: Int
        switch id {
        case 11...18: gridSize = 4
        case 19...28: gridSize = 5
        default: gridSize = 6
        }
        let options = generatedPiecesByGrid[gridSize] ?? [[.small, .square]]
        let pieces = options[(id - 1) % options.count]
        return LuggageSortLevel(id: id, gridSize: gridSize, pieces: pieces, stars: stars)
    }

    static var allLevels: [LuggageSortLevel] {
        (1...totalLevels).compactMap { level($0) }
    }

    /// Total stars if every level is completed with max stars.
    static var maxPossibleStars: Int {
        allLevels.reduce(0) { $0 + $1.stars }
    }
}

// MARK: - Placed piece (position on grid)

struct PlacedPiece: Identifiable {
    let id: UUID
    let kind: LuggagePieceKind
    let rotationIndex: Int  // 0–3
    let row: Int
    let col: Int

    var shape: PieceShape {
        kind.shape.rotations()[rotationIndex]
    }
}
