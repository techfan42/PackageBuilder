//
//  ApplicationValidator.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/11/26.
//
//

import Foundation

struct ApplicationValidator {
    static func isValidApplication(_ url: URL) -> Bool {
        // Verify the .app extension
        guard url.pathExtension.lowercased() == "app" else {
            return false
        }

        // Verify the application is a directory
        var isDirectory: ObjCBool = false

        guard FileManager.default.fileExists(
            atPath: url.path,
            isDirectory: &isDirectory
        ), isDirectory.boolValue else {
            return false
        }

        // Verify the application contains Info.plist
        let infoPlistURL = url.appendingPathComponent(
            "Contents/Info.plist"
        )

        guard FileManager.default.fileExists(
            atPath: infoPlistURL.path
        ) else {
            return false
        }

        return true
    }
    
    static func applicationVersion(_ url: URL) -> String? {
        guard let bundle = Bundle(url: url) else {
            return nil
        }
        
        return bundle.object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String
    }
}
