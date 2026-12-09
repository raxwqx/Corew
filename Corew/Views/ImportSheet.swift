import SwiftUI
import UniformTypeIdentifiers

struct ImportSheet: View {
    @EnvironmentObject private var store: LibraryStore
    @EnvironmentObject private var importer: ImportService
    @ObservedObject private var loc = LocalizationManager.shared
    @Environment(\.dismiss) private var dismiss

    @State private var showPicker = false

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    steps
                    pickButton

                    if importer.isImporting {
                        progress
                    }

                    if importer.importedCount > 0 || importer.failedCount > 0 {
                        summary
                    }

                    if let error = importer.errorMessage {
                        Text(error)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Theme.danger)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Theme.surface)
                            )
                    }
                }
                .padding(20)
            }
            .background(MetallicBackground())
            .navigationTitle(loc.t("import.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(loc.t("common.close")) { dismiss() }
                        .disabled(importer.isImporting)
                }
            }
            .fileImporter(
                isPresented: $showPicker,
                allowedContentTypes: [.audio, .movie],
                allowsMultipleSelection: true
            ) { result in
                switch result {
                case .success(let urls):
                    Task {
                        await importer.importFiles(urls, into: store)
                    }
                case .failure(let error):
                    importer.errorMessage = error.localizedDescription
                }
            }
        }
        .navigationViewStyle(.stack)
        .interactiveDismissDisabled(importer.isImporting)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                Circle()
                    .fill(Theme.placeholder)
                    .frame(width: 58, height: 58)
                Image(systemName: "square.and.arrow.down")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Theme.metallic)
            }

            Text(loc.t("import.header"))
                .font(.system(size: 21, weight: .bold))
                .foregroundColor(.white)

            Text(loc.t("import.subtitle"))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.silverDim)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 12) {
            step(1, loc.t("import.step1"))
            step(2, loc.t("import.step2"))
            step(3, loc.t("import.step3"))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Theme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Theme.stroke, lineWidth: 1)
                )
        )
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(number)")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(Theme.background)
                .frame(width: 20, height: 20)
                .background(Circle().fill(Theme.metallic))

            Text(text)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.silver)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var pickButton: some View {
        Button {
            showPicker = true
        } label: {
            HStack(spacing: 9) {
                Image(systemName: "folder.badge.plus")
                Text(loc.t("import.choose"))
            }
            .font(.system(size: 14, weight: .bold))
            .foregroundColor(Theme.background)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Theme.metallic)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(importer.isImporting)
    }

    private var progress: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(importer.currentFile.isEmpty ? loc.t("import.importing") : importer.currentFile)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.silverDim)
                    .lineLimit(1)
                Spacer()
                Text("\(Int(importer.progress * 100))%")
                    .font(.system(size: 11, weight: .semibold).monospacedDigit())
                    .foregroundColor(Theme.silver)
            }

            ProgressView(value: importer.progress)
                .tint(Theme.silver)
        }
    }

    private var summary: some View {
        HStack(spacing: 16) {
            Label(loc.f("import.added", importer.importedCount), systemImage: "checkmark.circle.fill")
                .foregroundColor(Theme.silver)
            if importer.failedCount > 0 {
                Label(loc.f("import.failed", importer.failedCount), systemImage: "exclamationmark.triangle.fill")
                    .foregroundColor(Theme.danger)
            }
        }
        .font(.system(size: 11, weight: .semibold))
    }
}
