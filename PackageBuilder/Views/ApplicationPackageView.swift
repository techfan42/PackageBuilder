//
//  ApplicationPackageView.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/11/26.
//
//

import SwiftUI
import UniformTypeIdentifiers

struct ApplicationPackageView: View {
    @StateObject private var viewModel = PackageBuilderViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading) {
            Button {
                dismiss()
            } label: {
                Label("Back", systemImage: "chevron.left")
            }
            .buttonStyle(.plain)
            .disabled(viewModel.isBuilding)
            .padding()
            
            VStack(alignment: .leading, spacing: 20) {
                // MARK: - Header
                VStack(alignment: .leading, spacing: 6) {
                    Text("Application Package")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Package a macOS application into an installer.")
                        .foregroundStyle(.secondary)
                }
                
                Divider()
                
                
                VStack(spacing: 20) {
                    Image(systemName: "square.and.arrow.down")
                        .font(.system(size: 50))
                        .foregroundStyle(.secondary)
                    
                    Text("Drop Application Here")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("or")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    
                    Button {
                        selectApplication()
                    } label: {
                        Text("Select Application...")
                            .foregroundStyle(.blue)
                    }
                    .buttonStyle(.plain)
                    .disabled(viewModel.isBuilding)
                    
                    if let selectedApp = viewModel.selectedApp {
                        Divider()
                        
                        Text("Selected:")
                            .font(.headline)
                        
                        Text(selectedApp.lastPathComponent)
                            .foregroundStyle(.blue)
                        
                        Button {
                            if viewModel.completedPackageURL != nil {
                                viewModel.showInFinder()
                            } else {
                                viewModel.showSavePanel()
                            }
                        } label: {
                            if viewModel.isBuilding {
                                ProgressView()
                                    .controlSize(.small)
                            } else if viewModel.completedPackageURL != nil {
                                Label("Show in Finder", systemImage: "folder")
                            } else {
                                Text("Build Package")
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(viewModel.isBuilding)
                        .padding(.top, 10)
                    }
                    
                    if !viewModel.status.message.isEmpty {
                        Text(viewModel.status.message)
                            .font(.callout)
                            .foregroundStyle(viewModel.status.color)
                    }
                    
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            viewModel.isTargeted
                            ? Color.accentColor.opacity(0.15)
                            : Color.gray.opacity(0.08)
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            viewModel.isTargeted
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
                    isTargeted: $viewModel.isTargeted
                ) { providers in
                    handleDrop(providers)
                }
            }
            .padding(20)
        }
        .frame(minHeight: 600)
        .toolbar(.hidden)
        .navigationTitle("Application Package")
    }

    // MARK: - Drag and Drop
    private func handleDrop(_ providers: [NSItemProvider]) -> Bool {
        guard !viewModel.isBuilding,
              let provider = providers.first else {
            return false
        }

        guard provider.canLoadObject(ofClass: NSURL.self) else {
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
    
    private func selectApplication() {
        let panel = NSOpenPanel()
        
        panel.title = "Select Application"
        panel.message = "Choose the application you want to package."
        
        panel.allowedContentTypes = [.applicationBundle]
        
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        
        if panel.runModal() == .OK {
            guard let url = panel.url else {
                return
            }
            
            viewModel.selectApplication(url)
        }
    }
}
