//
//  UserDefaults+LoginStatus.swift
//  IKara
//
//  Created by Assistant on 1/7/25.
//

import Foundation

extension UserDefaults {
    
    /// Lưu trạng thái đăng nhập
    func saveLoginStatus() {
        set(true, forKey: "isLoggedIn")
        print("[UserDefaults] Đã lưu trạng thái đăng nhập")
    }
    
    /// Kiểm tra xem user đã đăng nhập chưa
    /// - Returns: true nếu đã đăng nhập, false nếu chưa
    func isUserLoggedIn() -> Bool {
        return bool(forKey: "isLoggedIn")
    }
    
    /// Xóa trạng thái đăng nhập
    func clearLoginStatus() {
        removeObject(forKey: "isLoggedIn")
        print("[UserDefaults] Đã xóa trạng thái đăng nhập")
    }
    
    /// Lưu trạng thái đã hoàn thành onboarding
    func saveOnboardingCompleted() {
        set(true, forKey: "isOnboardingCompleted")
        print("[UserDefaults] Đã lưu trạng thái hoàn thành onboarding")
    }
    
    /// Kiểm tra xem user đã hoàn thành onboarding chưa
    /// - Returns: true nếu đã hoàn thành, false nếu chưa
    func isOnboardingCompleted() -> Bool {
        return bool(forKey: "isOnboardingCompleted")
    }
    
    /// Xóa trạng thái onboarding
    func clearOnboardingStatus() {
        removeObject(forKey: "isOnboardingCompleted")
        print("[UserDefaults] Đã xóa trạng thái onboarding")
    }
    
    /// Lưu trạng thá đãi mở hướng dẫn luyện nhịp
    func hideRhythmIntro() {
        set(true, forKey: "hideRhythmIntro")
        print("[UserDefaults] Đã lưu trạng thái đã mở hướng dẫn luyện nhịp")
    }
    
    func isHideRhythmIntro() -> Bool {
        return bool(forKey: "hideRhythmIntro")
    }
    
    func setBreathGuide() {
        set(true, forKey: "BreathGuide")
    }
    
    func getBreathGuide() -> Bool {
        return bool(forKey: "BreathGuide")
    }
}
