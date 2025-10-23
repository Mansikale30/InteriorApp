import SwiftUI

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 30) {
            Text(page.title)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.black)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 32)
                .padding(.top, 60)
            
            Image(systemName: "house.fill")
                .resizable()
                .scaledToFit()
                .frame(height: 200)
                .foregroundColor(Color(hex: "#E07B5F"))
                .padding(.horizontal, 32)
            
            Spacer()
        }
    }
}
