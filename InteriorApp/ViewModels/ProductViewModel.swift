import Foundation
import FirebaseFirestore
import Combine

class ProductViewModel: ObservableObject {
    @Published var products: [Product] = []
    @Published var categories: [String] = ["All"]
    @Published var selectedCategory = "All"
    @Published var isLoading = false
    @Published var errorMessage = ""

    private let db = Firestore.firestore()

    func fetchProducts() {
        isLoading = true
        errorMessage = ""
        var query: Query = db.collection("products")

        if selectedCategory != "All" {
            query = query.whereField("categories", isEqualTo: selectedCategory)
        }

        query.getDocuments { [weak self] snapshot, error in
            guard let self = self else { return }
            self.isLoading = false

            if let error = error {
                self.errorMessage = error.localizedDescription
                self.products = []
                return
            }

            guard let documents = snapshot?.documents else {
                self.products = []
                return
            }

            self.products = documents.compactMap { doc -> Product? in
                try? doc.data(as: Product.self)
            }
            self.updateCategories() // 👈 dynamically build categories
        }
    }

    // Dynamically extracts unique 'categories' from all products
    private func updateCategories() {
        var allCategories = Set(products.map { $0.categories })
        allCategories.remove("All")
        self.categories = ["All"] + Array(allCategories).sorted()
    }

    func getProduct(by id: String) -> Product? {
        return products.first { $0.productId == id || $0.id == id }
    }
}
