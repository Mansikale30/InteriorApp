import Foundation
import FirebaseFirestore

struct User: Identifiable, Codable {
    @DocumentID var id: String?
    var userId: String
    var username: String
    var email: String
    var password: String
    @ServerTimestamp var createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId
        case username
        case email
        case password
        case createdAt
    }
}
