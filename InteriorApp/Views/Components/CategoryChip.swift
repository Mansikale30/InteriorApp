

import SwiftUI

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .white : .black)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? Color(hex: "#E07B5F") : Color.white)
                )
        }
    }
}

// Preview
struct CategoryChip_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            CategoryChip(title: "All", isSelected: true) {
                print("All tapped")
            }
            
            CategoryChip(title: "Wood", isSelected: false) {
                print("Wood tapped")
            }
        }
        .padding()
    }
}
