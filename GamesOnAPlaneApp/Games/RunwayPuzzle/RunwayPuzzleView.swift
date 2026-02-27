//
//  RunwayPuzzleView.swift
//  GamesOnAPlaneApp
//
//  Slide planes so the target plane (🛩️) reaches the exit. Tap a plane, then tap a direction.
//

import SwiftUI

struct RunwayPuzzleView: View {
    @State private var currentLevel: RunwayPuzzleLevel?
    @State private var planes: [RunwayPlane] = []
    @State private var selectedPlaneId: Int?
    @State private var showWin: Bool = false
    @State private var starsEarned: Int = 0
    @AppStorage("runwayPuzzleStarsTotal") private var totalStars: Int = 0
    @AppStorage("starBalance") private var starBalance: Int = 0
    @AppStorage("runwayPuzzleLevelUnlocked") private var levelUnlocked: Int = 1

    var body: some View {
        Group {
            if let level = currentLevel {
                playView(level: level)
            } else {
                levelSelectView
            }
        }
        .navigationTitle("Runway Puzzle")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            if currentLevel != nil {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Levels") { exitLevel() }
                }
            }
        }
        .overlay {
            if showWin { winOverlay }
        }
    }

    // MARK: - Level select

    private var levelSelectView: some View {
        GeometryReader { geo in
            let layout = LevelGridLayout(availableWidth: geo.size.width, availableHeight: geo.size.height, levelCount: RunwayPuzzleLevel.allLevels.count)
            ScrollView {
                VStack(spacing: 12) {
                    MascotExplanationView(message: GameRegistry.mascotExplanation(for: .runwayPuzzle))
                        .padding(.horizontal, 8)
                    Text("\(totalStars) / \(RunwayPuzzleLevel.maxPossibleStars) ⭐")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)

                    LazyVGrid(columns: layout.columns, spacing: layout.spacing) {
                        ForEach(RunwayPuzzleLevel.allLevels) { level in
                            levelButton(level, cellSize: layout.cellSize)
                        }
                    }
                    .padding(.horizontal, layout.hPadding)
                    .padding(.bottom, 40)
                }
                .padding(.top, 16)
            }
        }
        .background(Color(.systemGroupedBackground))
    }

    private func levelButton(_ level: RunwayPuzzleLevel, cellSize: CGFloat) -> some View {
        let unlocked = level.id <= levelUnlocked
        return Button {
            startLevel(level)
        } label: {
            VStack(spacing: 4) {
                Text("\(level.id)")
                    .font(.system(size: 22, weight: .bold))
                Text("\(level.stars) ⭐")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .frame(width: cellSize, height: cellSize)
            .background(RoundedRectangle(cornerRadius: 12).fill(unlocked ? Color.primary.opacity(0.06) : Color.primary.opacity(0.03)))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(unlocked ? Color.primary.opacity(0.15) : Color.primary.opacity(0.08), lineWidth: 1))
            .foregroundColor(unlocked ? .primary : .secondary)
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
    }

    // MARK: - Play

    private func playView(level: RunwayPuzzleLevel) -> some View {
        VStack(spacing: 0) {
            MascotExplanationView(message: GameRegistry.levelInstruction(for: .runwayPuzzle), mascotSize: 48)
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 8)
            gridView(level: level)

            HStack(spacing: 24) {
                ForEach([("arrow.up", "Up"), ("arrow.down", "Down"), ("arrow.left", "Left"), ("arrow.right", "Right")], id: \.1) { pair in
                    Button {
                        moveSelected(direction: pair.1)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: pair.0)
                                .font(.system(size: 24, weight: .semibold))
                            Text(pair.1)
                                .font(.system(size: 10, weight: .medium))
                        }
                        .frame(width: 56, height: 56)
                        .background(Capsule().fill(Color.primary.opacity(0.1)))
                        .foregroundColor(.primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.bottom, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }

    private func gridView(level: RunwayPuzzleLevel) -> some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let cellW = w / CGFloat(level.cols)
            let cellH = h / CGFloat(level.rows)
            let cellSize = min(cellW, cellH)
            let gridW = cellSize * CGFloat(level.cols)
            let gridH = cellSize * CGFloat(level.rows)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.primary.opacity(0.06))
                    .frame(width: gridW, height: gridH)

                ForEach(0..<level.rows, id: \.self) { r in
                    ForEach(0..<level.cols, id: \.self) { c in
                        let isExit = r == level.exitRow && c == level.exitCol
                        RoundedRectangle(cornerRadius: 4)
                            .fill(isExit ? Color.green.opacity(0.3) : Color.clear)
                            .overlay(isExit ? RoundedRectangle(cornerRadius: 4).strokeBorder(Color.green, lineWidth: 2) : nil)
                            .frame(width: cellSize - 4, height: cellSize - 4)
                            .offset(x: 2 + CGFloat(c) * cellSize, y: 2 + CGFloat(r) * cellSize)
                    }
                }

                ForEach(planes) { plane in
                    planeView(plane: plane, cellSize: cellSize)
                        .onTapGesture { selectedPlaneId = plane.id }
                }
            }
            .frame(width: gridW, height: gridH)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(CGFloat(level.cols) / CGFloat(level.rows), contentMode: .fit)
        .padding(.horizontal, 20)
    }

    private func planeView(plane: RunwayPlane, cellSize: CGFloat) -> some View {
        let isSelected = selectedPlaneId == plane.id
        let emoji = plane.isTarget ? "🛩️" : "✈️"
        let width = plane.isHorizontal ? cellSize * 2 - 4 : cellSize - 4
        let height = plane.isHorizontal ? cellSize - 4 : cellSize * 2 - 4
        let offsetX = 2 + CGFloat(plane.col) * cellSize
        let offsetY = 2 + CGFloat(plane.row) * cellSize
        let rotation: Double = plane.isHorizontal ? 0 : -90
        return ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.primary.opacity(isSelected ? 0.12 : 0.06))
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(isSelected ? Color.accentColor : Color.clear, lineWidth: 3))
                .frame(width: width, height: height)
                .offset(x: offsetX, y: offsetY)
            Text(emoji)
                .font(.system(size: min(width, height) * 0.7))
                .rotationEffect(.degrees(rotation))
                .frame(width: width, height: height, alignment: .center)
                .offset(x: offsetX, y: offsetY)
        }
    }

    private func moveSelected(direction: String) {
        guard let level = currentLevel,
              let idx = planes.firstIndex(where: { $0.id == selectedPlaneId }) else { return }
        let plane = planes[idx]
        let occupied = Set(planes.filter { $0.id != plane.id }.flatMap { $0.cells().map { "\($0.0),\($0.1)" } })

        var deltaR = 0, deltaC = 0
        switch direction {
        case "Up":    if !plane.isHorizontal { deltaR = -1 }
        case "Down":  if !plane.isHorizontal { deltaR = 1 }
        case "Left":  if plane.isHorizontal { deltaC = -1 }
        case "Right": if plane.isHorizontal { deltaC = 1 }
        default: break
        }

        if deltaR == 0 && deltaC == 0 { return }

        var step = 0
        while true {
            let nextCells = plane.cells().map { (r: $0.0 + (step + 1) * deltaR, c: $0.1 + (step + 1) * deltaC) }
            let outOfBounds = nextCells.contains { r, c in r < 0 || r >= level.rows || c < 0 || c >= level.cols }
            let hit = nextCells.contains { occupied.contains("\($0.0),\($0.1)") }
            if outOfBounds || hit { break }
            step += 1
        }
        if step > 0 {
            planes[idx].row += step * deltaR
            planes[idx].col += step * deltaC
            checkWin(level: level)
        }
    }

    private func checkWin(level: RunwayPuzzleLevel) {
        guard let target = planes.first(where: { $0.isTarget }) else { return }
        let cells = target.cells()
        if cells.contains(where: { $0.0 == level.exitRow && $0.1 == level.exitCol }) {
            completeLevel()
        }
    }

    private func startLevel(_ level: RunwayPuzzleLevel) {
        currentLevel = level
        planes = level.planes.map { RunwayPlane(id: $0.id, row: $0.row, col: $0.col, isHorizontal: $0.isHorizontal, isTarget: $0.isTarget) }
        selectedPlaneId = nil
        showWin = false
    }

    private func completeLevel() {
        guard let level = currentLevel else { return }
        let toAdd = max(0, min(level.stars, RunwayPuzzleLevel.maxPossibleStars - totalStars))
        starsEarned = toAdd
        totalStars += toAdd
        starBalance += toAdd
        if level.id >= levelUnlocked && level.id < RunwayPuzzleLevel.totalLevels {
            levelUnlocked = level.id + 1
        }
        LuggageSortSound.playLevelComplete()
        showWin = true
    }

    private func exitLevel() {
        currentLevel = nil
        planes = []
        selectedPlaneId = nil
        showWin = false
    }

    private var winOverlay: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()
            ConfettiView(pieceCount: 80, duration: 4).ignoresSafeArea()
            VStack(spacing: 20) {
                MascotExplanationView(message: "Well done!", mascotSize: 56, compact: true)
                Text("Plane away!")
                    .font(.system(size: 24, weight: .bold))
                Text("You earned \(starsEarned) ⭐")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.secondary)
                HStack(spacing: 16) {
                    Button("Next level") {
                        showWin = false
                        if let level = currentLevel, level.id < RunwayPuzzleLevel.totalLevels,
                           let next = RunwayPuzzleLevel.level(level.id + 1), next.id <= levelUnlocked {
                            startLevel(next)
                        } else {
                            exitLevel()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    Button("Levels") {
                        showWin = false
                        exitLevel()
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding(32)
            .background(RoundedRectangle(cornerRadius: 20).fill(.regularMaterial))
            .shadow(radius: 20)
        }
    }
}

#Preview {
    RunwayPuzzleView()
}
