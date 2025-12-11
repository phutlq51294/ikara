//
//  OTPLoginView+Forms.swift
//  IKara
//
//  Created by MTDU on 20/6/25.
//

import SwiftUI

// MARK: - Success View
extension OTPLoginView {
    var SuccessView: some View {
        VStack(spacing: 20.h) {
            // Success icon
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)
            
            // Success message
            Text(Localization.authenticationSuccess.localizedString)
                .font(.roboto(size: 24.w))
                .fontWeight(.bold)
                .foregroundColor(.black)
            
            Text(Localization.processingLogin.localizedString)
                .font(.roboto(size: 16.w))
                .fontWeight(.regular)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            // User info
            VStack(alignment: .leading, spacing: 8.h) {
                Text(Localization.authenticationInfo.localizedString)
                    .font(.roboto(size: 14.w))
                    .fontWeight(.medium)
                    .foregroundColor(.black)
                
                VStack(alignment: .leading, spacing: 4.h) {
                    Text(String(format: Localization.phoneNumber.localizedString, viewModel.phoneNumber))
                        .font(.roboto(size: 12.w))
                        .foregroundColor(.gray)
                    
                    if let userID = viewModel.userID {
                        Text(String(format: Localization.userID.localizedString, userID))
                            .font(.roboto(size: 12.w))
                            .foregroundColor(.gray)
                    }
                    
                    if let token = viewModel.accessToken {
                        Text(String(format: Localization.accessToken.localizedString, String(token.prefix(20))))
                            .font(.roboto(size: 12.w))
                            .foregroundColor(.gray)
                    }
                }
                .padding(12.w)
                .background(Color.white)
                .cornerRadius(8.w)
                .overlay(
                    RoundedRectangle(cornerRadius: 8.w)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
            }
            .padding(.horizontal, 20.w)
        }
    }
}

// MARK: - Phone Number Form
extension OTPLoginView {
    @ViewBuilder
    var PhoneNumberForm: some View {
        if #available(iOS 15.0, *) {
            PhoneNumberFormView(viewModel: viewModel)
        } else {
            PhoneNumberFormViewLegacy(viewModel: viewModel)
        }
    }
}

@available(iOS 15.0, *)
struct PhoneNumberFormView: View {
    @ObservedObject var viewModel: OTPLoginViewModel
    @FocusState private var isPhoneNumberFocused: Bool
    
    var body: some View {
        VStack(spacing: 30.h) {
            // Phone number input
            VStack(spacing: 12.5.h) {
                TextField(Localization.enterPhoneNumber.localizedString, text: $viewModel.phoneNumber)
                    .font(.roboto(size: 14.h))
                    .modifier(OTPLoginView.KerningModifier(value: 0.28))
                    .keyboardType(.phonePad)
                    .textContentType(.telephoneNumber)
                    .focused($isPhoneNumberFocused)
                    .padding(.vertical, 10.w)
                    .frame(width: 288.w, height: 15.h)
                
                // Underline
                Capsule()
                    .frame(width: 288.w, height: 1.h)
                    .foregroundColor(Color.gray.opacity(0.5))
            }
            // Send OTP button
            Button(action: {
                viewModel.sendOTP()
            }) {
                Text(Localization.sendOTP.localizedString)
                    .font(.roboto(size: 16.h))
                    .kerning(0.24)
                    .fontWeight(.bold)
                    .lineSpacing(3.h)
                    .foregroundColor(.white)
                    .frame(width: 288.w, height: 50.h)
                    .background(viewModel.phoneNumber.isEmpty ? Color.gray.opacity(0.6) : ColorDefine.blue19A4FA.color)
                    .cornerRadius(30.w)
            }
            .disabled(viewModel.phoneNumber.isEmpty )
             
            // Error message display (if any)
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.roboto(size: 14.w))
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
        }
        .onAppear {
            // Tự động mở keyboard khi vào màn hình
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isPhoneNumberFocused = true
            }
        }
    }
}

// Fallback cho iOS 13-14
struct PhoneNumberFormViewLegacy: View {
    @ObservedObject var viewModel: OTPLoginViewModel
    
