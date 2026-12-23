import SwiftUI
import UniformTypeIdentifiers

struct InstallationScriptSelectionView: View {
    @ObservedObject var viewModel: UnifiedPackageViewModel
    
    let section: UnifiedPackageSection
    
    @State private var isTargeted = false
    
    private var isPreinstall: Bool {
        section == .preinstall
    }
    
    private var title: String {
        isPreinstall ? "Preinstall Script" : "Postinstall Script"
    }
    
    private var description: String {
        if isPreinstall {
            return "Select an optional script to run before installation."
        }
        
        return "Select an optional script to run after installation."
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(description)
                .foregroundStyle(.secondary)
            
            VStack(spacing: 12) {
                if let selectedURL = viewModel.selectedScript(for: section) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 36))
                        .foregroundStyle(.secondary)
                    
                    Text(selectedURL.lastPathComponent)
                        .font(.headline)
                    
                    Text(
                        isPreinstall
                            ? "Will be packaged as preinstall"
                            : "Will be packaged as postinstall"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    
                    HStack(spacing: 20) {
                        Button("Replace...") {
                            viewModel.chooseScript(for: section)
                        }
                        
                        Button("Remove") {
                            viewModel.removeScript(for: section)
                        }
                        .foregroundStyle(Color.red)
                    }
                    .buttonStyle(.plain)
                } else {
                    Image(systemName: "square.and.arrow.down")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    
                    Text("Drop Script Here")
                        .font(.headline)
                    
                    Text("or")
                        .foregroundStyle(.secondary)
                    
                    Button("Select Script...") {
                        viewModel.chooseScript(for: section)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(Color.blue)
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

            let status = viewModel.scriptStatus(for: section)

            if !status.message.isEmpty {
                Text(status.message)
                    .font(.callout)
                    .foregroundStyle(status.color)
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

    // MARK: - Drag and Drop

    private func handleDrop(
        _ providers: [NSItemProvider]
    ) -> Bool {
        guard let provider = providers.first,
              provider.canLoadObject(ofClass: NSURL.self) else {
            return false
        }

        _ = provider.loadObject(ofClass: NSURL.self) { item, error in
            guard let url = item as? URL else {
                return
            }

            Task { @MainActor in
                viewModel.selectScript(url, for: section)
            }
        }

        return true
    }
}

#Preview {
    InstallationScriptSelectionView(
        viewModel: UnifiedPackageViewModel(),
        section: .preinstall
    )
    .padding()
}
