//
//  ScriptPackageView.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/15/26.
//

import SwiftUI

struct ScriptPackageView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var packageIdentifier = ""
    @State private var packageVersion = "1.0"
    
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
                        icon: "arrow.down.doc"
                    )
                    
                    // MARK: - Postinstall
                    scriptSection(
                        title: "Postinstall Script",
                        description: "RUns after the package is installed.",
                        icon: "arrow.up.doc"
                    )
                    
                    // MARK: - Supporting Files
                    scriptSection(
                        title: "Supporting Files",
                        description: "Additional scripts or resources ued by the installation scripts.",
                        icon: "doc.on.doc"
                    )
                    
                    Divider()
                    
                    // MARK: - Package Information
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Package Information")
                            .font(.headline)
                        
                        LabeledContent("Package Identifier") {
                            TextField(
                                "com.example.macos.scriptpackage",
                                text: $packageIdentifier
                            )
                            .textFieldStyle(.roundedBorder)
                            .frame(maxWidth: 350)
                        }
                        
                        LabeledContent("Package Version") {
                            TextField(
                                "1.0",
                                text: $packageVersion
                            )
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 120)
                        }
                    }
                    
                    Divider()
                    
                    // MARK: - Build Button
                    HStack {
                        Spacer()
                        
                        Button("Build Package") {
                            // TODO: Add package building
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(true)
                    }
                }
                .padding(20)
            }
        }
        .frame(minWidth: 650, minHeight: 750)
        .toolbar(.hidden)
        .navigationTitle("Script Package")
    }
    
    // MARK: - Reusable Script Section
    private func scriptSection(
        title: String,
        description: String,
        icon: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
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
            
            HStack {
                Image(systemName: "square.and.arrow.down")
                    .foregroundStyle(.secondary)
                
                Text("Drop files here")
                    .foregroundStyle(.secondary)
                
                Text("or")
                    .foregroundStyle(.tertiary)
                
                Button("Select...") {
                    // TODO: Add file selection
                }
                .buttonStyle(.plain)
                .foregroundStyle(.blue)
                .disabled(true)
                
                Spacer()
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.gray.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(
                        Color.gray.opacity(0.3),
                        style: StrokeStyle(
                            lineWidth: 1,
                            dash: [6, 4]
                        )
                    )
            )
        }
    }
}

#Preview {
    ScriptPackageView()
}
