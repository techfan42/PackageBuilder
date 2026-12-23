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
    @Published var preinstallStatus: PackageStatus = .idle
    @Published var postinstallStatus: PackageStatus = .idle
    
    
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
    
    
    // MARK: - Installation Script Selection
    
    func selectScript(_ url: URL, for section: UnifiedPackageSection) {
        guard section == .preinstall || section == .postinstall else {
            return
        }
        
        var isDirectory: ObjCBool = false
        
        guard FileManager.default.fileExists(
            atPath: url.path,
            isDirectory: &isDirectory
        ), !isDirectory.boolValue else {
            let error = PackageStatus.error("Please select a valid script file.")
            
            switch section {
            case .preinstall:
                preinstallStatus = error
                
            case .postinstall:
                postinstallStatus = error
                
            default:
                break
            }
            
            return
        }
        
        switch section {
        case .preinstall:
            configuration.preinstallScript = url
            preinstallStatus = .information("Preinstall script selected.")
            
        case .postinstall:
            configuration.postinstallScript = url
            postinstallStatus = .information("Postinstall script selected.")
            
        default:
            break
        }
    }
    
    func removeScript(for section: UnifiedPackageSection) {
        switch section {
        case .preinstall:
            configuration.preinstallScript = nil
            preinstallStatus = .idle
            
        case .postinstall:
            configuration.postinstallScript = nil
            postinstallStatus = .idle
            
        default:
            break
        }
    }
    
    func chooseScript(for section: UnifiedPackageSection) {
        guard section == .preinstall || section == .postinstall else {
            return
        }
        
        let panel = NSOpenPanel()
        
        panel.title = section == .preinstall
            ? "Select Preinstall Script"
            : "Select Postinstall Script"
        
        panel.message = "Choose a script to include in the installer."
        
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        
        panel.allowedContentTypes = [.item]
        
        if panel.runModal() == .OK,
           let url = panel.url {
            selectScript(url, for: section)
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
    
    
    // MARK: - Script Information
    
    func selectedScript(for section: UnifiedPackageSection) -> URL? {
        switch section {
        case .preinstall:
            return configuration.preinstallScript
            
        case .postinstall:
            return configuration.postinstallScript
            
        default:
            return nil
        }
    }
    
    func scriptStatus(for section: UnifiedPackageSection) -> PackageStatus {
        switch section {
        case .preinstall:
            return preinstallStatus
            
        case .postinstall:
            return postinstallStatus
            
        default:
            return .idle
        }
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
