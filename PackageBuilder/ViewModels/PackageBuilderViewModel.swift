//
//  PackageBuilderViewModel.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/11/26.
//
//

import AppKit
import Combine
import Foundation
import UniformTypeIdentifiers

@MainActor
final class PackageBuilderViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var completedPackageURL: URL?
    @Published var destinationURL: URL?
    @Published var isBuilding = false
    @Published var isTargeted = false
    @Published var selectedApp: URL?
    @Published var status: PackageStatus = .idle
    
    // MARK: - Application Selection
    func selectApplication(_ url: URL) {
        guard !isBuilding else {
            return
        }
        
        destinationURL = nil
        completedPackageURL = nil
        
        if ApplicationValidator.isValidApplication(url) {
            selectedApp = url
            status = .information("Valid application selected.")
        } else {
            selectedApp = nil
            status = .error("Please drop a vaild macOS application.")
        }
    }
    
    // MARK: - Save Panel
    func showSavePanel() {
        guard let selectedApp, !isBuilding else {
            return
        }

        let appName = selectedApp
            .deletingPathExtension()
            .lastPathComponent
            .replacingOccurrences(of: " ", with: "")

        let version = ApplicationValidator.applicationVersion(selectedApp)
        
        let packageName: String
        
        if let version, !version.isEmpty {
            packageName = "\(appName)_\(version).pkg"
        } else {
            packageName = "\(appName).pkg"
        }

        let panel = NSSavePanel()

        panel.title = "Save Installer Package"
        panel.message = "Choose where to save the installer package."
        panel.nameFieldStringValue = packageName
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

        panel.allowedContentTypes = [UTType(filenameExtension: "pkg")!]
        panel.canCreateDirectories = true

        // Validate the destination before closing
        let validator = SavePanelValidator()
        panel.delegate = validator

        if panel.runModal() == .OK {
            guard let url = panel.url else {
                return
            }

            destinationURL = url
            buildPackage()
        }
    }
    
    // MARK: - Package Building
    func buildPackage() {
        guard let selectedApp,
              let destinationURL,
              !isBuilding else {
            return
        }
        
        isBuilding = true
        BuildActivity.shared.isBuilding = true
        completedPackageURL = nil
        status = .information("Building package...")
        
        Task {
            do {
                let output = try await PackageBuilderService.buildPackage(
                    sourceURL: selectedApp,
                    destinationURL: destinationURL
                )
                
                completedPackageURL = destinationURL
                
                status = .success("Package created successfully!")
                
                print(output)
            } catch {
                status = .error(error.localizedDescription)
            }
            
            isBuilding = false
            BuildActivity.shared.isBuilding = false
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
}
