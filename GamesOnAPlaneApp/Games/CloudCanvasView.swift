//
//  CloudCanvasView.swift
//  GamesOnAPlaneApp
//
//  Free-draw canvas with colors, brush types, and pencil types.
//

import SwiftUI

// MARK: - Drawing tool types

enum CanvasToolType: String, CaseIterable, Identifiable {
    case pencil = "Pencil"
    case brush = "Brush"
    case marker = "Marker"

    var id: String { rawValue }

    var lineWidth: CGFloat {
        switch self {
        case .pencil: return 2
        case .brush: return 8
        case .marker: return 16
        }
    }

    var opacity: Double {
        switch self {
        case .pencil: return 1
        case .brush: return 1
        case .marker: return 0.5
        }
    }

    var lineCap: CGLineCap {
        switch self {
        case .pencil: return .round
        case .brush: return .round
        case .marker: return .round
        }
    }

    var icon: String {
        switch self {
        case .pencil: return "pencil.tip"
        case .brush: return "paintbrush.fill"
        case .marker: return "highlighter"
        }
    }
}

// MARK: - Stroke model

struct DrawStroke: Identifiable {
    let id = UUID()
    var points: [CGPoint]
    var color: Color
    var lineWidth: CGFloat
    var opacity: Double
    var lineCap: CGLineCap
}

// MARK: - Canvas colors

private let canvasColors: [Color] = [
    .black, .white, .red, .orange, .yellow, .green, .mint, .teal,
    .cyan, .blue, .indigo, .purple, .pink, .brown, .gray
]

// MARK: - Cloud Canvas View

struct CloudCanvasView: View {
    var onMessage: ((String) -> Void)?

    @State private var strokes: [DrawStroke] = []
    @State private var currentStroke: DrawStroke?
    @State private var selectedColor: Color = .blue
    @State private var selectedTool: CanvasToolType = .brush
    @State private var showClearConfirm = false
    @AppStorage("cloudCanvasStarsTotal") private var cloudCanvasStarsTotal: Int = 0
    @AppStorage("starBalance") private var starBalance: Int = 0
    @State private var sessionStartTime: Date = .distantPast
    @State private var lastAwardedTenMinutes: Int = 0
    private static let maxCloudCanvasStars = 100

    var body: some View {
        VStack(spacing: 0) {
            Text("Cloud Canvas")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
                .padding(.bottom, 4)
            MascotExplanationView(message: GameRegistry.mascotExplanation(for: .cloudCanvas))
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
            toolBar
            colorBar
            canvasArea
        }
        .padding(.vertical, 8)
        .onAppear {
            sessionStartTime = Date()
            lastAwardedTenMinutes = 0
        }
        .onDisappear {
            awardStarsForSession()
        }
        .onReceive(Timer.publish(every: 60, on: .main, in: .common).autoconnect()) { _ in
            awardStarsForSession()
        }
        .confirmationDialog("Clear sky?", isPresented: $showClearConfirm) {
            Button("Clear", role: .destructive) { clearCanvas() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Erase everything on the canvas?")
        }
    }

    private var toolBar: some View {
        HStack(spacing: 12) {
            ForEach(CanvasToolType.allCases) { tool in
                Button {
                    selectedTool = tool
                } label: {
                    Image(systemName: tool.icon)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(selectedTool == tool ? .white : .primary)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(selectedTool == tool ? selectedColor : Color.primary.opacity(0.12))
                        )
                }
                .buttonStyle(.plain)
            }
            Spacer()
            Button {
                showClearConfirm = true
            } label: {
                Label("Clear", systemImage: "trash")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.red)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    private var canvasArea: some View {
        GeometryReader { geo in
            let canvasFrame = CGRect(origin: .zero, size: geo.size)
            ZStack {
                // Sky-style background (the canvas)
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.85, green: 0.92, blue: 1.0),
                                Color(red: 0.75, green: 0.88, blue: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(Color.primary.opacity(0.15), lineWidth: 1)
                    )

                // All strokes (drawn in canvas space)
                ForEach(strokes) { stroke in
                    strokePath(stroke, in: geo.size)
                }
                if let stroke = currentStroke {
                    strokePath(stroke, in: geo.size)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .contentShape(RoundedRectangle(cornerRadius: 16))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let loc = value.location
                        guard canvasFrame.contains(loc) else {
                            if currentStroke != nil {
                                if var s = currentStroke, let last = s.points.last, canvasFrame.contains(last) {
                                    currentStroke = nil
                                    strokes.append(s)
                                }
                            }
                            return
                        }
                        if currentStroke == nil {
                            currentStroke = DrawStroke(
                                points: [loc],
                                color: selectedColor,
                                lineWidth: selectedTool.lineWidth,
                                opacity: selectedTool.opacity,
                                lineCap: selectedTool.lineCap
                            )
                        } else if var s = currentStroke {
                            s.points.append(loc)
                            currentStroke = s
                        }
                    }
                    .onEnded { _ in
                        if let s = currentStroke {
                            strokes.append(s)
                        }
                        currentStroke = nil
                    }
            )
        }
        .padding(.horizontal, 16)
    }

    private func strokePath(_ stroke: DrawStroke, in size: CGSize) -> some View {
        Path { path in
            guard let first = stroke.points.first else { return }
            path.move(to: first)
            for p in stroke.points.dropFirst() {
                path.addLine(to: p)
            }
        }
        .stroke(stroke.color.opacity(stroke.opacity), style: StrokeStyle(lineWidth: stroke.lineWidth, lineCap: stroke.lineCap, lineJoin: .round))
    }

    private var colorBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Array(canvasColors.enumerated()), id: \.offset) { _, color in
                    Button {
                        selectedColor = color
                    } label: {
                        Circle()
                            .fill(color)
                            .frame(width: 36, height: 36)
                            .overlay(
                                Circle()
                                    .strokeBorder(selectedColor == color ? Color.primary : Color.clear, lineWidth: 3)
                            )
                            .overlay(
                                color == .white
                                    ? Circle().strokeBorder(Color.primary.opacity(0.3), lineWidth: 1)
                                    : nil
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .padding(.vertical, 6)
    }

    private func clearCanvas() {
        strokes = []
        currentStroke = nil
        onMessage?("Sky cleared! Ready for a new masterpiece.")
    }

    /// Award 1 star per 10 full minutes played this session, up to 100 for Cloud Canvas (app total is 500 across all games).
    private func awardStarsForSession() {
        let elapsed = Date().timeIntervalSince(sessionStartTime)
        let fullTenMinutes = Int(elapsed) / 600
        let starsToAward = min(fullTenMinutes - lastAwardedTenMinutes, Self.maxCloudCanvasStars - cloudCanvasStarsTotal)
        if starsToAward > 0 {
            lastAwardedTenMinutes = fullTenMinutes
            cloudCanvasStarsTotal += starsToAward
            starBalance += starsToAward
        }
    }
}

#Preview {
    CloudCanvasView()
}
