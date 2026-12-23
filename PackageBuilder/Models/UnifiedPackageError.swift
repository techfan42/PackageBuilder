import Foundation

enum UnifiedPackageError: LocalizedError {
    case invalidConfiguration
    case invalidPackageInformation
    case invalidApplication

    var errorDescription: String? {
        switch self {
        case .invalidConfiguration:
            return """
            The package configuration is incomplete.

            Select an application or at least one installation script.
            Supporting files require an installation script.
            """

        case .invalidPackageInformation:
            return """
            Please enter a valid package name, identifier, and version.
            """

        case .invalidApplication:
            return """
            The selected application is no longer valid or accessible.
            """
        }
    }
}
