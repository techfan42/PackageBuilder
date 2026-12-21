//
//  ScriptStagingError.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/21/26.
//

import Foundation

enum ScriptStagingError: LocalizedError {
    case noInstallationScripts
    case invalidSourceFile(String)
    case reservedFilename(String)
    case duplicateFilename(String)
    
    var errorDescription: String? {
        switch self {
        case .noInstallationScripts:
            return "Select at least one preinstall or postinstall script."
            
        case .invalidSourceFile(let filename):
            return "The selected file is not a vaild regular file: \(filename)"
            
        case .reservedFilename(let filename):
            return "The filenmame '\(filename)' is reserved for installation scripts."
            
        case .duplicateFilename(let filename):
            return "A file named '\(filename)' already exists in the staging directory."
        }
    }
}
