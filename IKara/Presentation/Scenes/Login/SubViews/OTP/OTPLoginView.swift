//
//  OTPLoginView.swift
//  IKara
//
//  Created by MTDU on 20/6/25.
//

import SwiftUI

struct OTPLoginView: View {
    @ObservedObject var viewModel: OTPLoginViewModel
    var onBack: (() -> Void)?
    var onLoginSuccess: ((TokenSocial) -> Void)?
    var onLoginError: ((String) -> Void)?
    
    var body: some View {
        ZStack {
            // Change background to white as per the design
            ColorDefine.whiteF2F4FA.color
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 0) {
                // Header
                HeaderView
                    .padding(.top, 20.5.h)
                
                Spacer().frame(height: 63.5.h)
                
                // Title and Subtitle
                TitleView
                
                Spacer().frame(height: 39.h)
                
                // Form content
                if viewModel.isCodeSent {
                    OTPForm
                        .padding(.top, -15.5.h)
                } else {
                    PhoneNumberForm
                }
                
                Spacer()
            }
            .padding(.horizontal, 15.5.w)
            
            // Loading overlay
            if viewModel.isLoading {
                LoadingView()
                    .transition(.opacity)
                    .zIndex(999)
            }
        }
        .navigationBarHidden(true) // Hide the default navigation bar
        .disabled(viewModel.isLoading)
        .allowsHitTesting(!viewModel.isLoading)
        .onAppear {
            viewModel.onLoginSuccess = onLoginSuccess
            viewModel.onLoginError = onLoginError
        }
    }
}

// MARK: - UI Components
extension OTPLoginView {
    private var HeaderView: some View {
        HStack {
            Button(action: {
                if viewModel.isCodeSent {
                    viewModel.isCodeSent = false
                    viewModel.verificationCode = ""
                    viewModel.errorMessage = nil
                } else {
                    onBack?()
                }
            }) {
                Img.icBack.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: 10, height: 17)
                    .foregroundColor(.black)
            }
            
            Spacer()
            
            Text(Localization.loginWithPhone.localizedString)
                .font(.roboto(size: 18.h))
                .fontWeight(.bold)
                .lineSpacing(3.h)
                .foregroundColor(.black)
                .padding(.top, -1.h)
            
            Spacer()
            
            // Dummy view để cân bằng nút back và căn giữa tiêu đề
            Color.clear.frame(width: 10, height: 17)
        }
    }
    
    private var TitleView: some View {
        VStack(spacing: 10.5.h) {
            Text(Localization.verifyPhone.localizedString)
                .font(.roboto(size: 16.h))
                .fontWeight(.bold)
                .kerning(0.32)
                .foregroundColor(.black)
                .frame(width: 173.w, height: 20.h)
            
            Text(
                viewModel.isCodeSent
                    ? Localization.enterOTP.localizedString
                    : Localization.enterPhoneForOTP.localizedString
            )
                .font(.roboto(size: 14.h))
                .fontWeight(.regular)
                .kerning(0.28)
                .lineSpacing(1.5.h)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(width: 225.w, alignment: .top)
                .clipped()
        }
    }
    
    struct KerningModifier: ViewModifier {
        let value: CGFloat
        
        func body(content: Content) -> some View {
            if #available(iOS 16.0, *) {
                content.kerning(value)
            } else {
                content // Không áp dụng kerning
            }
        }
    }
}

#if DEBUG
struct OTPLoginView_Previews: PreviewProvider {
    static var previews: some View {
        // --- Preview cho trạng thái nhập số điện thoại ---
        let phoneEntryViewModel = OTPLoginViewModel()
        
        // --- Preview cho trạng thái nhập mã OTP ---
        let otpEntryViewModel = OTPLoginViewModel()
        otpEntryViewModel.isCodeSent = true
        otpEntryViewModel.phoneNumber = "0987654321"
        
        return Group {
            // Màn hình nhập SĐT
            OTPLoginView(viewModel: phoneEntryViewModel, onBack: {})
                .previewDisplayName("1. Nhập số điện thoại")
            
            // Màn hình nhập mã OTP
            OTPLoginView(viewModel: otpEntryViewModel, onBack: {})
                .previewDisplayName("2. Nhập mã OTP")
        }
    }
}
#endif
