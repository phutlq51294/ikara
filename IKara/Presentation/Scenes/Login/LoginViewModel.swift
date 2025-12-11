import Foundation
import SwiftUI
import Combine

class LoginViewModel: ObservableObject {
	// MARK: - Usecases
	@Injected var exampleUsecase: ExampleUsecase
	@Injected var socialLoginUsecase: SocialLoginUsecase
	@Injected var profileUseCase: ProfileUsecase

	@Published var accounts: [RecentAccount] = []
	@Published var isShowingRecentLogin: Bool = true
	@Published var isLoading = false
	@Published var errorMessage: String?
	@Published var isShowingOTP: Bool = false
	@Published var isShowingEditProfileMobile: Bool = false
	@Published var editProfileMobileViewModel: EditProfileMobileViewModel?
	
	// Lưu thông tin từ login response để truyền vào EditProfileMobile
	private var loginResponseUser: UserModel?
	private var loginType: UserModel.ProviderType?
	private var loginMessage: String?
	private var loginStatus: String?
    
    @Published var listRecentAccount: [UserModel] = []
    @Published var fetchState: AppFetchState = .idle
    @Published var fetchStateRecent: AppFetchState = .idle

	var cancellables = Set<AnyCancellable>()

	func signIn(type: SignInButtonType) {
		switch type {
		case .mobile:
			loginMobile()
		case .facebook:
			loginFacebook()
		case .google:
			loginGoogle()
		case .apple:
			loginApple()
		}
	}

	func loginMobile() {
		isShowingOTP = true
		
		print("[LoginViewModel] Bắt đầu Mobile OTP login")
		
		// Reset error message
		errorMessage = nil
	}

	func loginGoogle() {
		isLoading = true
		guard let rootVC = UIApplication.shared.windows.first?.rootViewController else { isLoading = false; return }

		// Reset tokenSocial về nil trước khi bắt đầu
		GoogleAuthentication.shared.tokenSocial = nil
		GoogleAuthentication.shared.errorMessage = nil

		print("[LoginViewModel] Bắt đầu Google login")
		
		GoogleAuthentication.shared.startGoogleLogin(from: rootVC)

		// Lắng nghe token sau khi gọi Google Login
		GoogleAuthentication.shared.$tokenSocial
			.compactMap { $0 }
			.first()
			.sink { [weak self] tokenSocial in
				guard let self else { self?.isLoading = false; return }
				print("[LoginViewModel] Google Authen thành công: \(tokenSocial)")
				self.handleSocialLogin(tokenSocial: tokenSocial, type: .google)
			}
			.store(in: &cancellables)
		
		// Lắng nghe error message để xử lý khi huỷ login
		GoogleAuthentication.shared.$errorMessage
			.compactMap { $0 }
			.first()
			.sink { [weak self] errorMessage in
				print("[LoginViewModel] Google login bị huỷ hoặc lỗi: \(errorMessage)")
				self?.isLoading = false
			}
			.store(in: &cancellables)
		
		// Timeout sau 30 giây
		DispatchQueue.main.asyncAfter(deadline: .now() + 30) { [weak self] in
			if self?.isLoading == true {
				print("[LoginViewModel] Google login timeout sau 30 giây")
				self?.isLoading = false
			}
		}
	}

	func loginFacebook() {
		isLoading = true
		guard let rootVC = UIApplication.shared.windows.first?.rootViewController else { isLoading = false; return }

		// Reset tokenSocial về nil trước khi bắt đầu
		FacebookAuthentication.shared.tokenSocial = nil
		FacebookAuthentication.shared.errorMessage = nil

		print("[LoginViewModel] Bắt đầu Facebook login")
		
		FacebookAuthentication.shared.startFacebookLogin(from: rootVC)

		// Lắng nghe token sau khi gọi Facebook Login
		FacebookAuthentication.shared.$tokenSocial
			.compactMap { $0 }
			.first()
			.sink { [weak self] tokenSocial in
				guard let self else { self?.isLoading = false; return }
				print("[LoginViewModel] Facebook Authen thành công: \(tokenSocial)")
				self.handleSocialLogin(tokenSocial: tokenSocial, type: .facebook)
			}
			.store(in: &cancellables)
		
		// Lắng nghe error message để xử lý khi huỷ login
		FacebookAuthentication.shared.$errorMessage
			.compactMap { $0 }
			.first()
			.sink { [weak self] errorMessage in
				print("[LoginViewModel] Facebook login bị huỷ hoặc lỗi: \(errorMessage)")
				self?.isLoading = false
			}
			.store(in: &cancellables)
		
		// Timeout sau 30 giây
		DispatchQueue.main.asyncAfter(deadline: .now() + 30) { [weak self] in
			if self?.isLoading == true {
				print("[LoginViewModel] Facebook login timeout sau 30 giây")
				self?.isLoading = false
			}
		}
	}
	
