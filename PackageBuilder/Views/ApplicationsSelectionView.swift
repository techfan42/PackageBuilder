import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct ApplicationsSelectionView: View {
    @ObservedObject var viewModel: UnifiedPackageViewModel
    
    @State private var isTargeted = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Application")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Select an optional macOS application to include in the package.")
                .foregroundStyle(.secondary)
            
            VStack(spacing: 12) {
                if let appURL = viewModel.configuration.applicationURL {
                    let appIcon = NSWorkspace.shared.icon(
                        forFile: appURL.path
                    )
                    
                    Image(nsImage: appIcon)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 64, height: 64)
                    
                    Text(appURL.lastPathComponent)
                        .font(.headline)
                    
                    if let version = viewModel.selectedApplicationVersion {
                        Text("Version: \(version)")
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack(spacing: 20) {
                        Button("Replace...") {
                            viewModel.chooseApplication()
                        }
                        
                        Button("Remove") {
                            viewModel.removeApplication()
                        }
                        .foregroundStyle(.red)
                    }
                    .buttonStyle(.plain)
                } else {
                    Image(systemName: "square.and.arrow.down")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    
                    Text("Drop Application Here")
                        .font(.headline)
                    
                    Text("or")
                        .foregroundStyle(.secondary)
                    
                    Button("Select Application...") {
                        viewModel.chooseApplication()
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.blue)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        isTargeted
                            ? Color.accentColor.opacity(0.5)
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
            
            if !viewModel.applicationStatus.message.isEmpty {
                Text(viewModel.applicationStatus.message)
                    .font(.callout)
                    .foregroundStyle(viewModel.applicationStatus.color)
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
    private func handleDrop(_ providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first, provider.canLoadObject(ofClass: NSURL.self) else {
            return false
        }
        
        _ = provider.loadObject(ofClass: NSURL.self) { item, error in
            guard let url = item as? URL else {
                return
            }
            
            Task { @MainActor in
                viewModel.selectApplication(url)
            }
        }
        
        return true
    }
}

#Preview {
    ApplicationsSelectionView(
        viewModel: UnifiedPackageViewModel()
    )
    .padding()
}
