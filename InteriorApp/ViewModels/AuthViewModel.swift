import Foundation
import FirebaseAuth
import FirebaseFirestore
import Combine

class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var hasSeenOnboarding = false
    @Published var errorMessage = ""
    
    private let db = Firestore.firestore()
    
    init() {
        checkAuthStatus()
        checkOnboardingStatus()
    }
    
    func checkAuthStatus() {
        if Auth.auth().currentUser != nil {
            isAuthenticated = true
            fetchCurrentUser()
        }
    }
    
    func checkOnboardingStatus() {
        hasSeenOnboarding = UserDefaults.standard.bool(forKey: "hasSeenOnboarding")
    }
    
    func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
        hasSeenOnboarding = true
    }
    
    func register(email: String, password: String, username: String, completion: @escaping (Bool) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                self.errorMessage = error.localizedDescription
                completion(false)
                return
            }
            
            guard let userId = result?.user.uid else {
                completion(false)
                return
            }
            
            let newUser: [String: Any] = [
                "userId": userId,
                "username": username,
                "email": email,
                "password": password,
                "createdAt": Timestamp(date: Date())
            ]
            
            self.db.collection("user").document(userId).setData(newUser) { error in
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    completion(false)
                } else {
                    self.isAuthenticated = true
                    self.fetchCurrentUser()
                    completion(true)
                }
            }
        }
    }
    
    func login(email: String, password: String, completion: @escaping (Bool) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                self.errorMessage = error.localizedDescription
                completion(false)
                return
            }
            
            self.isAuthenticated = true
            self.fetchCurrentUser()
            completion(true)
        }
    }
    
    func logout() {
        do {
            try Auth.auth().signOut()
            isAuthenticated = false
            currentUser = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func fetchCurrentUser() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        db.collection("user").document(userId).getDocument { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }
            
            guard let snapshot = snapshot, snapshot.exists else {
                self.errorMessage = "User document not found"
                return
            }
            
            do {
                let user = try snapshot.data(as: User.self)
                self.currentUser = user
            } catch {
                self.errorMessage = "Error decoding user: \(error.localizedDescription)"
            }
        }
    }
}
