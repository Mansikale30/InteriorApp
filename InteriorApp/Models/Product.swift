


import Foundation
import FirebaseFirestore

struct Product: Identifiable, Codable {
    @DocumentID var id: String?
    var productId: String
    var name: String
    var description: String
    var price: Double
    var discount: Int
    var imageUrl: String
    var categories: String
    var rating: Int
    var instock: Bool
    
    enum CodingKeys: String, CodingKey {
        case id
        case productId
        case name
        case description
        case price
        case discount
        case imageUrl
        case categories
        case rating
        case instock
    }
    
    // Custom initializer to ensure productId is never nil
    init(id: String? = nil, productId: String, name: String, description: String, price: Double, discount: Int, imageUrl: String, categories: String, rating: Int, instock: Bool) {
        self.id = id ?? productId // Use productId as fallback for id
        self.productId = productId
        self.name = name
        self.description = description
        self.price = price
        self.discount = discount
        self.imageUrl = imageUrl
        self.categories = categories
        self.rating = rating
        self.instock = instock
    }
}
