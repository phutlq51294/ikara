//
//  LoginViewModel+RecentLogin.swift
//  IKara
//
//  Created by Phien on 3/12/25.
//
import Foundation
import SwiftUI
import Combine

extension LoginViewModel {
    func getRecentLogin() {
        guard fetchStateRecent == .idle else {
            return
        }
        fetchStateRecent = .loading
        let requestModel = DeviceInfo.shared.toUserRequestModel()
        
        socialLoginUsecase.getRecentLogin(params: requestModel)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    switch completion {
                    case .finished:
                       break
                    case .failure(let error):
                        self?.fetchStateRecent = .failed(error.message)
                        ToastUtils.showToastMessage(message: error.message)
                    }
                },
                receiveValue: { [weak self] data in
                    self?.listRecentAccount = data.users ?? []
                    if let hasRecent = self?.listRecentAccount.isNotEmpty, hasRecent {
                        self?.isShowingRecentLogin = true
                        self?.fetchStateRecent = .fetched
                    } else {
                        self?.isShowingRecentLogin = false
                        self?.fetchStateRecent = .failed(Localization.noInternetConnection.localizedString)
                        ToastUtils.showToastMessage(message: Localization.noInternetConnection.localizedString)
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func confirmConnectRecentUser(user: UserModel) {
        guard fetchState == .idle else {
            return
        }
        fetchState = .loading
        let extraParams: [String: Any] = [
            "password": user.password ?? "",
            "facebookId": user.facebookId ?? "",
        ]
        
        let requestParams = DeviceInfo.shared.toUserRequestMap(extra: extraParams)
        socialLoginUsecase.confirmConnectRecentUser(params: requestParams)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    switch completion {
                    case .finished:
                        break
                    case .failure(let error):
                        self?.fetchState = .failed(error.message)
                        ToastUtils.showToastMessage(message: error.message)
                    }
                },
                receiveValue: { [weak self] data in
                    self?.isLoading = false
                    if data.status == StatusApi.OK.status {
                        self?.fetchState = .fetched
                        self?.reloadProfileAfterLogin()
                    } else {
                        self?.fetchState = .failed(data.message ?? "Lỗi khi tải dữ liệu")
                        ToastUtils.showToastMessage(message: data.message ?? "Lỗi khi tải dữ liệu")
                    }
                }
            )
        
            .store(in: &cancellables)
    }
    
    func convertTypeRecentLogin (_ type: String) -> SignInButtonType {
        if type == UserModel.facebook {
            return .facebook
        } else if type == UserModel.google {
            return .google
        } else if type == UserModel.apple {
            return .apple
        } else {
            return .mobile
        }
    }
    
    func isRecentLogin(for type: SignInButtonType) -> Bool {
        guard let firstMethod = listRecentAccount.first?.authenticationMethod else {
            return false
        }
        return convertTypeRecentLogin(firstMethod) == type
    }
}
