//
//  SettingsView.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/14/26.
//
//

import SwiftUI
import AppKit

struct SettingsView: View {
    @AppStorage("defaultPackageFolder")
    private var defaultPackageFolder = ""
    
    @AppStorage("defaultIdentifierDomain")
    private var defaultIdentifierDomain = ""

    var body: some View {
        Form {
            Section("Package Settings") {
                LabeledContent("Default Package Location") {
                    HStack {
                        Text(folderDisplayName)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)

                        Button("Choose...") {
                            chooseFolder()
                        }
                    }
                }

                Text("New packages will default to this folder. You can still choose another location when saving.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button("Reset to Default") {
                    defaultPackageFolder = ""
                }
                .disabled(defaultPackageFolder.isEmpty)
            }
            
            Section("Package Identifiers") {
                LabeledContent("Default Identifier Domain") {
                    TextField(
                        "",
                        text: $defaultIdentifierDomain,
                        prompt: Text("com.example")
                    )
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 250)
                }
                
                Text("This domain will be used as the default prefix for new package identifiers.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 600, height: 420)
    }

    private var folderDisplayName: String {
        if defaultPackageFolder.isEmpty {
            return "Desktop"
        }

        return defaultPackageFolder
    }

    private func chooseFolder() {
        let panel = NSOpenPanel()

        panel.title = "Choose Default Package Location"
        panel.message = "Select the folder where packages should be saved by default."

        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true

        if panel.runModal() == .OK,
           let url = panel.url {

            defaultPackageFolder = url.path
        }
    }
}

#Preview {
    SettingsView()
}
