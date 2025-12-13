//
//  LoginView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI

struct LoginView: View {
	@ObservedObject var viewModel = LoginViewModel()
	@ObservedObject var otpViewModel = OTPLoginViewModel()
	@EnvironmentObject var mainViewModel: Application
	@State private var showPrivacyPolicy = false
	@State private var showTermsOfUse = false
 
	var body: some View {
		ZStack {
		if viewModel.isShowingEditProfileMobile, let editProfileViewModel = viewModel.editProfileMobileViewModel {
			EditProfileMobileView(
				onComplete: {
					viewModel.handleEditProfileMobileComplete()
				},
				onBack: {
					viewModel.handleEditProfileMobileBack()
				}
			)
			.environmentObject(editProfileViewModel)
			} else if viewModel.isShowingOTP {
				OTPLoginView(
					viewModel: otpViewModel,
					onBack: {
						viewModel.isShowingOTP = false
						viewModel.isLoading = false
					},
					onLoginSuccess: { tokenSocial in
						viewModel.handleOTPLogin(tokenSocial: tokenSocial)
					},
					onLoginError: { errorMessage in
						viewModel.errorMessage = errorMessage
						viewModel.isLoading = false
					}
				)
				.environmentObject(mainViewModel)
			} else if viewModel.isShowingRecentLogin {
				RecentLoginView(
					viewModel: viewModel,
					accounts: viewModel.accounts,
					showPrivacyPolicy: $showPrivacyPolicy,
					showTermsOfUse: $showTermsOfUse
				)
			} else {
				NewLoginView(
					viewModel: viewModel,
					showPrivacyPolicy: $showPrivacyPolicy,
					showTermsOfUse: $showTermsOfUse
				)
			}
            if viewModel.isLoading || viewModel.fetchState == .loading {
				ZStack {
					Color.black.opacity(0.3)
						.edgesIgnoringSafeArea(.all)
					LoadingView()
				}
			}
			
			// WebView hiển thị trên cùng khi được bật
			if showPrivacyPolicy {
				TermsWebView(
					url: URL(string: "https://www.ikara.co/privacy-policy") ?? URL(fileURLWithPath: ""),
					title: Localization.loginTermsPrivacy.localizedString.capitalizingFirstLetter(),
					onBack: {
						showPrivacyPolicy = false
					}
				)
				.zIndex(1000)
			} else if showTermsOfUse {
				TermsWebView(
					url: URL(string: "https://www.ikara.co/term") ?? URL(fileURLWithPath: ""),
					title: Localization.loginTermsUsage.localizedString.capitalizingFirstLetter(),
					onBack: {
						showTermsOfUse = false
					}
				)
				.zIndex(1000)
			}
		}
        .onAppear {
            viewModel.getRecentLogin()
        }
		.onValueChanged(of: viewModel.isShowingEditProfileMobile) { isShowing in
			if isShowing {
				// Xóa dữ liệu OTP và số điện thoại khi chuyển qua trang edit profile
				otpViewModel.resetState()
			}
		}
		.disabled(viewModel.isLoading)
		.allowsHitTesting(!viewModel.isLoading)
	}
}

struct NewLoginView: View {
	@EnvironmentObject var mainViewModel: Application
	@ObservedObject var viewModel: LoginViewModel
	@Binding var showPrivacyPolicy: Bool
	@Binding var showTermsOfUse: Bool
	@State private var logoScale: CGFloat = 0.5
	@State private var logoOpacity: Double = 0
	@State private var buttonsOffset: CGFloat = 50
	@State private var buttonsOpacity: Double = 0
	
	var body: some View {
		ZStack(alignment: .topTrailing) {
			// Modern gradient background
			AnimatedGradientBackground()
				.edgesIgnoringSafeArea(.all)
			
			VStack {
				Spacer().frame(height: 62.h)
				LoginLogo
				Spacer().frame(height: 34.5.h)
				SubTitle
				Spacer().frame(height: 41.5.h)

                VStack(spacing: 16.h) {
                    ForEach(Array(SignInButtonType.allCases.enumerated()), id: \.element) { index, type in
                        SignInButton(
                            type: type,
                            action: {
                                viewModel.signIn(type: type)
                            },
                            isRecent: viewModel.isRecentLogin(for: type)
                        )
                        .offset(y: buttonsOffset)
                        .opacity(buttonsOpacity)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(index) * 0.1), value: buttonsOffset)
                    }
                }
				Spacer().frame(height: 42.h)
				TermsAndConditions(
					showPrivacyPolicy: $showPrivacyPolicy,
					showTermsOfUse: $showTermsOfUse
				)
				.opacity(buttonsOpacity)
				Spacer()
			}

