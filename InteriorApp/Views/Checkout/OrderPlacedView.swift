import SwiftUI

struct OrderPlacedView: View {
    @Environment(\.dismiss) var dismiss
    let orderId: String
    
    var body: some View {
        ZStack {
            Color(hex: "#FAFAFA")
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                Image(systemName: "checkmark.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .foregroundColor(.green)
                
                Text("Order Placed")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.black)
                
                Text("Your order has been placed successfully!")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                VStack(spacing: 8) {
                    Text("Order ID")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    Text(orderId)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .padding(.horizontal, 40)
                
                Spacer()
                
                Button(action: {
                    dismiss()
                }) {
                    Text("Back to Home")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 28)
                                .fill(Color(hex: "#E07B5F"))
                        )
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
        }
    }
}
