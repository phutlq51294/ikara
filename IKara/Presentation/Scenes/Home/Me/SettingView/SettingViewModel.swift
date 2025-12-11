//
//  SettingViewModel.swift
//  IKara
//
//  Created by MTDU on 1/7/25.
//
import Combine
import SwiftUI

/// ViewModel cho màn hình Cài đặt, quản lý trạng thái hiển thị dialog đăng xuất và các hành động liên quan
class SettingViewModel: ObservableObject {
    /// Trạng thái hiển thị dialog xác nhận đăng xuất
    @Published var showLogoutDialog: Bool = false
    /// Trạng thái loading khi đang đăng xuất
    @Published var isLoading: Bool = false
    /// Thông báo lỗi
    @Published var errorMessage: String?
    
    /// Application instance để quản lý app state
    private let application: Application
    
    @Injected private var socialLoginUsecase: SocialLoginUsecase
    private var cancellables = Set<AnyCancellable>()
    
    init(application: Application) {
        self.application = application
    }
    
    /// Gọi khi người dùng bấm nút Đăng xuất
    func onLogoutButtonTapped() {
        showLogoutDialog = true
    }
    
    /// Gọi khi người dùng bấm nút "Không" trên dialog
    func onCancelLogout() {
        showLogoutDialog = false
    }
    
    /// Gọi khi người dùng xác nhận đăng xuất
    func onConfirmLogout() {
        showLogoutDialog = false
        isLoading = true
        errorMessage = nil
        
        socialLoginUsecase.logout()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    guard let self else { return }
                    if case .failure(let error) = completion {
                        self.isLoading = false
                        print("[SettingViewModel] Logout lỗi: \(error.message)")
                        self.errorMessage = error.message
                        self.handleLogout()
                    }
                },
                receiveValue: { [weak self] state in
                    guard let self else { return }
                    self.isLoading = false
                    if state.isSuccess && state.data?.status?.lowercased() == "ok" {
                        print("[SettingViewModel] Logout thành công")
                    } else {
                        let message = state.data?.message ?? "Đăng xuất thất bại"
                        print("[SettingViewModel] Logout thất bại: \(message)")
                        self.errorMessage = message
                    }
                    self.handleLogout()
                }
            )
            .store(in: &cancellables)
    }
    
    /// Xử lý khi logout thành công
    private func handleLogout() {
        // Xóa dữ liệu user khỏi UserManager
        UserManager.shared.logout()
        
        // Xóa trạng thái đăng nhập khỏi UserDefaults
        clearLoginStatus()
        
        // Chuyển app state về login
        print("[SettingViewModel] Chuyển app state về login")
        application.page = .login
        
        print("[SettingViewModel] Xử lý logout thành công")
    }
    
    /// Xóa trạng thái đăng nhập khỏi UserDefaults
    private func clearLoginStatus() {
        print("[SettingViewModel] Xóa trạng thái đăng nhập khỏi UserDefaults")
        UserDefaults.standard.clearLoginStatus()
    }
}
