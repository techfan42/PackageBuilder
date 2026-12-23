import Foundation

struct UnifiedPackageService {
    static func buildPackage(
        configuration: PackageConfiguration,
        destinationURL: URL
    ) async throws -> String {
        try await Task.detached(priority: .userInitiated) {
            let fileManager = FileManager.default

            // MARK: - Validate Configuration
            guard let buildType = await configuration.buildType,
                  await configuration.isBuildable else {
                throw UnifiedPackageError.invalidConfiguration
            }

            let packageName = configuration.packageName
                .trimmingCharacters(in: .whitespacesAndNewlines)

            guard !packageName.isEmpty,
                  await PackageInformationValidator.isValidIdentifier(
                    configuration.packageIdentifier
                  ),
                  await PackageInformationValidator.isValidVersion(
                    configuration.packageVersion
                  ) else {
                throw UnifiedPackageError.invalidPackageInformation
            }

            // MARK: - Prevent Overwriting
            guard !fileManager.fileExists(
                atPath: destinationURL.path
            ) else {
                throw PackageBuilderError.packageAlreadyExists
            }

            // MARK: - Validate Application
            if let applicationURL = configuration.applicationURL {
                guard await ApplicationValidator.isValidApplication(
                    applicationURL
                ) else {
                    throw UnifiedPackageError.invalidApplication
                }
            }

            // MARK: - Stage Scripts
            var stagingURL: URL?

            defer {
                if let stagingURL {
                    do {
                        try ScriptStagingService.removeStagingDirectory(
                            at: stagingURL
                        )
                    } catch {
                        print(
                            "Staging cleanup failed: \(error.localizedDescription)"
                        )
                    }
                }
            }

            switch buildType {
            case .applicationWithScripts, .scriptsOnly:
                stagingURL = try await ScriptStagingService.createStagingDirectory(
                    preinstall: configuration.preinstallScript,
                    postinstall: configuration.postinstallScript,
                    supportingFiles: configuration.supportingFiles
                )
            case .application:
                break
            }

            // MARK: - Configure pkgbuild
            let process = Process()

            process.executableURL = URL(
                fileURLWithPath: "/usr/bin/pkgbuild"
            )

            var arguments: [String] = []

            switch buildType {
            case .application:
                guard let applicationURL = configuration.applicationURL else {
                    throw UnifiedPackageError.invalidConfiguration
                }

                arguments += [
                    "--install-location",
                    "/Applications",
                    "--component",
                    applicationURL.path
                ]

            case .applicationWithScripts:
                guard let applicationURL = configuration.applicationURL,
                      let stagingURL else {
                    throw UnifiedPackageError.invalidConfiguration
                }

                let scriptsURL = stagingURL.appendingPathComponent(
                    "Scripts",
                    isDirectory: true
                )

                arguments += [
                    "--install-location",
                    "/Applications",
                    "--component",
                    applicationURL.path,
                    "--scripts",
                    scriptsURL.path
                ]

            case .scriptsOnly:
                guard let stagingURL else {
                    throw UnifiedPackageError.invalidConfiguration
                }

                let scriptsURL = stagingURL.appendingPathComponent(
                    "Scripts",
                    isDirectory: true
                )

                arguments += [
                    "--nopayload",
                    "--scripts",
                    scriptsURL.path
                ]
            }

            // MARK: - Package Metadata
            arguments += [
                "--identifier",
                configuration.packageIdentifier,
                "--version",
                configuration.packageVersion,
                destinationURL.path
            ]

            process.arguments = arguments

            // MARK: - Capture Output
            let outputPipe = Pipe()

            process.standardOutput = outputPipe
            process.standardError = outputPipe

            // MARK: - Execute pkgbuild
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
