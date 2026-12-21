//
//  PackageInformationValidator.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/21/26.
//

import Foundation

struct PackageInformationValidator {
    static func isValidIdentifier(_ identifier: String) -> Bool {
        let pattern = #"^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$"#
        
        return identifier.range(
            of: pattern,
            options: .regularExpression
        ) != nil
    }
    
    static func isValidVersion(_ version: String) -> Bool {
        let pattern = #"^[0-9]+(\.[0-9]+)*$"#
        
        return version.range(
            of: pattern,
            options: .regularExpression
        ) != nil
    }
}
