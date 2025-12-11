//
//  OTPLoginViewModel.swift
//  IKara
//
//  Created by MTDU on 20/6/25.
//

import Foundation
import FirebaseAuth
import SwiftUI

class OTPLoginViewModel: ObservableObject {
	@Published var phoneNumber = ""
	@Published var verificationCode = ""
	@Published var verificationID: String?
	@Published var isCodeSent = false
	@Published var isLoggedIn = false
	@Published var isLoading = false
	@Published var errorMessage: String?
	@Published var accessToken: String?
	@Published var userID: String?
	@Published var canSendOTP = true
	@Published var remainingTime: Int = 0
	
	// Callback để thông báo cho LoginViewModel
	var onLoginSuccess: ((TokenSocial) -> Void)?
	var onLoginError: ((String) -> Void)?
	
    var timer: Timer?
	var lastSendTime: Date?
	let minIntervalBetweenRequests: TimeInterval = 60 // 60 giây
}

// MARK: - OTP Sending
extension OTPLoginViewModel {
    func sendOTP() {
        // Giả lập cho số test
        if phoneNumber.trimmingCharacters(in: .whitespaces) == "0123456789" {
            self.verificationID = "FAKE_VERIFICATION_ID"
            self.isCodeSent = true
            self.errorMessage = nil
            print("[OTP] Đã gửi OTP giả lập tới 0123456789")
            return
        }
        guard validatePhoneNumber() else { return }
        guard checkRateLimit() else { return }
        
        let formattedPhone = formatPhoneNumber()
        print("[OTP] Bắt đầu gửi OTP tới: \(formattedPhone)")
        print("[OTP] Firebase Project ID: ikara-ios")
        print("[OTP] Bundle ID: com.vnapp.iKara")
        
        isLoading = true
        errorMessage = nil
        lastSendTime = Date()
        
        PhoneAuthProvider.provider()
            .verifyPhoneNumber(formattedPhone, uiDelegate: nil) { [weak self] verificationID, error in
                DispatchQueue.main.async {
                    self?.handleSendOTPResult(verificationID, error, formattedPhone)
                }
            }
    }
	
	private func validatePhoneNumber() -> Bool {
		let phone = phoneNumber.trimmingCharacters(in: .whitespaces)
		guard !phone.isEmpty else {
			errorMessage = Localization.pleaseEnterPhoneNumber.localizedString
			return false
		}
		let cleanPhone = phone.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
		guard cleanPhone.count >= 9 else {
			errorMessage = Localization.invalidPhoneNumber.localizedString
			return false
		}
		return true
	}
	
	private func formatPhoneNumber() -> String {
		let phone = phoneNumber.trimmingCharacters(in: .whitespaces)
		if phone.hasPrefix("+") {
			return phone
		} else if phone.hasPrefix("84") {
			return "+\(phone)"
		} else if phone.hasPrefix("0") {
			return "+84\(String(phone.dropFirst()))"
		} else {
			return "+84\(phone)"
		}
	}
	
	private func checkRateLimit() -> Bool {
		guard canSendOTP else {
			if remainingTime > 0 {
				errorMessage = String(format: Localization.pleaseWaitBeforeResend.localizedString, formatTime(remainingTime))
			} else {
				errorMessage = Localization.processingPreviousRequest.localizedString
			}
			return false
		}
		
		if let lastSend = lastSendTime {
			let timeSinceLastSend = Date().timeIntervalSince(lastSend)
			if timeSinceLastSend < minIntervalBetweenRequests {
				let remaining = Int(minIntervalBetweenRequests - timeSinceLastSend)
				// Khởi động timer đếm ngược nếu chưa có timer đang chạy
				if timer == nil || !timer!.isValid {
					startTimer(duration: remaining)
				}
				return false
			}
		}
		return true
	}
	
	private func handleSendOTPResult(_ verificationID: String?, _ error: Error?, _ formattedPhone: String) {
		isLoading = false
		
		if let error = error {
			handleSendOTPError(error)
			return
		}

		guard let verificationID = verificationID else {
			print("[OTP] Không nhận được verification ID")
			errorMessage = Localization.verificationIDNotFound.localizedString
			return
		}

		self.verificationID = verificationID
		isCodeSent = true
		errorMessage = nil
		print("[OTP] Đã gửi mã OTP thành công tới \(formattedPhone)")
		print("[OTP] Verification ID: \(verificationID)")
		startTimer(duration: 60)
	}
	
