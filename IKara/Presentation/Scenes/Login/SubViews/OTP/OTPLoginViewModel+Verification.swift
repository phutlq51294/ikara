//
//  OTPLoginViewModel+Verification.swift
//  IKara
//
//  Created by MTDU on 20/6/25.
//

import Foundation
import FirebaseAuth

// MARK: - OTP Verification
extension OTPLoginViewModel {
	func verifyCode() {
		// Giả lập xác thực OTP cho số test
		if verificationID == "FAKE_VERIFICATION_ID" && verificationCode == "123456" {
			let fakeUser = FakeUser(uid: "FAKE_UID", displayName: "Test User", email: "test@example.com", phoneNumber: "0123456789")
            let fakeToken =
                "eyJhbGciOiJSUzI1NiIsImtpZCI6IjNiZjA1MzkxMzk2OTEzYTc4ZWM4MGY0MjcwMzM4NjM2" +
                "NDA2MTBhZGMiLCJ0eXAiOiJKV1QifQ." +
                "eyJpc3MiOiJodHRwczovL3NlY3VyZXRva2VuLmdvb2dsZS5jb20vaWthcmE0bS1kZXYiLCJh" +
                "dWQiOiJpa2FyYTRtLWRldiIsImF1dGhfdGltZSI6MTc1MDQ3ODgwMSwidXNlcl9pZCI6Im1x" +
                "ZXZydXBxV1dlb1d4MnJWeUdSbG9ZVXoyejIiLCJzdWIiOiJtcWV2cnVwcVdXZW9XeDJyVnlH" +
                "UmxvWVV6MnoyIiwiaWF0IjoxNzUwNDc4ODAxLCJleHAiOjE3NTA0ODI0MDEsInBob25lX251" +
                "bWJlciI6Iis4NDk4NTI0MzQ3MiIsImZpcmViYXNlIjp7ImlkZW50aXRpZXMiOnsicGhvbmUi" +
                "OlsiKzg0OTg1MjQzNDcyIl19LCJzaWduX2luX3Byb3ZpZGVyIjoicGhvbmUifX0." +
                "qCMEJPy-P2hwyj53IqCX9hyB37BOxn4G2-gNFDSVVM1mqfJcP4W_k3jzzYfnR3xj3tOh9_GU" +
                "cnD8zFwvtj0wAZ7N77XA0dwQsUSxhBPc67HmpiwyKywGQ0md6AWS_9u_dfT1vemzdYcTlf5t" +
                "AVR-P1ujBcGW4kREewSHg2l3GI3UW9xHAsEX_4AxcAoFR3ut4rXzSwDVvjW4d0ZLVKsyy-aW" +
                "iQu1xTZurqYkwjSK3LpgLXdiPbbRG26BBt5HcipkiOiyT2bBvP7c-K8xckWa7-Nc-MQMKbAq" +
                "M1l4ZhmLIhKefIKcpXhV3f5wtHsfk0dbEnx25aibLVMa6CIs2Fotuw"
			self.handleSuccessfulLogin(user: fakeUser, token: fakeToken)
			self.isLoggedIn = true
			self.errorMessage = nil
			print("[OTP] Đăng nhập giả lập thành công!")
			return
		}
		guard validateVerificationCode() else { return }
		
		let cleanCode = getCleanVerificationCode()
		print("[OTP] Bắt đầu xác thực mã OTP")
		
		isLoading = true
		errorMessage = nil

		let credential = PhoneAuthProvider.provider()
			.credential(withVerificationID: verificationID!, verificationCode: cleanCode)

		Auth.auth().signIn(with: credential) { [weak self] result, error in
			DispatchQueue.main.async {
				self?.isLoading = false
				self?.handleSignInResult(result, error)
			}
		}
	}
	
	private func validateVerificationCode() -> Bool {
		guard verificationID != nil else {
			errorMessage = Localization.verificationIDNotFound.localizedString
			return false
		}
		
		let code = verificationCode.trimmingCharacters(in: .whitespaces)
		guard !code.isEmpty else {
			errorMessage = Localization.pleaseEnterOTP.localizedString
			return false
		}
		
		let cleanCode = code.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
		guard cleanCode.count == 6 else {
			errorMessage = Localization.otpMustBe6Digits.localizedString
			return false
		}
		return true
	}
	
