import Foundation
import SwiftData

@Model final class DocumentRecord {
    @Attribute(.unique) var id: UUID
    var name: String
    var createdAt: Date
    var originalHash: String
    init(id: UUID, name: String, originalHash: String) {
        self.id = id
        self.name = name
        self.originalHash = originalHash
        self.createdAt = Date()
    }
}
