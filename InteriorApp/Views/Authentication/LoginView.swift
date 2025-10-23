import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showRegister = false
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#FAFAFA")
                    .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    Spacer()
                    
                    Image(systemName: "house.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundColor(Color(hex: "#E07B5F"))
                        .padding(.bottom, 20)
                    
                    Text("Login to your account")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    VStack(spacing: 16) {
                        TextField("Email", text: $email)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                            )
                        
                        SecureField("Password", text: $password)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                            )
                    }
                    .padding(.horizontal, 32)
                    
                    if !authViewModel.errorMessage.isEmpty {
                        Text(authViewModel.errorMessage)
                            .foregroundColor(.red)
                            .font(.system(size: 14))
                            .padding(.horizontal, 32)
                    }
                    
                    Button(action: {
                        isLoading = true
                        authViewModel.login(email: email, password: password) { success in
                            isLoading = false
                        }
                    }) {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                        } else {
                            Text("Login")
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
                    .padding(.horizontal, 32)
                    .disabled(isLoading)
                    
                    Text("Or")
                        .foregroundColor(.gray)
                        .font(.system(size: 14))
                    
                    HStack(spacing: 20) {
                        SocialButton(icon: "g.circle.fill", color: .red)
                        SocialButton(icon: "f.circle.fill", color: .blue)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        showRegister = true
                    }) {
                        HStack(spacing: 4) {
                            Text("New User?")
                                .foregroundColor(.gray)
                            Text("Register")
                                .foregroundColor(Color(hex: "#E07B5F"))
                                .fontWeight(.semibold)
                        }
                        .font(.system(size: 14))
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showRegister) {
                RegisterView()
                    .environmentObject(authViewModel)
            }
        }
    }
}

struct SocialButton: View {
    let icon: String
    let color: Color
    
    var body: some View {
        Image(systemName: icon)
            .resizable()
            .scaledToFit()
            .frame(width: 40, height: 40)
            .foregroundColor(color)
    }
}
