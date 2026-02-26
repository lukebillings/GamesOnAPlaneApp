//
//  RunwayPuzzleModels.swift
//  GamesOnAPlaneApp
//
//  Rush Hour–style: slide planes so the target plane reaches the exit.
//

import Foundation
import SwiftUI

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
        let stars: Int = n <= 16 ? 1 : (n <= 33 ? 2 : 3)
        if n <= 10 {
            return predefinedLevel(id: n, stars: stars)
        }
        return generatedLevel(id: n, stars: stars)
    }

    private static func predefinedLevel(id: Int, stars: Int) -> RunwayPuzzleLevel? {
        switch id {
        case 1:
            return RunwayPuzzleLevel(id: 1, rows: 4, cols: 4, exitRow: 1, exitCol: 3, planes: [
                RunwayPlane(id: 0, row: 1, col: 0, isHorizontal: true, isTarget: true),
                RunwayPlane(id: 1, row: 0, col: 0, isHorizontal: false, isTarget: false),
                RunwayPlane(id: 2, row: 2, col: 0, isHorizontal: false, isTarget: false),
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
                RunwayPlane(id: 1, row: 0, col: 0, isHorizontal: false, isTarget: false),
                RunwayPlane(id: 2, row: 0, col: 3, isHorizontal: false, isTarget: false),
                RunwayPlane(id: 3, row: 2, col: 2, isHorizontal: true, isTarget: false),
            ], stars: 2)
        case 5:
            return RunwayPuzzleLevel(id: 5, rows: 5, cols: 5, exitRow: 2, exitCol: 4, planes: [
                RunwayPlane(id: 0, row: 2, col: 1, isHorizontal: true, isTarget: true),
                RunwayPlane(id: 1, row: 0, col: 0, isHorizontal: false, isTarget: false),
                RunwayPlane(id: 2, row: 1, col: 0, isHorizontal: true, isTarget: false),
                RunwayPlane(id: 3, row: 3, col: 2, isHorizontal: false, isTarget: false),
                RunwayPlane(id: 4, row: 4, col: 0, isHorizontal: true, isTarget: false),
            ], stars: 2)
        case 6...10:
            let count = min(7, 3 + id)
            return RunwayPuzzleLevel(id: id, rows: 5, cols: 6, exitRow: 2, exitCol: 5, planes: makeRandomPlanes(rows: 5, cols: 6, exitRow: 2, exitCol: 5, count: count), stars: stars)
        default:
            return nil
        }
    }

    private static func makeRandomPlanes(rows: Int, cols: Int, exitRow: Int, exitCol: Int, count: Int) -> [RunwayPlane] {
        var planes: [RunwayPlane] = []
        var occupied = Set<String>()
        planes.append(RunwayPlane(id: 0, row: exitRow, col: 0, isHorizontal: true, isTarget: true))
        for cell in [(exitRow, 0), (exitRow, 1)] { occupied.insert("\(cell.0),\(cell.1)") }
        var nextId = 1
        while planes.count < count, nextId < 25 {
            let horizontal = Bool.random()
            let r = Int.random(in: 0..<rows)
            let c = Int.random(in: 0..<(horizontal ? cols - 1 : cols))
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

    private static func generatedLevel(id: Int, stars: Int) -> RunwayPuzzleLevel? {
        let rows = min(6, max(4, 4 + (id / 12)))
        let cols = min(8, max(5, 5 + (id / 10)))
        let exitRow = rows / 2
        let exitCol = cols - 1
        let planeCount = min(10, max(4, 4 + (id / 6)))
        let planes = makeRandomPlanes(rows: rows, cols: cols, exitRow: exitRow, exitCol: exitCol, count: planeCount)
        return RunwayPuzzleLevel(id: id, rows: rows, cols: cols, exitRow: exitRow, exitCol: exitCol, planes: planes, stars: stars)
    }

    static var allLevels: [RunwayPuzzleLevel] {
        (1...totalLevels).compactMap { level($0) }
    }

    static var maxPossibleStars: Int {
        allLevels.reduce(0) { $0 + $1.stars }
    }
}
