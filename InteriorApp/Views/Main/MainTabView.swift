import SwiftUI

struct MainTabView: View {
    @StateObject private var productViewModel = ProductViewModel()
    @StateObject private var cartViewModel = CartViewModel()
    @StateObject private var wishlistViewModel = WishlistViewModel()
    @StateObject private var orderViewModel = OrderViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        TabView {
            HomeView()
                .environmentObject(productViewModel)
                .environmentObject(cartViewModel)
                .environmentObject(wishlistViewModel)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            CartView()
                .environmentObject(cartViewModel)
                .environmentObject(orderViewModel)
                .tabItem {
                    Label("Cart", systemImage: "cart.fill")
                }
                .badge(cartViewModel.cartItems.count)

            WishlistView()
                .environmentObject(wishlistViewModel)
                .environmentObject(cartViewModel)
                .tabItem {
                    Label("Wishlist", systemImage: "heart.fill")
                }
                .badge(wishlistViewModel.wishlistItems.count)

            OrdersView()
                .environmentObject(orderViewModel)
                .tabItem {
                    Label("Orders", systemImage: "shippingbox.fill")
                }

            ProfileView()
                .environmentObject(authViewModel)
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
        }
        .accentColor(Color(hex: "#E07B5F"))
        .onAppear {
            print("🚀 MainTabView appeared - initializing...")

            // Use Firestore/production data, not API/mock
//            $productViewModel.useMockData = false
            productViewModel.fetchProducts()

            cartViewModel.fetchCart()
            wishlistViewModel.fetchWishlist()
            orderViewModel.fetchOrders()
        }
    }
}
