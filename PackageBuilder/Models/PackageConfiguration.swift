import Foundation

struct PackageConfiguration: Equatable {
    // MARK: - Application
    var applicationURL: URL?
    
    // MARK: - Installation Scripts
    var preinstallScript: URL?
    var postinstallScript: URL?
    
    // MARK: - Supporitng Files
    var supportingFiles: [URL] = []
    
    // MARK: - Package Information
    var packageName = ""
    var packageIdentifier = ""
    var packageVersion = "1.0"
    
    
    // MARK: - Build Type
    var buildType: PackageBuildType? {
        let hasApplication = applicationURL != nil
        
        let hasScripts =
            preinstallScript != nil ||
            postinstallScript != nil
        
        switch (hasApplication, hasScripts) {
        case (true, false):
            return .application
            
        case (true, true):
            return .applicationWithScripts
            
        case (false, true):
            return .scriptsOnly
            
        case (false, false):
            return nil
        }
    }
    
    // MARK: - Basic Validation
    var isBuildable: Bool {
        guard buildType != nil else {
            return false
        }
        
        // Supporting files require an installation script
        if !supportingFiles.isEmpty &&
            preinstallScript == nil &&
            postinstallScript == nil {
                return false
        }
        
        return true
    }
}
