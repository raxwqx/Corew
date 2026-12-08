import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: LibraryStore
    @EnvironmentObject private var player: PlayerEngine
    @State private var showReset = false

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1.0"
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                section("Kitaplık") {
                    row("Şarkı", "\(store.tracks.count)")
                    row("Çalma listesi", "\(store.playlists.count)")
                    row("Toplam süre", TimeFormat.total(store.totalDuration))
                    row(
                        "Depolama",
                        ByteCountFormatter.string(
                            fromByteCount: store.storageBytes,
                            countStyle: .file
                        )
                    )
                }

                section("İçe aktarma") {
                    Text("Kendi yüklediğin şarkıları YouTube Studio'dan orijinal dosya olarak indir, Files'a kaydet ve uygulamada **Müzik ekle** ile seç. Uygulama dosyayı kendi kütüphanesine kopyalar.")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                        .fixedSize(horizontal: false, vertical: true)
                }

                section("Gizlilik") {
                    Text("STYX-TONE hiçbir veri toplamaz, hesap istemez ve müziklerini hiçbir sunucuya göndermez. Her şey cihazında kalır.")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                        .fixedSize(horizontal: false, vertical: true)
                }

                section("Hakkında") {
                    row("Sürüm", version)
                    Text("STYX-TONE · yerel, reklamsız, çevrimdışı müzik çalar.")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Theme.silverDim)
                }

                Button {
                    showReset = true
                } label: {
                    HStack {
                        Image(systemName: "trash")
                        Text("Kitaplığı sıfırla")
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
        .navigationTitle("Ayarlar")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(false)
        .confirmationDialog(
            "Tüm şarkılar ve çalma listeleri silinsin mi?",
            isPresented: $showReset,
            titleVisibility: .visible
        ) {
            Button("Sil", role: .destructive) {
                player.stop()
                store.resetAll()
            }
            Button("Vazgeç", role: .cancel) {}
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
