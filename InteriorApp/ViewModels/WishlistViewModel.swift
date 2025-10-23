//import Foundation
//import FirebaseAuth
//import FirebaseFirestore
//import Combine
//
//class WishlistViewModel: ObservableObject {
//    @Published var wishlistItems: [WishlistItem] = []
//    @Published var products: [String: Product] = [:]
//    @Published var isLoading = false
//    @Published var errorMessage = ""
//    
//    private let db = Firestore.firestore()
//    
//    func fetchWishlist() {
//        guard let userId = Auth.auth().currentUser?.uid else { return }
//        
//        isLoading = true
//        
//        db.collection("wishlist")
//            .whereField("userId", isEqualTo: userId)
//            .addSnapshotListener { [weak self] snapshot, error in
//                guard let self = self else { return }
//                self.isLoading = false
//                
//                if let error = error {
//                    self.errorMessage = error.localizedDescription
//                    return
//                }
//                
//                guard let documents = snapshot?.documents else { return }
//                
//                self.wishlistItems = documents.compactMap { doc -> WishlistItem? in
//                    try? doc.data(as: WishlistItem.self)
//                }
//                
//                self.fetchProductDetails()
//            }
//    }
//    
//    func fetchProductDetails() {
//        let productIds = wishlistItems.map { $0.productId }
//        
//        for productId in productIds {
//            db.collection("products")
//                .whereField("productId", isEqualTo: productId)
//                .getDocuments { [weak self] snapshot, error in
//                    guard let self = self else { return }
//                    
//                    if let error = error {
//                        self.errorMessage = error.localizedDescription
//                        return
//                    }
//                    
//                    guard let document = snapshot?.documents.first,
//                          let product = try? document.data(as: Product.self) else { return }
//                    
//                    self.products[productId] = product
//                }
//        }
//    }
//    
//    func addToWishlist(productId: String) {
//        guard let userId = Auth.auth().currentUser?.uid else { return }
//        
//        if wishlistItems.contains(where: { $0.productId == productId }) {
//            return
//        }
//        
//        let wishlistItem: [String: Any] = [
//            "productId": productId,
//            "userId": userId,
//            "addedAt": Timestamp(date: Date())
//        ]
//        
//        db.collection("wishlist").addDocument(data: wishlistItem) { [weak self] error in
//            if let error = error {
//                self?.errorMessage = error.localizedDescription
//            }
//        }
//    }
//    
//    func removeFromWishlist(productId: String) {
//        guard let item = wishlistItems.first(where: { $0.productId == productId }),
//              let itemId = item.id else { return }
//        
//        db.collection("wishlist").document(itemId).delete { [weak self] error in
//            if let error = error {
//                self?.errorMessage = error.localizedDescription
//            }
//        }
//    }
//    
//    func isInWishlist(productId: String) -> Bool {
//        return wishlistItems.contains(where: { $0.productId == productId })
//    }
//}


import Foundation
import FirebaseAuth
import FirebaseFirestore
import Combine

class WishlistViewModel: ObservableObject {
    @Published var wishlistItems: [WishlistItem] = []
    @Published var products: [String: Product] = [:]
    @Published var isLoading = false
    @Published var errorMessage = ""
    
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    deinit {
        listener?.remove()
    }
    
    func fetchWishlist() {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ No user logged in for wishlist")
            loadWishlistFromUserDefaults()
            return
        }
        
        print("✅ Fetching wishlist for user: \(userId)")
        isLoading = true
        
        listener = db.collection("wishlist")
            .whereField("userId", isEqualTo: userId)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                self.isLoading = false
                
                if let error = error {
                    print("❌ Wishlist fetch error: \(error.localizedDescription)")
                    self.errorMessage = error.localizedDescription
                    self.loadWishlistFromUserDefaults()
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("⚠️ No wishlist documents found")
                    self.wishlistItems = []
                    self.loadWishlistFromUserDefaults()
                    return
                }
                
                print("✅ Found \(documents.count) wishlist items")
                
                self.wishlistItems = documents.compactMap { doc -> WishlistItem? in
                    var item = try? doc.data(as: WishlistItem.self)
                    item?.id = doc.documentID
                    return item
                }
                
