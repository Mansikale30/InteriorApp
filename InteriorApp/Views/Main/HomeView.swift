


import SwiftUI

struct HomeView: View {
    @EnvironmentObject var productViewModel: ProductViewModel
    @EnvironmentObject var cartViewModel: CartViewModel
    @EnvironmentObject var wishlistViewModel: WishlistViewModel
    @State private var searchText = ""
    
    var filteredProducts: [Product] {
        if searchText.isEmpty {
            return productViewModel.products
        }
        return productViewModel.products.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.description.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#FAFAFA")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Image(systemName: "house.fill")
                            .font(.system(size: 24))
                            .foregroundColor(Color(hex: "#E07B5F"))
                        
                        Text("Heavenly")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
                    
                    // Search
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        
                        TextField("Search furniture", text: $searchText)
                            .textFieldStyle(PlainTextFieldStyle())
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                    
                    // Categories
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(productViewModel.categories, id: \.self) { category in
                                CategoryChip(
                                    title: category,
                                    isSelected: productViewModel.selectedCategory == category
                                ) {
                                    productViewModel.selectedCategory = category
                                    productViewModel.fetchProducts()
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 20)
                    
                    // Products Grid
                    if productViewModel.isLoading {
                        Spacer()
                        ProgressView("Loading products...")
                        Spacer()
                    } else if filteredProducts.isEmpty {
                        Spacer()
                        VStack(spacing: 16) {
                            Image(systemName: "tray")
                                .font(.system(size: 64))
                                .foregroundColor(.gray)
                            Text("No products found")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.gray)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 16),
                                GridItem(.flexible(), spacing: 16)
                            ], spacing: 16) {
                                // ✅ FIXED: Use explicit id parameter
                                ForEach(filteredProducts, id: \.productId) { product in
                                    NavigationLink(destination:
                                        ProductDetailView(product: product)
                                            .environmentObject(cartViewModel)
                                            .environmentObject(wishlistViewModel)
                                    ) {
                                        ProductCard(
                                            product: product,
                                            isInWishlist: wishlistViewModel.isInWishlist(productId: product.productId)
                                        ) {
                                            print("❤️ Heart tapped from HomeView for: \(product.name)")
                                            if wishlistViewModel.isInWishlist(productId: product.productId) {
                                                wishlistViewModel.removeFromWishlist(productId: product.productId)
                                            } else {
                                                wishlistViewModel.addToWishlist(productId: product.productId)
                                            }
                                        }
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }

                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                if productViewModel.products.isEmpty {
                    productViewModel.fetchProducts()
                }
            }
        }
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(ProductViewModel())
            .environmentObject(CartViewModel())
            .environmentObject(WishlistViewModel())
    }
}
