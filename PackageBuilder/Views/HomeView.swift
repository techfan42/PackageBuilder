//
//  HomeView.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/14/26.
//
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Image(systemName: "shippingbox")
                    .font(.system(size: 48))
                    .foregroundStyle(.tint)
                
                Text("Package Builder")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("What would you like to build?")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            
            // Package Options
            VStack(spacing: 12) {
                ForEach(PackageType.allCases, id: \.self) { type in
                    NavigationLink(value: type) {
                        HStack(spacing: 16) {
                            Image(systemName: type.icon)
                                .font(.system(size: 28))
                                .frame(width: 40)
                                .foregroundStyle(.tint)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(type.rawValue)
                                    .font(.headline)
                                
                                Text(type.description)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            if type.isAvailable {
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.secondary)
                            } else {
                                Text("Coming Soon")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.08))
                        )
                        .contentShape(
                            RoundedRectangle(cornerRadius: 12)
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(!type.isAvailable)
                }
            }
            .frame(maxWidth: 550)
        }
        .padding(30)
        .frame(minWidth: 600, minHeight: 600)
        .navigationTitle("Package Builder")
    }
}

#Preview {
    HomeView()
}