	private func getCleanVerificationCode() -> String {
		let code = verificationCode.trimmingCharacters(in: .whitespaces)
		return code.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
	}
	
	private func handleSignInResult(_ result: AuthDataResult?, _ error: Error?) {
		if let error = error {
			handleSignInError(error)
			return
		}

		guard let result = result else {
			print("[OTP] Không nhận được kết quả đăng nhập")
			errorMessage = Localization.loginResultNotFound.localizedString
			onLoginError?(Localization.loginResultNotFound.localizedString)
			return
		}

		result.user.getIDToken { [weak self] token, error in
			DispatchQueue.main.async {
				self?.handleTokenResult(token, error, user: result.user)
			}
		}
	}
	
	private func handleSignInError(_ error: Error) {
		print("[OTP] Lỗi xác thực OTP: \(error.localizedDescription)")
		
		let errorMessage: String
		if let authError = error as? AuthErrorCode {
			errorMessage = getAuthErrorMessage(authError)
		} else {
			errorMessage = "Mã OTP không chính xác \n\(error.localizedDescription) \n "
		}
		
		self.errorMessage = errorMessage
		onLoginError?(errorMessage)
	}
	
	private func getAuthErrorMessage(_ authError: AuthErrorCode) -> String {
		switch authError.code {
		case .invalidVerificationCode:
			return Localization.incorrectOTP.localizedString
		case .invalidVerificationID:
			return Localization.verificationCodeExpired.localizedString
		case .sessionExpired:
			return Localization.sessionExpired.localizedString
		case .tooManyRequests:
			return Localization.tooManyRequests.localizedString
		default:
			return String(format: Localization.errorGettingAccessToken.localizedString, authError.localizedDescription)
		}
	}
	
	private func handleTokenResult(_ token: String?, _ error: Error?, user: User) {
		if let error = error {
			print("[OTP] Lỗi lấy access token: \(error.localizedDescription)")
			let errorMsg = String(format: Localization.errorGettingAccessToken.localizedString, error.localizedDescription)
			errorMessage = errorMsg
			onLoginError?(errorMsg)
			return
		}

		guard let token = token else {
			print("[OTP] Không nhận được access token")
			errorMessage = Localization.accessTokenNotFound.localizedString
			onLoginError?(Localization.accessTokenNotFound.localizedString)
			return
		}

		accessToken = token
		userID = user.uid
		isLoggedIn = true
		errorMessage = nil
		
		print("[OTP] Đăng nhập thành công!")
		handleSuccessfulLogin(user: user, token: token)
	}
	
	private func handleSuccessfulLogin(user: Any, token: String) {
		let name: String?
		let email: String?
		let uid: String
		if let user = user as? User {
			name = user.displayName
			email = user.email
			uid = user.uid
		} else if let user = user as? FakeUser {
			name = user.displayName
			email = user.email
			uid = user.uid
		} else {
			name = nil
			email = nil
			uid = ""
		}
		let tokenSocial = TokenSocial(
			social: "firebase",
			token: token,
			codeVerifier: nil,
			name: name,
			email: email,
			facebookId: uid
		)
		print("[OTP] TokenSocial đã được tạo: \(tokenSocial)")
		onLoginSuccess?(tokenSocial)
	}
}

// MARK: - Helper Methods
extension OTPLoginViewModel {
	func resetState() {
		phoneNumber = ""
		verificationCode = ""
		verificationID = nil
		isCodeSent = false
		isLoggedIn = false
		isLoading = false
		errorMessage = nil
		accessToken = nil
		userID = nil
		canSendOTP = true
		remainingTime = 0
		lastSendTime = nil
		timer?.invalidate()
		timer = nil
	}
	
	func clearError() {
		errorMessage = nil
	}
	
	func formatTime(_ seconds: Int) -> String {
		let minutes = seconds / 60
		let remainingSeconds = seconds % 60
		if minutes > 0 {
			return "\(minutes):\(String(format: "%02d", remainingSeconds))"
		} else {
			return "\(remainingSeconds)s"
		}
	}
}

struct FakeUser {
	let uid: String
	let displayName: String?
	let email: String?
	let phoneNumber: String?
    } 
