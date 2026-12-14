//
//  PackageBuilderService.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/11/26.
//
//

import Foundation

struct PackageBuilderService {
    static func buildPackage(
        sourceURL: URL,
        destinationURL: URL
    ) async throws -> String {
        return try await Task.detached {
            // Access security-scoped resources if available
            let sourceAccess = sourceURL.startAccessingSecurityScopedResource()
            let outputAccess = destinationURL.startAccessingSecurityScopedResource()

            defer {
                if sourceAccess {
                    sourceURL.stopAccessingSecurityScopedResource()
                }

                if outputAccess {
                    destinationURL.stopAccessingSecurityScopedResource()
                }
            }
            
            // Prevent overwriting an existing package
            guard !FileManager.default.fileExists(
                atPath: destinationURL.path
            ) else {
                throw PackageBuilderError.packageAlreadyExists
            }

            // Configure pkgbuild
            let process = Process()

            process.executableURL = URL(
                fileURLWithPath: "/usr/bin/pkgbuild"
            )

            process.arguments = [
                "--install-location",
                "/Applications",
                "--component",
                sourceURL.path,
                destinationURL.path
            ]

            // Capture command output
            let outputPipe = Pipe()

            process.standardOutput = outputPipe
            process.standardError = outputPipe

            // Execute pkgbuild
            try process.run()

            let outputData = outputPipe
                .fileHandleForReading
                .readDataToEndOfFile()

            process.waitUntilExit()

            let output = String(
                data: outputData,
                encoding: .utf8
            ) ?? ""

            // Check whether pkgbuild succeeded
            guard process.terminationStatus == 0 else {
                throw PackageBuilderError.buildFailed(
                    exitCode: process.terminationStatus,
                    output: output
                )
            }

            return output

        }.value
    }
    
    enum PackageBuilderError: LocalizedError {
        case packageAlreadyExists
        case buildFailed(exitCode: Int32, output: String)

        var errorDescription: String? {
            switch self {
            case .packageAlreadyExists:
                return "A package already exists at the selected destination."

            case .buildFailed(let exitCode, let output):
                return """
                Package build failed with exit code \(exitCode).

                \(output)
                """
            }
        }
    }
}
