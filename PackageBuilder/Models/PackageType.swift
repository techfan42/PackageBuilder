//
//  PackageType.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/14/26.
//
//

import Foundation

enum PackageType: String, CaseIterable, Hashable {
    case application = "Application Package"
    case script = "Script Package"
    case files = "File Distribution"
    
    var description: String {
        switch self {
        case .application:
            return "Package a macOS application into an installer."
            
        case .script:
            return "Create a payload-free package that executes scripts."
            
        case .files:
            return "Install files and folders into specified locations."
        }
    }
    
    var icon: String {
        switch self {
        case .application:
            return "app.badge"
            
        case .script:
            return "terminal"
            
        case .files:
            return "folder.badge.gearshape"
        }
    }
    
    var isAvailable: Bool {
        self == .application || self == .script
    }
}
