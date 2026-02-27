//
//  LevelGridLayout.swift
//  GamesOnAPlaneApp
//
//  Computes grid columns and cell size so the level picker fills the screen with larger squares on iPad.
//

import SwiftUI

struct LevelGridLayout {
    let columns: [GridItem]
    let cellSize: CGFloat
    let spacing: CGFloat
    let hPadding: CGFloat

    /// - Parameters:
    ///   - availableWidth: Width of the level select area (e.g. from GeometryReader).
    ///   - availableHeight: Height of the level select area.
    ///   - levelCount: Number of levels (e.g. 50).
    init(availableWidth: CGFloat, availableHeight: CGFloat, levelCount: Int) {
        let spacing: CGFloat = 12
        let hPadding: CGFloat = 20
        let headerHeight: CGFloat = 90
        let bottomPadding: CGFloat = 56

        let columnsCount = availableWidth > 500 ? 10 : 5
        let rowsCount = (levelCount + columnsCount - 1) / columnsCount

        let widthForGrid = availableWidth - hPadding * 2
        let heightForGrid = availableHeight - headerHeight - bottomPadding

        let cellWidth = widthForGrid > 0 ? (widthForGrid - CGFloat(columnsCount - 1) * spacing) / CGFloat(columnsCount) : 72
        let cellHeight = heightForGrid > 0 ? (heightForGrid - CGFloat(rowsCount - 1) * spacing) / CGFloat(rowsCount) : 72

        let cellSize = max(min(cellWidth, cellHeight), 64)

        self.columns = Array(repeating: GridItem(.fixed(cellSize), spacing: spacing), count: columnsCount)
        self.cellSize = cellSize
        self.spacing = spacing
        self.hPadding = hPadding
    }
}
