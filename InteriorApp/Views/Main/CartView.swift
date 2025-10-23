//import SwiftUI
//
//struct CartView: View {
//    @EnvironmentObject var cartViewModel: CartViewModel
//    @EnvironmentObject var orderViewModel: OrderViewModel
//    @State private var showPayment = false
//    
//    var body: some View {
//        NavigationView {
//            ZStack {
//                Color(hex: "#FAFAFA")
//                    .ignoresSafeArea()
//                
//                VStack(spacing: 0) {
//                    Text("My Cart")
//                        .font(.system(size: 24, weight: .bold))
//                        .foregroundColor(.black)
//                        .frame(maxWidth: .infinity, alignment: .leading)
//                        .padding(.horizontal, 20)
//                        .padding(.vertical, 16)
//                    
//                    if cartViewModel.isLoading {
//                        Spacer()
//                        ProgressView()
//                        Spacer()
//                    } else if cartViewModel.cartItems.isEmpty {
//                        Spacer()
//                        VStack(spacing: 20) {
//                            Image(systemName: "cart")
//                                .font(.system(size: 80))
//                                .foregroundColor(.gray)
//                            Text("Your cart is empty")
//                                .font(.system(size: 18, weight: .medium))
//                                .foregroundColor(.gray)
//                        }
//                        Spacer()
//                    } else {
//                        ScrollView {
//                            VStack(spacing: 16) {
//                                ForEach(cartViewModel.cartItems) { item in
//                                    if let product = cartViewModel.products[item.productId] {
//                                        CartItemRow(item: item, product: product)
//                                            .environmentObject(cartViewModel)
//                                    }
//                                }
//                            }
//                            .padding(.horizontal, 20)
//                            .padding(.bottom, 20)
//                        }
//                        
//                        VStack(spacing: 12) {
//                            HStack {
//                                Text("Subtotal")
//                                    .foregroundColor(.gray)
//                                Spacer()
//                                Text("₹\(Int(cartViewModel.subtotal))")
//                                    .fontWeight(.semibold)
//                            }
//                            
//                            HStack {
//                                Text("Shipping fee")
//                                    .foregroundColor(.gray)
//                                Spacer()
//                                Text("₹\(Int(cartViewModel.shippingFee))")
//                                    .fontWeight(.semibold)
//                            }
//                            
//                            Divider()
//                            
//                            HStack {
//                                Text("Total")
//                                    .font(.system(size: 18, weight: .bold))
//                                Spacer()
//                                Text("₹\(Int(cartViewModel.total))")
//                                    .font(.system(size: 20, weight: .bold))
//                                    .foregroundColor(Color(hex: "#E07B5F"))
//                            }
//                        }
//                        .padding(20)
//                        .background(Color.white)
//                        .cornerRadius(20)
//                        .padding(.horizontal, 20)
//                        
//                        Button(action: {
//                            showPayment = true
//                        }) {
//                            Text("Continue and Pay")
//                                .font(.system(size: 16, weight: .semibold))
//                                .foregroundColor(.white)
//                                .frame(maxWidth: .infinity)
//                                .frame(height: 56)
//                                .background(
//                                    RoundedRectangle(cornerRadius: 28)
//                                        .fill(Color(hex: "#E07B5F"))
//                                )
//                        }
//                        .padding(.horizontal, 20)
//                        .padding(.bottom, 20)
//                    }
//                }
//            }
//            .navigationBarHidden(true)
//            .sheet(isPresented: $showPayment) {
//                PaymentView()
//                    .environmentObject(cartViewModel)
//                    .environmentObject(orderViewModel)
//            }
//        }
//    }
//}
//
//struct CartItemRow: View {
//    @EnvironmentObject var cartViewModel: CartViewModel
//    let item: CartItem
//    let product: Product
//    
//    var discountedPrice: Double {
//        product.price * Double(100 - product.discount) / 100
//    }
//    
//    var body: some View {
//        HStack(spacing: 12) {
//            AsyncImage(url: URL(string: product.imageUrl)) { phase in
//                switch phase {
//                case .empty:
//                    ZStack {
//                        Rectangle()
//                            .fill(Color.gray.opacity(0.2))
//                        ProgressView()
//                    }
//                case .success(let image):
//                    image
//                        .resizable()
//                        .scaledToFill()
//                case .failure:
//                    ZStack {
//                        Rectangle()
//                            .fill(Color.gray.opacity(0.2))
//                        Image(systemName: "photo")
//                            .foregroundColor(.gray)
//                    }
//                @unknown default:
//                    Rectangle()
//                        .fill(Color.gray.opacity(0.2))
//                }
//            }
//            .frame(width: 80, height: 80)
//            .cornerRadius(12)
//            
//            VStack(alignment: .leading, spacing: 6) {
//                Text(product.name)
//                    .font(.system(size: 16, weight: .semibold))
//                    .lineLimit(1)
//                
//                Text("₹\(Int(discountedPrice))")
//                    .font(.system(size: 14, weight: .bold))
//                    .foregroundColor(Color(hex: "#E07B5F"))
//                
//                HStack(spacing: 12) {
//                    Button(action: {
//                        if let id = item.id {
//                            cartViewModel.updateQuantity(itemId: id, quantity: item.quantity - 1)
//                        }
//                    }) {
//                        Image(systemName: "minus.circle.fill")
//                            .foregroundColor(.gray)
//                            .font(.system(size: 24))
//                    }
//                    
//                    Text("\(item.quantity)")
//                        .font(.system(size: 14, weight: .semibold))
//                        .frame(width: 30)
//                    
//                    Button(action: {
//                        if let id = item.id {
//                            cartViewModel.updateQuantity(itemId: id, quantity: item.quantity + 1)
//                        }
//                    }) {
//                        Image(systemName: "plus.circle.fill")
//                            .foregroundColor(Color(hex: "#E07B5F"))
//                            .font(.system(size: 24))
//                    }
//                }
//            }
//            
//            Spacer()
//            
//            Button(action: {
//                if let id = item.id {
//                    cartViewModel.removeFromCart(itemId: id)
//                }
//            }) {
//                Image(systemName: "trash")
//                    .foregroundColor(.red)
//            }
//        }
//        .padding()
//        .background(Color.white)
//        .cornerRadius(16)
//    }
//}


