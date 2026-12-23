import Foundation

enum UnifiedPackageSection: String, CaseIterable, Hashable {
    case application = "Application"
    case preinstall = "Preinstall Script"
    case postinstall = "Postinstall Script"
    case supportingFiles = "Supporting Files"
    case packageInformation = "Package Information"
    
    var icon: String {
        switch self {
        case .application:
            return "app.badge"
            
        case .preinstall:
            return "arrow.down.doc"
            
        case .postinstall:
            return "arrow.up.doc"
            
        case .supportingFiles:
            return "doc.on.doc"
            
        case .packageInformation:
            return "shippingbox"
        }
    }
}
