import SwiftUI

@main
struct PackageBuilderApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self)
    private var appDelegate
    
    var body: some Scene {
        Window("Package Builder", id: "main") {
            UnifiedPackageView()
                .background {
                    WindowAccessor()
                }
        }
        
        Settings {
            SettingsView()
        }
    }
}
