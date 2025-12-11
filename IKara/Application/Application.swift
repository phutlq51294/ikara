//
//  MainViewModel.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import Foundation
import Combine

class Application: ObservableObject {
    @Injected private var profileUseCase: ProfileUsecase
    
    @Published var page: Page = .splash
    @Published var fetchState: AppFetchState = .idle
    @Published var selectedTabOnLogin: TabItem = .lesson
    
    private var cancellables = Set<AnyCancellable>()

    func initializeIfNeeded() {
        NetworkMonitor.shared.startMonitoring()
        guard fetchState == .idle else { return }
        fetchState = .loading
        fetchProfile()
    }
    
    func requestTracking() {
        if #available(iOS 14, *) {
            TrackingManager.shared.requestTrackingIfNeeded { status in
                print("ATT status: \(status.rawValue)")
            }
        }
    }
    
    private func fetchProfile() {
        let requestModel = DeviceInfo.shared.toUserRequestModel()
        profileUseCase.getMyProfile(userRequestModel: requestModel)
            .timeout(.seconds(5), scheduler: DispatchQueue.main) { NetworkError.timeoutError }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    switch completion {
                    case .finished:
                        break
                    case .failure(let error):
                        if error.backendError?.errorCode == ErrorConnectionCode.timeOut.rawValue {
                            self?.handleTimeout()
                        } else {
                            self?.handleFailure(message: error.message)
                        }
                    }
                },
                receiveValue: { [weak self] data in
                    self?.handleSuccess(data: data)
                }
            )
        
        .store(in: &cancellables)
    }
    
    private func handleTimeout() {
        ToastUtils.showToastMessage(message: "Có lỗi xảy ra, hãy kiểm tra kết nối và đăng nhập lại")
        fetchState = .failed("Timeout khi lấy thông tin người dùng")
        page = .login
    }
    
    private func handleSuccess(data: NetworkData) {
        requestTracking()
        guard let user = data.user else {
            handleInvalidUser(message: "Không tìm thấy thông tin người dùng")
            return
        }
        
        guard isValid(user: user) else {
            handleInvalidUser(message: "Thông tin người dùng không hợp lệ")
            return
        }
        
        UserManager.shared.setCurrentUser(user)
        
        if UserDefaults.standard.isOnboardingCompleted() {
            selectedTabOnLogin = .lesson
            page = .home
            print("[Application] Điều hướng tới Home sau khi lấy profile thành công")
        } else {
            page = .onboarding
            print("[Application] Điều hướng tới Onboarding do chưa hoàn thành")
        }
        
        fetchState = .fetched
    }
    
    private func handleFailure(message: String) {
        requestTracking()
        print("[Application] Lỗi khi lấy profile: \(message)")
        fetchState = .failed(message)
    }
    
    private func handleInvalidUser(message: String) {
        print("[Application] Không thể xác thực người dùng: \(message)")
        UserManager.shared.setCurrentUser(nil)
        UserManager.shared.logout()
        UserDefaults.standard.clearLoginStatus()
        page = .login
        fetchState = .failed(message)
    }
    
    private func isValid(user: UserModel) -> Bool {
        guard let uid = user.uid, uid > 0 else { return false }
        guard let userId = user.userId, !userId.isEmpty else { return false }
        guard let facebookId = user.facebookId, !facebookId.isEmpty else { return false }
        return true
    }
    
    /// Kiểm tra xem user có cần làm onboarding không
    /// - Returns: true nếu user cần làm onboarding, false nếu không
    func needsOnboarding() -> Bool {
        return UserDefaults.standard.isUserLoggedIn() && !UserDefaults.standard.isOnboardingCompleted()
    }
    
    /// Kiểm tra xem user có cần làm onboarding không khi mở app lần đầu
    /// - Returns: true nếu user cần làm onboarding, false nếu không
    func needsOnboardingOnFirstLaunch() -> Bool {
        return UserDefaults.standard.isUserLoggedIn() && !UserDefaults.standard.isOnboardingCompleted()
    }
    
    deinit {
        cancellables.removeAll()
    }
}
