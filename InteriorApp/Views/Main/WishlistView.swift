


import SwiftUI

struct WishlistView: View {
    @EnvironmentObject var wishlistViewModel: WishlistViewModel
    @EnvironmentObject var cartViewModel: CartViewModel
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#FAFAFA")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Text("Wishlist")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                    
                    if wishlistViewModel.isLoading {
                        Spacer()
                        ProgressView("Loading wishlist...")
                        Spacer()
                    } else if wishlistViewModel.wishlistItems.isEmpty {
                        Spacer()
                        VStack(spacing: 20) {
                            Image(systemName: "heart")
                                .font(.system(size: 80))
                                .foregroundColor(.gray)
                            Text("Your wishlist is empty")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.gray)
                            
                            Text("Save items you like")
                                .font(.system(size: 14))
                                .foregroundColor(.gray.opacity(0.7))
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 16),
                                GridItem(.flexible(), spacing: 16)
                            ], spacing: 16) {
                                ForEach(wishlistViewModel.wishlistItems, id: \.productId) { item in
                                    if let product = wishlistViewModel.products[item.productId] {
                                        WishlistProductCard(product: product)
                                            .environmentObject(wishlistViewModel)
                                            .environmentObject(cartViewModel)
                                    } else {
                                        WishlistLoadingCard()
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
            .onAppear {
                print("💝 WishlistView appeared - fetching wishlist")
                wishlistViewModel.fetchWishlist()
            }
        }
    }
}

struct WishlistProductCard: View {
    @EnvironmentObject var wishlistViewModel: WishlistViewModel
    @EnvironmentObject var cartViewModel: CartViewModel
    let product: Product
    
    var discountedPrice: Double {
        product.price * Double(100 - product.discount) / 100
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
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
                            .scaledToFill()
                    case .failure:
                        ZStack {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                            Image(systemName: "photo")
                                .foregroundColor(.gray)
                        }
                    @unknown default:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                    }
                }
                .frame(height: 150)
                .cornerRadius(12)
                
                Button(action: {
                    wishlistViewModel.removeFromWishlist(productId: product.productId)
                }) {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.red)
                        .padding(8)
                        .background(Color.white)
                        .clipShape(Circle())
                }
                .padding(8)
            }
            
            Text(product.name)
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(2)
            
            HStack {
                Text("₹\(Int(discountedPrice))")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color(hex: "#E07B5F"))
                
                if product.discount > 0 {
                    Text("₹\(Int(product.price))")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                        .strikethrough()
                }
            }
            
            Button(action: {
                cartViewModel.addToCart(productId: product.productId)
            }) {
                Text("Add to Cart")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color(hex: "#E07B5F"))
                    .cornerRadius(8)
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(16)
    }
}

struct WishlistLoadingCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Rectangle()
                .fill(Color.gray.opacity(0.2))
                .frame(height: 150)
                .cornerRadius(12)
                .overlay(ProgressView())
            
            Text("Loading...")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.gray)
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(16)
    }
}

struct WishlistView_Previews: PreviewProvider {
    static var previews: some View {
        WishlistView()
            .environmentObject(WishlistViewModel())
            .environmentObject(CartViewModel())
    }
}