	private func handleSendOTPError(_ error: Error) {
		print("[OTP] Lỗi gửi OTP: \(error.localizedDescription)")
		print("[OTP] Error details: \(error)")
		
		// Debug thêm thông tin chi tiết
		if let authError = error as? AuthErrorCode {
			print("[OTP] AuthErrorCode: \(authError.code.rawValue)")
			print("[OTP] AuthError description: \(authError.localizedDescription)")
		}
		
		// Kiểm tra xem có phải lỗi liên quan đến số điện thoại không hợp lệ không
		let isInvalidPhoneError = checkIfInvalidPhoneError(error)
		
		let errorMessage: String
		if isInvalidPhoneError {
			errorMessage = Localization.invalidPhoneNumber.localizedString
		} else if let authError = error as? AuthErrorCode {
			errorMessage = getSendOTPErrorMessage(authError)
		} else {
			if error.localizedDescription.contains("blocked all requests") {
				startTimer(duration: 300)
				errorMessage = Localization.deviceBlockedTooManyRequests.localizedString
			} else {
				errorMessage = String(format: Localization.errorGettingAccessToken.localizedString, error.localizedDescription)
			}
		}
		self.errorMessage = errorMessage
	}
	
	/// Kiểm tra xem lỗi có phải là lỗi số điện thoại không hợp lệ không
	private func checkIfInvalidPhoneError(_ error: Error) -> Bool {
		// Kiểm tra AuthErrorCode với code invalidPhoneNumber
		if let authError = error as? AuthErrorCode {
			if authError.code == .invalidPhoneNumber {
				return true
			}
		}
		
		// Kiểm tra error description chứa "TOO_LONG" hoặc các từ khóa liên quan
		let errorDescription = error.localizedDescription.uppercased()
		if errorDescription.contains("TOO_LONG") ||
		   errorDescription.contains("TOO_SHORT") ||
		   errorDescription.contains("INVALID_PHONE") {
			return true
		}
		
		// Kiểm tra userInfo có chứa ERROR_INVALID_PHONE_NUMBER
		let nsError = error as NSError
		if let errorName = nsError.userInfo["FIRAuthErrorUserInfoNameKey"] as? String {
			if errorName.contains("INVALID_PHONE") || errorName == "ERROR_INVALID_PHONE_NUMBER" {
				return true
			}
		}
		
		// Kiểm tra error code 17042 (TOO_LONG) hoặc các code liên quan đến invalid phone
		if nsError.code == 17042 || nsError.code == 17026 {
			return true
		}
		
		return false
	}
	
	private func getSendOTPErrorMessage(_ authError: AuthErrorCode) -> String {
		switch authError.code {
		case .invalidPhoneNumber:
			return Localization.invalidPhoneNumber.localizedString
		case .tooManyRequests:
			startTimer(duration: 300)
			return Localization.tooManyRequests.localizedString
		case .networkError:
			return Localization.networkError.localizedString
		default:
			return String(format: Localization.errorGettingAccessToken.localizedString, authError.localizedDescription)
		}
	}
	
	private func startTimer(duration: Int) {
		canSendOTP = false
		remainingTime = duration
		
		timer?.invalidate()
		timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
			guard let self = self else { return }
			if self.remainingTime > 0 {
				self.remainingTime -= 1
				// Cập nhật errorMessage với thời gian còn lại để hiển thị đếm ngược
				// Chỉ cập nhật nếu errorMessage hiện tại là về resend hoặc nil
				// Không ghi đè các error message khác (như lỗi verify OTP)
				if !self.canSendOTP {
					let currentError = self.errorMessage ?? ""
					let isResendError = currentError.contains("trước khi gửi lại OTP") || 
									   currentError == Localization.processingPreviousRequest.localizedString ||
									   currentError.isEmpty
					if isResendError {
						self.errorMessage = String(format: Localization.pleaseWaitBeforeResend.localizedString, self.formatTime(self.remainingTime))
					}
				}
			} else {
				self.canSendOTP = true
				self.timer?.invalidate()
				self.timer = nil
				// Chỉ clear errorMessage nếu nó là về resend, không clear lỗi verify OTP
				let currentError = self.errorMessage ?? ""
				if currentError.contains("trước khi gửi lại OTP") || 
				   currentError == Localization.processingPreviousRequest.localizedString {
					self.errorMessage = nil
				}
			}
		}
	}
}
