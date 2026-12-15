import Foundation

// Local integrity metadata, not a trusted timestamp or identity proof.
struct SigningEvent: Codable, Sendable {
    let documentID: UUID
    let originalHash: String
    let finalizedHash: String
    let confirmedAt: Date
    let intentVersion: String
}
