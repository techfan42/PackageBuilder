import SwiftUI

struct PackageInformationSelectionView: View {
    @ObservedObject var viewModel: UnifiedPackageViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // MARK: - Header
            Text("Package Information")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Configure the package name, identifier, and version.")
                .foregroundStyle(.secondary)

            // MARK: - Application Metadata
            if viewModel.configuration.applicationURL != nil {
                Button {
                    viewModel.useApplicationInformation()
                } label: {
                    Label(
                        "Use Application Information",
                        systemImage: "arrow.down.doc"
                    )
                }
                .buttonStyle(.bordered)

                Text("Populate the fields using the selected application's name, bundle identifier, and version.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Divider()

            // MARK: - Package Name
            LabeledContent("Package Name") {
                TextField(
                    "",
                    text: $viewModel.configuration.packageName,
                    prompt: Text("Configure Printers")
                )
                .textFieldStyle(.roundedBorder)
            }

            // MARK: - Package Identifier
            LabeledContent("Package Identifier") {
                HStack(spacing: 10) {
                    TextField(
                        "",
                        text: $viewModel.configuration.packageIdentifier,
                        prompt: Text("com.example.configureprinters")
                    )
                    .textFieldStyle(.roundedBorder)

                    Button("Generate") {
                        viewModel.generatePackageIdentifier()
                    }
                    .disabled(
                        viewModel.configuration.packageName
                            .trimmingCharacters(
                                in: .whitespacesAndNewlines
                            )
                            .isEmpty
                    )
                }
            }

            // MARK: - Package Version
            LabeledContent("Package Version") {
                TextField(
                    "",
                    text: $viewModel.configuration.packageVersion,
                    prompt: Text("1.0")
                )
                .textFieldStyle(.roundedBorder)
                .frame(width: 140)
            }

            Divider()

            // MARK: - Validation
            if let message = viewModel.packageInformationMessage {
                Label(
                    message,
                    systemImage: "exclamationmark.circle"
                )
                .font(.callout)
                .foregroundStyle(Color.red)
            } else {
                Label(
                    "Package information is valid.",
                    systemImage: "checkmark.circle"
                )
                .font(.callout)
                .foregroundStyle(Color.green)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    PackageInformationSelectionView(
        viewModel: UnifiedPackageViewModel()
    )
    .padding()
}
