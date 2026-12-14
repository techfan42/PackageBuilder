//
//  WindowCloseCoordinator.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/14/26.
//
//

import AppKit
import SwiftUI

@MainActor
final class WindowCloseCoordinator: NSObject, NSWindowDelegate {
    static let shared = WindowCloseCoordinator()

    private override init() {
        super.init()
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        guard BuildActivity.shared.isBuilding else {
            return true
        }

        let alert = NSAlert()

        alert.messageText = "Quit Package Builder?"

        alert.informativeText = """
        A package is currently being built.

        Quitting now may interrupt the build and leave an incomplete installer package.
        """

        alert.alertStyle = .warning

        alert.addButton(withTitle: "Continue Building")
        alert.addButton(withTitle: "Quit Anyway")

        return alert.runModal() == .alertSecondButtonReturn
    }
}
