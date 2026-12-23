import SwiftUI

struct UnifiedPackageView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedSection: UnifiedPackageSection = .application
    
    @StateObject private var viewModel = UnifiedPackageViewModel()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // MARK: - Back Navigation
            Button {
                dismiss()
            } label: {
                Label("Back", systemImage: "chevron.left")
            }
            .buttonStyle(.plain)
            .disabled(viewModel.isBuilding)
            .padding()
            
            Divider()
            
            // MARK: - Main Workspace
            HStack(spacing: 0) {
                UnifiedPackageSidebar(
                    selection: $selectedSection,
                    viewModel: viewModel
                )
                .disabled(viewModel.isBuilding)
                
                Divider()
                
                VStack(alignment: .leading, spacing: 16) {
                    ScrollView {
                        selectedSectionContent
                            .disabled(viewModel.isBuilding)
                            .padding(20)
                            .frame(
                                maxWidth: .infinity,
                                alignment: .topLeading
                            )
                    }
                    
                    Spacer(minLength: 0)
                    
                    Divider()
                    
                    if !viewModel.buildStatus.message.isEmpty {
                        Text(viewModel.buildStatus.message)
                            .font(.callout)
                            .foregroundStyle(viewModel.buildStatus.color)
                            .padding(.horizontal)
                    }

                    HStack {
                        Spacer()
                        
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
                        .disabled(
                            viewModel.isBuilding ||
                            (
                                viewModel.completedPackageURL == nil &&
                                (
                                    !viewModel.configuration.isBuildable ||
                                    !viewModel.isPackageInformationValid
                                )
                            )
                        )
                    }
                    .padding()
                }
            }
        }
        .frame(minWidth: 800, minHeight: 500)
        .toolbar(.hidden)
        .navigationTitle("Create Package")
        .onChange(of: viewModel.configuration) { oldValue, newValue in
            if oldValue != newValue {
                viewModel.resetCompletedPackage()
            }
        }
    }
    
    // MARK: - Selected Section
    
    @ViewBuilder
    private var selectedSectionContent: some View {
        switch selectedSection {
        case .application:
            ApplicationsSelectionView(viewModel: viewModel)
            
        case .preinstall:
            InstallationScriptSelectionView(viewModel: viewModel, section: .preinstall)
            
        case .postinstall:
            InstallationScriptSelectionView(viewModel: viewModel, section: .postinstall)
            
        case .supportingFiles:
            SupportingFilesSelectionView(viewModel: viewModel)
            
        case .packageInformation:
            PackageInformationSelectionView(viewModel: viewModel)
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
