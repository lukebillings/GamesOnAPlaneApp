//
//  LostAndFoundView.swift
//  GamesOnAPlaneApp
//
//  Find the items! Memory match with French-themed pairs.
//  Grid shows for 3 seconds, then tap to find matching pairs. Gets harder each level.
//

import SwiftUI

// MARK: - French theme symbols (pairs)
// No alcohol or pork-based items (e.g. wine, beer, bacon, sausage).

private let frenchThemeSymbols: [String] = ["🥐", "🧀", "🥖", "🗼", "🍎", "🎭", "🇫🇷", "☕"]

// MARK: - Card model

struct LostAndFoundCard: Identifiable {
    let id: UUID
    let symbol: String
    var isRevealed: Bool
    var isMatched: Bool
}

// MARK: - Level config (grid gets bigger = harder)

struct LostAndFoundLevel {
    let rows: Int
    let columns: Int
    var pairCount: Int { (rows * columns) / 2 }
}

// MARK: - Lost And Found View

struct LostAndFoundView: View {
    var onMessage: ((String) -> Void)?

    @State private var level: Int = 1
    @State private var cards: [LostAndFoundCard] = []
    @State private var previewPhase: Bool = true
    @State private var previewDone: Bool = false
    @State private var firstSelectedId: UUID?
    @State private var secondSelectedId: UUID?
    @State private var canTap: Bool = false
    @State private var showWin: Bool = false
    @State private var starsEarnedThisRound: Int = 0
    @State private var countdown: Int = 3
    @AppStorage("lostAndFoundStarsTotal") private var totalStars: Int = 0
    @AppStorage("starBalance") private var starBalance: Int = 0

    /// Harder levels award more stars (level 1 = 1, level 2 = 2, level 3 = 3).
    private func starsForLevel(_ level: Int) -> Int {
        min(max(level, 1), 3)
    }

    private var currentLevelConfig: LostAndFoundLevel {
        switch level {
        case 1: return LostAndFoundLevel(rows: 2, columns: 3)
        case 2: return LostAndFoundLevel(rows: 2, columns: 4)
        case 3: return LostAndFoundLevel(rows: 3, columns: 4)
        default: return LostAndFoundLevel(rows: 3, columns: 4)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 4)
            if previewPhase {
                previewOverlay
                    .padding(.bottom, 4)
            }
            gridView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.bottom, 16)
        .onAppear { startLevel() }
        .alert("Found them all!", isPresented: $showWin) {
            Button("Next level") { advanceLevel() }
            Button("Play again", role: .cancel) { startLevel() }
        } message: {
            Text("You earned \(starsEarnedThisRound) ⭐ (Total: \(totalStars) ⭐). Ready for a harder grid?")
        }
    }

    private var header: some View {
        HStack {
            Text("Level \(level)")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.secondary)
            Spacer()
            HStack(spacing: 4) {
                Text("⭐")
                    .font(.system(size: 18))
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
        .padding(.horizontal, 4)
    }

    private var previewOverlay: some View {
        Text("Remember where each item is!")
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(.secondary)
            .padding(8)
    }

    private var gridView: some View {
        let config = currentLevelConfig
        return GeometryReader { geo in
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

    private func startLevel() {
        let config = currentLevelConfig
        let symbols = Array(frenchThemeSymbols.prefix(config.pairCount))
        var pairSymbols: [String] = []
        for s in symbols {
            pairSymbols.append(s)
            pairSymbols.append(s)
        }
        pairSymbols.shuffle()

        cards = pairSymbols.enumerated().map { _, sym in
            LostAndFoundCard(id: UUID(), symbol: sym, isRevealed: false, isMatched: false)
        }
        previewPhase = true
        previewDone = false
        canTap = false
        firstSelectedId = nil
        secondSelectedId = nil
        countdown = 3

        startPreviewCountdown()
    }

    private func startPreviewCountdown() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            countdown = 2
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            countdown = 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            endPreview()
        }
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
            return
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
                    starsEarnedThisRound = starsForLevel(level)
                    totalStars += starsEarnedThisRound
                    starBalance += starsEarnedThisRound
                    showWin = true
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

    private func advanceLevel() {
        level = min(level + 1, 3)
        startLevel()
    }
}

#Preview {
    LostAndFoundView()
}
