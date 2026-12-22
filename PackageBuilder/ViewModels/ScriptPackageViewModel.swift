//
//  ScriptPackageViewModel.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/15/26.
//

import AppKit
import Combine
import Foundation
import UniformTypeIdentifiers

@MainActor
final class ScriptPackageViewModel: ObservableObject {
    @Published var preinstallScript: URL?
    @Published var postinstallScript: URL?
    @Published var supportingFiles: [URL] = []
    
    @Published var packageName = ""
    @Published var packageIdentifier = ""
    @Published var packageVersion = "1.0"
    
    @Published var status: PackageStatus = .idle
    @Published var sectionMessages: [ScriptPackageSection: PackageStatus] = [:]
    
    @Published var isBuilding = false
    @Published var completedPackageURL: URL?
    
    // MARK: - Section Status
    
    var preinstallStatus: SectionStatus {
        if preinstallScript != nil {
            return .complete
        }
        
        if postinstallScript != nil {
            return .optional
        }
        
        return .incomplete
    }
    
    var postinstallStatus: SectionStatus {
        if postinstallScript != nil {
            return .complete
        }
        
        if preinstallScript != nil {
            return .optional
        }
        
        return .incomplete
    }
    
    var supportingFilesStatus: SectionStatus {
        if let message = sectionMessages[.supportingFiles] {
            if case .error = message {
                return .incomplete
            }
        }

        if supportingFiles.isEmpty {
            return .optional
        }

        return .complete
    }
    
    var packageInformationStatus: SectionStatus {
        if isPackageInformationValid {
            return .complete
        }
        
        return .incomplete
    }
    
    var isPackageInformationValid: Bool {
        let nameIsValid = !packageName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty
        
        let identifierIsValid =
            PackageInformationValidator.isValidIdentifier(
                packageIdentifier
            )
        
        let versionIsValid =
            PackageInformationValidator.isValidVersion(
                packageVersion
            )
        
        return nameIsValid &&
            identifierIsValid &&
            versionIsValid
    }
    
    var packageInformationMessage: String? {
        if packageName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Please enter a package name."
        }
        
        if !PackageInformationValidator.isValidIdentifier(packageIdentifier) {
            return "Please enter a valid package identifier."
        }
        
        if !PackageInformationValidator.isValidVersion(packageVersion) {
            return "Please enter a valid package version."
        }
        