			CloseButton
				.padding(.top, 8.w)
		}
		.onAppear {
			withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
				logoScale = 1.0
				logoOpacity = 1.0
			}
			withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
				buttonsOffset = 0
				buttonsOpacity = 1.0
			}
		}
	}

	var LoginLogo: some View {
		Img.icLogin.image
			.resizable()
			.frame(width: 174.35.w, height: 169.w)
			.scaleEffect(logoScale)
			.opacity(logoOpacity)
			.shadow(
				color: ModernColors.neonBlue.opacity(0.3),
				radius: 20,
				y: 10
			)
	}
	
	var SubTitle: some View {
		Text(Localization.loginSubtitle.localizedString)
			.font(.roboto(size: 16.h))
			.fontWeight(.regular)
			.kerning(-0.24)
			.foregroundColor(.white)
			.multilineTextAlignment(.center)
			.frame(width: 283.h)
			.opacity(logoOpacity)
	}
	
	var CloseButton: some View {
		Button(action: {
			viewModel.isShowingRecentLogin = true
		}) {
			Img.CloseX.image
				.resizable()
				.frame(width: 16.w, height: 16.w)
				.padding(16.w)
		}
	}
}

struct RecentLoginView: View {
	@EnvironmentObject var mainViewModel: Application
	@ObservedObject var viewModel: LoginViewModel
	let accounts: [RecentAccount]
	@Binding var showPrivacyPolicy: Bool
	@Binding var showTermsOfUse: Bool

	var body: some View {
		ZStack {
			ColorDefine.whiteF2F4FA.color
				.edgesIgnoringSafeArea(.all)
			VStack {
				HStack {
					BackButton
						.padding(.leading, 16.w)
					Spacer()
				}
				Spacer().frame(height: 40.5.h)
				LoginLogo
				Spacer().frame(height: 62.5.h)
				SubTitle
				Spacer().frame(height: 38.5.h)
				VStack(spacing: 12.h) {
                    if viewModel.fetchStateRecent == .loading {
                        Spacer()
                        LoadingView()
                        Spacer()
                    } else {
                        ForEach(viewModel.listRecentAccount.prefix(4), id: \.facebookId) { account in
                            RecentAccountRow(user: account)
                                .onTapGesture {

                                    viewModel.fetchState = .idle
                                    viewModel.confirmConnectRecentUser(user: account)
                                }
                        }
						Spacer()
                    }
				}
                .frame(height: 316.h)
				Spacer().frame(height: 32.5.h)
				LoginwithOtherAccount
				Spacer().frame(height: 34.h)
				TermsAndConditions(
					showPrivacyPolicy: $showPrivacyPolicy,
					showTermsOfUse: $showTermsOfUse
				)
                Spacer()
			}
		}
	}
	
	var LoginLogo: some View {
		Img.icLogin2.image
			.resizable()
			.frame(width: 136.52.w, height: 133.55.w)
	}
	
	var SubTitle: some View {
		Text(Localization.loginRecentTitle.localizedString)
			.font(.roboto(size: 24.h))
			.fontWeight(.bold)
			.kerning(-0.24)
			.foregroundColor(.black)
			.multilineTextAlignment(.center)
			.frame(width: 300.h)
	}
	
	var LoginwithOtherAccount: some View {
		Button(action: {
			viewModel.isShowingRecentLogin = false
		}) {
			HStack(spacing: 6.h) {
				Text(Localization.loginWithOtherAccount.localizedString)
					.font(.roboto(size: 16.h))
					.fontWeight(.regular)
					.kerning(-0.24)
					.foregroundColor(.gray)
					.multilineTextAlignment(.center)
					.frame(height: 19.h)
				Img.icArrow.image
					.resizable()
					.foregroundColor(.gray)
					.frame(width: 6.w, height: 10.w)
			}
            .frame(maxWidth: .infinity)
		}
	}
	
	var CloseButton: some View {
		Button(action: {
			mainViewModel.page = .home
		}) {
			Img.CloseX.image
				.resizable()
				.frame(width: 16.w, height: 16.w)
				.padding(.top, 18.h)
		}
	}
	
	var BackButton: some View {
		Button(action: {
			viewModel.isShowingRecentLogin = false
		}) {
			Img.icBack.image
				.resizable()
				.frame(width: 10.w, height: 17.w)
				.padding(.top, 21.h)
		}
	}
}

struct TermsAndConditions: View {
	@Binding var showPrivacyPolicy: Bool
	@Binding var showTermsOfUse: Bool
	
	var body: some View {
			ClickableTermsTextView(
				privacyText: Localization.loginTermsPrivacy.localizedString,
				termsText: Localization.loginTermsUsage.localizedString,
				onPrivacyTap: { showPrivacyPolicy = true },
                onTermsTap: { showTermsOfUse = true }
			)
		.padding(.horizontal, 44.w)
		.frame(maxWidth: .infinity)
	}
}

class NonSelectableTextView: UITextView {
	override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
		return false
	}
}

