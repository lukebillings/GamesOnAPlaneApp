//
//  SettingsView.swift
//  GamesOnAPlaneApp
//

import SwiftUI
import StoreKit

struct SettingsView: View {
    @AppStorage("useDarkMode") private var useDarkMode = false
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("soundEffectsEnabled") private var soundEffectsEnabled = true
    @Environment(\.requestReview) private var requestReview
    @Environment(\.openURL) private var openURL

    private let termsURL = URL(string: "https://example.com/terms")!
    private let privacyURL = URL(string: "https://example.com/privacy")!
    private let appShareURL = URL(string: "https://apps.apple.com/app/games-on-a-plane/id000000000")!

    var body: some View {
        VStack(spacing: 0) {
            Text("Settings")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
                .padding(.bottom, 16)

            ScrollView {
                VStack(spacing: 0) {
                    SettingsSection(title: "Appearance") {
                        SettingsRow(icon: "moon.fill", title: "Dark mode") {
                            Toggle("", isOn: $useDarkMode)
                                .labelsHidden()
                        }
                    }

                    SettingsSection(title: "Notifications") {
                        SettingsRow(icon: "bell.fill", title: "Notifications") {
                            Toggle("", isOn: $notificationsEnabled)
                                .labelsHidden()
                        }
                    }

                    SettingsSection(title: "Sound") {
                        SettingsRow(icon: "speaker.wave.2.fill", title: "Sound effects") {
                            Toggle("", isOn: $soundEffectsEnabled)
                                .labelsHidden()
                        }
                    }

                    SettingsSection(title: "Support") {
                        ShareLink(
                            item: appShareURL,
                            subject: Text("Games on a Plane"),
                            message: Text("Check out Games on a Plane!")
                        ) {
                            SettingsRowContent(icon: "square.and.arrow.up", title: "Share Games on a Plane") {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.secondary)
                            }
                        }
                        .buttonStyle(.plain)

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

                    SettingsSection(title: "Legal") {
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
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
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
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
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
