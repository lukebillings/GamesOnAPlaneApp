//
//  RunwayPuzzleModels.swift
//  GamesOnAPlaneApp
//
//  Rush Hour–style: slide planes so the target plane reaches the exit.
//

import Foundation
import SwiftUI

// Seeded RNG so the same level number always produces the same layout.
private struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: Int) {
        self.state = UInt64(truncatingIfNeeded: seed)
        if self.state == 0 { self.state = 1 }
    }
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

struct RunwayPlane: Identifiable, Equatable {
    let id: Int
    var row: Int
    var col: Int
    var isHorizontal: Bool
    var isTarget: Bool

    func cells() -> [(Int, Int)] {
        if isHorizontal {
            return [(row, col), (row, col + 1)]
        } else {
            return [(row, col), (row + 1, col)]
        }
    }
}

struct RunwayPuzzleLevel: Identifiable {
    let id: Int
    let rows: Int
    let cols: Int
    let exitRow: Int
    let exitCol: Int
    let planes: [RunwayPlane]
    let stars: Int

    static let totalLevels = 50

    static func level(_ n: Int) -> RunwayPuzzleLevel? {
        guard n >= 1, n <= totalLevels else { return nil }
        let stars: Int = n <= 17 ? 1 : (n <= 33 ? 2 : 3)
        if n <= 10 {
            return predefinedLevel(id: n, stars: stars)
        }
        return generatedLevel(id: n, stars: stars)
    }

    private static func predefinedLevel(id: Int, stars: Int) -> RunwayPuzzleLevel? {
        switch id {
        case 1:
            // Move V blocker down from (0,2) to block target's path without overlap
            return RunwayPuzzleLevel(id: 1, rows: 4, cols: 4, exitRow: 1, exitCol: 3, planes: [
                RunwayPlane(id: 0, row: 1, col: 0, isHorizontal: true, isTarget: true),
                RunwayPlane(id: 1, row: 0, col: 2, isHorizontal: false, isTarget: false),
            ], stars: 1)
        case 2:
            return RunwayPuzzleLevel(id: 2, rows: 4, cols: 4, exitRow: 1, exitCol: 3, planes: [
                RunwayPlane(id: 0, row: 1, col: 0, isHorizontal: true, isTarget: true),
                RunwayPlane(id: 1, row: 0, col: 1, isHorizontal: true, isTarget: false),
                RunwayPlane(id: 2, row: 1, col: 2, isHorizontal: false, isTarget: false),
            ], stars: 1)
        case 3:
            return RunwayPuzzleLevel(id: 3, rows: 4, cols: 5, exitRow: 2, exitCol: 4, planes: [
                RunwayPlane(id: 0, row: 2, col: 1, isHorizontal: true, isTarget: true),
                RunwayPlane(id: 1, row: 0, col: 0, isHorizontal: false, isTarget: false),
                RunwayPlane(id: 2, row: 1, col: 2, isHorizontal: true, isTarget: false),
                RunwayPlane(id: 3, row: 3, col: 0, isHorizontal: true, isTarget: false),
            ], stars: 1)
        case 4:
            return RunwayPuzzleLevel(id: 4, rows: 4, cols: 5, exitRow: 1, exitCol: 4, planes: [
                RunwayPlane(id: 0, row: 1, col: 0, isHorizontal: true, isTarget: true),
                RunwayPlane(id: 1, row: 0, col: 2, isHorizontal: false, isTarget: false),
                RunwayPlane(id: 2, row: 0, col: 3, isHorizontal: false, isTarget: false),
                RunwayPlane(id: 3, row: 2, col: 3, isHorizontal: true, isTarget: false),
            ], stars: 2)
        case 5:
            return RunwayPuzzleLevel(id: 5, rows: 5, cols: 5, exitRow: 2, exitCol: 4, planes: [
                RunwayPlane(id: 0, row: 2, col: 1, isHorizontal: true, isTarget: true),
                RunwayPlane(id: 1, row: 0, col: 0, isHorizontal: false, isTarget: false),
                RunwayPlane(id: 2, row: 1, col: 3, isHorizontal: false, isTarget: false),
                RunwayPlane(id: 3, row: 3, col: 2, isHorizontal: false, isTarget: false),
                RunwayPlane(id: 4, row: 4, col: 0, isHorizontal: true, isTarget: false),
            ], stars: 2)
        case 6...10:
            let count = min(7, 3 + id)
            var rng = SeededRandomNumberGenerator(seed: id)
            return RunwayPuzzleLevel(id: id, rows: 5, cols: 6, exitRow: 2, exitCol: 5, planes: makeSolvablePlanes(rows: 5, cols: 6, exitRow: 2, exitCol: 5, count: count, rng: &rng), stars: stars)
        default:
            return nil
        }
    }