    var body: some View {
        VStack(spacing: 30.h) {
            // Phone number input
            VStack(spacing: 12.5.h) {
                PhoneNumberTextFieldWrapper(text: $viewModel.phoneNumber)
                    .font(.roboto(size: 14.h))
                    .modifier(OTPLoginView.KerningModifier(value: 0.28))
                    .padding(.vertical, 10.w)
                    .frame(width: 288.w, height: 15.h)
                
                // Underline
                Capsule()
                    .frame(width: 288.w, height: 1.h)
                    .foregroundColor(Color.gray.opacity(0.5))
            }
            // Send OTP button
            Button(action: {
                viewModel.sendOTP()
            }) {
                Text(Localization.sendOTP.localizedString)
                    .font(.roboto(size: 16.h))
                    .kerning(0.24)
                    .fontWeight(.bold)
                    .lineSpacing(3.h)
                    .foregroundColor(.white)
                    .frame(width: 288.w, height: 50.h)
                    .background(viewModel.phoneNumber.isEmpty ? Color.gray.opacity(0.6) : ColorDefine.blue19A4FA.color)
                    .cornerRadius(30.w)
            }
            .disabled(viewModel.phoneNumber.isEmpty )
             
            // Error message display (if any)
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.roboto(size: 14.w))
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
        }
    }
}

struct PhoneNumberTextFieldWrapper: UIViewRepresentable {
    @Binding var text: String
    
    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.placeholder = Localization.enterPhoneNumber.localizedString
        textField.keyboardType = .phonePad
        textField.textContentType = .telephoneNumber
        textField.delegate = context.coordinator
        textField.font = UIFont.systemFont(ofSize: 14)
        // Tự động mở keyboard khi view được tạo
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            textField.becomeFirstResponder()
        }
        return textField
    }
    
    func updateUIView(_ uiView: UITextField, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextFieldDelegate {
        var parent: PhoneNumberTextFieldWrapper
        
        init(_ parent: PhoneNumberTextFieldWrapper) {
            self.parent = parent
        }
        
        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            if let text = textField.text,
               let textRange = Range(range, in: text) {
                let updatedText = text.replacingCharacters(in: textRange, with: string)
                parent.text = updatedText
            }
            return true
        }
    }
}

// MARK: - OTP Form
extension OTPLoginView {
    var OTPForm: some View {
        VStack(spacing: 0) {
            
            if #available(iOS 15.0, *) {
                OTPTextField(text: $viewModel.verificationCode, size: 6)
                    .padding(.top, 19.h)
            } else {
                // Fallback on earlier versions
            }
            
            Spacer().frame(height: 29.5.h)
            
            // Verify button
            Button(action: {
                viewModel.verifyCode()
            }) {
                Text(Localization.confirm.localizedString.uppercased())
                    .font(.roboto(size: 16.h))
                    .kerning(0.24)
                    .fontWeight(.bold)
                    .lineSpacing(3.h)
                    .foregroundColor(.white)
                    .frame(width: 288.w, height: 50.h)
                    .background(
                        viewModel.verificationCode.count < 6
                            ? Color.gray.opacity(0.6)
                            : ColorDefine.blue19A4FA.color
                    )
                    .cornerRadius(30.w)
            }
            .disabled(viewModel.verificationCode.count < 6)
            
            Spacer().frame(height: 13.h)
            
            // Resend OTP button
            Button(action: {
                viewModel.sendOTP()
            }) {
                HStack {
                    if !viewModel.canSendOTP && viewModel.remainingTime > 0 {
                        (
                            Text(Localization.pleaseWait.localizedString)
                                .foregroundColor(.gray) +
                            Text(viewModel.formatTime(viewModel.remainingTime))
                                .foregroundColor(ColorDefine.blue19A4FA.color) +
                            Text(Localization.toGetOTP.localizedString)
                                .foregroundColor(.gray)
                        )
                        .font(.roboto(size: 14.w))
                        .fontWeight(.regular)
                    } else {
                        Text(Localization.resendOTP.localizedString)
                            .font(.roboto(size: 14.w))
                            .fontWeight(.regular)
                            .kerning(0.28)
                            .foregroundColor(ColorDefine.blue19A4FA.color)
                            .underline()
                    }
                }
            }
            .disabled(!viewModel.canSendOTP)
            
            // Error message - không hiển thị message "Vui lòng đợi ... trước khi gửi lại OTP"
            if let errorMessage = viewModel.errorMessage,
               !errorMessage.contains("trước khi gửi lại OTP") {
                VStack(spacing: 8.h) {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                        Text(Localization.error.localizedString)
                            .font(.roboto(size: 14.w))
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                    }
                    
                    Text(errorMessage)
                        .font(.roboto(size: 14.w))
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                }
                .padding(16.w)
                .background(Color.red.opacity(0.1))
                .cornerRadius(8.w)
                .padding(.top, 20.w)
                .padding(.horizontal, 20.w)
            }
        }
        .padding(.horizontal, 20.w)
    }
}

