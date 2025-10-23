


import Foundation
import FirebaseFirestore

struct WishlistItem: Identifiable, Codable {
    @DocumentID var id: String?
    var productId: String
    var userId: String
    var addedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case productId
        case userId
        case addedAt
    }
}
