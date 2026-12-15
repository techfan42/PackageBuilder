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
    @Published var status: PackageStatus = .idle
    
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
        var isDirectory: ObjCBool = false
        
        guard FileManager.default.fileExists(
            atPath: url.path(),
            isDirectory: &isDirectory
        ), !isDirectory.boolValue else {
            status = .error("Please select a valid script file.")
            return
        }
        
        switch type {
        case .preinstall:
            preinstallScript = url
        case .postinstall:
            postinstallScript = url
        }
        
        status = .information("\(type.title) script selected.")
    }
    
    func removeScript(for type: ScriptType) {
        switch type {
        case .preinstall:
            preinstallScript = nil
        case .postinstall:
            postinstallScript = nil
        }
        
        status = .idle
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
}