	func loginApple() {
		isLoading = true
		AppleAuthentication.shared.startSignInWithAppleFlow()

		// Lắng nghe token sau khi gọi Apple Sign In
		AppleAuthentication.shared.$tokenSocial
			.compactMap { $0 }
			.first()
			.sink { [weak self] tokenSocial in
				guard let self else { self?.isLoading = false; return }
				print("[LoginViewModel] Apple Authen thành công: \(tokenSocial)")
				self.handleSocialLogin(tokenSocial: tokenSocial, type: .apple)
			}
			.store(in: &cancellables)
		
		// Lắng nghe error message để xử lý khi huỷ login
		AppleAuthentication.shared.$errorMessage
			.compactMap { $0 }
			.first()
			.sink { [weak self] errorMessage in
				print("[LoginViewModel] Apple login bị huỷ hoặc lỗi: \(errorMessage)")
				self?.isLoading = false
			}
			.store(in: &cancellables)
		
		// Timeout sau 30 giây
		DispatchQueue.main.asyncAfter(deadline: .now() + 30) { [weak self] in
			if self?.isLoading == true {
				print("[LoginViewModel] Apple login timeout sau 30 giây")
				self?.isLoading = false
			}
		}
	}

	func handleOTPLogin(tokenSocial: TokenSocial) {
		print("[LoginViewModel] OTP authentication thành công: \(tokenSocial)")
		
		// Set loading khi bắt đầu gọi API
		isLoading = true
		
		// Gọi API với endpoint mới cho Firebase authentication
		socialLoginUsecase.loginSocial(type: .mobile, tokenSocial: tokenSocial)
			.receive(on: DispatchQueue.main)
			.sink(
				receiveCompletion: { [weak self] completion in
					guard let self else { return }
					switch completion {
					case .finished:
						break
					case .failure(let error):
						print("[LoginViewModel] Mobile OTP login API thất bại: \(error.message)")
						self.errorMessage = error.message
						self.isLoading = false
						self.isShowingOTP = false
					}
				},
				receiveValue: { [weak self] state in
					print("[LoginViewModel] Mobile OTP login API thành công")
					self?.handleLoginSuccess(state: state, type: .mobile)
				}
			)
			.store(in: &cancellables)
	}
    deinit {
        cancellables.removeAll()
        Logger.debug(message: "\(String(describing: type(of: self))) deinit")
    }
}

// MARK: - Login Helper Methods
extension LoginViewModel {
	private func handleSocialLogin(tokenSocial: TokenSocial, type: UserModel.ProviderType) {
		socialLoginUsecase.loginSocial(type: type, tokenSocial: tokenSocial)
			.receive(on: DispatchQueue.main)
			.sink(
				receiveCompletion: { [weak self] completion in
					guard let self else { return }
					switch completion {
					case .finished:
						break
					case .failure(let error):
						print("[LoginViewModel] \(type) login API thất bại: \(error.message)")
						self.errorMessage = error.message
						self.isLoading = false
					}
				},
				receiveValue: { [weak self] state in
					print("[LoginViewModel] \(type) login API thành công")
					self?.handleLoginSuccess(state: state, type: type)
				}
			)
			.store(in: &cancellables)
	}
	
	private func handleLoginSuccess(state: NetworkState, type: UserModel.ProviderType) {
		if let networkData = state.data {
			print("[LoginViewModel] NetworkData: \(networkData)")
			self.logNetworkData(networkData)

			// Kiểm tra nếu status = FAILED thì hiển thị Toast với message
			if let status = networkData.status, status == StatusApi.FAILED.status {
				let message = networkData.message ?? "Đăng nhập thất bại"
				print("[LoginViewModel] Login API trả về status FAILED: \(message)")
				DispatchQueue.main.async { [weak self] in
					self?.isLoading = false
					self?.isShowingOTP = false
					ToastUtils.showToastMessage(message: message)
				}
				return
			}

			// Lưu type, user, message và status từ login response để dùng sau
			self.loginType = type
			self.loginMessage = networkData.message
			self.loginStatus = networkData.status
			if let user = networkData.user {
				self.loginResponseUser = user
			}
			
			// Sau khi login thành công, luôn gọi getMyProfile để reload profile
			// Nếu getMyProfile trả về message="ERROR", status="OK" thì sẽ hiển thị EditProfileMobile
			print("[LoginViewModel] Login thành công, bắt đầu reload profile")
			DispatchQueue.main.async { [weak self] in
				self?.isLoading = false
				self?.isShowingOTP = false
				self?.reloadProfileAfterLogin()
			}
		} else {
			print("[LoginViewModel][ERROR] Không có data từ server.")
			self.isLoading = false
			self.isShowingOTP = false
		}
	}
	
