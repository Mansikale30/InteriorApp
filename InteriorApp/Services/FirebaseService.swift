import Foundation
import FirebaseAuth
import FirebaseFirestore
import Combine

class FirebaseService {
    static let shared = FirebaseService()
    private let db = Firestore.firestore()
    
    private init() {}
    
    // MARK: - Authentication
    
    func signUp(email: String, password: String, username: String, completion: @escaping (Result<String, Error>) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let userId = result?.user.uid else {
                completion(.failure(NSError(domain: "FirebaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "User ID not found"])))
                return
            }
            
            let userData: [String: Any] = [
                "userId": userId,
                "username": username,
                "email": email,
                "password": password,
                "createdAt": Timestamp(date: Date())
            ]
            
            self?.db.collection("user").document(userId).setData(userData) { error in
                if let error = error {
                    completion(.failure(error))
                } else {
                    completion(.success(userId))
                }
            }
        }
    }
    
    func signIn(email: String, password: String, completion: @escaping (Result<String, Error>) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let userId = result?.user.uid else {
                completion(.failure(NSError(domain: "FirebaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "User ID not found"])))
                return
            }
            
            completion(.success(userId))
        }
    }
    
    func signOut() throws {
        try Auth.auth().signOut()
    }
    
    func getCurrentUserId() -> String? {
        return Auth.auth().currentUser?.uid
    }
    
    // MARK: - User Operations
    
    func fetchUser(userId: String, completion: @escaping (Result<User, Error>) -> Void) {
        db.collection("user").document(userId).getDocument { snapshot, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let snapshot = snapshot, snapshot.exists else {
                completion(.failure(NSError(domain: "FirebaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "User data not found"])))
                return
            }
            
            do {
                let user = try snapshot.data(as: User.self)
                completion(.success(user))
            } catch {
                completion(.failure(error))
            }
        }
    }
    
    func updateUser(userId: String, data: [String: Any], completion: @escaping (Result<Void, Error>) -> Void) {
        db.collection("user").document(userId).updateData(data) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    // MARK: - Product Operations
    
    func fetchProducts(category: String? = nil, completion: @escaping (Result<[Product], Error>) -> Void) {
        var query: Query = db.collection("products")
        
        if let category = category, category != "All" {
            query = query.whereField("categories", isEqualTo: category)
        }
        
        query.getDocuments { snapshot, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let documents = snapshot?.documents else {
                completion(.success([]))
                return
            }
            
            let products = documents.compactMap { doc -> Product? in
                try? doc.data(as: Product.self)
            }
            
            completion(.success(products))
        }
    }
    
    func fetchProduct(productId: String, completion: @escaping (Result<Product, Error>) -> Void) {
        db.collection("products")
            .whereField("productId", isEqualTo: productId)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let document = snapshot?.documents.first,
                      let product = try? document.data(as: Product.self) else {
                    completion(.failure(NSError(domain: "FirebaseService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Product not found"])))
                    return
                }
                
                completion(.success(product))
            }
    }
    
    // MARK: - Cart Operations
    
    func fetchCart(userId: String, completion: @escaping (Result<[CartItem], Error>) -> Void) {
        db.collection("carts")
            .whereField("userId", isEqualTo: userId)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(.success([]))
                    return
                }
                
                let cartItems = documents.compactMap { doc -> CartItem? in
                    try? doc.data(as: CartItem.self)
                }
                
                completion(.success(cartItems))
            }
    }
    
    func addToCart(userId: String, productId: String, quantity: Int, completion: @escaping (Result<Void, Error>) -> Void) {
        let cartData: [String: Any] = [
            "userId": userId,
            "productId": productId,
            "quantity": quantity,
            "addedAt": Timestamp(date: Date())
        ]
        
        db.collection("carts").addDocument(data: cartData) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    func updateCartQuantity(cartItemId: String, quantity: Int, completion: @escaping (Result<Void, Error>) -> Void) {
        db.collection("carts").document(cartItemId).updateData(["quantity": quantity]) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    func removeFromCart(cartItemId: String, completion: @escaping (Result<Void, Error>) -> Void) {
        db.collection("carts").document(cartItemId).delete { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    // MARK: - Wishlist Operations
    
    func fetchWishlist(userId: String, completion: @escaping (Result<[WishlistItem], Error>) -> Void) {
        db.collection("wishlist")
            .whereField("userId", isEqualTo: userId)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(.success([]))
                    return
                }
                
                let wishlistItems = documents.compactMap { doc -> WishlistItem? in
                    try? doc.data(as: WishlistItem.self)
                }
                
                completion(.success(wishlistItems))
            }
    }
    
    func addToWishlist(userId: String, productId: String, completion: @escaping (Result<Void, Error>) -> Void) {
        let wishlistData: [String: Any] = [
            "userId": userId,
            "productId": productId,
            "addedAt": Timestamp(date: Date())
        ]
        
        db.collection("wishlist").addDocument(data: wishlistData) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    func removeFromWishlist(wishlistItemId: String, completion: @escaping (Result<Void, Error>) -> Void) {
        db.collection("wishlist").document(wishlistItemId).delete { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    // MARK: - Order Operations
    
    func createOrder(userId: String, items: [[String: Any]], subtotal: Double, shippingFee: Double, total: Double, paymentMethod: String, completion: @escaping (Result<String, Error>) -> Void) {
        let orderId = UUID().uuidString
        
        let orderData: [String: Any] = [
            "orderId": orderId,
            "userId": userId,
            "items": items,
            "subTotal": subtotal,
            "shippingFee": shippingFee,
            "total": total,
            "status": "done",
            "paymentMethod": paymentMethod,
            "createdAt": Timestamp(date: Date()),
            "deliveryDate": Timestamp(date: Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date())
        ]
        
        db.collection("orders").addDocument(data: orderData) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(orderId))
            }
        }
    }
    
    func fetchOrders(userId: String, completion: @escaping (Result<[Order], Error>) -> Void) {
        db.collection("orders")
            .whereField("userId", isEqualTo: userId)
            .order(by: "createdAt", descending: true)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(.success([]))
                    return
                }
                
                let orders = documents.compactMap { doc -> Order? in
                    try? doc.data(as: Order.self)
                }
                
                completion(.success(orders))
            }
    }
}
