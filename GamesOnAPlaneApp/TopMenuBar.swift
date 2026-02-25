//
//  TopMenuBar.swift
//  GamesOnAPlaneApp
//
//  Top bar: mascot, flight time left (center), star score.
//

import SwiftUI

struct TopMenuBar: View {
    var starScore: Int = 800
    @AppStorage("flightEndTime") private var flightEndTime: Double = 0
    @State private var now: Date = Date()

    private var flightTimeLeftText: String? {
        guard flightEndTime > 0 else { return nil }
        let remaining = flightEndTime - now.timeIntervalSince1970
        guard remaining > 0 else { return nil }
        let totalSeconds = Int(remaining)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    var body: some View {
        HStack {
            Image("Mascot")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 36, height: 36)
                .clipShape(Circle())
                .overlay {
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.85, green: 0.65, blue: 0.13),
                                    Color(red: 0.95, green: 0.8, blue: 0.3)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2.5
                        )
                }
                .padding(.leading, 20)
                .padding(.top, 8)

            Spacer()

            if let left = flightTimeLeftText {
                Text("Flight time left: \(left)")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            HStack(spacing: 6) {
                Text("\(starScore)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.primary)
                Text("⭐")
                    .font(.system(size: 20))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background {
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay {
                        Capsule()
                            .strokeBorder(Color.primary.opacity(0.1), lineWidth: 1)
                    }
            }
            .padding(.trailing, 20)
            .padding(.top, 8)
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            now = Date()
        }
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.2).ignoresSafeArea()
        VStack {
            TopMenuBar(starScore: 800)
            Spacer()
        }
    }
}
