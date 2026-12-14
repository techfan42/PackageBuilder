//
//  SavePanelValidator.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/11/26.
//
//

import AppKit
import Foundation

@MainActor
final class SavePanelValidator: NSObject, NSOpenSavePanelDelegate {
    func panel(_ sender: Any, validate url: URL) throws {
        guard !FileManager.default.fileExists(
            atPath: url.path
        ) else {
            throw NSError(
                domain: "PackageBuilder.SavePanel",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "A package with this name already exists.",
                    NSLocalizedRecoverySuggestionErrorKey:
                        "Please enter a different filename."
                ]
            )
        }
    }
}
