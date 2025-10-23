import SwiftUI

struct PaymentView: View {
    @EnvironmentObject var cartViewModel: CartViewModel
    @EnvironmentObject var orderViewModel: OrderViewModel
    @Environment(\.dismiss) var dismiss
    @State private var selectedPayment = "GPay"
    @State private var isProcessing = false
    @State private var showOrderPlaced = false
    @State private var orderId: String?
    
    let paymentMethods = [
        ("GPay", "g.circle.fill"),
        ("Apple Pay", "apple.logo"),
        ("PayPal", "p.circle.fill")
    ]
    
    var body: some View {
        ZStack {
            Color(hex: "#FAFAFA")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.black)
                    }
                    
                    Spacer()
                    
                    Text("Select Payment Method")
                        .font(.system(size: 18, weight: .semibold))
                    
                    Spacer()
                    
                    Color.clear.frame(width: 24)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(paymentMethods, id: \.0) { method in
                            PaymentMethodButton(
                                title: method.0,
                                icon: method.1,
                                isSelected: selectedPayment == method.0
                            ) {
                                selectedPayment = method.0
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
                
                VStack(spacing: 8) {
                    HStack {
                        Text("Total")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                        Spacer()
                        Text("₹\(Int(cartViewModel.total))")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                    }
                    
                    Text("Estimated Delivery By Saturday")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(20)
                .padding(.horizontal, 20)
                
                Button(action: {
                    isProcessing = true
                    orderViewModel.createOrder(cartViewModel: cartViewModel, paymentMethod: selectedPayment) { success, newOrderId in
                        isProcessing = false
                        if success, let newOrderId = newOrderId {
                            orderId = newOrderId
                            showOrderPlaced = true
                        }
                    }
                }) {
                    if isProcessing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                    } else {
                        Text("Confirm and Pay")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(Color(hex: "#E07B5F"))
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                .disabled(isProcessing)
            }
        }
        .navigationBarHidden(true)
        .fullScreenCover(isPresented: $showOrderPlaced) {
            OrderPlacedView(orderId: orderId ?? "")
        }
    }
}

struct PaymentMethodButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(.black)
                
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.black)
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? Color(hex: "#E07B5F") : .gray)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color(hex: "#E07B5F") : Color.clear, lineWidth: 2)
            )
        }
    }
}
