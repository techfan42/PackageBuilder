//
//  PackageBuilderError.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/22/26.
//

import Foundation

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