struct ClickableTermsTextView: UIViewRepresentable {
	let privacyText: String
	let termsText: String
	let onPrivacyTap: () -> Void
	let onTermsTap: () -> Void
	
	func makeUIView(context: Context) -> UITextView {
		let textView = NonSelectableTextView()
		textView.isEditable = false
		textView.isScrollEnabled = false
		textView.backgroundColor = .clear
		textView.textContainerInset = .zero
		textView.textContainer.lineFragmentPadding = 0
		textView.textContainer.widthTracksTextView = true
		textView.textContainer.maximumNumberOfLines = 2
		textView.textContainer.lineBreakMode = .byWordWrapping
		textView.textContainer.size = CGSize(width: UIScreen.main.bounds.width - 50, height: .greatestFiniteMagnitude)
		textView.delegate = context.coordinator
		textView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
		textView.setContentHuggingPriority(.defaultLow, for: .horizontal)
		
		let prefix = Localization.loginTermsPrefix.localizedString
		let and = Localization.loginTermsAnd.localizedString
		let fullText = "\(prefix) \(privacyText) \(and) \(termsText)"
		
		let attributedString = NSMutableAttributedString(string: fullText)
		let font = UIFont(name: "Roboto-Medium", size: 12) ?? UIFont.systemFont(ofSize: 12)
		let paragraphStyle = NSMutableParagraphStyle()
		paragraphStyle.alignment = .center
		paragraphStyle.lineSpacing = 3 * (UIScreen.main.bounds.height / 812)
		paragraphStyle.lineBreakMode = .byWordWrapping
		paragraphStyle.hyphenationFactor = 0
		
		attributedString.addAttributes([
			.font: font,
			.foregroundColor: UIColor.gray,
			.paragraphStyle: paragraphStyle,
			.kern: 0.24
		], range: NSRange(location: 0, length: fullText.count))
		
		if let privacyRange = fullText.range(of: privacyText) {
			let nsRange = NSRange(privacyRange, in: fullText)
			attributedString.addAttribute(.foregroundColor, value: ColorDefine.blue19A4FA.uiColor, range: nsRange)
			attributedString.addAttribute(.link, value: "privacy://", range: nsRange)
		}
		
		if let termsRange = fullText.range(of: termsText) {
			let nsRange = NSRange(termsRange, in: fullText)
			attributedString.addAttribute(.foregroundColor, value: ColorDefine.blue19A4FA.uiColor, range: nsRange)
			attributedString.addAttribute(.link, value: "terms://", range: nsRange)
		}
		
		textView.attributedText = attributedString
		textView.linkTextAttributes = [
			.foregroundColor: ColorDefine.blue19A4FA.uiColor,
			.underlineStyle: NSUnderlineStyle().rawValue
		]
		
		return textView
	}
	
	func updateUIView(_ uiView: UITextView, context: Context) {
		DispatchQueue.main.async {
			let availableWidth = UIScreen.main.bounds.width - 50
			uiView.textContainer.size = CGSize(width: availableWidth, height: .greatestFiniteMagnitude)
			uiView.textContainer.widthTracksTextView = true
			uiView.invalidateIntrinsicContentSize()
		}
	}
	
	func makeCoordinator() -> Coordinator {
		Coordinator(onPrivacyTap: onPrivacyTap, onTermsTap: onTermsTap)
	}
	
	class Coordinator: NSObject, UITextViewDelegate {
		let onPrivacyTap: () -> Void
		let onTermsTap: () -> Void
		
		init(onPrivacyTap: @escaping () -> Void, onTermsTap: @escaping () -> Void) {
			self.onPrivacyTap = onPrivacyTap
			self.onTermsTap = onTermsTap
		}
		
		func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
			if URL.scheme == "privacy" {
				onPrivacyTap()
				return false
			} else if URL.scheme == "terms" {
				onTermsTap()
				return false
			}
			return true
		}
	}
}

struct TermsWebView: View {
	let url: URL
	let title: String
	let onBack: VoidCallBack
	
	var body: some View {
		ZStack {
            Color.white
				.edgesIgnoringSafeArea(.all)
			
			VStack(spacing: 0) {
			headerView
			WebView(url: url)
				.edgesIgnoringSafeArea(.bottom)
			}
		}
		.padding(.top, ScreenUtils.legacyStackTopInset)
	}
	
	var headerView: some View {
		HStack {
			Button(action: {
				onBack()
			}) {
				Img.icBack.image
					.resizable()
					.scaledToFit()
					.frame(width: 10.w, height: 16.w)
					.padding(.leading, 13.w)
			}
			
			Text(title.capitalizingFirstLetter())
                .font(.roboto(.medium, size: 16.h))
				.foregroundColor(.black)
				.padding(.leading, 11.w)
			Spacer()
		}
		.padding(.top, 22.h)
	}
}

#Preview {
	LoginView(viewModel: LoginViewModel())
		.environmentObject(Application())
}
