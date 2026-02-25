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
