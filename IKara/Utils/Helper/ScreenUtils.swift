//
//  ScreenUtils.swift
//  IKara
//
//  Created by admin on 18/11/25.
//

import Foundation
import SwiftUI

class ScreenUtils {
    
    static var width: CGFloat = UIScreen.main.bounds.width
    
    static var height: CGFloat = UIScreen.main.bounds.height
    
    static var padingTop: CGFloat = UIApplication.shared.windows.first?.safeAreaInsets.top ?? 0
    
    static func getSafeAreaInsets() -> UIEdgeInsets {
        if #available(iOS 15.0, *) {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                return window.safeAreaInsets
            }
        } else {
            if let window = UIApplication.shared.windows.first {
                return window.safeAreaInsets
            }
        }
        return .zero
    }

    static func getTopViewController() -> UIViewController? {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            return rootViewController
        }
        return nil
    }

    static var isIOS14OrLater: Bool {
        if #available(iOS 14, *) {
            return true
        } else {
            return false
        }
    }
    
    /// Check device has notch
    static let hasNotch: Bool = {
        ScreenUtils.getSafeAreaInsets().bottom > 0
    }()
    
    static let isIphone6: Bool = {
        width == 375 && height == 667
    }()
    
    static var isIpad: Bool {
        return UIDevice.current.userInterfaceIdiom == .pad
    }
    
    static var isIphone: Bool {
        return UIDevice.current.userInterfaceIdiom == .phone
    }
    
    static var legacyStackTopInset: CGFloat {
        #if os(iOS)
        if #available(iOS 15.0, *) {
            return 0
        } else {
            return padingTop + 12
        }
        #else
        return 0
        #endif
    }
}
