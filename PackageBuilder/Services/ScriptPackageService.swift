//
//  ScriptPackageService.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/22/26.
//

import Foundation

struct ScriptPackageService {
    static func buildPackage(
        preinstall: URL?,
        postinstall: URL?,
        supportingFiles: [URL],
        identifier: String,
        version: String,
        destinationURL: URL
    ) async throws -> String {
        try await Task.detached {
            // Prevent overwriting existing packages
            guard !FileManager.default.fileExists(
                atPath: destinationURL.path
            ) else {
                throw PackageBuilderError.packageAlreadyExists
            }
            
            // Create the temporary staging directory
            let stagingURL = try await ScriptStagingService.createStagingDirectory(
                preinstall: preinstall,
                postinstall: postinstall,
                supportingFiles: supportingFiles
            )
            
            // Always attempt cleanup
            defer {
                do {
                    try await ScriptStagingService.removeStagingDirectory(
                        at: stagingURL
                    )
                } catch {
                    print("Staging cleanup failed: \(error.localizedDescription)")
                }
            }
            
            let scriptsURL = stagingURL.appendingPathComponent(
                "Scripts",
                isDirectory: true
            )
            
            // Configure pkgbuild
            let process = Process()
            
            process.executableURL = URL(
                fileURLWithPath: "/usr/bin/pkgbuild"
            )
            
            process.arguments = [
                "--nopayload",
                "--scripts",
                scriptsURL.path,
                "--identifier",
                identifier,
                "--version",
                version,
                destinationURL.path
            ]
            
            // Capture command output
            let outputPipe = Pipe()
            
            process.standardOutput = outputPipe
            process.standardError = outputPipe
            
            // Run pkgbuild
            try process.run()
            
            let outputData = outputPipe
                .fileHandleForReading
                .readDataToEndOfFile()
            
            process.waitUntilExit()
            
            let output = String(
                data: outputData,
                encoding: .utf8
            ) ?? ""
            
            guard process.terminationStatus == 0 else {
                throw PackageBuilderError.buildFailed(
                    exitCode: process.terminationStatus,
                    output: output
                )
            }
            
            return output
        }.value
    }
}
