import SwiftUI

struct UnifiedPackageSidebar: View {
    @Binding var selection: UnifiedPackageSection
    
    @ObservedObject var viewModel: UnifiedPackageViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Package Configuration")
                .font(.headline)
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            
            ForEach(UnifiedPackageSection.allCases, id: \.self) { section in
                Button {
                    selection = section
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: section.icon)
                            .frame(width: 20)

                        Text(section.rawValue)

                        Spacer()
                        
                        let status = viewModel.sectionStatus(for: section)

                        Circle()
                            .fill(status.color)
                            .frame(width: 10, height: 10)
                            .accessibilityLabel(
                                viewModel.sectionTooltip(for: section)
                            )
                            .help(
                                viewModel.sectionTooltip(for: section)
                            )
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(
                                selection == section
                                    ? Color.accentColor.opacity(0.15)
                                    : Color.clear
                            )
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            
            Spacer()
        }
        .padding(12)
        .frame(width: 230)
        .background(Color.gray.opacity(0.05))
    }
}

#Preview {
    @Previewable @State var selection: UnifiedPackageSection = .application
    
    UnifiedPackageSidebar(
        selection: $selection,
        viewModel: UnifiedPackageViewModel()
    )
    .frame(height: 500)
}
