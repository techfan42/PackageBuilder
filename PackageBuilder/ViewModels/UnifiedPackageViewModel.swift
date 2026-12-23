import AppKit
import Combine
import Foundation
import UniformTypeIdentifiers

@MainActor
final class UnifiedPackageViewModel: ObservableObject {
    // MARK: - Package Configuration
    @Published var configuration = PackageConfiguration()
    
    // MARK: - Section Status
    @Published var applicationStatus: PackageStatus = .idle
    
    // MARK: - Application Selection
    func selectApplication(_ url: URL) {
        guard ApplicationValidator.isValidApplication(url) else {
            applicationStatus = .error(
                "Please select a valid macOS application."
            )
            
            return
        }
        
        configuration.applicationURL = url
        
        applicationStatus = .information(
            "Valid application selected."
        )
    }
    
    func removeApplication() {
        configuration.applicationURL = nil
        applicationStatus = .idle
    }
    
    func chooseApplication() {
        let panel = NSOpenPanel()
        
        panel.title = "Select Application"
        panel.message = "Choose the application to include in the package."
        
        panel.allowedContentTypes = [.applicationBundle]
        
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        
        if panel.runModal() == .OK,
           let url = panel.url {
            selectApplication(url)
        }
    }
    
    // MARK: - Application Information
    var selectedApplicationName: String? {
        configuration.applicationURL?.lastPathComponent
    }
    
    var selectedApplicationVersion: String? {
        guard let url = configuration.applicationURL else {
            return nil
        }
        
        return ApplicationValidator.applicationVersion(url)
    }
    
    // MARK: - Build Type
    var detectedBuildType: String {
        switch configuration.buildType {
        case .application:
            return "Application Package"
            
        case .applicationWithScripts:
            return "Application Package with Scripts"
            
        case .scriptsOnly:
            return "Payload-Free Script Package"
            
        case nil:
            return "No package components selected"
        }
    }
}
