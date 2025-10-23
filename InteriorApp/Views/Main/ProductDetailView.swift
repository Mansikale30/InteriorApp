import SwiftUI

struct ProductDetailView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var cartViewModel: CartViewModel
    @EnvironmentObject var wishlistViewModel: WishlistViewModel
    
    let product: Product
    @State private var selectedImageIndex = 0
    @State private var showAddedToCart = false
    @State private var showAddedToWishlist = false
    
    var discountedPrice: Double {
        product.price * Double(100 - product.discount) / 100
    }
    
    var isInWishlist: Bool {
        wishlistViewModel.isInWishlist(productId: product.productId)
    }
    
    var body: some View {
        ZStack {
            Color(hex: "#FAFAFA")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Product Image with Navigation
                    ZStack(alignment: .topTrailing) {
                        AsyncImage(url: URL(string: product.imageUrl)) { phase in
                            switch phase {
                            case .empty:
                                ZStack {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.2))
                                    ProgressView()
                                }
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFit()
                            case .failure:
                                ZStack {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.2))
                                    VStack(spacing: 12) {
                                        Image(systemName: "photo")
                                            .font(.system(size: 48))
                                            .foregroundColor(.gray)
                                        Text("Image not available")
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                    }
                                }
                            @unknown default:
                                Rectangle()
                                    .fill(Color.gray.opacity(0.2))
                            }
                        }
                        .frame(height: 400)
                        .background(Color.white)
                        
                        // Wishlist Button
                        Button(action: {
                            print("❤️ Wishlist button tapped for: \(product.name)")
                            if isInWishlist {
                                wishlistViewModel.removeFromWishlist(productId: product.productId)
                                showAddedToWishlist = false
                            } else {
                                wishlistViewModel.addToWishlist(productId: product.productId)
                                showAddedToWishlist = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                    showAddedToWishlist = false
                                }
                            }
                        }) {
                            Image(systemName: isInWishlist ? "heart.fill" : "heart")
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(isInWishlist ? .red : .black)
                                .frame(width: 48, height: 48)
                                .background(
                                    Circle()
                                        .fill(Color.white)
                                        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                                )
                        }
                        .padding(16)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        // Product Name
                        Text(product.name)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                        
                        // Rating and Stock
                        HStack(spacing: 16) {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.orange)
                                    .font(.system(size: 16))
                                Text("\(product.rating)")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.black)
                            }
                            
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(product.instock ? Color.green : Color.red)
                                    .frame(width: 8, height: 8)
                                Text(product.instock ? "In Stock" : "Out of Stock")
                                    .font(.system(size: 14))
                                    .foregroundColor(product.instock ? .green : .red)
                            }
                        }
                        
                        // Description
                        Text("The \(product.name) is a unique and stylish addition to your \(product.categories.lowercased()), featuring a wooden sink countertop and a matching mirror.")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                            .lineSpacing(4)
                        
                        Divider()
                            .padding(.vertical, 8)
                        
                        // Price Section
                        HStack(alignment: .center, spacing: 12) {
                            Text("₹\(Int(discountedPrice))")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(Color(hex: "#E07B5F"))
                            
                            if product.discount > 0 {
                                Text("₹\(Int(product.price))")
                                    .font(.system(size: 18))
                                    .foregroundColor(.gray)
                                    .strikethrough()
                                
                                Text("\(product.discount)% OFF")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.green)
                                    .cornerRadius(8)
                            }
                        }
                        
                        Divider()
                            .padding(.vertical, 8)
                        
                        // Product Details
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Product Details")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.black)
                            
                            DetailRow(title: "Category", value: product.categories)
                            DetailRow(title: "Product ID", value: product.productId)
                            DetailRow(title: "Availability", value: product.instock ? "In Stock" : "Out of Stock")
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100) // Space for button
                }
            }
            
            // Add to Cart Button (Fixed at bottom)
            VStack {
                Spacer()
                
                Button(action: {
                    print("🛒 Add to Cart tapped for: \(product.name)")
                    cartViewModel.addToCart(productId: product.productId)
                    showAddedToCart = true
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        showAddedToCart = false
                    }
                }) {
                    HStack {
                        Image(systemName: "cart.fill")
                            .font(.system(size: 20))
                        Text("Add to Cart")
                            .font(.system(size: 18, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        RoundedRectangle(cornerRadius: 28)
                            .fill(product.instock ? Color(hex: "#E07B5F") : Color.gray)
                    )
                }
                .disabled(!product.instock)
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                .background(
                    Rectangle()
                        .fill(Color(hex: "#FAFAFA"))
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: -5)
                )
            }
            
            // Success Messages
            if showAddedToCart {
                VStack {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Added to cart!")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .padding()
                    .background(
                        Capsule()
                            .fill(Color.black.opacity(0.8))
                    )
                    .padding(.top, 60)
                    
                    Spacer()
                }
                .transition(.move(edge: .top))
                .animation(.spring(), value: showAddedToCart)
            }
            
            if showAddedToWishlist {
                VStack {
                    HStack {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.red)
                        Text("Added to wishlist!")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .padding()
                    .background(
                        Capsule()
                            .fill(Color.black.opacity(0.8))
                    )
                    .padding(.top, 60)
                    
                    Spacer()
                }
                .transition(.move(edge: .top))
                .animation(.spring(), value: showAddedToWishlist)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    dismiss()
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Back")
                    }
                    .foregroundColor(.black)
                }
            }
            
            ToolbarItem(placement: .principal) {
                Text("Product Details")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.black)
            }
        }
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.black)
        }
    }
}

struct ProductDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ProductDetailView(
                product: Product(
                    id: "sample_1",
                    productId: "sample_1",
                    name: "Wooden Bathroom Sink With Mirror",
                    description: "Best sink",
                    price: 79999.00,
                    discount: 19,
                    imageUrl: "https://cdn.dummyjson.com/products/images/furniture/Annibale%20Colombo%20Bed/1.png",
                    categories: "Furniture",
                    rating: 4,
                    instock: true
                )
            )
            .environmentObject(CartViewModel())
            .environmentObject(WishlistViewModel())
        }
    }
}
