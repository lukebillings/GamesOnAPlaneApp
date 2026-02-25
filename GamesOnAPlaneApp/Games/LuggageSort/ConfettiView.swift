//
//  ConfettiView.swift
//  GamesOnAPlaneApp
//
//  Confetti falling from the top when a level is complete.
//

import SwiftUI

struct ConfettiView: View {
    let pieceCount: Int
    let duration: Double
    @State private var startTime: Date?

    private static let colors: [Color] = [
        .red, .orange, .yellow, .green, .blue, .purple, .pink
    ]

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation(minimumInterval: 1/30)) { timeline in
                let t = startTime.map { timeline.date.timeIntervalSince($0) } ?? 0
                ZStack(alignment: .topLeading) {
                    ForEach(0..<pieceCount, id: \.self) { i in
                        confettiPiece(index: i, time: t, width: geo.size.width, height: geo.size.height)
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear { startTime = Date() }
    }

    private func confettiPiece(index: Int, time: Double, width: CGFloat, height: CGFloat) -> some View {
        let seed = Double(index)
        let color = Self.colors[index % Self.colors.count]
        let x0 = CGFloat((seed * 0.13).truncatingRemainder(dividingBy: 1)) * width
        let delay = (seed * 0.07).truncatingRemainder(dividingBy: 1.2)
        let fallDuration = max(0.1, duration - delay)
        let progress = min(1, max(0, (time - delay) / fallDuration))
        let y = progress * (height + 100)
        let x = x0 + CGFloat(sin(time * 2 + seed) * 40)
        let rotation = time * (3 + (seed.truncatingRemainder(dividingBy: 2)))
        let size: CGFloat = 6 + CGFloat((seed * 0.3).truncatingRemainder(dividingBy: 4))

        return RoundedRectangle(cornerRadius: 1)
            .fill(color)
            .frame(width: size, height: size * 0.6)
            .rotationEffect(.radians(rotation))
            .position(x: x, y: y)
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        ConfettiView(pieceCount: 80, duration: 4)
    }
}
