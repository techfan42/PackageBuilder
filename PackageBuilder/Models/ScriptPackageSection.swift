//
//  ScriptPackageSection.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/22/26.
//

import Foundation

enum ScriptPackageSection: String, CaseIterable, Hashable {
    case preinstall = "Preinstall Script"
    case postinstall = "Postinstall Script"
    case supportingFiles = "Supporting Files"
    case packageInformation = "Package Information"
    
    var icon: String {
        switch self {
        case .preinstall:
            return "arrow.down.doc"
        case .postinstall:
            return "arrow.up.doc"
        case .supportingFiles:
            return "doc.on.doc"
        case .packageInformation:
            return "shippingbox"
        }
    }
}
