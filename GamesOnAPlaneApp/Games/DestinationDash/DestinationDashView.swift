//
//  DestinationDashView.swift
//  GamesOnAPlaneApp
//
//  Level select and gameplay: collect all required sushi; miss one = fail.
//

import SwiftUI

// MARK: - Falling item model

struct FallingSushiItem: Identifiable {
    let id = UUID()
    let emoji: String
    var x: CGFloat
    var y: CGFloat
    var speed: CGFloat
}

// MARK: - Pop effect (sushi goes pop when you tap it)

struct CatchBurstView: View {
    let emoji: String
    let position: CGPoint
    @Binding var popScale: CGFloat
    @Binding var popOpacity: Double

    var body: some View {
        Text(emoji)
            .font(.system(size: 56))
            .scaleEffect(popScale)
            .opacity(popOpacity)
            .position(position)
    }
}

// MARK: - Destination Dash View

struct DestinationDashView: View {
    var onMessage: ((String) -> Void)?

    private static let emoji = "🍣"
    private static let itemSize: CGFloat = 52
    private static let updateInterval: TimeInterval = 1.0 / 60.0

    @State private var currentLevel: DestinationDashLevel?
    @State private var items: [FallingSushiItem] = []
    @State private var collected: Int = 0
    @AppStorage("starBalance") private var starBalance: Int = 0
    @AppStorage("destinationDashStarsTotal") private var totalStars: Int = 0
    @State private var missedOne: Bool = false
    @State private var showWin: Bool = false
    @State private var starsEarned: Int = 0
    @State private var gameStartTime: Date = .distantPast
    @State private var lastSpawnTime: Date = .distantPast
    @State private var lastUpdateTime: Date = .distantPast
    @State private var burstEmoji: String = ""
    @State private var burstPosition: CGPoint = .zero
    @State private var popScale: CGFloat = 1
    @State private var popOpacity: Double = 1
    @State private var showBurst: Bool = false
    @State private var burstId: Int = 0
    @State private var screenSize: CGSize = .zero
    @AppStorage("destinationDashLevelUnlocked") private var levelUnlocked: Int = 1