import SwiftUI

struct CartView: View {
    @EnvironmentObject var cartViewModel: CartViewModel
    @EnvironmentObject var orderViewModel: OrderViewModel
    @State private var showPayment = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#FAFAFA")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Text("My Cart")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                    
                    if cartViewModel.isLoading {
                        Spacer()
                        ProgressView("Loading cart...")
                        Spacer()
                    } else if cartViewModel.cartItems.isEmpty {
                        Spacer()
                        VStack(spacing: 20) {
                            Image(systemName: "cart")
                                .font(.system(size: 80))
                                .foregroundColor(.gray)
                            Text("Your cart is empty")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.gray)
                            
                            Text("Add products to get started")
                                .font(.system(size: 14))
                                .foregroundColor(.gray.opacity(0.7))
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(spacing: 16) {
                                ForEach(cartViewModel.cartItems) { item in
                                    if let product = cartViewModel.products[item.productId] {
                                        CartItemRow(item: item, product: product)
                                            .environmentObject(cartViewModel)
                                    } else {
                                        CartItemLoadingRow(item: item)
                                            .environmentObject(cartViewModel)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)
                        }
                        
                        VStack(spacing: 12) {
                            HStack {
                                Text("Subtotal")
                                    .foregroundColor(.gray)
                                Spacer()
                                Text("₹\(Int(cartViewModel.subtotal))")
                                    .fontWeight(.semibold)
                            }
                            
                            HStack {
                                Text("Shipping fee")
                                    .foregroundColor(.gray)
                                Spacer()
                                Text("₹\(Int(cartViewModel.shippingFee))")
                                    .fontWeight(.semibold)
                            }
                            
                            Divider()
                            
                            HStack {
                                Text("Total")
                                    .font(.system(size: 18, weight: .bold))
                                Spacer()
                                Text("₹\(Int(cartViewModel.total))")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(Color(hex: "#E07B5F"))
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .padding(.horizontal, 20)
                        
                        Button(action: {
                            showPayment = true
                        }) {
                            Text("Continue and Pay")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    RoundedRectangle(cornerRadius: 28)
                                        .fill(Color(hex: "#E07B5F"))
                                )
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showPayment) {
                PaymentView()
                    .environmentObject(cartViewModel)
                    .environmentObject(orderViewModel)
            }
        }
        .onAppear {
            print("🛒 CartView appeared - fetching cart")
            cartViewModel.fetchCart()
        }
    }
}

struct CartItemRow: View {
    @EnvironmentObject var cartViewModel: CartViewModel
    let item: CartItem
    let product: Product
    
    var discountedPrice: Double {
        product.price * Double(100 - product.discount) / 100
    }
    
    var body: some View {
        HStack(spacing: 12) {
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
            .frame(width: 80, height: 80)
            .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(product.name)
                    .font(.system(size: 16, weight: .semibold))
                    .lineLimit(2)
                
                Text("₹\(Int(discountedPrice))")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(hex: "#E07B5F"))
                
                HStack(spacing: 12) {
                    Button(action: {
                        if let id = item.id {
                            cartViewModel.updateQuantity(itemId: id, quantity: item.quantity - 1)
                        }
                    }) {
                        Image(systemName: "minus.circle.fill")
                            .foregroundColor(.gray)
                            .font(.system(size: 24))
                    }
                    
                    Text("\(item.quantity)")
                        .font(.system(size: 14, weight: .semibold))
                        .frame(width: 30)
                    
                    Button(action: {
                        if let id = item.id {
                            cartViewModel.updateQuantity(itemId: id, quantity: item.quantity + 1)
                        }
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(Color(hex: "#E07B5F"))
                            .font(.system(size: 24))
                    }
                }
            }
            
            Spacer()
            
            Button(action: {
                if let id = item.id {
                    cartViewModel.removeFromCart(itemId: id)
                }
            }) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
    }
}

struct CartItemLoadingRow: View {
    @EnvironmentObject var cartViewModel: CartViewModel
    let item: CartItem
    
    var body: some View {
        HStack(spacing: 12) {
            Rectangle()
                .fill(Color.gray.opacity(0.2))
                .frame(width: 80, height: 80)
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 6) {
                Text("Loading...")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.gray)
                
                ProgressView()
                    .scaleEffect(0.8)
            }
            
            Spacer()
            
            Button(action: {
                if let id = item.id {
                    cartViewModel.removeFromCart(itemId: id)
                }
            }) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
    }
}

struct CartView_Previews: PreviewProvider {
    static var previews: some View {
        CartView()
            .environmentObject(CartViewModel())
            .environmentObject(OrderViewModel())
    }
}
