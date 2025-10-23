import SwiftUI
import FirebaseAuth

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showEditProfile = false
    @State private var showLogoutAlert = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#FAFAFA")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Text("Profile")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 20)
                    
                    ScrollView {
                        VStack(spacing: 24) {
                            VStack(spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(Color(hex: "#E07B5F").opacity(0.2))
                                        .frame(width: 100, height: 100)
                                    
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(Color(hex: "#E07B5F"))
                                }
                                
                                VStack(spacing: 4) {
                                    Text(authViewModel.currentUser?.username ?? "User")
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.black)
                                    
                                    Text(authViewModel.currentUser?.email ?? "")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                }
                                
                                Button(action: {
                                    showEditProfile = true
                                }) {
                                    Text("Edit Profile")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Color(hex: "#E07B5F"))
                                        .padding(.horizontal, 24)
                                        .padding(.vertical, 10)
                                        .background(
                                            RoundedRectangle(cornerRadius: 20)
                                                .stroke(Color(hex: "#E07B5F"), lineWidth: 1.5)
                                        )
                                }
                            }
                            .padding(.vertical, 24)
                            .frame(maxWidth: .infinity)
                            .background(Color.white)
                            .cornerRadius(20)
                            .padding(.horizontal, 20)
                            
                            VStack(spacing: 0) {
                                Text("Account Settings")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 20)
                                    .padding(.bottom, 12)
                                
                                VStack(spacing: 1) {
                                    ProfileMenuItem(
                                        icon: "person.circle",
                                        title: "Personal Information",
                                        action: { showEditProfile = true }
                                    )
                                    
                                    ProfileMenuItem(
                                        icon: "location.circle",
                                        title: "Manage Addresses",
                                        action: { }
                                    )
                                    
                                    ProfileMenuItem(
                                        icon: "creditcard.circle",
                                        title: "Payment Methods",
                                        action: { }
                                    )
                                    
                                    ProfileMenuItem(
                                        icon: "bell.circle",
                                        title: "Notifications",
                                        action: { }
                                    )
                                }
                                .background(Color.white)
                                .cornerRadius(16)
                                .padding(.horizontal, 20)
                            }
                            
                            VStack(spacing: 0) {
                                Text("App Settings")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 20)
                                    .padding(.bottom, 12)
                                
                                VStack(spacing: 1) {
                                    ProfileMenuItem(
                                        icon: "questionmark.circle",
                                        title: "Help & Support",
                                        action: { }
                                    )
                                    
                                    ProfileMenuItem(
                                        icon: "doc.text.circle",
                                        title: "Terms & Conditions",
                                        action: { }
                                    )
                                    
                                    ProfileMenuItem(
                                        icon: "lock.circle",
                                        title: "Privacy Policy",
                                        action: { }
                                    )
                                    
                                    ProfileMenuItem(
                                        icon: "info.circle",
                                        title: "About App",
                                        action: { }
                                    )
                                }
                                .background(Color.white)
                                .cornerRadius(16)
                                .padding(.horizontal, 20)
                            }
                            
                            Button(action: {
                                showLogoutAlert = true
                            }) {
                                HStack {
                                    Image(systemName: "rectangle.portrait.and.arrow.right")
                                        .font(.system(size: 20))
                                    Text("Logout")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    RoundedRectangle(cornerRadius: 28)
                                        .fill(Color.red)
                                )
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 16)
                            .padding(.bottom, 32)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showEditProfile) {
                EditProfileView()
                    .environmentObject(authViewModel)
            }
            .alert("Logout", isPresented: $showLogoutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Logout", role: .destructive) {
                    authViewModel.logout()
                }
            } message: {
                Text("Are you sure you want to logout?")
            }
        }
    }
}

struct ProfileMenuItem: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(Color(hex: "#E07B5F"))
                    .frame(width: 32)
                
                Text(title)
                    .font(.system(size: 16))
                    .foregroundColor(.black)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(Color.white)
        }
    }
}

struct EditProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    @State private var username: String = ""
    @State private var email: String = ""
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#FAFAFA")
                    .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 20))
                                .foregroundColor(.black)
                        }
                        
                        Spacer()
                        
                        Text("Edit Profile")
                            .font(.system(size: 18, weight: .semibold))
                        
                        Spacer()
                        
                        Color.clear.frame(width: 20)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    
                    ZStack {
                        Circle()
                            .fill(Color(hex: "#E07B5F").opacity(0.2))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "person.fill")
                            .font(.system(size: 50))
                            .foregroundColor(Color(hex: "#E07B5F"))
                        
                        Button(action: {
                        }) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Color(hex: "#E07B5F"))
                                .clipShape(Circle())
                        }
                        .offset(x: 35, y: 35)
                    }
                    .padding(.top, 20)
                    
                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Username")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)
                            
                            TextField("Enter username", text: $username)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)
                            
                            TextField("Enter email", text: $email)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    Spacer()
                    
                    Button(action: {
                        isLoading = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                            isLoading = false
                            dismiss()
                        }
                    }) {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                        } else {
                            Text("Save Changes")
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
                    .disabled(isLoading)
                }
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            username = authViewModel.currentUser?.username ?? ""
            email = authViewModel.currentUser?.email ?? ""
        }
    }
}
