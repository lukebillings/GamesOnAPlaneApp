//
//  HomeView.swift
//  GamesOnAPlaneApp
//

import SwiftUI
import RealityKit

struct HomeView: View {
    @AppStorage("starBalance") private var starBalance: Int = 0
    @AppStorage("userDisplayName") private var userDisplayName: String = ""
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @AppStorage("shopUnlockedIds") private var unlockedIdsString: String = "cloud,moon,satellite,sun,ufo"
    @AppStorage("orbiterVisibleIds") private var visibleIdsString: String = "cloud,moon,satellite,sun,ufo"
    @State private var baseRotation: Angle = .zero
    @State private var dragPreviousTranslation: CGFloat = 0
    @State private var autoRotationDegrees: Double = 0
    @State private var orbitTime: Double = 0
    @State private var selectedMenuTab: LiquidMenuTab = .home
    private let autoSpinDegreesPerSecond: Double = 30

    private var rotation: Angle {
        baseRotation + .degrees(autoRotationDegrees)
    }

    private var unlockedOrbiterIds: Set<String> {
        Set(unlockedIdsString.split(separator: ",").map(String.init).filter { !$0.isEmpty })
    }

    private var visibleOrbiterIds: Set<String> {
        Set(visibleIdsString.split(separator: ",").map(String.init).filter { !$0.isEmpty })
    }

    private let topBarHeight: CGFloat = 52

    var body: some View {
        VStack(spacing: 0) {
            TopMenuBar(starScore: starBalance)
                .frame(height: topBarHeight)
                .frame(maxWidth: .infinity)
                .background(Color(uiColor: .systemBackground))

            Group {
                switch selectedMenuTab {
                case .home:
                    homeContent
                case .shop:
                    ShopView()
                case .games:
                    NavigationStack { GamesView() }
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(uiColor: .systemBackground))

            LiquidMenuBar(selectedTab: $selectedMenuTab)
        }
        .background(Color(uiColor: .systemBackground))
        .ignoresSafeArea(edges: .bottom)
        .fullScreenCover(isPresented: Binding(get: { !hasCompletedOnboarding }, set: { _ in })) {
            OnboardingView()
                .presentationBackground(.clear)
        }
    }

    private var homeContent: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text("👋 Hi \(userDisplayName.isEmpty ? "there" : userDisplayName)!")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.primary)
                Text("Where to?")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 24)
            .padding(.top, 16)

            Spacer(minLength: 40)

            GeometryReader { _ in
                ZStack(alignment: .topLeading) {
                    RealityView { content in
                        let pivot = Entity()
                        pivot.name = "pivot"
                        pivot.position = SIMD3(0, -0.25, 0)
                        content.add(pivot)

                        let light = PointLight()
                        light.light.intensity = 8000
                        light.light.color = .white
                        light.position = SIMD3(x: 0.5, y: 1, z: 1)
                        pivot.addChild(light)

                        let fillLight = PointLight()
                        fillLight.light.intensity = 3000
                        fillLight.light.color = .white
                        fillLight.position = SIMD3(x: -0.5, y: -0.3, z: 0.8)
                        pivot.addChild(fillLight)

                        guard let earthURL = Bundle.main.url(forResource: "earth", withExtension: "usdz") else { return }
                        if let entity = try? await ModelEntity(contentsOf: earthURL) {
                            entity.components.remove(GroundingShadowComponent.self)
                            for child in entity.children {
                                child.components.remove(GroundingShadowComponent.self)
                            }
                            let bounds = entity.visualBounds(relativeTo: nil)
                            let extents = bounds.extents
                            let maxDimension = max(extents.x, max(extents.y, extents.z))
                            if maxDimension > 0 {
                                let desiredSize: Float = 1.0
                                let scaleFactor = desiredSize / maxDimension
                                entity.scale = [scaleFactor, scaleFactor, scaleFactor]
                            }
                            entity.position = .zero
                            pivot.addChild(entity)
                        }

                        let unlocked = unlockedOrbiterIds
                        for (index, item) in EarthOrbiters.all.enumerated() where unlocked.contains(item.id) {
                            guard let url = Bundle.main.url(forResource: item.resourceName, withExtension: "usdz") else { continue }
                            guard let orbiter = try? await ModelEntity(contentsOf: url) else { continue }
                            orbiter.components.remove(GroundingShadowComponent.self)
                            for child in orbiter.children {
                                child.components.remove(GroundingShadowComponent.self)
                            }
                            let phase = Float(index) * (2 * .pi / Float(max(1, EarthOrbiters.all.count))) + item.orbitPhaseOffset
                            let angle = item.orbitSpeed * 0 + phase
                            orbiter.position = SIMD3(
                                item.orbitRadius * cos(angle),
                                item.orbitHeight,
                                item.orbitRadius * sin(angle)
                            )
                            orbiter.scale = [item.orbitScale, item.orbitScale, item.orbitScale]
                            orbiter.name = "orbiter_\(item.id)"
                            pivot.addChild(orbiter)
                        }
                    } update: { content in
                        guard let pivot = content.entities.first(where: { $0.name == "pivot" }) else { return }
                        let tilt = simd_quatf(angle: Float(Angle.degrees(23.5).radians), axis: [1, 0, 0])
                        let spin = simd_quatf(angle: Float(rotation.radians), axis: [0, 1, 0])
                        pivot.orientation = tilt * spin

                        let visible = visibleOrbiterIds
                        for child in pivot.children where child.name.hasPrefix("orbiter_") {
                            let id = String(child.name.dropFirst("orbiter_".count))
                            child.isEnabled = visible.contains(id)
                            guard let item = EarthOrbiters.item(id: id) else { continue }
                            let phase = Float(EarthOrbiters.all.firstIndex(where: { $0.id == id }) ?? 0) * (2 * .pi / Float(max(1, EarthOrbiters.all.count))) + item.orbitPhaseOffset
                            let angle = Float(orbitTime) * item.orbitSpeed + phase
                            child.position = SIMD3(
                                item.orbitRadius * cos(angle),
                                item.orbitHeight,
                                item.orbitRadius * sin(angle)
                            )
                        }
                    } placeholder: {
                        Color.clear
                    }
                    .id(unlockedIdsString)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                baseRotation += .degrees(Double(value.translation.width - dragPreviousTranslation) * 0.5)
                                dragPreviousTranslation = value.translation.width
                            }
                            .onEnded { _ in
                                dragPreviousTranslation = 0
                            }
                    )
                }
                .onReceive(Timer.publish(every: 1/30, on: .main, in: .common).autoconnect()) { _ in
                    autoRotationDegrees += autoSpinDegreesPerSecond / 30
                    orbitTime += 1.0 / 30.0
                }
            }
            .frame(minHeight: 420)
            .padding(.top, 24)

            Spacer(minLength: 20)
        }
    }
}

#Preview {
    HomeView()
}
