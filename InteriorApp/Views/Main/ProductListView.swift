import SwiftUI

struct ProductListView: View {
    @EnvironmentObject var productViewModel: ProductViewModel
    @EnvironmentObject var cartViewModel: CartViewModel
    @EnvironmentObject var wishlistViewModel: WishlistViewModel
    @State private var searchText = ""
    @State private var showFilterSheet = false
    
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
                    // Header with Search
                    VStack(spacing: 12) {
                        HStack {
                            Text("Products")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.black)
                            
                            Spacer()
                            
                            Button(action: {
                                showFilterSheet = true
                            }) {
                                Image(systemName: "slider.horizontal.3")
                                    .font(.system(size: 20))
                                    .foregroundColor(.black)
                            }
                        }
                        
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                            
                            TextField("Search products...", text: $searchText)
                                .textFieldStyle(PlainTextFieldStyle())
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 12)
                    
                    // Category Tabs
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
                    .padding(.bottom, 16)
                    
                    // Products Grid
                    if productViewModel.isLoading {
                        Spacer()
                        ProgressView()
                            .scaleEffect(1.5)
                        Spacer()
                    } else if filteredProducts.isEmpty {
                        Spacer()
                        VStack(spacing: 16) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 60))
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
                                ForEach(filteredProducts) { product in
                                    NavigationLink(destination:
                                        ProductDetailView(product: product)
                                            .environmentObject(cartViewModel)
                                            .environmentObject(wishlistViewModel)
                                    ) {
                                        ProductCard(
                                            product: product,
                                            isInWishlist: wishlistViewModel.isInWishlist(productId: product.productId)
                                        ) {
                                            if wishlistViewModel.isInWishlist(productId: product.productId) {
                                                wishlistViewModel.removeFromWishlist(productId: product.productId)
                                            } else {
                                                wishlistViewModel.addToWishlist(productId: product.productId)
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showFilterSheet) {
                FilterSheetView()
                    .environmentObject(productViewModel)
            }
        }
    }
}

struct FilterSheetView: View {
    @EnvironmentObject var productViewModel: ProductViewModel
    @Environment(\.dismiss) var dismiss
    @State private var selectedCategory: String = "All"
    @State private var priceRange: ClosedRange<Double> = 0...10000
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#FAFAFA")
                    .ignoresSafeArea()
                
                VStack(alignment: .leading, spacing: 24) {
                    Text("Filter Products")
                        .font(.system(size: 24, weight: .bold))
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Category")
                            .font(.system(size: 16, weight: .semibold))
                            .padding(.horizontal, 20)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(productViewModel.categories, id: \.self) { category in
                                    CategoryChip(
                                        title: category,
                                        isSelected: selectedCategory == category
                                    ) {
                                        selectedCategory = category
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Price Range")
                            .font(.system(size: 16, weight: .semibold))
                            .padding(.horizontal, 20)
                        
                        Text("₹\(Int(priceRange.lowerBound)) - ₹\(Int(priceRange.upperBound))")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .padding(.horizontal, 20)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 16) {
                        Button(action: {
                            selectedCategory = "All"
                            priceRange = 0...10000
                        }) {
                            Text("Reset")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#E07B5F"))
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    RoundedRectangle(cornerRadius: 28)
                                        .stroke(Color(hex: "#E07B5F"), lineWidth: 2)
                                )
                        }
                        
                        Button(action: {
                            productViewModel.selectedCategory = selectedCategory
                            productViewModel.fetchProducts()
                            dismiss()
                        }) {
                            Text("Apply")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    RoundedRectangle(cornerRadius: 28)
                                        .fill(Color(hex: "#E07B5F"))
                                )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            .navigationBarHidden(true)
        }
    }
}
