import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            HomeView()
                .navigationDestination(for: PackageType.self) { type in
                    switch type {
                    case .unified:
                        UnifiedPackageView()
                        
                    case .application:
                        ApplicationPackageView()
                    
                    case .script:
                        ScriptPackageView()
                    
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
