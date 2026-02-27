//
//  LuggageSortView.swift
//  GamesOnAPlaneApp
//
//  Level select and gameplay for Luggage Sort.
//

import SwiftUI

struct LuggageSortView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var currentLevel: LuggageSortLevel?
    @State private var placed: [PlacedPiece] = []
    @State private var unplaced: [(id: UUID, kind: LuggagePieceKind)] = []
    @State private var selectedUnplacedId: UUID?
    @State private var selectedRotationIndex: Int = 0
    @State private var showWin: Bool = false
    @State private var starsEarned: Int = 0
    @AppStorage("luggageSortStarsTotal") private var totalStars: Int = 0
    @AppStorage("starBalance") private var starBalance: Int = 0
    @AppStorage("luggageSortLevelUnlocked") private var levelUnlocked: Int = 1

    var body: some View {
        Group {
            if let level = currentLevel {
                playView(level: level)
            } else {
                levelSelectView
            }
        }
        .navigationTitle("Luggage Sort")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            if currentLevel != nil {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Levels") {
                        exitLevel()
                    }
                }
            }
        }
        .overlay {
            if showWin {
                winOverlay
            }
        }
    }

    // MARK: - Level select

    private var levelSelectView: some View {
        GeometryReader { geo in
            let layout = LevelGridLayout(availableWidth: geo.size.width, availableHeight: geo.size.height, levelCount: LuggageSortLevel.allLevels.count)
            ScrollView {
                VStack(spacing: 12) {
                    MascotExplanationView(message: GameRegistry.mascotExplanation(for: .luggageSort))
                        .padding(.horizontal, 8)
                    Text("\(totalStars) / \(LuggageSortLevel.maxPossibleStars) ⭐")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)

                    LazyVGrid(columns: layout.columns, spacing: layout.spacing) {
                        ForEach(LuggageSortLevel.allLevels) { level in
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

    private func levelButton(_ level: LuggageSortLevel, cellSize: CGFloat) -> some View {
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
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(unlocked ? Color.primary.opacity(0.06) : Color.primary.opacity(0.03))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(unlocked ? Color.primary.opacity(0.15) : Color.primary.opacity(0.08), lineWidth: 1)
            )
            .foregroundColor(unlocked ? .primary : .secondary)
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
    }

    // MARK: - Play

    private func playView(level: LuggageSortLevel) -> some View {
        VStack(spacing: 0) {
            MascotExplanationView(message: GameRegistry.levelInstruction(for: .luggageSort), mascotSize: 48)
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 8)
            LuggageSortGridView(
            level: level,
            placed: placed,
            unplaced: unplaced,
            selectedUnplacedId: selectedUnplacedId,
            selectedRotationIndex: selectedRotationIndex,
            onSelect: { selectedUnplacedId = $0 },
            onPlace: { id, kind, rot, row, col in
                placePiece(id: id, kind: kind, rot: rot, row: row, col: col)
                return true
            },
            onRemove: removePiece,
            onRotateSelected: {
                selectedRotationIndex = (selectedRotationIndex + 1) % 4
            }
        )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color(.systemGroupedBackground))
    }

    private func placePiece(id: UUID, kind: LuggagePieceKind, rot: Int, row: Int, col: Int) {
        LuggageSortSound.playPiecePlaced()
        LuggageSortSound.pieceDropped()
        let piece = PlacedPiece(id: UUID(), kind: kind, rotationIndex: rot, row: row, col: col)
        placed.append(piece)
        unplaced.removeAll { $0.id == id }
        selectedUnplacedId = unplaced.first?.id
        selectedRotationIndex = 0
        if unplaced.isEmpty {
            completeLevel()
        }
    }

    private func removePiece(_ piece: PlacedPiece) {
        placed.removeAll { $0.id == piece.id }
        unplaced.append((id: UUID(), kind: piece.kind))
    }

    private func completeLevel() {
        guard let level = currentLevel else { return }
        LuggageSortSound.playLevelComplete()
        let toAdd = max(0, min(level.stars, LuggageSortLevel.maxPossibleStars - totalStars))
        starsEarned = toAdd
        totalStars += toAdd
        starBalance += toAdd
        if level.id >= levelUnlocked && level.id < LuggageSortLevel.totalLevels {
            levelUnlocked = level.id + 1
        }
        showWin = true
    }

    private func startLevel(_ level: LuggageSortLevel) {
        currentLevel = level
        placed = []
        unplaced = level.pieces.map { (id: UUID(), kind: $0) }
        selectedUnplacedId = unplaced.first?.id
        selectedRotationIndex = 0
        showWin = false
    }

    private func exitLevel() {
        currentLevel = nil
        placed = []
        unplaced = []
        selectedUnplacedId = nil
        showWin = false
    }

    // MARK: - Win overlay

    private var winOverlay: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            ConfettiView(pieceCount: 80, duration: 4)
                .ignoresSafeArea()
            VStack(spacing: 20) {
                MascotExplanationView(message: "Well done!", mascotSize: 56, compact: true)
                Text("Hold packed!")
                    .font(.system(size: 24, weight: .bold))
                Text("You earned \(starsEarned) ⭐")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.secondary)
                HStack(spacing: 8) {
                    ForEach(0..<starsEarned, id: \.self) { _ in
                        Text("⭐")
                            .font(.system(size: 36))
                    }
                }
                HStack(spacing: 16) {
                    Button("Next level") {
                        showWin = false
                        if let level = currentLevel, level.id < LuggageSortLevel.totalLevels,
                           let next = LuggageSortLevel.level(level.id + 1), next.id <= levelUnlocked {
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
                .padding(.top, 8)
            }
            .padding(32)
            .background(RoundedRectangle(cornerRadius: 20).fill(.regularMaterial))
            .shadow(radius: 20)
        }
    }
}

#Preview {
    LuggageSortView()
}
