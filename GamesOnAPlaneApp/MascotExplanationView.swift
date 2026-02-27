//
//  MascotExplanationView.swift
//  GamesOnAPlaneApp
//
//  Mascot in a circle with a speech bubble for personalised game explanations.
//

import SwiftUI

struct MascotExplanationView: View {
    let message: String
    var mascotSize: CGFloat = 44
    var compact: Bool = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image("Mascot")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: mascotSize, height: mascotSize)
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

            Text(message)
                .font(.system(size: compact ? 14 : 15, weight: .medium))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.leading)
                .lineLimit(compact ? 3 : nil)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.primary.opacity(0.06))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
                        }
                }
                .overlay(alignment: .topLeading) {
                    Triangle()
                        .fill(Color.primary.opacity(0.06))
                        .overlay {
                            Triangle()
                                .stroke(Color.primary.opacity(0.12), lineWidth: 1)
                        }
                        .frame(width: 12, height: 12)
                        .offset(x: -6, y: mascotSize / 2 - 6)
                }

            Spacer(minLength: 0)
        }
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    VStack {
        MascotExplanationView(message: "Gate's closing here in London—I need your help! The hold has to be packed before takeoff.")
        MascotExplanationView(message: "We're stuck! Mexico City's tarmac is jammed.", compact: true)
    }
    .padding()
}
