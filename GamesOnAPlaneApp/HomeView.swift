//
//  HomeView.swift
//  GamesOnAPlaneApp
//

import SwiftUI
import RealityKit

struct HomeView: View {
    @State private var rotation: Angle = .zero
    @State private var lastRotation: Angle = .zero
    @State private var tilt: Angle = .zero
    @State private var lastTilt: Angle = .zero

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Text("Hello World")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 16)

                Spacer(minLength: 20)

                RealityView { content in
                    guard let url = Bundle.main.url(forResource: "earth", withExtension: "usdz") else { return }
                    if let entity = try? await ModelEntity(contentsOf: url) {
                        let bounds = entity.visualBounds(relativeTo: nil)
                        let extents = bounds.extents
                        let maxDimension = max(extents.x, max(extents.y, extents.z))
                        if maxDimension > 0 {
                            let desiredSize: Float = 1.5
                            let scaleFactor = desiredSize / maxDimension
                            entity.scale = [scaleFactor, scaleFactor, scaleFactor]
                        }
                        entity.position = .zero
                        entity.name = "earth"
                        content.add(entity)
                    }
                } update: { content in
                    if let earth = content.entities.first(where: { $0.name == "earth" }) {
                        let yaw = simd_quatf(angle: Float(rotation.radians), axis: [0, 1, 0])
                        let pitch = simd_quatf(angle: Float(tilt.radians), axis: [1, 0, 0])
                        earth.orientation = pitch * yaw
                    }
                }
                .frame(width: 350, height: 350)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            rotation = lastRotation + .degrees(Double(value.translation.width) * 0.5)
                            tilt = lastTilt + .degrees(Double(value.translation.height) * 0.5)
                        }
                        .onEnded { _ in
                            lastRotation = rotation
                            lastTilt = tilt
                        }
                )

                Spacer(minLength: 20)
            }
        }
    }
}

#Preview {
    HomeView()
}
