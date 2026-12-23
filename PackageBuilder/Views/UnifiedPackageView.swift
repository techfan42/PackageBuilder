import SwiftUI

struct UnifiedPackageView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedSection: UnifiedPackageSection = .application
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // MARK: - Back Navigation
            Button {
                dismiss()
            } label: {
                Label("Back", systemImage: "chevron.left")
            }
            .buttonStyle(.plain)
            .padding()
            
            Divider()
            
            // MARK: - Main Workspace
            HStack(spacing: 0) {
                UnifiedPackageSidebar(
                    selection: $selectedSection
                )
                
                Divider()
                
                VStack(alignment: .leading, spacing: 16) {
                    ScrollView {
                        selectedSectionContent
                            .padding(20)
                            .frame(
                                maxWidth: .infinity,
                                alignment: .topLeading
                            )
                    }
                    
                    Spacer(minLength: 0)
                    
                    Divider()
                    
                    HStack {
                        Spacer()
                        
                        Button("Build Package") {
                            // TODO: Implement Package Build
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(true)
                    }
                    .padding()
                }
            }
        }
        .frame(minWidth: 800, minHeight: 500)
        .toolbar(.hidden)
        .navigationTitle("Create Package")
    }
    
    // MARK: - Selected Section
    
    @ViewBuilder
    private var selectedSectionContent: some View {
        switch selectedSection {
        case .application:
            placeholderSection(
                title: "Application",
                description: "Select an optional macOS application to include in the package.",
                icon: "app.badge"
            )
            
        case .preinstall:
            placeholderSection(
                title: "Preinstall Script",
                description: "Select a script to run before installation.",
                icon: "arrow.down.doc"
            )
            
        case .postinstall:
            placeholderSection(
                title: "Postinstall Script",
                description: "Select a script to run after installation.",
                icon: "arrow.up.doc"
            )
            
        case .supportingFiles:
            placeholderSection(
                title: "Supporting Files",
                description: "Add scripts or resources used by the installation scripts.",
                icon: "doc.on.doc"
            )
            
        case .packageInformation:
            placeholderSection(
                title: "Package Information",
                description: "Configure the package name, identifier, and version.",
                icon: "shippingbox"
            )
        }
    }
    
    // MARK: - Placeholder Section
    private func placeholderSection(
        title: String,
        description: String,
        icon: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Label(title, systemImage: icon)
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(description)
                .foregroundStyle(.secondary)
            
            Divider()
            
            Text("Configuration controls will be added in a future milestone.")
                .font(.callout)
                .foregroundStyle(.tertiary)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    UnifiedPackageView()
}
