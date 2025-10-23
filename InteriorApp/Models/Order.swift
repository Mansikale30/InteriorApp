import Foundation
import FirebaseFirestore

struct Order: Identifiable, Codable {
    @DocumentID var id: String?
    var orderId: String
    var userId: String
    var total: Double
    var subTotal: Double
    var shippingFee: Double
    var status: String
    var paymentMethod: String
    @ServerTimestamp var createdAt: Date?
    var deliveryDate: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case orderId
        case userId
        case total
        case subTotal
        case shippingFee
        case status
        case paymentMethod
        case createdAt
        case deliveryDate
    }
}
