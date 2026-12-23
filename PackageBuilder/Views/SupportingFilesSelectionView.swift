import SwiftUI
import UniformTypeIdentifiers

struct SupportingFilesSelectionView: View {
    @ObservedObject var viewModel: UnifiedPackageViewModel

    @State private var isTargeted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Supporting Files")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Add scripts or resources used by the installation scripts.")
                .foregroundStyle(.secondary)

            VStack(spacing: 12) {
                Image(systemName: "square.and.arrow.down")
                    .font(.system(size: 36))
                    .foregroundStyle(.secondary)

                Text("Drop Supporting Files Here")
                    .font(.headline)

                Text("or")
                    .foregroundStyle(.secondary)

                Button("Add Files...") {
                    viewModel.chooseSupportingFiles()
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.blue)

                if !viewModel.configuration.supportingFiles.isEmpty {
                    Divider()

                    ForEach(
                        viewModel.configuration.supportingFiles,
                        id: \.self
                    ) { url in
                        HStack {
                            Label(
                                url.lastPathComponent,
                                systemImage: "doc"
                            )

                            Spacer()

                            Button {
                                viewModel.removeSupportingFile(url)
                            } label: {
                                Image(systemName: "minus.circle")
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(Color.red)
                            .help("Remove supporting file")
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        isTargeted
                            ? Color.accentColor.opacity(0.15)
                            : Color.gray.opacity(0.08)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        isTargeted
                            ? Color.accentColor
                            : Color.gray.opacity(0.3),
                        style: StrokeStyle(
                            lineWidth: 2,
                            dash: [8, 5]
                        )
                    )
            )
            .onDrop(
                of: [.fileURL],
                isTargeted: $isTargeted
            ) { providers in
                handleDrop(providers)
            }

            if !viewModel.supportingFilesStatus.message.isEmpty {
                Text(viewModel.supportingFilesStatus.message)
                    .font(.callout)
                    .foregroundStyle(
                        viewModel.supportingFilesStatus.color
                    )
            }

            Divider()

            LabeledContent("Detected Package Type") {
                Text(viewModel.detectedBuildType)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Multi-File Drag and Drop
    private func handleDrop(
        _ providers: [NSItemProvider]
    ) -> Bool {
        let validProviders = providers.filter {
            $0.canLoadObject(ofClass: NSURL.self)
        }

        guard !validProviders.isEmpty else {
            return false
        }

        Task { @MainActor in
            var urls: [URL] = []

            for provider in validProviders {
                if let url = await loadFileURL(from: provider) {
                    urls.append(url)
                }
            }

            viewModel.addSupportingFiles(urls)
        }

        return true
    }

    private func loadFileURL(
        from provider: NSItemProvider
    ) async -> URL? {
        await withCheckedContinuation { continuation in
            _ = provider.loadObject(ofClass: NSURL.self) { item, error in
                continuation.resume(
                    returning: item as? URL
                )
            }
        }
    }
}

#Preview {
    SupportingFilesSelectionView(
        viewModel: UnifiedPackageViewModel()
    )
    .padding()
}
