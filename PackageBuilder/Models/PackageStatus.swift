//
//  PackageStatus.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/11/26.
//
//

import SwiftUI

enum PackageStatus {
    case idle
    case information(String)
    case success(String)
    case error(String)
    
    var message: String {
        switch self {
        case .idle:
            return ""
        
        case .information(let message):
            return message
        
        case .success(let message):
            return message
        
        case .error(let message):
            return message
        }
    }
    
    var color: Color {
        switch self {
        case .idle:
            return .secondary
            
        case .information:
            return .blue
            
        case .success:
            return .green
            
        case .error:
            return .red
        }
    }
}