    private static func makeRandomPlanes(rows: Int, cols: Int, exitRow: Int, exitCol: Int, count: Int, rng: inout SeededRandomNumberGenerator) -> [RunwayPlane] {
        var planes: [RunwayPlane] = []
        var occupied = Set<String>()
        planes.append(RunwayPlane(id: 0, row: exitRow, col: 0, isHorizontal: true, isTarget: true))
        for cell in [(exitRow, 0), (exitRow, 1)] { occupied.insert("\(cell.0),\(cell.1)") }
        var nextId = 1
        while planes.count < count, nextId < 25 {
            let horizontal = Bool.random(using: &rng)
            let r = Int.random(in: 0..<rows, using: &rng)
            let c = Int.random(in: 0..<(horizontal ? cols - 1 : cols), using: &rng)
            let cells: [(Int, Int)] = horizontal ? [(r, c), (r, c + 1)] : [(r, c), (r + 1, c)]
            let valid = horizontal ? (r < rows && c + 1 < cols) : (r + 1 < rows && c < cols)
            if valid && !cells.contains(where: { occupied.contains("\($0.0),\($0.1)") }) {
                for cell in cells { occupied.insert("\(cell.0),\(cell.1)") }
                planes.append(RunwayPlane(id: nextId, row: r, col: c, isHorizontal: horizontal, isTarget: false))
                nextId += 1
            }
        }
        return planes
    }

    // MARK: - Solvable level generation (scramble from solved state so every level is completable)

    private static func makeSolvablePlanes(rows: Int, cols: Int, exitRow: Int, exitCol: Int, count: Int, rng: inout SeededRandomNumberGenerator) -> [RunwayPlane] {
        // Start from solved: target with its tail at exitCol-1 (cells exitRow,exitCol-1 and exitRow,exitCol).
        var planes: [RunwayPlane] = [
            RunwayPlane(id: 0, row: exitRow, col: exitCol - 1, isHorizontal: true, isTarget: true)
        ]
        var occupied = Set(planes[0].cells().map { "\($0.0),\($0.1)" })
        var nextId = 1
        // Add obstacles in random positions until we have count planes.
        let maxAttempts = 200
        var attempts = 0
        while planes.count < count, attempts < maxAttempts {
            attempts += 1
            let horizontal = Bool.random(using: &rng)
            let r = Int.random(in: 0..<rows, using: &rng)
            let c = Int.random(in: 0..<(horizontal ? cols - 1 : cols), using: &rng)
            let cells: [(Int, Int)] = horizontal ? [(r, c), (r, c + 1)] : [(r, c), (r + 1, c)]
            let valid = horizontal ? (c + 1 < cols) : (r + 1 < rows)
            if valid && !cells.contains(where: { occupied.contains("\($0.0),\($0.1)") }) {
                for cell in cells { occupied.insert("\(cell.0),\(cell.1)") }
                planes.append(RunwayPlane(id: nextId, row: r, col: c, isHorizontal: horizontal, isTarget: false))
                nextId += 1
            }
        }
        // Scramble by applying random valid moves (state stays solvable since we only reverse from solved).
        let scrambleMoves = 12 + (count * 2)
        for _ in 0..<scrambleMoves {
            let moves = validMoves(planes: planes, rows: rows, cols: cols)
            if moves.isEmpty { break }
            let idx = Int.random(in: 0..<moves.count, using: &rng)
            let (planeIndex, direction) = moves[idx]
            if let next = applyMove(planes: planes, planeIndex: planeIndex, direction: direction, rows: rows, cols: cols) {
                // Only accept the move if it doesn't create overlaps
                let allCells = next.flatMap { $0.cells().map { "\($0.0),\($0.1)" } }
                if Set(allCells).count == allCells.count {
                    planes = next
                }
            }
        }
        return planes
    }