	private func logNetworkData(_ networkData: NetworkData) {
		if let jsonData = try? JSONEncoder().encode(networkData),
		let jsonString = String(data: jsonData, encoding: .utf8) {
			print("[LoginViewModel] JSON từ NetworkData:\n\(jsonString)")
		}
	}

	private func handleUserLogin(_ user: UserModel, _ type: UserModel.ProviderType) {
		print("[LoginViewModel] handleUserLogin được gọi")
		print("[LoginViewModel] User: \(user.name ?? "nil")")
		print("[LoginViewModel] Provider: \(type)")
		DispatchQueue.main.async { [weak self] in
			self?.isLoading = false
			self?.isShowingOTP = false
			
			// Cập nhật user vào UserManager
			UserManager.shared.setCurrentUser(user)
			
			// Điều hướng thẳng vào home, không cần reload profile
			self?.updateApplicationStateAfterLogin()
			
			print("[LoginViewModel] Đã cập nhật user và điều hướng vào home")
		}
	}
	
	/// Hiển thị màn hình EditProfileMobile khi getMyProfile không trả về user (mobile login lần đầu)
	private func showEditProfileMobile() {
		print("[LoginViewModel] Hiển thị màn hình EditProfileMobile (getMyProfile không trả về user)")
		// Truyền user data (bao gồm password và facebookId) từ login response vào EditProfileMobileViewModel
		guard let user = loginResponseUser else {
			print("[LoginViewModel][ERROR] Không có user data từ login response để hiển thị EditProfileMobile")
			// Nếu không có user từ login response, tạo user mới với thông tin cơ bản
			editProfileMobileViewModel = EditProfileMobileViewModel()
			isShowingEditProfileMobile = true
			return
		}
		
		editProfileMobileViewModel = EditProfileMobileViewModel(
			user: user,
			password: user.password,
			facebookId: user.facebookId
		)
		isShowingEditProfileMobile = true
	}
	
	/// Xử lý khi hoàn thành EditProfileMobile
	func handleEditProfileMobileComplete() {
		print("[LoginViewModel] Hoàn thành EditProfileMobile, điều hướng vào home")
		isShowingEditProfileMobile = false
		editProfileMobileViewModel = nil
		loginResponseUser = nil
		loginType = nil
		loginMessage = nil
		loginStatus = nil
		
		// Điều hướng vào home sau khi cập nhật profile
		if let user = UserManager.shared.getCurrentUser() {
			updateApplicationStateAfterLogin()
		} else {
			// Nếu không có user, reload profile
			reloadProfileAfterLogin()
		}
	}
	
	/// Xử lý khi bấm Back trong EditProfileMobile - quay về trang Login
	func handleEditProfileMobileBack() {
		print("[LoginViewModel] Bấm Back trong EditProfileMobile, quay về trang Login")
		isShowingEditProfileMobile = false
		editProfileMobileViewModel = nil
		loginResponseUser = nil
		loginType = nil
		loginMessage = nil
		loginStatus = nil
		isLoading = false
	}
}

// MARK: - Profile Management After Login
extension LoginViewModel {
	/// Reload profile sau khi đăng nhập thành công
	func reloadProfileAfterLogin() {
		print("[LoginViewModel] Bắt đầu reload profile sau khi đăng nhập")
		fetchProfileAfterLogin()
	}
	
	/// Fetch profile sau khi đăng nhập với các điều kiện chỉnh sửa
	private func fetchProfileAfterLogin() {
		fetchState = .loading
		let requestModel = DeviceInfo.shared.toUserRequestModel()
		profileUseCase.getMyProfile(userRequestModel: requestModel)
			.receive(on: DispatchQueue.main)
			.sink { [weak self] completion in
				switch completion {
				case .finished:
					break
				case .failure(let error):
					self?.handleProfileFetchFailure(message: error.message)
				}
			} receiveValue: { [weak self] data in
				self?.handleProfileFetchSuccess(data: data)
			}
			.store(in: &cancellables)
	}
	