    var body: some View {
        Group {
            if let level = currentLevel {
                playView(level: level)
            } else {
                levelSelectView
            }
        }
        .navigationTitle("Destination Dash")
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
            if missedOne { gameOverOverlay }
        }
    }

    // MARK: - Level select

    private var levelSelectView: some View {
        GeometryReader { geo in
            let layout = LevelGridLayout(availableWidth: geo.size.width, availableHeight: geo.size.height, levelCount: DestinationDashLevel.allLevels.count)
            ScrollView {
                VStack(spacing: 12) {
                    MascotExplanationView(message: GameRegistry.mascotExplanation(for: .destinationDash))
                        .padding(.horizontal, 8)
                    Text("\(totalStars) / \(DestinationDashLevel.maxPossibleStars) ⭐")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)

                    LazyVGrid(columns: layout.columns, spacing: layout.spacing) {
                        ForEach(DestinationDashLevel.allLevels) { level in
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

    private func levelButton(_ level: DestinationDashLevel, cellSize: CGFloat) -> some View {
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

    private func playView(level: DestinationDashLevel) -> some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                VStack(spacing: 0) {
                    instructionHeader(level: level)
                    gameArea(size: size, level: level)
                }
                .onAppear {
                    screenSize = size
                }
                .onChange(of: size) { _, newSize in screenSize = newSize }

                if showBurst {
                    CatchBurstView(emoji: burstEmoji, position: burstPosition, popScale: $popScale, popOpacity: $popOpacity)
                        .id(burstId)
                        .allowsHitTesting(false)
                        .onAppear {
                            popScale = 1
                            popOpacity = 1
                            if UserDefaults.standard.object(forKey: "hapticFeedbackEnabled") as? Bool ?? true {
                                let generator = UIImpactFeedbackGenerator(style: .light)
                                generator.impactOccurred()
                            }
                            withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) { popScale = 1.6 }
                            withAnimation(.easeOut(duration: 0.15)) { popOpacity = 0 }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { showBurst = false }
                        }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onReceive(Timer.publish(every: Self.updateInterval, on: .main, in: .common).autoconnect()) { _ in
            guard let level = currentLevel, !missedOne, !showWin else { return }
            updateGame(level: level, screenHeight: screenSize.height)
        }
    }

    private func instructionHeader(level: DestinationDashLevel) -> some View {
        VStack(spacing: 8) {
            MascotExplanationView(message: GameRegistry.levelInstruction(for: .destinationDash), mascotSize: 48)
            HStack(spacing: 4) {
                Text("\(collected)/\(level.sushiToCollect)")
                    .font(.system(size: 20, weight: .bold))
                Text("🍣")
                    .font(.system(size: 22))
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private func gameArea(size: CGSize, level: DestinationDashLevel) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(items) { item in
                fallingItemView(item: item, in: size)
            }
        }
        .frame(width: size.width, height: size.height - 80)
        .clipped()
    }

    private func fallingItemView(item: FallingSushiItem, in size: CGSize) -> some View {
        Button {
            catchItem(item, in: size)
        } label: {
            Text(item.emoji)
                .font(.system(size: 44))
        }
        .buttonStyle(.plain)
        .frame(width: Self.itemSize * 2, height: Self.itemSize * 2)
        .contentShape(Circle())
        .position(x: item.x, y: item.y)
    }

    private func catchItem(_ item: FallingSushiItem, in size: CGSize) {
        guard let level = currentLevel, !missedOne, !showWin else { return }
        burstEmoji = item.emoji
        burstPosition = CGPoint(x: item.x, y: item.y + 72)
        burstId += 1
        showBurst = true
        collected += 1
        items.removeAll { $0.id == item.id }
        if collected >= level.sushiToCollect {
            completeLevel()
        }
    }

    private func startLevel(_ level: DestinationDashLevel) {
        currentLevel = level
        items = []
        collected = 0
        missedOne = false
        showWin = false
        gameStartTime = Date()
        lastSpawnTime = Date()
        lastUpdateTime = Date()
        if screenSize.width > 0 {
            let margin: CGFloat = 50
            let x = margin + CGFloat.random(in: 0...(max(0, screenSize.width - margin * 2)))
            items.append(FallingSushiItem(emoji: Self.emoji, x: x, y: -Self.itemSize, speed: level.baseSpeed))
        }
    }

    private func updateGame(level: DestinationDashLevel, screenHeight: CGFloat) {
        let now = Date()
        let delta = now.timeIntervalSince(lastUpdateTime)
        lastUpdateTime = now

        if screenSize.width > 0, now.timeIntervalSince(lastSpawnTime) >= level.spawnInterval {
            lastSpawnTime = now
            let margin: CGFloat = 50
            let x = margin + CGFloat.random(in: 0...(max(0, screenSize.width - margin * 2)))
            items.append(FallingSushiItem(emoji: Self.emoji, x: x, y: -Self.itemSize, speed: level.baseSpeed))
        }

        let gameAreaBottom = screenHeight - 100
        let bottom = gameAreaBottom + Self.itemSize
        items = items.compactMap { item in
            var next = item
            next.y += next.speed * CGFloat(delta)
            if next.y > bottom {
                missedOne = true
                return nil
            }
            return next
        }
    }

    private func completeLevel() {
        guard let level = currentLevel else { return }
        let toAdd = max(0, min(level.stars, DestinationDashLevel.maxPossibleStars - totalStars))
        starsEarned = toAdd
        totalStars += toAdd
        starBalance += toAdd
        if level.id >= levelUnlocked && level.id < DestinationDashLevel.totalLevels {
            levelUnlocked = level.id + 1
        }
        LuggageSortSound.playLevelComplete()
        showWin = true
        onMessage?("You collected all \(level.sushiToCollect) sushi! Great job!")
    }

    private func exitLevel() {
        currentLevel = nil
        items = []
        collected = 0
        missedOne = false
        showWin = false
    }

    private var winOverlay: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()
            ConfettiView(pieceCount: 80, duration: 4).ignoresSafeArea()
            VStack(spacing: 20) {
                MascotExplanationView(message: "Well done!", mascotSize: 56, compact: true)
                Text("Level complete!")
                    .font(.system(size: 24, weight: .bold))
                Text("You earned \(starsEarned) ⭐")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.secondary)
                HStack(spacing: 16) {
                    Button("Next level") {
                        showWin = false
                        if let level = currentLevel, level.id < DestinationDashLevel.totalLevels,
                           let next = DestinationDashLevel.level(level.id + 1), next.id <= levelUnlocked {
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

    private var gameOverOverlay: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()
            VStack(spacing: 20) {
                Text("Oops!")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                Text("A sushi got away. Don't miss any!")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Button("Try again") {
                    if let level = currentLevel {
                        startLevel(level)
                    }
                }
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Capsule().fill(Color.blue))
                Button("Levels") {
                    exitLevel()
                }
                .foregroundColor(.white)
            }
            .padding(32)
            .background(RoundedRectangle(cornerRadius: 20).fill(Color(.systemBackground).opacity(0.95)))
            .shadow(radius: 20)
        }
    }
}

#Preview {
    DestinationDashView()
}
