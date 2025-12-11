//
//  FacebookAuthentication.swift
//  IKara
//
//  Created by MTDU on 18/6/25.
//

import Foundation
import FBSDKLoginKit
import SwiftUI

final class FacebookAuthentication: NSObject, ObservableObject {
    static let shared = FacebookAuthentication()
    
    @Published var tokenSocial: TokenSocial?
    @Published var errorMessage: String?

    override private init() {
        super.init()
    }

    private func handleLoginResult(_ result: LoginManagerLoginResult?, _ error: Error?) {
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                print("[FacebookAuth][ERROR] Self đã bị giải phóng")
                return
            }
            
            if let error = error {
                self.errorMessage = error.localizedDescription
                print("[FacebookAuth][ERROR] \(error)")
                return
            }

            guard let result = result, !result.isCancelled else {
                self.errorMessage = Localization.userCancelledFacebook.localizedString
                print("[FacebookAuth] Đăng nhập bị huỷ")
                return
            }
            
            guard let token = AccessToken.current?.tokenString else {
                self.errorMessage = Localization.noAccessToken.localizedString
                print("[FacebookAuth][ERROR] Không có token")
                return
            }

            print("[FacebookAuth] Token: \(token)")
            
            self.tokenSocial = TokenSocial(
                social: "facebook",
                token: token,
                codeVerifier: nil,
                name: nil,
                email: nil,
                facebookId: AccessToken.current?.userID
            )

            print("[FacebookAuth] TokenSocial đã được tạo: \(String(describing: self.tokenSocial))")
            print("[FacebookAuth] handleLoginResult hoàn thành")
        }
    }

    func startFacebookLogin(from viewController: UIViewController) {
        print("[FacebookAuth] Kiểm tra quyền theo dõi trước khi đăng nhập Facebook")

        TrackingAuthorizationManager.requestAuthorization { [weak self] status in
            guard let self = self else { return }

            switch status {
            case .authorized:
                print("[FacebookAuth] ✅ ATT được cấp. Tiến hành đăng nhập Facebook.")
                self.performFacebookLogin(from: viewController)

            case .denied, .restricted, .unavailable, .notDetermined:
                print("[FacebookAuth] ❌ Không được cấp ATT. Hủy đăng nhập Facebook.")
                self.showTrackingPermissionAlert(from: viewController)
            }
        }
    }

    private func showTrackingPermissionAlert(from viewController: UIViewController) {
        let alert = UIAlertController(
            title: Localization.trackingPermission.localizedString,
            message: Localization.trackingPermissionMessage.localizedString,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: Localization.cancel.localizedString, style: .cancel, handler: { _ in
            self.errorMessage = Localization.trackingPermissionMessage.localizedString
        }))
        alert.addAction(UIAlertAction(title: Localization.install.localizedString, style: .default, handler: { _ in
            if let url = URL(string: UIApplication.openSettingsURLString), UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
            self.errorMessage = Localization.trackingPermissionMessage.localizedString
        }))
        viewController.present(alert, animated: true, completion: nil)
    }

    private func performFacebookLogin(from viewController: UIViewController) {
        print("[FacebookAuth] Bắt đầu đăng nhập Facebook")

        LoginManager().logOut()
        AccessToken.current = nil
        print("[FacebookAuth] Đã logout Facebook")

        let loginManager = LoginManager()
        loginManager.logIn(
            permissions: ["public_profile", "email"],
            from: viewController
        ) { [weak self] result, error in
            self?.handleLoginResult(result, error)
        }
    }
}
