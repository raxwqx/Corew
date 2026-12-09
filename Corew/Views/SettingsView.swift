import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: LibraryStore
    @EnvironmentObject private var player: PlayerEngine
    @ObservedObject private var loc = LocalizationManager.shared
    @State private var showReset = false

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.2.0"
    }

    private var sleepStatus: String {
        if let remaining = player.sleepTimerRemaining {
            return loc.f("player.sleep.remaining", TimeFormat.clock(remaining))
        }
        if player.sleepAtEndOfTrack {
            return loc.t("player.sleep.endOfTrack")
        }
        return loc.t("player.sleep.off")
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                languageSection
                playbackSection

                section(loc.t("settings.library")) {
                    row(loc.t("settings.songs"), "\(store.tracks.count)")
                    row(loc.t("settings.playlists"), "\(store.playlists.count)")
                    row(loc.t("settings.totalDuration"), TimeFormat.total(store.totalDuration))
                    row(
                        loc.t("settings.storage"),
                        ByteCountFormatter.string(
                            fromByteCount: store.storageBytes,
                            countStyle: .file
                        )
                    )
                }

                section(loc.t("settings.import")) {
                    Text(loc.t("settings.importBody"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                        .fixedSize(horizontal: false, vertical: true)
                }

                section(loc.t("settings.privacy")) {
                    Text(loc.t("settings.privacyBody"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                        .fixedSize(horizontal: false, vertical: true)
                }

                section(loc.t("settings.about")) {
                    row(loc.t("settings.version"), version)
                    Text(loc.t("settings.tagline"))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Button {
                    showReset = true
                } label: {
                    HStack {
                        Image(systemName: "trash")
                        Text(loc.t("settings.reset"))
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Theme.danger)
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(Theme.surface)
                            .overlay(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .stroke(Theme.danger.opacity(0.25), lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(PressableButtonStyle())
            }
            .padding(18)
            .padding(.bottom, 24)
        }
        .background(MetallicBackground())
        .navigationTitle(loc.t("settings.title"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(false)
        .confirmationDialog(
            loc.t("settings.resetConfirm"),
            isPresented: $showReset,
            titleVisibility: .visible
        ) {
            Button(loc.t("common.delete"), role: .destructive) {
                player.stop()
                store.resetAll()
            }
            Button(loc.t("common.cancel"), role: .cancel) {}
        }
    }

    private var languageSection: some View {
        section(loc.t("settings.language")) {
            Text(loc.t("settings.languageBody"))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.silverDim)
                .fixedSize(horizontal: false, vertical: true)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8),
                ],
                spacing: 8
            ) {
                ForEach(AppLanguage.allCases) { language in
                    languageChip(language)
                }
            }
        }
    }

    private func languageChip(_ language: AppLanguage) -> some View {
        let isSelected = loc.language == language

        return Button {
            withAnimation(Motion.panel) {
                loc.language = language
            }
            Haptics.light()
        } label: {
            HStack(spacing: 7) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 13, weight: .semibold))
                Text(loc.displayName(for: language))
                    .font(.system(size: 12, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 0)
            }
            .foregroundColor(isSelected ? Theme.background : Theme.silver)
            .padding(.horizontal, 12)
            .frame(height: 40)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(Theme.surfaceElevated)
                    if isSelected {
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill(Theme.metallic)
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .stroke(isSelected ? Color.clear : Theme.stroke, lineWidth: 1)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var playbackSection: some View {
        section(loc.t("settings.playback")) {
            Text(loc.t("settings.sleepBody"))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.silverDim)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                Label(loc.t("settings.sleep"), systemImage: "moon.zzz.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Theme.silver)

                Spacer()

                Menu {
                    ForEach([15, 30, 45, 60], id: \.self) { minutes in
                        Button(loc.f("time.minutes", minutes)) {
                            player.startSleepTimer(minutes: minutes)
                        }
                    }
                    Button(loc.t("player.sleep.endOfTrack")) {
                        player.sleepAtEndOfCurrentTrack()
                    }
                    if player.sleepTimerRemaining != nil || player.sleepAtEndOfTrack {
                        Divider()
                        Button(loc.t("player.sleep.cancel"), role: .destructive) {
                            player.cancelSleepTimer()
                        }
                    }
                } label: {
                    Text(sleepStatus)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Theme.silverBright)
                }
            }
        }
    }

    private func section<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Theme.silverDim)

            VStack(alignment: .leading, spacing: 9) {
                content()
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Theme.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Theme.stroke, lineWidth: 1)
                    )
            )
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.silverDim)
            Spacer()
            Text(value)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}
