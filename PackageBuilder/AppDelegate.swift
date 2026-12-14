//
//  AppDelegate.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/14/26.
//
//

import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

    // MARK: - Application Lifecycle
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }

    // MARK: - Quit Confirmation
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard BuildActivity.shared.isBuilding else {
            return .terminateNow
        }

        return confirmQuit() ? .terminateNow : .terminateCancel
    }

    // MARK: - Confirmation Dialog
    private func confirmQuit() -> Bool {
        let alert = NSAlert()

        alert.messageText = "Quit Package Builder?"

        alert.informativeText = """
        A package is currently being built.

        Quitting now may interrupt the build and leave an incomplete installer package.
        """

        alert.alertStyle = .warning

        alert.addButton(withTitle: "Continue Building")
        alert.addButton(withTitle: "Quit Anyway")

        let response = alert.runModal()

        return response == .alertSecondButtonReturn
    }
}
