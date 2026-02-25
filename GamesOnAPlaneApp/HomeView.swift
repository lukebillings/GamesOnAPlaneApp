//
//  HomeView.swift
//  GamesOnAPlaneApp
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [AppTheme.skyGradientTop, AppTheme.skyGradientBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            Text("Hello World")
                .font(AppFont.chalkboard(28, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
        }
    }
}

#Preview {
    HomeView()
}
