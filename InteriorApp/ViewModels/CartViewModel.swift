


import Foundation
import FirebaseAuth
import FirebaseFirestore
import Combine

class CartViewModel: ObservableObject {
    @Published var cartItems: [CartItem] = []
    @Published var products: [String: Product] = [:]
    @Published var isLoading = false
    @Published var errorMessage = ""
    
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    var subtotal: Double {
        cartItems.reduce(0) { total, item in
            guard let product = products[item.productId] else { return total }
            let discountedPrice = product.price * Double(100 - product.discount) / 100
            return total + (discountedPrice * Double(item.quantity))
        }
    }
    
    var shippingFee: Double {
        return subtotal > 0 ? 100 : 0
    }
    
    var total: Double {
        return subtotal + shippingFee
    }
    
    deinit {
        listener?.remove()
    }
    
    func fetchCart() {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ No user logged in")
            loadCartFromUserDefaults()
            return
        }
        
        print("✅ Fetching cart for user: \(userId)")
        isLoading = true
        
        // Real-time listener
        listener = db.collection("carts")
            .whereField("userId", isEqualTo: userId)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                self.isLoading = false
                
                if let error = error {
                    print("❌ Cart fetch error: \(error.localizedDescription)")
                    self.errorMessage = error.localizedDescription
                    self.loadCartFromUserDefaults()
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("⚠️ No cart documents found")
                    self.cartItems = []
                    self.loadCartFromUserDefaults()
                    return
                }
                
                print("✅ Found \(documents.count) cart items")
                
                self.cartItems = documents.compactMap { doc -> CartItem? in
                    var item = try? doc.data(as: CartItem.self)
                    item?.id = doc.documentID
                    return item
                }
                
                self.saveCartToUserDefaults()
                self.fetchProductDetails()
            }
    }
    
    func fetchProductDetails() {
        let productIds = cartItems.map { $0.productId }
        
        for productId in productIds {
            // Check if already loaded
            if products[productId] != nil {
                continue
            }
            
            db.collection("products")
                .whereField("productId", isEqualTo: productId)
                .getDocuments { [weak self] snapshot, error in
                    guard let self = self else { return }
                    
                    if let error = error {
                        print("❌ Error fetching product \(productId): \(error)")
                        return
                    }
                    
                    guard let document = snapshot?.documents.first,
                          let product = try? document.data(as: Product.self) else {
                        print("❌ Product not found: \(productId)")
                        return
                    }
                    
                    print("✅ Loaded product: \(product.name)")
                    self.products[productId] = product
                }
        }
    }
    
    func addToCart(productId: String) {
        print("🛒 === ADD TO CART START ===")
        print("🛒 Product ID: \(productId)")
        
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ No user logged in")
            print("💾 Saving to UserDefaults instead")
            addToLocalCart(productId: productId)
            
            // Create dummy cart item for immediate UI update
            let dummyItem = CartItem(
                id: UUID().uuidString,
                productId: productId,
                userId: "local",
                quantity: 1,
                addedAt: Date()
            )
            self.cartItems.append(dummyItem)
            print("✅ Added to local cart and UI")
            return
        }
        
        print("✅ User ID: \(userId)")
        
        // Check if item already exists
        if let existingItem = cartItems.first(where: { $0.productId == productId }) {
            print("ℹ️ Item already in cart, updating quantity")
            if let itemId = existingItem.id {
                updateQuantity(itemId: itemId, quantity: existingItem.quantity + 1)
            }
            return
        }
        
        let cartData: [String: Any] = [
            "productId": productId,
            "userId": userId,
            "quantity": 1,
            "addedAt": Timestamp(date: Date())
        ]
        
        print("📤 Sending to Firebase...")
        
        db.collection("carts").addDocument(data: cartData) { [weak self] error in
            if let error = error {
                print("❌ Firebase Error: \(error.localizedDescription)")
                self?.errorMessage = error.localizedDescription
                self?.addToLocalCart(productId: productId)
            } else {
                print("✅ SUCCESS! Added to Firebase cart")
                print("🛒 === ADD TO CART END ===")
            }
        }
    }

    
    func updateQuantity(itemId: String, quantity: Int) {
        if quantity <= 0 {
            removeFromCart(itemId: itemId)
            return
        }
        
        print("🔄 Updating quantity for \(itemId) to \(quantity)")
        
        db.collection("carts").document(itemId).updateData([
            "quantity": quantity
        ]) { [weak self] error in
            if let error = error {
                print("❌ Failed to update quantity: \(error)")
                self?.errorMessage = error.localizedDescription
            } else {
                print("✅ Quantity updated")
            }
        }
    }
    
    func removeFromCart(itemId: String) {
        print("🗑️ Removing item: \(itemId)")
        
        db.collection("carts").document(itemId).delete { [weak self] error in
            if let error = error {
                print("❌ Failed to remove: \(error)")
                self?.errorMessage = error.localizedDescription
            } else {
                print("✅ Item removed")
            }
        }
    }
    
    func clearCart() {
        print("🗑️ Clearing entire cart")
        
        for item in cartItems {
            if let id = item.id {
                db.collection("carts").document(id).delete()
            }
        }
        
        cartItems = []
        products = [:]
        clearLocalCart()
    }
    
    // MARK: - Local Storage (Fallback)
    
    private func addToLocalCart(productId: String) {
        var localCart = UserDefaults.standard.stringArray(forKey: "localCart") ?? []
        if !localCart.contains(productId) {
            localCart.append(productId)
            UserDefaults.standard.set(localCart, forKey: "localCart")
            print("💾 Saved to local cart: \(productId)")
        }
    }
    
    private func loadCartFromUserDefaults() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let localCart = UserDefaults.standard.stringArray(forKey: "localCart") ?? []
        print("📦 Loading \(localCart.count) items from local storage")
        
        cartItems = localCart.map { productId in
            CartItem(
                id: UUID().uuidString,
                productId: productId,
                userId: userId,
                quantity: 1,
                addedAt: Date()
            )
        }
    }
    
    private func saveCartToUserDefaults() {
        let productIds = cartItems.map { $0.productId }
        UserDefaults.standard.set(productIds, forKey: "localCart")
        print("💾 Saved \(productIds.count) items to local storage")
    }
    
    private func clearLocalCart() {
        UserDefaults.standard.removeObject(forKey: "localCart")
        print("🗑️ Cleared local cart")
    }
}
