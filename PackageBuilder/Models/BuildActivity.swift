//
//  BuildActivity.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/14/26.
//
//

import Combine
import Foundation

@MainActor
final class BuildActivity: ObservableObject {
    static let shared = BuildActivity()
    
    @Published var isBuilding = false
    
    private init() {}
}
