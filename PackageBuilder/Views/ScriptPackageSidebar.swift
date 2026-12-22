//
//  ScriptPackageSidebar.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/22/26.
//

import SwiftUI

struct ScriptPackageSidebar: View {
    @Binding var selection: ScriptPackageSection
    
    @ObservedObject var viewModel: ScriptPackageViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Script Package")
                .font(.headline)
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            
            ForEach(ScriptPackageSection.allCases, id: \.self) { section in
                Button {
                    selection = section
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: section.icon)
                            .frame(width: 20)
                        
                        Text(section.rawValue)
                        
                        Spacer()
                        
                        Circle()
                            .fill(viewModel.status(for: section).color)
                            .frame(width: 10, height: 10)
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
        .frame(width: 220)
        .background(Color.gray.opacity(0.05))
    }
}

#Preview {
    @Previewable @State var selection: ScriptPackageSection = .preinstall
    
    ScriptPackageSidebar(
        selection: $selection,
        viewModel: ScriptPackageViewModel()
    )
        .frame(height: 450)
}