    private static func occupiedSet(planes: [RunwayPlane], excludingId: Int) -> Set<String> {
        Set(planes.filter { $0.id != excludingId }.flatMap { $0.cells().map { "\($0.0),\($0.1)" } })
    }

    private static func validMoves(planes: [RunwayPlane], rows: Int, cols: Int) -> [(Int, String)] {
        var list: [(Int, String)] = []
        for (idx, plane) in planes.enumerated() {
            let occupied = occupiedSet(planes: planes, excludingId: plane.id)
            for direction in ["Up", "Down", "Left", "Right"] {
                var deltaR = 0, deltaC = 0
                switch direction {
                case "Up":    if !plane.isHorizontal { deltaR = -1 }
                case "Down":  if !plane.isHorizontal { deltaR = 1 }
                case "Left":  if plane.isHorizontal { deltaC = -1 }
                case "Right": if plane.isHorizontal { deltaC = 1 }
                default: break
                }
                if deltaR == 0 && deltaC == 0 { continue }
                var step = 0
                while true {
                    let nextCells = plane.cells().map { (r: $0.0 + (step + 1) * deltaR, c: $0.1 + (step + 1) * deltaC) }
                    let outOfBounds = nextCells.contains { r, c in r < 0 || r >= rows || c < 0 || c >= cols }
                    let hit = nextCells.contains { occupied.contains("\($0.0),\($0.1)") }
                    if outOfBounds || hit { break }
                    step += 1
                }
                if step > 0 { list.append((idx, direction)) }
            }
        }
        return list
    }

    private static func applyMove(planes: [RunwayPlane], planeIndex: Int, direction: String, rows: Int, cols: Int) -> [RunwayPlane]? {
        guard planeIndex < planes.count else { return nil }
        let plane = planes[planeIndex]
        let occupied = occupiedSet(planes: planes, excludingId: plane.id)
        var deltaR = 0, deltaC = 0
        switch direction {
        case "Up":    if !plane.isHorizontal { deltaR = -1 }
        case "Down":  if !plane.isHorizontal { deltaR = 1 }
        case "Left":  if plane.isHorizontal { deltaC = -1 }
        case "Right": if plane.isHorizontal { deltaC = 1 }
        default: return nil
        }
        if deltaR == 0 && deltaC == 0 { return nil }
        var step = 0
        while true {
            let nextCells = plane.cells().map { (r: $0.0 + (step + 1) * deltaR, c: $0.1 + (step + 1) * deltaC) }
            let outOfBounds = nextCells.contains { r, c in r < 0 || r >= rows || c < 0 || c >= cols }
            let hit = nextCells.contains { occupied.contains("\($0.0),\($0.1)") }
            if outOfBounds || hit { break }
            step += 1
        }
        if step == 0 { return nil }
        var next = planes
        next[planeIndex] = RunwayPlane(id: plane.id, row: plane.row + step * deltaR, col: plane.col + step * deltaC, isHorizontal: plane.isHorizontal, isTarget: plane.isTarget)
        return next
    }

    private static func generatedLevel(id: Int, stars: Int) -> RunwayPuzzleLevel? {
        let rows = min(6, max(4, 4 + (id / 12)))
        let cols = min(8, max(5, 5 + (id / 10)))
        let exitRow = rows / 2
        let exitCol = cols - 1
        let planeCount = min(10, max(4, 4 + (id / 6)))
        var rng = SeededRandomNumberGenerator(seed: id)
        let planes = makeSolvablePlanes(rows: rows, cols: cols, exitRow: exitRow, exitCol: exitCol, count: planeCount, rng: &rng)
        return RunwayPuzzleLevel(id: id, rows: rows, cols: cols, exitRow: exitRow, exitCol: exitCol, planes: planes, stars: stars)
    }

    static var allLevels: [RunwayPuzzleLevel] {
        (1...totalLevels).compactMap { level($0) }
    }

    /// Total stars this game contributes to the app total (500 across all games).
    static let maxPossibleStars = 100
}
