//
//  HomeView.swift
//  GamesOnAPlaneApp
//

import SwiftUI
import RealityKit

struct HomeView: View {
    @State private var rotation: Angle = .zero
    @State private var lastRotation: Angle = .zero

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

                Spacer(minLength: 60)

                RealityView { content in
                    let light = DirectionalLight()
                    light.light.intensity = 3000
                    light.light.color = .white
                    light.position = SIMD3(x: 0.5, y: 1, z: 1)
                    content.add(light)

                    guard let url = Bundle.main.url(forResource: "earth", withExtension: "usdz") else { return }
                    if let entity = try? await ModelEntity(contentsOf: url) {
                        let bounds = entity.visualBounds(relativeTo: nil)
                        let extents = bounds.extents
                        let maxDimension = max(extents.x, max(extents.y, extents.z))
                        if maxDimension > 0 {
                            let desiredSize: Float = 1.0
                            let scaleFactor = desiredSize / maxDimension
                            entity.scale = [scaleFactor, scaleFactor, scaleFactor]
                        }
                        entity.position = SIMD3<Float>(x: 0, y: 0, z: 0)
                        entity.name = "earth"
                        content.add(entity)
                    }
                } update: { content in
                    if let earth = content.entities.first(where: { $0.name == "earth" }) {
                        earth.orientation = simd_quatf(angle: Float(rotation.radians), axis: [0, 1, 0])
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 100)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            rotation = lastRotation + .degrees(Double(value.translation.width) * 0.5)
                        }
                        .onEnded { _ in
                            lastRotation = rotation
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