@available(iOS 15.0, *)
struct HiddenCursorTextFieldWrapper: UIViewRepresentable {
    @Binding var text: String
    @Binding var isFocused: Bool
    let maxLength: Int
    
    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.tintColor = .clear
        textField.textColor = .clear
        textField.backgroundColor = .clear
        textField.keyboardType = .numberPad
        textField.textContentType = .oneTimeCode
        textField.borderStyle = .none
        textField.delegate = context.coordinator
        return textField
    }
    
    func updateUIView(_ uiView: UITextField, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }
        if isFocused && !uiView.isFirstResponder {
            uiView.becomeFirstResponder()
        } else if !isFocused && uiView.isFirstResponder {
            uiView.resignFirstResponder()
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextFieldDelegate {
        var parent: HiddenCursorTextFieldWrapper
        
        init(_ parent: HiddenCursorTextFieldWrapper) {
            self.parent = parent
        }
        
        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            // Lọc chỉ lấy số từ string được nhập/paste
            let numericString = string.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
            
            guard !numericString.isEmpty || string.isEmpty else {
                return false
            }
            
            let currentText = textField.text ?? ""
            guard let textRange = Range(range, in: currentText) else {
                return false
            }
            
            // Thay thế phần được chọn bằng số đã lọc
            let updatedText = currentText.replacingCharacters(in: textRange, with: numericString)
            
            // Giới hạn độ dài tối đa
            let limitedText = String(updatedText.prefix(parent.maxLength))
            
            // Cập nhật text
            parent.text = limitedText
            
            // Cập nhật textField để đồng bộ
            textField.text = limitedText
            
            return false
        }
        
        func textFieldDidBeginEditing(_ textField: UITextField) {
            parent.isFocused = true
        }
        
        func textFieldDidEndEditing(_ textField: UITextField) {
            parent.isFocused = false
        }
    }
}

@available(iOS 15.0, *)
struct OTPTextField: View {
    @Binding var text: String
    let size: Int
    
    @State private var isFocused: Bool = false
    @State private var cursorOpacity: Double = 1.0
    @State private var cursorTimer: Timer?
    
    var body: some View {
        HStack(spacing: 14.w) {
            ForEach(0..<size, id: \.self) { index in
                VStack(spacing: 14.h) {
                    ZStack {
                        Text(getPinDigit(at: index))
                            .font(.roboto(size: 24.w))
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                            .frame(minWidth: 20.w)
                        
                        // Con trỏ nhấp nháy
                        if isFocused && index == text.count && text.count < size {
                            Rectangle()
                                .frame(width: 1.w, height: 14.h)
                                .foregroundColor(ColorDefine.blue19A4FA.color)
                                .opacity(cursorOpacity)
                                .offset(x: -11.w)
                        }
                    }
                    
                    Capsule()
                        .frame(width: 36.w, height: 1.h)
                        .offset(y: -10.h)
                        .foregroundColor(
                            index < text.count
                                ? ColorDefine.blue19A4FA.color
                                : Color.gray.opacity(0.5)
                        )
                }
            }
        }
        .background(
            HiddenCursorTextFieldWrapper(text: $text, isFocused: $isFocused, maxLength: size)
                .frame(width: 1, height: 1)
                .opacity(0)
        )
        .onTapGesture {
            isFocused = true
        }
        .onChange(of: isFocused) { focused in
            if focused {
                startCursorAnimation()
            } else {
                stopCursorAnimation()
            }
        }
        .onChange(of: text.count) { count in
            if isFocused && count < size {
                startCursorAnimation()
            } else {
                stopCursorAnimation()
            }
        }
        .onAppear {
            // Tự động focus khi view xuất hiện
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isFocused = true
            }
        }
        .onDisappear {
            stopCursorAnimation()
        }
    }
    
    private func getPinDigit(at index: Int) -> String {
        guard text.count > index else {
            return " "
        }
        let charIndex = text.index(text.startIndex, offsetBy: index)
        return String(text[charIndex])
    }
    
    private func startCursorAnimation() {
        stopCursorAnimation()
        cursorOpacity = 1.0
        cursorTimer = Timer.scheduledTimer(withTimeInterval: 0.6, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.3)) {
                cursorOpacity = cursorOpacity == 1.0 ? 0.0 : 1.0
            }
        }
    }
    
    private func stopCursorAnimation() {
        cursorTimer?.invalidate()
        cursorTimer = nil
        cursorOpacity = 0
    }
}
