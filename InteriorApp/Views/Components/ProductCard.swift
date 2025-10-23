


import SwiftUI

struct ProductCard: View {
    let product: Product
    let isInWishlist: Bool
    let onWishlistTap: () -> Void
    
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
                
                Button(action: onWishlistTap) {
                    Image(systemName: isInWishlist ? "heart.fill" : "heart")
                        .foregroundColor(isInWishlist ? .red : .gray)
                        .padding(8)
                        .background(Color.white)
                        .clipShape(Circle())
                }
                .padding(8)
            }
            
            Text(product.name)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.black)
                .lineLimit(1)
            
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
            
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .foregroundColor(.orange)
                    .font(.system(size: 10))
                Text("\(product.rating)")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(16)
    }
}

// Preview
struct ProductCard_Previews: PreviewProvider {
    static var previews: some View {
        ProductCard(
            product: Product(
                productId: "1",
                name: "Modern Wooden Sofa",
                description: "Premium sofa",
                price: 24999.00,
                discount: 15,
                imageUrl: "https://via.placeholder.com/300",
                categories: "Sofa",
                rating: 4,
                instock: true
            ),
            isInWishlist: false
        ) {
            print("Wishlist tapped")
        }
        .frame(width: 180)
        .padding()
    }
}
