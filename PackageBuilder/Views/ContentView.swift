//
//  ContentView.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/14/26.
//
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            HomeView()
                .navigationDestination(for: PackageType.self) { type in
                    switch type {
                    case .application:
                        ApplicationPackageView()
                    
                    case .script:
                        Text("Script Packaging Coming Soon")
                    
                    case .files:
                        Text("File Distribution Coming Soon")
                    }
                }
        }
    }
}

#Preview {
    ContentView()
}
