



import Foundation
import FirebaseAuth
import FirebaseFirestore
import Combine

class OrderViewModel: ObservableObject {
    @Published var orders: [Order] = []
    @Published var isLoading = false
    @Published var errorMessage = ""
    
    private let db = Firestore.firestore()
    
    func createOrder(cartViewModel: CartViewModel, paymentMethod: String, completion: @escaping (Bool, String?) -> Void) {
        guard let userId = Auth.auth().currentUser?.uid else {
            completion(false, nil)
            return
        }
        
        let orderId = UUID().uuidString
        let items = cartViewModel.cartItems.map { item -> [String: Any] in
            return [
                "productId": item.productId,
                "quantity": item.quantity
            ]
        }
        
        let orderData: [String: Any] = [
            "orderId": orderId,
            "userId": userId,
            "items": items,
            "subTotal": cartViewModel.subtotal,
            "shippingFee": cartViewModel.shippingFee,
            "total": cartViewModel.total,
            "status": "done",
            "paymentMethod": paymentMethod,
            "createdAt": Timestamp(date: Date()),
            "deliveryDate": Timestamp(date: Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date())
        ]
        
        db.collection("orders").addDocument(data: orderData) { [weak self] error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
                completion(false, nil)
            } else {
                cartViewModel.clearCart()
                self?.fetchOrders() // Refresh orders
                completion(true, orderId)
            }
        }
    }
    
    func fetchOrders() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        isLoading = true
        
        // ✅ FIXED: Simple query without sorting (no index required)
        db.collection("orders")
            .whereField("userId", isEqualTo: userId)
            .getDocuments { [weak self] snapshot, error in
                guard let self = self else { return }
                self.isLoading = false
                
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    print("Error fetching orders: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    self.orders = []
                    return
                }
                
                self.orders = documents.compactMap { doc -> Order? in
                    try? doc.data(as: Order.self)
                }
                
                // ✅ Sort in memory instead of in query
                self.orders.sort { order1, order2 in
                    guard let date1 = order1.createdAt, let date2 = order2.createdAt else {
                        return false
                    }
                    return date1 > date2
                }
            }
    }
}
