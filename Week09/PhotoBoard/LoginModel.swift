// Login reference: MoLobby in the class project.
// https://github.com/molab-itp/98-MoGallery-Private
// Public version: https://github.com/molab-itp/98-MoGallery

import Observation
import UIKit
import FirebaseCore
import FirebaseAuth
import GoogleSignIn

@MainActor
@Observable class LoginModel {
    var user: FirebaseAuth.User?
    var message = ""
    var isSigningIn = false

    init() {
        user = Auth.auth().currentUser
    }

    func signIn() async {
        guard !isSigningIn else { return }
        message = ""
        isSigningIn = true
        defer { isSigningIn = false }

        guard let clientID = FirebaseApp.app()?.options.clientID else {
            message = "Google sign-in is not configured."
            return
        }
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }),
              let controller = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
            message = "Could not open sign-in. Please try again."
            return
        }

        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)

        do {
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: controller)
            guard let idToken = result.user.idToken?.tokenString else {
                message = "Could not finish Google sign-in. Please try again."
                return
            }

            // Use the Google account to sign in to Firebase.
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: result.user.accessToken.tokenString
            )
            let resultUser = try await Auth.auth().signIn(with: credential)
            user = resultUser.user
        } catch {
            let error = error as NSError
            if error.domain == kGIDSignInErrorDomain && error.code == GIDSignInError.canceled.rawValue {
                return
            }
            message = "Could not sign in. Check your connection and try again."
        }
    }

    func signOut() {
        guard !isSigningIn else { return }
        message = ""
        do {
            try Auth.auth().signOut()
            GIDSignIn.sharedInstance.signOut()
            user = nil
        } catch {
            message = "Could not sign out. Please try again."
        }
    }
}
