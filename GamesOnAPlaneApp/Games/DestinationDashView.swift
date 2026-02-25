//
//  DestinationDashView.swift
//  GamesOnAPlaneApp
//
//  Save the sushi! Tap falling sushi before they fall off the screen.
//  Game over after 3 missed. 1 star per sushi saved. Pop effect + haptic on catch.
//

import SwiftUI

// MARK: - Falling item model

struct FallingItem: Identifiable {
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

    // No alcohol or pork-based items.
    private static let emojis = ["🍣"]
    private static let baseSpeed: CGFloat = 45
    private static let speedRampPerSecond: CGFloat = 25
    private static let spawnInterval: TimeInterval = 1.4
    private static let maxMissed = 3
    private static let itemSize: CGFloat = 52
    private static let updateInterval: TimeInterval = 1.0 / 60.0

    @State private var items: [FallingItem] = []
    @State private var stars: Int = 0
    @AppStorage("starBalance") private var starBalance: Int = 0
    @State private var missedCount: Int = 0
    @State private var isGameOver: Bool = false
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

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                VStack(spacing: 0) {
                    instructionText
                    gameArea(size: size)
                }
                .onAppear {
                    screenSize = size
                    startGame()
                }
                .onChange(of: size) { _, newSize in screenSize = newSize }

                // Pop effect overlay (sushi goes pop!)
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
                            withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
                                popScale = 1.6
                            }
                            withAnimation(.easeOut(duration: 0.15)) {
                                popOpacity = 0
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                showBurst = false
                            }
                        }
                }

                // Game over overlay
                if isGameOver {
                    gameOverOverlay
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onReceive(Timer.publish(every: Self.updateInterval, on: .main, in: .common).autoconnect()) { _ in
            guard !isGameOver else { return }
            updateGame(screenHeight: screenSize.height)
        }
    }

    private var instructionText: some View {
        VStack(spacing: 8) {
            Text("We need your help! Our sushi has fell out the window, can you help save it?")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
            HStack(spacing: 4) {
                Text("⭐")
                    .font(.system(size: 22))
                Text("\(stars)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }

    private func gameArea(size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(items) { item in
                fallingItemView(item: item, in: size)
            }
        }
        .frame(width: size.width, height: size.height - 80)
        .clipped()
    }

    private func fallingItemView(item: FallingItem, in size: CGSize) -> some View {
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

    private func catchItem(_ item: FallingItem, in size: CGSize) {
        guard !isGameOver else { return }
        burstEmoji = item.emoji
        burstPosition = CGPoint(x: item.x, y: item.y + 72)
        burstId += 1
        showBurst = true
        stars += 1
        items.removeAll { $0.id == item.id }
    }

    private func startGame() {
        isGameOver = false
        stars = 0
        missedCount = 0
        items = []
        gameStartTime = Date()
        lastSpawnTime = Date()
        lastUpdateTime = Date()
    }

    private func updateGame(screenHeight: CGFloat) {
        let now = Date()
        let elapsed = now.timeIntervalSince(gameStartTime)
        let delta = now.timeIntervalSince(lastUpdateTime)
        lastUpdateTime = now

        // Current fall speed (increases over time) - all items use this so world gets faster
        let currentSpeed = Self.baseSpeed + CGFloat(elapsed) * Self.speedRampPerSecond

        // Spawn new item
        if now.timeIntervalSince(lastSpawnTime) >= Self.spawnInterval, screenSize.width > 0 {
            lastSpawnTime = now
            let margin: CGFloat = 50
            let x = margin + CGFloat.random(in: 0...(max(0, screenSize.width - margin * 2)))
            let emoji = Self.emojis.randomElement() ?? "🍣"
            items.append(FallingItem(emoji: emoji, x: x, y: -Self.itemSize, speed: currentSpeed))
        }

        // Move items down; remove if past bottom and count as missed
        let gameAreaBottom = screenSize.height - 100
        let bottom = gameAreaBottom + Self.itemSize
        var newMissed = 0
        items = items.compactMap { item in
            var next = item
            next.speed = currentSpeed
            next.y += next.speed * CGFloat(delta)
            if next.y > bottom {
                newMissed += 1
                return nil
            }
            return next
        }
        missedCount += newMissed
        if missedCount >= Self.maxMissed {
            isGameOver = true
            starBalance += stars
            onMessage?("You saved \(stars) sushi! Great job!")
        }
    }

    private var gameOverOverlay: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            VStack(spacing: 20) {
                Text("Game Over")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                Text("You saved \(stars) sushi!")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                HStack(spacing: 4) {
                    ForEach(0..<min(stars, 10), id: \.self) { _ in
                        Text("⭐")
                            .font(.system(size: 28))
                    }
                    if stars > 10 {
                        Text("+\(stars)")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                Button("Play Again") {
                    startGame()
                }
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Capsule().fill(Color.blue))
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
