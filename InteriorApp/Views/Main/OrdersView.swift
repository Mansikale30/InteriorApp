import SwiftUI

struct OrdersView: View {
    @EnvironmentObject var orderViewModel: OrderViewModel
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#FAFAFA")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Text("My Orders")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                    
                    if orderViewModel.isLoading {
                        Spacer()
                        ProgressView()
                        Spacer()
                    } else if orderViewModel.orders.isEmpty {
                        Spacer()
                        VStack(spacing: 20) {
                            Image(systemName: "shippingbox")
                                .font(.system(size: 80))
                                .foregroundColor(.gray)
                            Text("No orders yet")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.gray)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(spacing: 16) {
                                ForEach(orderViewModel.orders) { order in
                                    OrderCard(order: order)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

struct OrderCard: View {
    let order: Order
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Order #\(order.orderId.prefix(8))")
                    .font(.system(size: 16, weight: .semibold))
                
                Spacer()
                
                Text(order.status.capitalized)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.green)
                    .cornerRadius(12)
            }
            
            Divider()
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Amount")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text("₹\(Int(order.total))")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "#E07B5F"))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Payment Method")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text(order.paymentMethod)
                        .font(.system(size: 14, weight: .medium))
                }
            }
            
            if let deliveryDate = order.deliveryDate {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.gray)
                    Text("Estimated Delivery: \(deliveryDate, style: .date)")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
    }
}
