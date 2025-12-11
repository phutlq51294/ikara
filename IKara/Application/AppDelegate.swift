//
//  AppDelegate.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 29/12/2024.
//

import UIKit
import FBSDKCoreKit
import GoogleSignIn
import FirebaseCore
import FirebaseAuth
import AppTrackingTransparency

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    // MARK: - App Launch

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // Facebook SDK initialization
        ApplicationDelegate.shared.application(
            application,
            didFinishLaunchingWithOptions: launchOptions
        )

        // Google Sign-In configuration
        configureGoogleSignIn()
        FirebaseApp.configure()

		Task {
			await RecordingMigrationManager.shared.migrateIfNeeded()
			await SongLyricMigrationManager.shared.migrateIfNeeded()
		}

        return true
    }

    // MARK: - Google Sign-In Configuration

    private func configureGoogleSignIn() {
        guard
            let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
            let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
            let dict = try? PropertyListSerialization.propertyList(
                from: data,
                options: [],
                format: nil
            ) as? [String: Any],
            let clientID = dict["CLIENT_ID"] as? String
        else {
            print("❌ [GoogleSignIn] Không tìm thấy CLIENT_ID trong GoogleService-Info.plist")
            return
        }

        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config

        print("✅ [GoogleSignIn] Đã cấu hình thành công với clientID: \(clientID)")
    }

    // MARK: - Handle URL Callbacks

    func application(
        _ app: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey: Any] = [:]
    ) -> Bool {
        // Firebase Auth callback - phải xử lý trước
        if Auth.auth().canHandle(url) {
            return true
        }
        
        // Google Sign-In callback
        if GIDSignIn.sharedInstance.handle(url) {
            return true
        }

        // Facebook Login callback
        return ApplicationDelegate.shared.application(
            app,
            open: url,
            options: options
        )
    }

    // MARK: - UISceneSession Lifecycle

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(
        _ application: UIApplication,
        didDiscardSceneSessions sceneSessions: Set<UISceneSession>
    ) {
        // No special handling needed
    }
}
