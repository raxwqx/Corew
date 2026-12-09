import SwiftUI

struct QueueView: View {
    @EnvironmentObject private var player: PlayerEngine
    @ObservedObject private var loc = LocalizationManager.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                if player.queue.isEmpty {
                    Text(loc.t("queue.empty"))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                } else {
                    LazyVStack(spacing: 2) {
                        ForEach(player.queue.indices, id: \.self) { index in
                            let track = player.queue[index]
                            Button {
                                player.play(at: index)
                                dismiss()
                            } label: {
                                row(track, isCurrent: index == player.queueIndex)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }
            }
            .background(MetallicBackground())
            .navigationTitle(loc.t("queue.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(loc.t("common.close")) { dismiss() }
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    private func row(_ track: Track, isCurrent: Bool) -> some View {
        HStack(spacing: 11) {
            ZStack(alignment: .bottomTrailing) {
                ArtworkView(url: track.artworkURL, size: 46)

                if isCurrent {
                    Circle()
                        .fill(Theme.background.opacity(0.9))
                        .frame(width: 18, height: 18)
                        .overlay(
                            Image(systemName: player.isPlaying ? "speaker.wave.2.fill" : "pause.fill")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(Theme.silverBright)
                        )
                        .offset(x: 3, y: 3)
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(track.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(isCurrent ? Theme.silverBright : .white)
                    .lineLimit(1)
                Text(isCurrent ? loc.t("queue.now") : track.artist)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.silverDim)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Text(TimeFormat.clock(track.duration))
                .font(.system(size: 10, weight: .medium).monospacedDigit())
                .foregroundColor(Theme.silverDim)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(isCurrent ? Theme.surfaceElevated : Color.clear)
        )
        .contentShape(Rectangle())
    }
}
