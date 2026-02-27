//
//  EarthOrbiters.swift
//  GamesOnAPlaneApp
//
//  Catalog of USDZ items that can be bought and shown orbiting Earth on the home scene.
//  Each has a Bundle resource name, shop info, and orbit parameters.
//

import Foundation

struct EarthOrbiterItem: Identifiable {
    let id: String
    /// Resource name for Bundle.main.url(forResource:withExtension: "usdz")
    let resourceName: String
    let name: String
    let emoji: String
    let price: Int
    /// Distance from Earth center (Earth has size ~1.0)
    let orbitRadius: Float
    /// Radians per second (each orbiter has a distinct speed)
    let orbitSpeed: Float
    /// Scale of the model (relative to scene)
    let orbitScale: Float
    /// Height above the orbit plane (Y offset); positive = higher on screen, negative = lower
    let orbitHeight: Float
    /// Phase offset in radians (e.g. .pi to place opposite the sun)
    let orbitPhaseOffset: Float
}

enum EarthOrbiters {
    /// Each orbiter uses a distinct orbitHeight so they orbit on different horizontal planes and don't overlap.
    /// Shop and home globe use this order: cloud, moon, sun, satellite, ufo. Prices spread over 500 total stars, each cost more than the last.
    static let all: [EarthOrbiterItem] = [
        EarthOrbiterItem(id: "cloud", resourceName: "Cloud", name: "Cloud", emoji: "☁️", price: 20, orbitRadius: 1.45, orbitSpeed: 0.35, orbitScale: 0.14, orbitHeight: -0.35, orbitPhaseOffset: 0),
        EarthOrbiterItem(id: "moon", resourceName: "Moon", name: "Moon", emoji: "🌙", price: 60, orbitRadius: 1.75, orbitSpeed: 0.08, orbitScale: 0.06, orbitHeight: -0.55, orbitPhaseOffset: .pi),
        EarthOrbiterItem(id: "sun", resourceName: "Sun", name: "Sun", emoji: "☀️", price: 100, orbitRadius: 2.4, orbitSpeed: 0.04, orbitScale: 0.38, orbitHeight: 0.85, orbitPhaseOffset: 0),
        EarthOrbiterItem(id: "satellite", resourceName: "Satellite", name: "Satellite", emoji: "🛰️", price: 140, orbitRadius: 1.55, orbitSpeed: 0.7, orbitScale: 0.005, orbitHeight: 0, orbitPhaseOffset: 0),
        EarthOrbiterItem(id: "ufo", resourceName: "Flying saucer", name: "UFO", emoji: "🛸", price: 180, orbitRadius: 1.65, orbitSpeed: 0.5, orbitScale: 0.006, orbitHeight: 0.35, orbitPhaseOffset: 0),
    ]

    static func item(id: String) -> EarthOrbiterItem? {
        all.first { $0.id == id }
    }
}
