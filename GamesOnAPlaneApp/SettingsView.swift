//
//  SettingsView.swift
//  GamesOnAPlaneApp
//

import SwiftUI
import StoreKit

struct SettingsView: View {
    @AppStorage("useSystemAppearance") private var useSystemAppearance = true
    @AppStorage("useDarkMode") private var useDarkMode = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("soundEffectsEnabled") private var soundEffectsEnabled = true
    @AppStorage("hapticFeedbackEnabled") private var hapticFeedbackEnabled = true
    @AppStorage("shopUnlockedIds") private var unlockedIdsString: String = ""
    @AppStorage("orbiterVisibleIds") private var visibleIdsString: String = ""
    @Environment(\.requestReview) private var requestReview
    @Environment(\.openURL) private var openURL

    private let termsURL = URL(string: "https://lukebillings.github.io/GamesOnAPlaneApp/termsandconditions/index.html")!
    private let privacyURL = URL(string: "https://lukebillings.github.io/GamesOnAPlaneApp/privacypolicy/index.html")!
    private let attributionsURL = URL(string: "https://lukebillings.github.io/GamesOnAPlaneApp/attributions/index.html")!

    var body: some View {
        VStack(spacing: 0) {
            Text("Settings")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
                .padding(.bottom, 16)

            List {
                Section("Testing") {
                    Button {
                        let allIds = EarthOrbiters.all.map(\.id).sorted()
                        unlockedIdsString = allIds.joined(separator: ",")
                        visibleIdsString = allIds.joined(separator: ",")
                    } label: {
                        SettingsRowContent(icon: "globe.americas.fill", title: "Unlock all Earth orbiters") {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.primary)
                }

                Section("Preferences") {
                    SettingsRow(icon: "moon.fill", title: "Dark mode") {
                        Toggle("", isOn: Binding(
                            get: { useSystemAppearance ? (colorScheme == .dark) : useDarkMode },
                            set: { newValue in
                                useSystemAppearance = false
                                useDarkMode = newValue
                            }
                        ))
                            .labelsHidden()
                    }
                    SettingsRow(icon: "speaker.wave.2.fill", title: "Sound effects") {
                        Toggle("", isOn: $soundEffectsEnabled)
                            .labelsHidden()
                    }
                    SettingsRow(icon: "hand.tap.fill", title: "Haptic feedback") {
                        Toggle("", isOn: $hapticFeedbackEnabled)
                            .labelsHidden()
                    }
                }

                Section("Support") {
                        Button {
                            requestReview()
                        } label: {
                            SettingsRowContent(icon: "star.fill", title: "Rate Games on a Plane") {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(.primary)
                }

                Section("Legal") {
                    SettingsRow(icon: "doc.text.fill", title: "Terms and conditions") {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                    .onTapGesture { openURL(termsURL) }

                    SettingsRow(icon: "hand.raised.fill", title: "Privacy policy") {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                    .onTapGesture { openURL(privacyURL) }

                    SettingsRow(icon: "text.badge.checkmark", title: "Attributions") {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                    .onTapGesture { openURL(attributionsURL) }
                }
            }
            .listStyle(.insetGrouped)
            .listSectionSpacing(.custom(24))
            .scrollContentBackground(.hidden)
        }
        .background(Color(uiColor: .systemGroupedBackground))
    }
}

// MARK: - Section & row helpers

private struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.secondary)
                .textCase(.uppercase)
                .padding(.top, 20)
                .padding(.bottom, 4)

            VStack(spacing: 0) {
                content
            }
            .background(RoundedRectangle(cornerRadius: 12).fill(Color(uiColor: .secondarySystemGroupedBackground)))
        }
    }
}

private struct SettingsRow<Trailing: View>: View {
    let icon: String
    let title: String
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        SettingsRowContent(icon: icon, title: title, trailing: trailing)
    }
}

private struct SettingsRowContent<Trailing: View>: View {
    let icon: String
    let title: String
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.secondary)
                .frame(width: 28, alignment: .center)

            Text(title)
                .font(.system(size: 17, weight: .regular))
                .foregroundColor(.primary)

            Spacer(minLength: 8)

            trailing()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

#Preview {
    SettingsView()
}
