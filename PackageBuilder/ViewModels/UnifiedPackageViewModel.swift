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
    @Published var supportingFilesStatus: PackageStatus = .idle
    
    
    // MARK: - Build Properties
    
    @Published var isBuilding = false
    @Published var completedPackageURL: URL?
    @Published var buildStatus: PackageStatus = .idle
    
    
    // MARK: - Application Selection
    
    func selectApplication(_ url: URL) {
        guard ApplicationValidator.isValidApplication(url) else {
            applicationStatus = .error(
                "Please select a valid macOS application."
            )
            
            return
        }
        
        configuration.applicationURL = url
        
        // Automatically populate package information
        useApplicationInformation()
        
        applicationStatus = .information(
            "Valid application selected."
        )
    }
    
    func removeApplication() {
        guard let applicationURL = configuration.applicationURL else {
            return
        }

        // Get the application's original metadata
        let appName = applicationURL
            .deletingPathExtension()
            .lastPathComponent

        let appIdentifier = ApplicationValidator.applicationIdentifier(applicationURL) ?? ""

        let appVersion = ApplicationValidator.applicationVersion(applicationURL) ?? "1.0"

        // Clear the name only if it matches the application
        if configuration.packageName == appName {
            configuration.packageName = ""
        }

        // Clear the identifier only if it matches the application
        if configuration.packageIdentifier == appIdentifier {
            configuration.packageIdentifier = ""
        }

        // Clear the version only if it matches the application
        if configuration.packageVersion == appVersion {
            configuration.packageVersion = ""
        }

        // Remove the application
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
    
    
    // MARK: - Supporting File Selection

    func addSupportingFiles(_ urls: [URL]) {
        var addedCount = 0
        var rejectedFiles: [String] = []

        for url in urls {
            let filename = url.lastPathComponent

            // Reject reserved installation script filenames
            let lowercaseName = filename.lowercased()

            guard lowercaseName != "preinstall", lowercaseName != "postinstall" else {
                rejectedFiles.append(filename)
                continue
            }

            // Reject duplicate filenames
            guard !configuration.supportingFiles.contains(where: {
                $0.lastPathComponent.lowercased() == lowercaseName
            }) else {
                rejectedFiles.append(filename)
                continue
            }

            // Verify the file exists and isn't a directory
            var isDirectory: ObjCBool = false

            guard FileManager.default.fileExists(
                atPath: url.path,
                isDirectory: &isDirectory
            ), !isDirectory.boolValue else {
                rejectedFiles.append(filename)
                continue
            }

            configuration.supportingFiles.append(url)
            addedCount += 1
        }

        if !rejectedFiles.isEmpty {
            supportingFilesStatus = .error(
                "Some files were not added: \(rejectedFiles.joined(separator: ", "))"
            )
        } else if addedCount > 0 {
            supportingFilesStatus = .information(
                "\(addedCount) supporting file(s) added."
            )
        }
    }
    
    func removeSupportingFile(_ url: URL) {
        configuration.supportingFiles.removeAll { $0 == url }

        if configuration.supportingFiles.isEmpty {
            supportingFilesStatus = .idle
        } else {
            supportingFilesStatus = .information(
                "Supporting file removed."
            )
        }
    }

    func chooseSupportingFiles() {
        let panel = NSOpenPanel()

        panel.title = "Select Supporting Files"
        panel.message = "Choose scripts or resources to include in the package."

        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true

        panel.allowedContentTypes = [.item]

        if panel.runModal() == .OK {
            addSupportingFiles(panel.urls)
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
    
    func useApplicationInformation() {
        guard let applicationURL = configuration.applicationURL else {
            return
        }

        configuration.packageName = applicationURL
            .deletingPathExtension()
            .lastPathComponent

        configuration.packageIdentifier =
            ApplicationValidator.applicationIdentifier(applicationURL) ?? ""

        configuration.packageVersion =
            ApplicationValidator.applicationVersion(applicationURL) ?? "1.0"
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
    
    
    // MARK: - Package Information
    
    func generatePackageIdentifier() {
        let domain = UserDefaults.standard.string(
            forKey: "defaultIdentifierDomain"
        ) ?? ""
        
        let name = configuration.packageName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: " ", with: "")
        
        guard !name.isEmpty else {
            configuration.packageIdentifier = ""
            return
        }
        
        if domain.isEmpty {
            configuration.packageIdentifier = name
        } else {
            configuration.packageIdentifier = "\(domain).\(name)"
        }
    }
    
    var isPackageInformationValid: Bool {
        let name = configuration.packageName
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !name.isEmpty else {
            return false
        }

        guard PackageInformationValidator.isValidIdentifier(
            configuration.packageIdentifier
        ) else {
            return false
        }

        guard PackageInformationValidator.isValidVersion(
            configuration.packageVersion
        ) else {
            return false
        }

        return true
    }
    
    var packageInformationMessage: String? {
        if configuration.packageName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty {
            return "Please enter a package name."
        }

        if !PackageInformationValidator.isValidIdentifier(
            configuration.packageIdentifier
        ) {
            return "Please enter a valid package identifier."
        }

        if !PackageInformationValidator.isValidVersion(
            configuration.packageVersion
        ) {
            return "Please enter a valid package version."
        }

        return nil
    }
    
    
    // MARK: - Package Building
    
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
    
    func buildPackage(destinationURL: URL) {
        guard !isBuilding else {
            return
        }

        guard configuration.isBuildable,
              isPackageInformationValid else {
            buildStatus = .error(
                "Please complete the required package configuration."
            )

            return
        }

        isBuilding = true
        BuildActivity.shared.isBuilding = true

        completedPackageURL = nil

        buildStatus = .information(
            "Building package..."
        )

        // Capture the configuration at the start of the build.
        let buildConfiguration = configuration

        Task {
            defer {
                isBuilding = false
                BuildActivity.shared.isBuilding = false
            }

            do {
                let output = try await UnifiedPackageService.buildPackage(
                    configuration: buildConfiguration,
                    destinationURL: destinationURL
                )

                completedPackageURL = destinationURL

                buildStatus = .success(
                    "Package created successfully!"
                )

                print(output)
            } catch {
                buildStatus = .error(
                    error.localizedDescription
                )
            }
        }
    }
    
    func showSavePanel() {
        guard !isBuilding else {
            return
        }

        guard configuration.isBuildable,
              isPackageInformationValid else {
            buildStatus = .error(
                "Please complete the required package configuration."
            )

            return
        }

        let safeName = configuration.packageName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "")

        let filename = "\(safeName)_\(configuration.packageVersion).pkg"

        let panel = NSSavePanel()

        panel.title = "Save Installer Package"
        panel.message = "Choose where to save the installer package."
        panel.nameFieldStringValue = filename

        panel.allowedContentTypes = [
            UTType(filenameExtension: "pkg")!
        ]

        panel.canCreateDirectories = true

        let savedFolder = UserDefaults.standard.string(
            forKey: "defaultPackageFolder"
        ) ?? ""

        let defaultFolder: URL

        if savedFolder.isEmpty {
            defaultFolder = FileManager.default.urls(
                for: .desktopDirectory,
                in: .userDomainMask
            )[0]
        } else {
            defaultFolder = URL(fileURLWithPath: savedFolder)
        }

        var isDirectory: ObjCBool = false

        if FileManager.default.fileExists(
            atPath: defaultFolder.path,
            isDirectory: &isDirectory
        ), isDirectory.boolValue {
            panel.directoryURL = defaultFolder
        }

        let validator = SavePanelValidator()

        panel.delegate = validator

        if panel.runModal() == .OK,
           let destinationURL = panel.url {
            buildPackage(destinationURL: destinationURL)
        }
    }
    
    func showInFinder() {
        guard let completedPackageURL else {
            return
        }

        NSWorkspace.shared.activateFileViewerSelecting(
            [completedPackageURL]
        )
    }
    
    
    // MARK: - Sidebar Information

    var applicationSectionStatus: SectionStatus {
        if case .error = applicationStatus {
            return .incomplete
        }

        if configuration.applicationURL != nil {
            return .complete
        }

        return .optional
    }

    var preinstallSectionStatus: SectionStatus {
        if case .error = preinstallStatus {
            return .incomplete
        }

        if configuration.preinstallScript != nil {
            return .complete
        }

        if configuration.applicationURL != nil ||
           configuration.postinstallScript != nil {
            return .optional
        }

        return .incomplete
    }

    var postinstallSectionStatus: SectionStatus {
        if case .error = postinstallStatus {
            return .incomplete
        }

        if configuration.postinstallScript != nil {
            return .complete
        }

        if configuration.applicationURL != nil ||
           configuration.preinstallScript != nil {
            return .optional
        }

        return .incomplete
    }

    var supportingFilesSectionStatus: SectionStatus {
        if case .error = supportingFilesStatus {
            return .incomplete
        }

        if configuration.supportingFiles.isEmpty {
            return .optional
        }

        return .complete
    }

    var packageInformationSectionStatus: SectionStatus {
        if isPackageInformationValid {
            return .complete
        }

        return .incomplete
    }
    
    func sectionStatus(for section: UnifiedPackageSection) -> SectionStatus {
        switch section {
        case .application:
            return applicationSectionStatus

        case .preinstall:
            return preinstallSectionStatus

        case .postinstall:
            return postinstallSectionStatus

        case .supportingFiles:
            return supportingFilesSectionStatus

        case .packageInformation:
            return packageInformationSectionStatus
        }
    }
    
    func sectionTooltip(for section: UnifiedPackageSection) -> String {
        let status = sectionStatus(for: section)

        switch status {
        case .complete:
            return "Complete"

        case .optional:
            return "Optional"

        case .incomplete:
            switch section {
            case .application:
                return "The selected application is invalid."

            case .preinstall, .postinstall:
                return "Add an application, preinstall script, or postinstall script."

            case .supportingFiles:
                return "One or more supporting files could not be added."

            case .packageInformation:
                return "Package information is incomplete or invalid."
            }
        }
    }
    
    
    // MARK: - Other Functions
    
    func resetCompletedPackage() {
        completedPackageURL = nil
        buildStatus = .idle
    }
}
