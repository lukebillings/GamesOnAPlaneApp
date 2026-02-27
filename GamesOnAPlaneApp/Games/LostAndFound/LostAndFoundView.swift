//
//  LostAndFoundView.swift
//  GamesOnAPlaneApp
//
//  Level select and gameplay for Lost and Found. Find the matching pairs!
//

import SwiftUI

struct LostAndFoundView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var currentLevel: LostAndFoundLevel?
    @State private var cards: [LostAndFoundCard] = []
    @State private var previewPhase: Bool = true
    @State private var firstSelectedId: UUID?
    @State private var secondSelectedId: UUID?
    @State private var canTap: Bool = false
    @State private var showWin: Bool = false
    @State private var starsEarned: Int = 0
    @State private var countdown: Int = 3
    @AppStorage("lostAndFoundStarsTotal") private var totalStars: Int = 0
    @AppStorage("starBalance") private var starBalance: Int = 0
    @AppStorage("lostAndFoundLevelUnlocked") private var levelUnlocked: Int = 1

    var body: some View {
        Group {
            if let level = currentLevel {
                playView(level: level)
            } else {
                levelSelectView
            }
        }
        .navigationTitle("Lost and Found")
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
            if showWin { winOverlay }
        }
    }

    // MARK: - Level select

    private var levelSelectView: some View {
        GeometryReader { geo in
            let layout = LevelGridLayout(availableWidth: geo.size.width, availableHeight: geo.size.height, levelCount: LostAndFoundLevel.allLevels.count)
            ScrollView {
                VStack(spacing: 12) {
                    MascotExplanationView(message: GameRegistry.mascotExplanation(for: .lostAndFound))
                        .padding(.horizontal, 8)
                    Text("\(totalStars) / \(LostAndFoundLevel.maxPossibleStars) ⭐")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)

                    LazyVGrid(columns: layout.columns, spacing: layout.spacing) {
                        ForEach(LostAndFoundLevel.allLevels) { level in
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

    private func levelButton(_ level: LostAndFoundLevel, cellSize: CGFloat) -> some View {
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

    private func playView(level: LostAndFoundLevel) -> some View {
        VStack(spacing: 0) {
            MascotExplanationView(message: GameRegistry.levelInstruction(for: .lostAndFound), mascotSize: 48)
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 4)
            header(level: level)
            if previewPhase {
                Text("Remember where each item is! \(countdown)s")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.orange)
                    .padding(8)
            }
            gridView(level: level)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func header(level: LostAndFoundLevel) -> some View {
        HStack {
            Text("Level \(level.id)")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.secondary)
            Spacer()
            HStack(spacing: 4) {
                Text("⭐")
                Text("\(totalStars)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.secondary)
            }
            .padding(.trailing, 8)
            if previewPhase {
                Text("Memorize! \(countdown)s")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.orange)
            } else {
                Text("Find the pairs!")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 4)
    }

    private func gridView(level: LostAndFoundLevel) -> some View {
        GeometryReader { geo in
            let config = level
            let spacing: CGFloat = 12
            let totalSpacingW = spacing * CGFloat(config.columns - 1)
            let totalSpacingH = spacing * CGFloat(config.rows - 1)
            let availableW = geo.size.width - totalSpacingW
            let availableH = geo.size.height - totalSpacingH
            let cellW = availableW / CGFloat(config.columns)
            let cellH = availableH / CGFloat(config.rows)
            let side = min(cellW, cellH)

            LazyVGrid(columns: Array(repeating: GridItem(.fixed(side), spacing: spacing), count: config.columns), spacing: spacing) {
                ForEach(cards) { card in
                    cardView(card: card, size: side)
                }
            }
            .frame(width: CGFloat(config.columns) * side + totalSpacingW, height: CGFloat(config.rows) * side + totalSpacingH)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func cardView(card: LostAndFoundCard, size: CGFloat) -> some View {
        let showFace = previewPhase || card.isRevealed || card.isMatched
        let isSelected = card.id == firstSelectedId || card.id == secondSelectedId

        return Button {
            guard canTap, !card.isMatched, !card.isRevealed else { return }
            selectCard(card)
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray5))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(isSelected ? Color.blue : Color.clear, lineWidth: 3)
                    )
                if showFace {
                    Text(card.symbol)
                        .font(.system(size: size * 0.55))
                } else {
                    Text("?")
                        .font(.system(size: size * 0.5, weight: .bold))
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: size, height: size)
        }
        .buttonStyle(.plain)
        .disabled(!canTap || card.isMatched)
        .opacity(card.isMatched ? 0.6 : 1)
    }

    private func startLevel(_ level: LostAndFoundLevel) {
        currentLevel = level
        let symbols = Array(lostAndFoundSymbols.prefix(level.pairCount))
        var pairSymbols: [String] = []
        for s in symbols {
            pairSymbols.append(s)
            pairSymbols.append(s)
        }
        pairSymbols.shuffle()
        cards = pairSymbols.map { sym in
            LostAndFoundCard(id: UUID(), symbol: sym, isRevealed: false, isMatched: false)
        }
        previewPhase = true
        canTap = false
        firstSelectedId = nil
        secondSelectedId = nil
        countdown = 3
        showWin = false
        startPreviewCountdown()
    }

    private func startPreviewCountdown() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { countdown = 2 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { countdown = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { endPreview() }
    }

    private func endPreview() {
        previewPhase = false
        canTap = true
        countdown = 0
    }

    private func selectCard(_ card: LostAndFoundCard) {
        if firstSelectedId == nil {
            firstSelectedId = card.id
            revealCard(card.id)
            return
        }
        if secondSelectedId == nil, card.id != firstSelectedId {
            secondSelectedId = card.id
            revealCard(card.id)
            checkMatch()
        }
    }

    private func revealCard(_ id: UUID) {
        if let i = cards.firstIndex(where: { $0.id == id }) {
            cards[i].isRevealed = true
        }
    }

    private func checkMatch() {
        guard let a = firstSelectedId, let b = secondSelectedId else { return }
        canTap = false
        let cardA = cards.first { $0.id == a }!
        let cardB = cards.first { $0.id == b }!
        let match = cardA.symbol == cardB.symbol

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            if match {
                if let i = cards.firstIndex(where: { $0.id == a }) { cards[i].isMatched = true }
                if let j = cards.firstIndex(where: { $0.id == b }) { cards[j].isMatched = true }
                if cards.allSatisfy({ $0.isMatched }) {
                    completeLevel()
                }
            } else {
                if let i = cards.firstIndex(where: { $0.id == a }) { cards[i].isRevealed = false }
                if let j = cards.firstIndex(where: { $0.id == b }) { cards[j].isRevealed = false }
            }
            firstSelectedId = nil
            secondSelectedId = nil
            canTap = true
        }
    }

    private func completeLevel() {
        guard let level = currentLevel else { return }
        let toAdd = max(0, min(level.stars, LostAndFoundLevel.maxPossibleStars - totalStars))
        starsEarned = toAdd
        totalStars += toAdd
        starBalance += toAdd
        if level.id >= levelUnlocked && level.id < LostAndFoundLevel.totalLevels {
            levelUnlocked = level.id + 1
        }
        LuggageSortSound.playLevelComplete()
        showWin = true
    }

    private var winOverlay: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()
            ConfettiView(pieceCount: 80, duration: 4).ignoresSafeArea()
            VStack(spacing: 20) {
                MascotExplanationView(message: "Well done!", mascotSize: 56, compact: true)
                Text("Found them all!")
                    .font(.system(size: 24, weight: .bold))
                Text("You earned \(starsEarned) ⭐ (\(totalStars) / \(LostAndFoundLevel.maxPossibleStars) stars total)")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                HStack(spacing: 16) {
                    Button("Next level") {
                        showWin = false
                        if let level = currentLevel, level.id < LostAndFoundLevel.totalLevels,
                           let next = LostAndFoundLevel.level(level.id + 1), next.id <= levelUnlocked {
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

    private func exitLevel() {
        currentLevel = nil
        cards = []
        showWin = false
    }
}

#Preview {
    LostAndFoundView()
}
