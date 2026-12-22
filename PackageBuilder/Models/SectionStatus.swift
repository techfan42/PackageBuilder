import SwiftUI

enum SectionStatus {
    case incomplete
    case optional
    case complete
    
    var color: Color {
        switch self {
        case .incomplete:
            return .red
        case .optional:
            return .gray
        case .complete:
            return .green
        }
    }
}