                self.saveWishlistToUserDefaults()
                self.fetchProductDetails()
            }
    }
    
    func fetchProductDetails() {
        let productIds = wishlistItems.map { $0.productId }
        
        for productId in productIds {
            if products[productId] != nil {
                continue
            }
            
            db.collection("products")
                .whereField("productId", isEqualTo: productId)
                .getDocuments { [weak self] snapshot, error in
                    guard let self = self else { return }
                    
                    if let error = error {
                        print("❌ Error fetching product: \(error)")
                        return
                    }
                    
                    guard let document = snapshot?.documents.first,
                          let product = try? document.data(as: Product.self) else {
                        print("❌ Product not found: \(productId)")
                        return
                    }
                    
                    print("✅ Loaded wishlist product: \(product.name)")
                    self.products[productId] = product
                }
        }
    }
    
    func addToWishlist(productId: String) {
        print("💝 === ADD TO WISHLIST START ===")
        print("💝 Product ID: \(productId)")
        
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ No user logged in")
            print("💾 Saving to UserDefaults instead")
            addToLocalWishlist(productId: productId)
            
            // Create dummy wishlist item for immediate UI update
            let dummyItem = WishlistItem(
                id: UUID().uuidString,
                productId: productId,
                userId: "local",
                addedAt: Date()
            )
            self.wishlistItems.append(dummyItem)
            print("✅ Added to local wishlist and UI")
            return
        }
        
        print("✅ User ID: \(userId)")
        
        if wishlistItems.contains(where: { $0.productId == productId }) {
            print("ℹ️ Item already in wishlist")
            return
        }
        
        let wishlistData: [String: Any] = [
            "productId": productId,
            "userId": userId,
            "addedAt": Timestamp(date: Date())
        ]
        
        print("📤 Sending to Firebase...")
        
        db.collection("wishlist").addDocument(data: wishlistData) { [weak self] error in
            if let error = error {
                print("❌ Firebase Error: \(error.localizedDescription)")
                self?.errorMessage = error.localizedDescription
                self?.addToLocalWishlist(productId: productId)
            } else {
                print("✅ SUCCESS! Added to Firebase wishlist")
                print("💝 === ADD TO WISHLIST END ===")
            }
        }
    }

    func removeFromWishlist(productId: String) {
        print("🗑️ Removing from wishlist: \(productId)")
        
        guard let item = wishlistItems.first(where: { $0.productId == productId }),
              let itemId = item.id else {
            print("❌ Item not found in wishlist")
            removeFromLocalWishlist(productId: productId)
            return
        }
        
        db.collection("wishlist").document(itemId).delete { [weak self] error in
            if let error = error {
                print("❌ Failed to remove from wishlist: \(error)")
                self?.errorMessage = error.localizedDescription
            } else {
                print("✅ Removed from wishlist")
                self?.removeFromLocalWishlist(productId: productId)
            }
        }
    }
    
    func isInWishlist(productId: String) -> Bool {
        let inWishlist = wishlistItems.contains(where: { $0.productId == productId })
        print("🔍 Checking wishlist for \(productId): \(inWishlist)")
        return inWishlist
    }
    
    // MARK: - Local Storage (Fallback)
    
    private func addToLocalWishlist(productId: String) {
        var localWishlist = UserDefaults.standard.stringArray(forKey: "localWishlist") ?? []
        if !localWishlist.contains(productId) {
            localWishlist.append(productId)
            UserDefaults.standard.set(localWishlist, forKey: "localWishlist")
            print("💾 Saved to local wishlist: \(productId)")
        }
    }
    
    private func removeFromLocalWishlist(productId: String) {
        var localWishlist = UserDefaults.standard.stringArray(forKey: "localWishlist") ?? []
        localWishlist.removeAll { $0 == productId }
        UserDefaults.standard.set(localWishlist, forKey: "localWishlist")
        print("🗑️ Removed from local wishlist: \(productId)")
    }
    
    private func loadWishlistFromUserDefaults() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let localWishlist = UserDefaults.standard.stringArray(forKey: "localWishlist") ?? []
        print("📦 Loading \(localWishlist.count) items from local wishlist")
        
        wishlistItems = localWishlist.map { productId in
            WishlistItem(
                id: UUID().uuidString,
                productId: productId,
                userId: userId,
                addedAt: Date()
            )
        }
    }
    
    private func saveWishlistToUserDefaults() {
        let productIds = wishlistItems.map { $0.productId }
        UserDefaults.standard.set(productIds, forKey: "localWishlist")
        print("💾 Saved \(productIds.count) items to local wishlist")
    }
}
