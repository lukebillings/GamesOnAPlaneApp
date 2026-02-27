//
//  LuggageSortGridView.swift
//  GamesOnAPlaneApp
//
//  The plane hold grid and piece placement.
//

import SwiftUI

// MARK: - Grid + tray

struct LuggageSortGridView: View {
    let level: LuggageSortLevel
    let placed: [PlacedPiece]
    let unplaced: [(id: UUID, kind: LuggagePieceKind)]
    let selectedUnplacedId: UUID?
    let selectedRotationIndex: Int
    let onSelect: (UUID?) -> Void
    let onPlace: (UUID, LuggagePieceKind, Int, Int, Int) -> Bool
    let onRemove: (PlacedPiece) -> Void
    let onRotateSelected: () -> Void

    private let cellPadding: CGFloat = 4
    /// Grid uses more of the screen as levels progress (more cells = bigger play area).
    private var gridFractionOfHeight: CGFloat {
        level.gridSize >= 5 ? 0.6 : (level.gridSize >= 4 ? 0.55 : 0.5)
    }

    var body: some View {
        GeometryReader { geo in
            gridBody(containerWidth: geo.size.width, containerHeight: geo.size.height)
        }
        .padding()
    }

    private func gridBody(containerWidth: CGFloat, containerHeight: CGFloat) -> some View {
        let maxSideByHeight = (containerHeight * gridFractionOfHeight) - 40 - cellPadding * 2
        let maxSideByWidth = containerWidth - 48 - cellPadding * 2
        let side = min(maxSideByHeight, maxSideByWidth)
        let gridCellSize = (side - cellPadding * CGFloat(level.gridSize + 1)) / CGFloat(level.gridSize)

        return VStack(spacing: 20) {
            // Hold label + grid (top half of screen)
            VStack(spacing: 8) {
                Text("Plane hold")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.secondary)
                gridView(side: side, cellSize: gridCellSize)
            }

            // Pieces to place (same cell size as on the board)
            if !unplaced.isEmpty {
                VStack(spacing: 8) {
                    Text("Drag pieces onto the grid, or tap to select then tap a cell. Tap a piece to rotate.")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    pieceTray(cellSize: gridCellSize)
                }
            }
        }
    }

    private func gridView(side: CGFloat, cellSize: CGFloat) -> some View {
        return ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 12)
                .fill(.clear)
                .frame(width: side + cellPadding * 2, height: side + cellPadding * 2)

            ForEach(0..<level.gridSize, id: \.self) { r in
                ForEach(0..<level.gridSize, id: \.self) { c in
                    gridCell(r: r, c: c, cellSize: cellSize)
                }
            }

            ForEach(placed) { piece in
                placedPieceView(piece: piece, cellSize: cellSize)
            }
        }
        .frame(width: side + cellPadding * 2, height: side + cellPadding * 2)
        .dropDestination(for: DraggedLuggagePiece.self) { pieces, location in
            guard let dragged = pieces.first else { return false }
            return tryDrop(dragged, location: location, cellSize: cellSize)
        } isTargeted: { _ in }
    }

    private func tryDrop(_ dragged: DraggedLuggagePiece, location: CGPoint, cellSize: CGFloat) -> Bool {
        let shape = dragged.kind.shape.rotations()[dragged.rotationIndex]
        let col = Int((location.x - cellPadding) / (cellSize + cellPadding))
        let row = Int((location.y - cellPadding) / (cellSize + cellPadding))
        let r = min(max(0, row), level.gridSize - shape.height)
        let c = min(max(0, col), level.gridSize - shape.width)
        if canPlace(shape: shape, atRow: r, col: c) {
            return onPlace(dragged.id, dragged.kind, dragged.rotationIndex, r, c)
        }
        return false
    }

    private func gridCell(r: Int, c: Int, cellSize: CGFloat) -> some View {
        let x = cellPadding + CGFloat(c) * (cellSize + cellPadding)
        let y = cellPadding + CGFloat(r) * (cellSize + cellPadding)
        return RoundedRectangle(cornerRadius: 4)
            .fill(Color.primary.opacity(0.08))
            .frame(width: cellSize, height: cellSize)
            .position(x: x + cellSize/2, y: y + cellSize/2)
            .onTapGesture {
                tryPlaceAt(row: r, col: c, cellSize: cellSize)
            }
    }

    private func tryPlaceAt(row: Int, col: Int, cellSize: CGFloat) {
        guard let selectedId = selectedUnplacedId,
              let item = unplaced.first(where: { $0.id == selectedId }) else { return }
        let shape = item.kind.shape.rotations()[selectedRotationIndex]
        if canPlace(shape: shape, atRow: row, col: col) {
            _ = onPlace(item.id, item.kind, selectedRotationIndex, row, col)
        }
    }

    private func canPlace(shape: PieceShape, atRow row: Int, col: Int) -> Bool {
        let cells = shape.cells()
        for (dr, dc) in cells {
            let r = row + dr
            let c = col + dc
            if r < 0 || r >= level.gridSize || c < 0 || c >= level.gridSize { return false }
            if occupiedByPlaced(row: r, col: c) != nil { return false }
        }
        return true
    }

    private func occupiedByPlaced(row: Int, col: Int) -> PlacedPiece? {
        for piece in placed {
            let cells = piece.shape.cells()
            for (dr, dc) in cells {
                if piece.row + dr == row && piece.col + dc == col { return piece }
            }
        }
        return nil
    }

    private func placedPieceView(piece: PlacedPiece, cellSize: CGFloat) -> some View {
        let shape = piece.shape
        let cells = shape.cells()
        let emojiSize = min(cellSize - 4, cellSize * 0.85)
        return ZStack(alignment: .topLeading) {
            ForEach(Array(cells.enumerated()), id: \.offset) { _, cell in
                let r = cell.0, c = cell.1
                Text(piece.kind.emoji)
                    .font(.system(size: emojiSize))
                    .frame(width: cellSize - 2, height: cellSize - 2)
                    .offset(
                        x: cellPadding + CGFloat(piece.col + c) * (cellSize + cellPadding),
                        y: cellPadding + CGFloat(piece.row + r) * (cellSize + cellPadding)
                    )
            }
        }
        .onTapGesture { onRemove(piece) }
    }

    private func pieceTray(cellSize: CGFloat) -> some View {
        let maxPieceHeight = unplaced.map { kind in
            let shape = kind.kind.shape
            return max(shape.width, shape.height)
        }.max() ?? 1
        let trayHeight = CGFloat(maxPieceHeight) * (cellSize + cellPadding) + cellPadding + 24

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(unplaced, id: \.id) { item in
                    pieceTrayItem(id: item.id, kind: item.kind, cellSize: cellSize, isSelected: selectedUnplacedId == item.id)
                }
            }
            .padding(.horizontal, 8)
        }
        .frame(height: trayHeight)
    }

    private func pieceTrayItem(id: UUID, kind: LuggagePieceKind, cellSize: CGFloat, isSelected: Bool) -> some View {
        let rotIndex = isSelected ? selectedRotationIndex : 0
        let shape = kind.shape.rotations()[rotIndex]
        let cells = shape.cells()
        let w = shape.width
        let h = shape.height
        let pieceWidth = CGFloat(w) * (cellSize + cellPadding) - cellPadding
        let pieceHeight = CGFloat(h) * (cellSize + cellPadding) - cellPadding
        let emojiSize = min(cellSize - 4, cellSize * 0.85)

        return ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 8)
                .fill(isSelected ? Color.accentColor.opacity(0.2) : Color.primary.opacity(0.06))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(isSelected ? Color.accentColor : Color.primary.opacity(0.15), lineWidth: isSelected ? 2 : 1))
                .frame(width: pieceWidth + 16, height: pieceHeight + 16)

            ForEach(Array(cells.enumerated()), id: \.offset) { _, cell in
                Text(kind.emoji)
                    .font(.system(size: emojiSize))
                    .frame(width: cellSize - 2, height: cellSize - 2)
                    .offset(
                        x: CGFloat(cell.1) * (cellSize + cellPadding) + 8,
                        y: CGFloat(cell.0) * (cellSize + cellPadding) + 8
                    )
            }
        }
        .frame(width: pieceWidth + 16, height: pieceHeight + 16, alignment: .topLeading)
        .onTapGesture {
            if isSelected {
                onRotateSelected()
            } else {
                LuggageSortSound.pieceSelected()
                onSelect(id)
            }
        }
        .draggable(DraggedLuggagePiece(id: id, kind: kind, rotationIndex: isSelected ? selectedRotationIndex : 0))
    }

}
