//
//  GoogleAuthentication.swift
//  IKara
//
//  Created by MTDU on 19/6/25.
//

import Foundation
import GoogleSignIn
import SwiftUI

final class GoogleAuthentication: NSObject, ObservableObject {
	static let shared = GoogleAuthentication()

	@Published var tokenSocial: TokenSocial?
	@Published var errorMessage: String?

	override private init() {
		super.init()
	}

	/// Hàm bắt đầu quá trình đăng nhập Google
	func startGoogleLogin(from viewController: UIViewController) {
		print("[GoogleAuth] Bắt đầu đăng nhập Google")

		// Kiểm tra cấu hình Google Sign-In
		guard let clientID = GIDSignIn.sharedInstance.configuration?.clientID else {
			self.errorMessage = Localization.googleNotConfigured.localizedString
			print("[GoogleAuth][ERROR] Google Sign-In chưa được cấu hình")
			return
		}
		
		print("[GoogleAuth] Sử dụng Google Client ID: \(clientID)")

		GIDSignIn.sharedInstance.signIn(withPresenting: viewController) { [weak self] signInResult, error in
			print("[GoogleAuth] Callback được gọi")
			guard let self = self else { return }

			if let error = error {
				self.errorMessage = error.localizedDescription
				print("[GoogleAuth][ERROR] \(error.localizedDescription)")
				return
			}

			guard let result = signInResult else {
				self.errorMessage = Localization.loginFailed.localizedString
				print("[GoogleAuth][ERROR] signInResult rỗng")
				return
			}

			let user = result.user

			guard let idToken = user.idToken?.tokenString else {
				self.errorMessage = Localization.noIdToken.localizedString
				print("[GoogleAuth][ERROR] Thiếu idToken")
				return
			}

			print("[GoogleAuth] Đăng nhập thành công với Google")
			print("[GoogleAuth] Tên: \(user.profile?.name ?? "nil")")
			print("[GoogleAuth] Email: \(user.profile?.email ?? "nil")")

			self.tokenSocial = TokenSocial(
				social: "google",
				token: idToken,
				codeVerifier: nil,
				name: user.profile?.name,
				email: user.profile?.email,
				facebookId: nil
			)

			print("[GoogleAuth] TokenSocial đã được tạo: \(String(describing: self.tokenSocial))")
		}
	}

	func signOut() {
		GIDSignIn.sharedInstance.signOut()
		self.tokenSocial = nil
		print("[GoogleAuth] Đã đăng xuất Google")
	}
}
