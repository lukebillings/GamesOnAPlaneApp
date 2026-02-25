//
//  OnboardingView.swift
//  GamesOnAPlaneApp
//
//  Apple-style centered modal card for onboarding (like an App Store review prompt).
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("userDisplayName") private var userDisplayName: String = ""
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @AppStorage("flightEndTime") private var flightEndTime: Double = 0

    @State private var step: Int = 1
    @State private var nameInput: String = ""
    @State private var isStartingFlight: Bool = true
    @State private var flightHours: Int = 1
    @State private var flightMinutes: Int = 0
    @FocusState private var fieldFocused: Bool

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()

            cardContent
                .frame(maxWidth: 340)
                .padding(.horizontal, 24)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.18), radius: 24, y: 8)
                )
                .padding(.horizontal, 24)
        }
        .interactiveDismissDisabled()
    }

    @ViewBuilder
    private var cardContent: some View {
        switch step {
        case 1: welcomeCard
        case 2: flightCard
        default: walkthroughCard
        }
    }

    // MARK: - Step 1: Welcome + Name

    private var welcomeCard: some View {
        VStack(spacing: 20) {
            Image("Mascot")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 64, height: 64)
                .clipShape(Circle())
                .padding(.top, 28)

            Text("Welcome aboard\nyour flight!")
                .font(.system(size: 22, weight: .bold))
                .multilineTextAlignment(.center)
                .foregroundColor(.primary)

            Text("What would you like to be called?")
                .font(.system(size: 15))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            TextField("Your name", text: $nameInput)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 17))
                .focused($fieldFocused)
                .submitLabel(.continue)
                .padding(.horizontal, 4)

            Divider()

            Button {
                saveName()
            } label: {
                Text("Continue")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(nameInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .secondary : .blue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .disabled(nameInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .padding(.bottom, 8)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Step 2: Flight

    private var flightCard: some View {
        VStack(spacing: 18) {
            Image(systemName: "airplane")
                .font(.system(size: 36))
                .foregroundColor(.blue)
                .padding(.top, 28)

            Text("Starting a flight?")
                .font(.system(size: 22, weight: .bold))
                .multilineTextAlignment(.center)
                .foregroundColor(.primary)

            HStack(spacing: 12) {
                togglePill("Yes", selected: isStartingFlight) { isStartingFlight = true }
                togglePill("No", selected: !isStartingFlight) { isStartingFlight = false }
            }
            .padding(.horizontal, 4)

            if isStartingFlight {
                VStack(spacing: 6) {
                    Text("How long is your flight?")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                    HStack(spacing: 0) {
                        Picker("Hours", selection: $flightHours) {
                            ForEach(0...20, id: \.self) { h in
                                Text("\(h) hr").tag(h)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 100, height: 120)
                        .clipped()

                        Picker("Minutes", selection: $flightMinutes) {
                            ForEach(Array(stride(from: 0, through: 55, by: 5)), id: \.self) { m in
                                Text("\(m) min").tag(m)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 110, height: 120)
                        .clipped()
                    }
                }
                .transition(.opacity)
            }

            Divider()

            Button {
                saveFlight()
            } label: {
                Text("Continue")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.blue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .padding(.bottom, 8)
        }
        .padding(.horizontal, 20)
        .animation(.easeInOut(duration: 0.2), value: isStartingFlight)
    }

    // MARK: - Step 3: Walkthrough

    private var walkthroughCard: some View {
        VStack(spacing: 18) {
            Image("Mascot")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 56, height: 56)
                .clipShape(Circle())
                .padding(.top, 28)

            Text("Quick tour")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.primary)

            VStack(alignment: .leading, spacing: 14) {
                tourRow(icon: "globe.americas.fill", label: "Tap the Earth or **Games** to find games.")
                tourRow(icon: "bag.fill", label: "Tap **Shop** to buy cool things.")
                tourRow(icon: "gearshape.fill", label: "Tap **Settings** to customise your experience.")
            }
            .padding(.horizontal, 4)

            Divider()

            Button {
                finish()
            } label: {
                Text("Get started")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.blue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .padding(.bottom, 8)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Helpers

    private func togglePill(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(selected ? .white : .primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    Capsule().fill(selected ? Color.blue : Color(.systemGray5))
                )
        }
        .buttonStyle(.plain)
    }

    private func tourRow(icon: String, label: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.blue)
                .frame(width: 24, alignment: .center)
            Text(LocalizedStringKey(label))
                .font(.system(size: 15))
                .foregroundColor(.primary)
        }
    }

    private func saveName() {
        let trimmed = nameInput.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { userDisplayName = trimmed }
        withAnimation(.easeInOut(duration: 0.25)) { step = 2 }
    }

    private func saveFlight() {
        if isStartingFlight {
            let total = flightHours * 60 + flightMinutes
            flightEndTime = total > 0 ? Date().timeIntervalSince1970 + Double(total * 60) : 0
        } else {
            flightEndTime = 0
        }
        withAnimation(.easeInOut(duration: 0.25)) { step = 3 }
    }

    private func finish() {
        hasCompletedOnboarding = true
    }
}

#Preview {
    OnboardingView()
}
