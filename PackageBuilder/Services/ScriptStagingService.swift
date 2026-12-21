//
//  ScriptStagingService.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/21/26.
//

import Foundation

struct ScriptStagingService {
    // MARK: - Create Staging Directory
    static func createStagingDirectory(
        preinstall: URL?,
        postinstall: URL?,
        supportingFiles: [URL]
    ) throws -> URL {
        let fileManager = FileManager.default

        // Require at least one installation script
        guard preinstall != nil || postinstall != nil else {
            throw ScriptStagingError.noInstallationScripts
        }

        // Create a unique temporary directory
        let stagingURL = fileManager.temporaryDirectory
            .appendingPathComponent(
                "PackageBuilder-\(UUID().uuidString)",
                isDirectory: true
            )

        let scriptsURL = stagingURL.appendingPathComponent(
            "Scripts",
            isDirectory: true
        )

        try fileManager.createDirectory(
            at: scriptsURL,
            withIntermediateDirectories: true
        )

        // Clean up if staging fails partway through
        do {
            // Stage preinstall
            if let preinstall {
                try copyScript(
                    from: preinstall,
                    to: scriptsURL.appendingPathComponent("preinstall")
                )
            }

            // Stage postinstall
            if let postinstall {
                try copyScript(
                    from: postinstall,
                    to: scriptsURL.appendingPathComponent("postinstall")
                )
            }

            // Stage supporting files
            for file in supportingFiles {
                let filename = file.lastPathComponent

                // Prevent reserved filenames
                guard filename.lowercased() != "preinstall",
                      filename.lowercased() != "postinstall" else {
                    throw ScriptStagingError.reservedFilename(filename)
                }

                let destination = scriptsURL.appendingPathComponent(
                    filename
                )

                // Prevent filename conflicts
                let existingNames = try fileManager.contentsOfDirectory(
                    atPath: scriptsURL.path
                )

                guard !existingNames.contains(where: {
                    $0.lowercased() == filename.lowercased()
                }) else {
                    throw ScriptStagingError.duplicateFilename(filename)
                }

                try validateRegularFile(file)

                try fileManager.copyItem(
                    at: file,
                    to: destination
                )
            }

            return stagingURL

        } catch {
            try? fileManager.removeItem(at: stagingURL)
            throw error
        }
    }

    // MARK: - Copy Installation Script
    private static func copyScript(
        from source: URL,
        to destination: URL
    ) throws {
        let fileManager = FileManager.default

        try validateRegularFile(source)

        // Copy without modifying the original
        try fileManager.copyItem(
            at: source,
            to: destination
        )

        // Make the staged script executable
        try fileManager.setAttributes(
            [.posixPermissions: 0o755],
            ofItemAtPath: destination.path
        )
    }

    // MARK: - Validate Source File
    private static func validateRegularFile(_ url: URL) throws {
        let values = try url.resourceValues(
            forKeys: [.isRegularFileKey, .isSymbolicLinkKey]
        )

        guard values.isRegularFile == true,
              values.isSymbolicLink != true else {
            throw ScriptStagingError.invalidSourceFile(
                url.lastPathComponent
            )
        }
    }

    // MARK: - Cleanup
    static func removeStagingDirectory(
        at url: URL
    ) throws {
        try FileManager.default.removeItem(at: url)
    }
}