	/// Xử lý khi fetch profile thành công
	private func handleProfileFetchSuccess(data: NetworkData) {
		print("[LoginViewModel] Fetch profile thành công")
		
		// Request tracking
		requestTracking()
		
		// Kiểm tra nếu getMyProfile trả về message="ERROR", status="OK" và là mobile login và có user từ login response -> hiển thị EditProfileMobile
		if data.message?.uppercased() == "ERROR" && 
		   data.status?.uppercased() == "OK" && 
		   loginType == .mobile && 
		   loginResponseUser != nil {
			print("[LoginViewModel] getMyProfile trả về message=ERROR, status=OK cho mobile login, hiển thị EditProfileMobile")
			isLoading = false
			fetchState = .idle
			showEditProfileMobile()
			return
		}
		
		// Kiểm tra nếu không có user và là mobile login lần đầu -> hiển thị EditProfileMobile
		guard let user = data.user else {
			if loginType == .mobile {
				// Mobile login lần đầu, getMyProfile không trả về user -> hiển thị EditProfileMobile
				print("[LoginViewModel] getMyProfile không trả về user cho mobile login lần đầu, hiển thị EditProfileMobile")
				isLoading = false
				fetchState = .idle
				showEditProfileMobile()
			} else {
				// Không phải mobile login -> xử lý lỗi bình thường
				handleInvalidUser(message: "Không tìm thấy thông tin người dùng")
			}
			return
		}
		
		guard isValidUser(user: user) else {
			if loginType == .mobile {
				// Mobile login lần đầu, user không hợp lệ -> hiển thị EditProfileMobile
				print("[LoginViewModel] User không hợp lệ cho mobile login lần đầu, hiển thị EditProfileMobile")
				isLoading = false
				fetchState = .idle
				showEditProfileMobile()
			} else {
				handleInvalidUser(message: "Thông tin người dùng không hợp lệ")
			}
			return
		}
		
		// Cập nhật user vào UserManager
		UserManager.shared.setCurrentUser(user)
		
		// Reset login response data
		loginResponseUser = nil
		loginType = nil
		loginMessage = nil
		loginStatus = nil
		
		// Reset loading state
		isLoading = false
		fetchState = .fetched
		
		// Cập nhật Application state để điều hướng
		updateApplicationStateAfterLogin()
		
		print("[LoginViewModel] Đã reload profile và cập nhật state thành công")
	}
	
	/// Xử lý khi fetch profile thất bại
	private func handleProfileFetchFailure(message: String) {
		print("[LoginViewModel] Lỗi khi lấy profile: \(message)")
		requestTracking()
		errorMessage = message
		isLoading = false
		fetchState = .failed(message)
	}
	
	/// Xử lý khi user không hợp lệ
	private func handleInvalidUser(message: String) {
		print("[LoginViewModel] Không thể xác thực người dùng: \(message)")
		UserManager.shared.setCurrentUser(nil)
		UserManager.shared.logout()
		UserDefaults.standard.clearLoginStatus()
		errorMessage = message
		isLoading = false
		fetchState = .failed(message)
		
		// Cập nhật Application state về login
		if let app = getApplication() {
			app.page = .login
			app.fetchState = .failed(message)
		}
	}
	
	/// Kiểm tra user có hợp lệ không
	private func isValidUser(user: UserModel) -> Bool {
		guard let uid = user.uid, uid > 0 else { return false }
		guard let userId = user.userId, !userId.isEmpty else { return false }
		guard let facebookId = user.facebookId, !facebookId.isEmpty else { return false }
		return true
	}
	
	/// Cập nhật Application state sau khi login thành công
	private func updateApplicationStateAfterLogin() {
		guard let app = getApplication() else {
			print("[LoginViewModel] Không thể truy cập Application instance")
			return
		}
		
		// Cập nhật fetch state
		app.fetchState = .fetched
		
		// Điều hướng dựa trên onboarding status
		if UserDefaults.standard.isOnboardingCompleted() {
			app.selectedTabOnLogin = .lesson
			app.page = .home
			print("[LoginViewModel] Điều hướng tới Home sau khi lấy profile thành công")
		} else {
			app.page = .onboarding
			print("[LoginViewModel] Điều hướng tới Onboarding do chưa hoàn thành")
		}
	}
	
	/// Request tracking
	private func requestTracking() {
		if #available(iOS 14, *) {
			TrackingManager.shared.requestTrackingIfNeeded { status in
				print("[LoginViewModel] ATT status: \(status.rawValue)")
			}
		}
	}
	
	/// Lấy Application instance từ SceneDelegate
	private func getApplication() -> Application? {
		return (UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate)?.application
	}
}
