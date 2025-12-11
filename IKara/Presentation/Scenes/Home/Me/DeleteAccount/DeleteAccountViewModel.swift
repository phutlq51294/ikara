//
//  Untitled.swift
//  IKara
//
//  Created by Phien on 20/11/25.
//
import SwiftUI
import Combine

class DeleteAccountViewModel: ObservableObject {
    @Injected var profileUseCase: ProfileUsecase
    private var cancellables = Set<AnyCancellable>()
    @Published var fetchState: AppFetchState = .idle
    @Published var errorMessage: String?
    @Published var selectedOption1 = false
    @Published var selectedOption2 = false
    @Published var selectedOption3 = false
    @Published var selectedOption4 = false
    @Published var selectedOption5 = false
    @Published var isStep2 = false
    
    func deleteAccount(onSuccess: @escaping VoidCallBack) {
        guard fetchState == .idle else { return }
        fetchState = .loading
        let requestModel = DeviceInfo.shared.toUserRequestModel()
        profileUseCase.deleteAccount(userRequestModel: requestModel)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                switch completion {
                case .finished:
                    self?.fetchState = .fetched
                case .failure(let error):
                    self?.fetchState = .failed(error.message)
                    self?.errorMessage = error.message
                    print("Lỗi xoá tài khoản : \(error)")
                }
            } receiveValue: { [weak self] respone in
                
                if respone.status == StatusApi.OK.status {
                    print("Xoá thành công")
                    onSuccess()
                } else {
                    
                    self?.errorMessage = respone.message ?? "Xoá tài khoản thất bại"
                }
            }
            .store(in: &cancellables)
    }
    
    func handleDeleteAccountSuccess() {
        // Logout và quay về màn hình login
        UserManager.shared.logout()
        // Xóa trạng thái đăng nhập khỏi UserDefaults
        clearLoginStatus()
        // Quay về màn hình login
//        application.page = .login
    }
    /// Xóa trạng thái đăng nhập khỏi UserDefaults
    func clearLoginStatus() {
        print("[SettingViewModel] Xóa trạng thái đăng nhập khỏi UserDefaults")
        UserDefaults.standard.clearLoginStatus()
    }
    
    deinit {
        cancellables.removeAll()
        Logger.debug(message: "\(String(describing: type(of: self))) deinit")
    }
}
