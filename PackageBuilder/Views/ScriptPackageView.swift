//
//  ScriptPackageView.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/15/26.
//

import SwiftUI
import UniformTypeIdentifiers

struct ScriptPackageView: View {
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var viewModel = ScriptPackageViewModel()
    
    @State private var preinstallTargeted = false
    @State private var postinstallTargeted = false
    @State private var supportingFilesTargeted = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // MARK: - Navigation
            Button {
                dismiss()
            } label: {
                Label("Back", systemImage: "chevron.left")
            }
            .buttonStyle(.plain)
            .padding()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // MARK: - Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Script Package")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Create a payload-free installer package that executes scripts.")
                            .foregroundStyle(.secondary)
                    }
                    
                    Divider()
                    
                    // MARK: - Preinstall
                    scriptSection(
                        title: "Preinstall Script",
                        description: "Runs before the package is installed.",
                        icon: "arrow.down.doc",
                        type: .preinstall,
                        selectedURL: viewModel.preinstallScript,
                        isTargeted: $preinstallTargeted
                    )
                    
                    // MARK: - Postinstall
                    scriptSection(
                        title: "Postinstall Script",
                        description: "Runs after the package is installed.",
                        icon: "arrow.up.doc",
                        type: .postinstall,
                        selectedURL: viewModel.postinstallScript,
                        isTargeted: $postinstallTargeted
                    )
                    
                    if !viewModel.status.message.isEmpty {
                        Text(viewModel.status.message)
                            .font(.callout)
                            .foregroundStyle(viewModel.status.color)
                    }
                    
                    // MARK: - Supporting Files
                    supportingFilesSection()
                    
                    Divider()
                    
                    // MARK: - Package Information
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Package Information")
                            .font(.headline)

                        LabeledContent("Package Name") {
                            TextField(
                                "configureprinters",
                                text: $viewModel.packageName
                            )
                            .textFieldStyle(.roundedBorder)
                            .frame(maxWidth: 350)
                        }

                        LabeledContent("Package Identifier") {
                            HStack {
                                TextField(
                                    "com.example.configureprinters",
                                    text: $viewModel.packageIdentifier
                                )
                                .textFieldStyle(.roundedBorder)

                                Button("Generate") {
                                    viewModel.generatePackageIdentifier()
                                }
                                .disabled(viewModel.packageName.isEmpty)
                            }
                            .frame(maxWidth: 350)
                        }

                        LabeledContent("Package Version") {
                            TextField(
                                "1.0",
                                text: $viewModel.packageVersion
                            )
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 120)
                        }
                    }
                    
                    Divider()
                    
                    // MARK: - Build Button
                    HStack {
                        Spacer()
                        
                        Button("Validate Package Information") {
                            if viewModel.isPackageInformationValid {
                                viewModel.status = .success(
                                    "Package information is valid."
                                )
                            } else {
                                viewModel.status = .error(
                                    "Please enter a valid package name, identifier, and version."
                                )
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding(20)
            }
        }
        .frame(minWidth: 650, minHeight: 600)
        .toolbar(.hidden)
        .navigationTitle("Script Package")
    }
    
    // MARK: - Reusable Script Section
    private func scriptSection(
        title: String,
        description: String,
        icon: String,
        type: ScriptPackageViewModel.ScriptType,
        selectedURL: URL?,
        isTargeted: Binding<Bool>
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)

                    Text(description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            VStack(spacing: 12) {
                if let selectedURL {
                    Label(
                        selectedURL.lastPathComponent,
                        systemImage: "doc.text"
                    )
                    .foregroundStyle(.primary)

                    HStack(spacing: 16) {
                        Button("Replace...") {
                            viewModel.chooseScript(for: type)
                        }

                        Button("Remove") {
                            viewModel.removeScript(for: type)
                        }
                        .foregroundStyle(.red)
                    }
                    .buttonStyle(.plain)
                } else {
                    Image(systemName: "square.and.arrow.down")
                        .foregroundStyle(.secondary)

                    Text("Drop Script Here")
                        .foregroundStyle(.secondary)

                    Text("or")
                        .foregroundStyle(.tertiary)

                    Button("Select Script...") {
                        viewModel.chooseScript(for: type)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.blue)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(
                        isTargeted.wrappedValue
                            ? Color.accentColor.opacity(0.15)
                            : Color.gray.opacity(0.08)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(
                        isTargeted.wrappedValue
                            ? Color.accentColor
                            : Color.gray.opacity(0.3),
                        style: StrokeStyle(
                            lineWidth: 1,
                            dash: [6, 4]
                        )
                    )
            )
            .onDrop(
                of: [.fileURL],
                isTargeted: isTargeted
            ) { providers in
                handleScriptDrop(providers, for: type)
            }
        }
    }
    
    private func handleScriptDrop(
        _ providers: [NSItemProvider],
        for type: ScriptPackageViewModel.ScriptType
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
                viewModel.selectScript(url, for: type)
            }
        }

        return true
    }
    
    // MARK: - Supporting Files
    private func supportingFilesSection() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Supporting Files", systemImage: "doc.on.doc")
                .font(.headline)

            Text("Additional scripts or resources used by the installation scripts.")
                .font(.caption)
                .foregroundStyle(.secondary)

            VStack(spacing: 12) {
                Image(systemName: "square.and.arrow.down")
                    .foregroundStyle(.secondary)

                Text("Drop Supporting Files Here")
                    .foregroundStyle(.secondary)

                Text("or")
                    .foregroundStyle(.tertiary)

                Button("Add Files...") {
                    viewModel.chooseSupportingFiles()
                }
                .buttonStyle(.plain)
                .foregroundStyle(.blue)

                if !viewModel.supportingFiles.isEmpty {
                    Divider()

                    ForEach(viewModel.supportingFiles, id: \.self) { url in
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
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(
                        supportingFilesTargeted
                            ? Color.accentColor.opacity(0.15)
                            : Color.gray.opacity(0.08)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(
                        supportingFilesTargeted
                            ? Color.accentColor
                            : Color.gray.opacity(0.3),
                        style: StrokeStyle(
                            lineWidth: 1,
                            dash: [6, 4]
                        )
                    )
            )
            .onDrop(
                of: [.fileURL],
                isTargeted: $supportingFilesTargeted
            ) { providers in
                handleSupportingFilesDrop(providers)
            }
        }
    }
    
    private func handleSupportingFilesDrop(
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
    ScriptPackageView()
}
