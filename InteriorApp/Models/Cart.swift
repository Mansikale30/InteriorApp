


import Foundation
import FirebaseFirestore

struct CartItem: Identifiable, Codable {
    @DocumentID var id: String?
    var productId: String
    var userId: String
    var quantity: Int
    var addedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case productId
        case userId
        case quantity
        case addedAt
    }
}
