//
//  TopMenuBar.swift
//  GamesOnAPlaneApp
//
//  Top bar showing the user's star score (e.g. 800 ⭐).
//

import SwiftUI

struct TopMenuBar: View {
    var starScore: Int = 800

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