        return nil
    }
    
    // MARK: - Script Selection
    
    enum ScriptType {
        case preinstall
        case postinstall
        
        var title: String {
            switch self {
            case .preinstall: "Preinstall"
            case .postinstall: "Postinstall"
            }
        }
    }
    
    func selectScript(_ url: URL, for type: ScriptType) {
        let section: ScriptPackageSection

        switch type {
        case .preinstall:
            section = .preinstall
        case .postinstall:
            section = .postinstall
        }

        var isDirectory: ObjCBool = false

        guard FileManager.default.fileExists(
            atPath: url.path,
            isDirectory: &isDirectory
        ), !isDirectory.boolValue else {
            setSectionMessage(
                .error("Please select a valid script file."),
                for: section
            )
            
            return
        }

        switch type {
        case .preinstall:
            preinstallScript = url
        case .postinstall:
            postinstallScript = url
        }

        setSectionMessage(
            .information("\(type.title) script selected."),
            for: section
        )
    }
    
    func removeScript(for type: ScriptType) {
        switch type {
        case .preinstall:
            preinstallScript = nil
            clearSectionMessage(for: .preinstall)
        case .postinstall:
            postinstallScript = nil
            clearSectionMessage(for: .postinstall)
        }
    }
    
    // MARK: - Supporting Files
    
    func addSupportingFiles(_ urls: [URL]) {
        var addedCount = 0
        var rejectedFiles: [String] = []
        
        for url in urls {
            let filename = url.lastPathComponent
            
            // Prevent reserved filenames
            guard filename != "preinstall",
                  filename != "postinstall" else {
                rejectedFiles.append(filename)
                continue
            }
            
            // Prevent duplicate filenames
            guard !supportingFiles.contains(where: {
                $0.lastPathComponent.lowercased() == filename.lowercased()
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
            
            supportingFiles.append(url)
            addedCount += 1
        }
        
        if !rejectedFiles.isEmpty {
            setSectionMessage(
                .error(
                    "Some files were not added: \(rejectedFiles.joined(separator: ", "))"
                ),
                for: .supportingFiles
            )
        } else if addedCount > 0 {
            setSectionMessage(
                .information(
                    "\(addedCount) supporting file(s) added."
                ),
                for: .supportingFiles
            )
        }
    }
    
    func removeSupportingFile(_ url: URL) {
        supportingFiles.removeAll { $0 == url }

        if supportingFiles.isEmpty {
            clearSectionMessage(for: .supportingFiles)
        } else {
            setSectionMessage(
                .information("Supporting file removed."),
                for: .supportingFiles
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
    
    func chooseScript(for type: ScriptType) {
        let panel = NSOpenPanel()
        
        panel.title = "Select \(type.title) Script"
        panel.message = "Choose a script to include in the installer."
        
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        
        // Allow scripts with different extensions or no extension.
        panel.allowedContentTypes = [.item]
        
        if panel.runModal() == .OK,
           let url = panel.url {
            selectScript(url, for: type)
        }
    }
    
    // MARK: - Package Identifier
    
    func generatePackageIdentifier() {
        let domain = UserDefaults.standard.string(
            forKey: "defaultIdentifierDomain"
        ) ?? ""
        
        let name = packageName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: " ", with: "")
        
        guard !name.isEmpty else {
            packageIdentifier = ""
            return
        }
        
        if domain.isEmpty {
            packageIdentifier = ""
        } else {
            packageIdentifier = "\(domain).\(name)"
        }
    }
    
    // MARK: - Test Script Staging
    
    func testScriptStaging() {
        var stagingURL: URL?

        do {
            let url = try ScriptStagingService.createStagingDirectory(
                preinstall: preinstallScript,
                postinstall: postinstallScript,
                supportingFiles: supportingFiles
            )

            stagingURL = url

            let scriptsURL = url.appendingPathComponent("Scripts")

            let files = try FileManager.default.contentsOfDirectory(
                atPath: scriptsURL.path
            )

            print("Staging directory: \(scriptsURL.path)")
            print("Staged files:")

            for filename in files.sorted() {
                let fileURL = scriptsURL.appendingPathComponent(filename)

                let attributes = try FileManager.default.attributesOfItem(
                    atPath: fileURL.path
                )

                let permissions = attributes[.posixPermissions] as? NSNumber

                let permissionText = permissions.map {
                    String($0.intValue, radix: 8)
                } ?? "Unknown"

                print("  \(filename) - Permissions: \(permissionText)")
            }

            status = .success(
                "Script staging completed successfully."
            )
        } catch {
            status = .error(
                error.localizedDescription
            )
        }

        // Remove the temporary directory after testing
        if let stagingURL {
            do {
                try ScriptStagingService.removeStagingDirectory(
                    at: stagingURL
                )

                print("Temporary staging directory removed.")
            } catch {
                status = .error(
                    "Staging cleanup failed: \(error.localizedDescription)"
                )
            }
        }
    }
    
    func status(for section: ScriptPackageSection) -> SectionStatus {
        switch section {
        case .preinstall:
            return preinstallStatus
        case .postinstall:
            return postinstallStatus
        case .supportingFiles:
            return supportingFilesStatus
        case .packageInformation:
            return packageInformationStatus
        }
    }
    
    // MARK: - Section Messages
    
    func setSectionMessage(_ message: PackageStatus, for section: ScriptPackageSection) {
        sectionMessages[section] = message
    }
    
    func clearSectionMessage(for section: ScriptPackageSection) {
        sectionMessages.removeValue(forKey: section)
    }
    
    // MARK: - Package Building
    
    func buildPackage(destinationURL: URL) {
        guard !isBuilding else {
            return
        }
        
        guard preinstallScript != nil || postinstallScript != nil else {
            status = .error(
                "Select at least one preinstall or postinstall script."
            )
            
            return
        }
        
        guard isPackageInformationValid else {
            status = .error(
                "Please correct the package information before building."
            )
            
            return
        }
        
        isBuilding = true
        BuildActivity.shared.isBuilding = true
        
        completedPackageURL = nil
        status = .information("Building script package...")
        
        // Capture the current selections
        let preinstall = preinstallScript
        let postinstall = postinstallScript
        let files = supportingFiles
        let identifier = packageIdentifier
        let version = packageVersion
        
        Task {
            defer {
                isBuilding = false
                BuildActivity.shared.isBuilding = false
            }
            
            do {
                let output = try await ScriptPackageService.buildPackage(
                    preinstall: preinstall,
                    postinstall: postinstall,
                    supportingFiles: files,
                    identifier: identifier,
                    version: version,
                    destinationURL: destinationURL
                )
                
                completedPackageURL = destinationURL
                
                status = .success(
                    "Script package created successfully!"
                )
                
                print(output)
            } catch {
                status = .error(error.localizedDescription)
            }
        }
    }
    
    // MARK: - Save Panel

    func showSavePanel() {
        guard !isBuilding else {
            return
        }

        guard preinstallScript != nil || postinstallScript != nil else {
            status = .error(
                "Select at least one installation script."
            )

            return
        }

        guard isPackageInformationValid else {
            status = .error(
                "Please correct the package information."
            )

            return
        }

        let safeName = packageName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "")

        let filename = "\(safeName)_\(packageVersion).pkg"

        let panel = NSSavePanel()

        panel.title = "Save Script Package"
        panel.message = "Choose where to save the installer package."
        panel.nameFieldStringValue = filename
        panel.allowedContentTypes = [
            UTType(filenameExtension: "pkg")!
        ]
        panel.canCreateDirectories = true

        // Use configured default folder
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

        // Reuse existing overwrite protection
        let validator = SavePanelValidator()
        panel.delegate = validator

        if panel.runModal() == .OK,
           let destinationURL = panel.url {
            buildPackage(destinationURL: destinationURL)
        }
    }
    
    // MARK: - Finder

    func showInFinder() {
        guard let completedPackageURL else {
            return
        }

        NSWorkspace.shared.activateFileViewerSelecting(
            [completedPackageURL]
        )
    }
    
    func resetCompletedPackage() {
        completedPackageURL = nil
    }
}
