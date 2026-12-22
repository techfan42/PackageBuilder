import Combine
import Foundation

@MainActor
final class BuildActivity: ObservableObject {
    static let shared = BuildActivity()
    
    @Published var isBuilding = false
    
    private init() {}
}
