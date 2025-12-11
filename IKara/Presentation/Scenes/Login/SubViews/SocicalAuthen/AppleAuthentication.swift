import Foundation
import AuthenticationServices
import SwiftUI

final class AppleAuthentication: NSObject, ObservableObject {
    static let shared = AppleAuthentication()
    
    @Published var appleToken: String?
    @Published var userIdentifier: String?
    @Published var email: String?
    @Published var fullName: PersonNameComponents?
    @Published var errorMessage: String?
    @Published var tokenSocial: TokenSocial?
    
    override private init() { super.init() }
    
    func startSignInWithAppleFlow() {
        self.tokenSocial = nil
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }

    func loginApple() async -> TokenSocial {
        return await withCheckedContinuation { continuation in
            self.startSignInWithAppleFlow { tokenSocial in
                continuation.resume(returning: tokenSocial)
            }
        }
    }

    func startSignInWithAppleFlow(completion: @escaping (TokenSocial) -> Void) {
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        let controller = ASAuthorizationController(authorizationRequests: [request])
        let delegate = AppleSignInDelegate { tokenSocial in
            completion(tokenSocial)
        }
        controller.delegate = delegate
        controller.presentationContextProvider = delegate
        controller.performRequests()
    }
}

// MARK: - ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding
extension AppleAuthentication: ASAuthorizationControllerDelegate,
    ASAuthorizationControllerPresentationContextProviding {
    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            self.userIdentifier = appleIDCredential.user
            self.fullName = appleIDCredential.fullName
            self.email = appleIDCredential.email
            if let identityToken = appleIDCredential.identityToken {
                let base64Token = identityToken.base64EncodedString()
                self.appleToken = base64Token
            } else {
                self.appleToken = nil
            }
            let nameString = [appleIDCredential.fullName?.givenName, appleIDCredential.fullName?.familyName]
                .compactMap { $0 }
                .joined(separator: " ")
            print("[AppleAuth] name: \(nameString), email: \(self.email ?? "nil"), token: \(self.appleToken ?? "nil"), userIdentifier: \(self.userIdentifier ?? "nil")")
            self.tokenSocial = TokenSocial(
                social: "apple",
                token: self.appleToken,
                codeVerifier: nil,
                name: nameString.isEmpty ? nil : nameString,
                email: self.email,
                facebookId: self.userIdentifier?.replacingOccurrences(of: ".", with: "")
            )
            print("[AppleAuth] tokenSocial: \(String(describing: self.tokenSocial))")
            self.errorMessage = nil
        }
    }
    
    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        self.errorMessage = error.localizedDescription
    }
    
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        // Đảm bảo trả về UIWindow hiện tại
        return UIApplication.shared.windows.first { $0.isKeyWindow } ?? ASPresentationAnchor()
    }
}

// Delegate riêng để trả về TokenSocial qua closure
final class AppleSignInDelegate: NSObject,
    ASAuthorizationControllerDelegate,
    ASAuthorizationControllerPresentationContextProviding {
    let completion: (TokenSocial) -> Void

    init(completion: @escaping (TokenSocial) -> Void) {
        self.completion = completion
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
            let token = credential.identityToken.flatMap { String(data: $0, encoding: .utf8) }
            let name: String? = {
                if let family = credential.fullName?.familyName, let given = credential.fullName?.givenName {
                    return "\(family) \(given)"
                }
                return nil
            }()
            let email = credential.email
            let facebookId = credential.user.replacingOccurrences(of: ".", with: "")
            let tokenSocial = TokenSocial(
                social: "apple",
                token: token,
                codeVerifier: nil,
                name: name,
                email: email,
                facebookId: facebookId
            )
            completion(tokenSocial)
        } else {
            completion(TokenSocial(
                social: "apple",
                token: nil,
                codeVerifier: nil,
                name: nil,
                email: nil,
                facebookId: nil
            ))
        }
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        completion(TokenSocial(
            social: "apple",
            token: nil,
            codeVerifier: nil,
            name: nil,
            email: nil,
            facebookId: nil
        ))
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        UIApplication.shared.windows.first { $0.isKeyWindow } ?? ASPresentationAnchor()
    }
}
