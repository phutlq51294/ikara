//
//  ToastUtils.swift
//  IKara
//
//  Created by Phien on 24/11/25.
//

import Foundation
import SwiftUI

struct ToastPosition {
    static let bottom: Int = 0
    static let center: Int = 1
    static let top: Int = 2
}

struct ToastViews {
    let parentView: UIView
    let toastView: UIView
    let toastBGView: UIView
    let titleLabel: UILabel
}

// ToastUtils
class ToastUtils {
    static func showToastMessage(message: String) {
        showToastMessage(message: message, inview: nil, position: ToastPosition.bottom, backgroundAlpha: 0.5)
    }
    static func showToastMessage(
        message: String,
        inview aView: UIView?,
        position: Int?,
        backgroundAlpha: CGFloat?
    ) {
        let finalPosition = position ?? ToastPosition.bottom
        let finalAlpha = backgroundAlpha ?? 0.5
        
        DispatchQueue.main.async {
            guard let parentView = getParentView(from: aView) else { return }
            
            let toastView = UIView()
            let toastBGView = UIView()
            let titleLabel = UILabel()
            
            let toastViews = ToastViews(
                parentView: parentView,
                toastView: toastView,
                toastBGView: toastBGView,
                titleLabel: titleLabel
            )
            setupToastViews(
                views: toastViews,
                message: message,
                backgroundAlpha: finalAlpha
            )
            
            setupConstraints(
                toastView: toastView,
                toastBGView: toastBGView,
                titleLabel: titleLabel,
                parentView: parentView,
                position: finalPosition
            )
            
            animateToast(toastView)
        }
    }
    
    private static func getParentView(from aView: UIView?) -> UIView? {
        if let view = aView {
            return view
        } else if let view = getVisibleViewController(nil)?.view {
            return view
        }
        return nil
    }
    
    private static func setupToastViews(
        views: ToastViews,
        message: String,
        backgroundAlpha: CGFloat
    ) {
        let parentView = views.parentView
        let toastView = views.toastView
        let toastBGView = views.toastBGView
        let titleLabel = views.titleLabel
        parentView.addSubview(toastView)
        toastView.addSubview(toastBGView)
        toastView.addSubview(titleLabel)
        
        titleLabel.numberOfLines = 0
        titleLabel.lineBreakMode = .byWordWrapping
        titleLabel.textColor = .white
        titleLabel.text = message
        titleLabel.textAlignment = .center
        
        toastBGView.backgroundColor = UIColor.black
        toastBGView.alpha = backgroundAlpha
        
        toastView.clipsToBounds = true
        toastView.layer.cornerRadius = 15
        toastView.alpha = 0
        
        toastView.translatesAutoresizingMaskIntoConstraints = false
        toastBGView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private static func setupConstraints(
        toastView: UIView,
        toastBGView: UIView,
        titleLabel: UILabel,
        parentView: UIView,
        position: Int
    ) {
        switch position {
        case ToastPosition.bottom:
            setupBottomConstraints(toastView: toastView, titleLabel: titleLabel, parentView: parentView)
        case ToastPosition.center:
            setupCenterConstraints(toastView: toastView, titleLabel: titleLabel, parentView: parentView)
        default:
            setupTopConstraints(toastView: toastView, titleLabel: titleLabel, parentView: parentView)
        }
        
        setupBackgroundConstraints(toastBGView: toastBGView, toastView: toastView)
    }
    
    private static func setupBottomConstraints(toastView: UIView, titleLabel: UILabel, parentView: UIView) {
        NSLayoutConstraint.activate([
            toastView.bottomAnchor.constraint(equalTo: parentView.bottomAnchor, constant: -50),
            toastView.centerXAnchor.constraint(equalTo: parentView.centerXAnchor),
            toastView.widthAnchor.constraint(equalTo: titleLabel.widthAnchor, constant: 32),
            toastView.topAnchor.constraint(equalTo: titleLabel.topAnchor, constant: -16),
            
            titleLabel.bottomAnchor.constraint(equalTo: toastView.bottomAnchor, constant: -16),
            titleLabel.centerXAnchor.constraint(equalTo: toastView.centerXAnchor),
            titleLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 100),
            titleLabel.widthAnchor.constraint(lessThanOrEqualToConstant: ScreenUtils.width - 100),
            titleLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 20)
        ])
    }
    
    private static func setupCenterConstraints(toastView: UIView, titleLabel: UILabel, parentView: UIView) {
        NSLayoutConstraint.activate([
            toastView.centerYAnchor.constraint(equalTo: parentView.centerYAnchor),
            toastView.centerXAnchor.constraint(equalTo: parentView.centerXAnchor),
            toastView.widthAnchor.constraint(equalTo: titleLabel.widthAnchor, constant: 32),
            toastView.heightAnchor.constraint(equalTo: titleLabel.heightAnchor, constant: 32),
            
            titleLabel.centerXAnchor.constraint(equalTo: toastView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: toastView.centerYAnchor),
            titleLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 100),
            titleLabel.widthAnchor.constraint(lessThanOrEqualToConstant: ScreenUtils.width - 100),
            titleLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 20)
        ])
    }
    
    private static func setupTopConstraints(toastView: UIView, titleLabel: UILabel, parentView: UIView) {
        NSLayoutConstraint.activate([
            toastView.topAnchor.constraint(equalTo: parentView.topAnchor, constant: 70),
            toastView.centerXAnchor.constraint(equalTo: parentView.centerXAnchor),
            toastView.widthAnchor.constraint(equalTo: titleLabel.widthAnchor, constant: 32),
            toastView.heightAnchor.constraint(equalTo: titleLabel.heightAnchor, constant: 32),
            
            titleLabel.topAnchor.constraint(equalTo: toastView.topAnchor, constant: 16),
            titleLabel.centerXAnchor.constraint(equalTo: toastView.centerXAnchor),
            titleLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 100),
            titleLabel.widthAnchor.constraint(lessThanOrEqualToConstant: ScreenUtils.width - 100),
            titleLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 20)
        ])
    }
    
    private static func setupBackgroundConstraints(toastBGView: UIView, toastView: UIView) {
        NSLayoutConstraint.activate([
            toastBGView.topAnchor.constraint(equalTo: toastView.topAnchor),
            toastBGView.leadingAnchor.constraint(equalTo: toastView.leadingAnchor),
            toastBGView.bottomAnchor.constraint(equalTo: toastView.bottomAnchor),
            toastBGView.trailingAnchor.constraint(equalTo: toastView.trailingAnchor)
        ])
    }
    
    private static func animateToast(_ toastView: UIView) {
        UIView.animate(withDuration: 0.35, animations: {
            toastView.alpha = 1
        }, completion: { _ in
            delayWithSeconds(3) {
                UIView.animate(withDuration: 0.6, animations: {
                    toastView.alpha = 0
                }, completion: { _ in
                    toastView.removeFromSuperview()
                })
            }
        })
    }
    
    static func delayWithSeconds(_ seconds: Double, completion: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
            completion()
        }
    }
    
    static func getVisibleViewController(_ rootViewController: UIViewController?) -> UIViewController? {
        
        var rootVC = rootViewController
        if rootVC == nil {
            if #available(iOS 13.0, *) {
                rootVC = UIApplication.shared.connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .flatMap { $0.windows }
                    .first { $0.isKeyWindow }?.rootViewController
            } else {
                rootVC = UIApplication.shared.keyWindow?.rootViewController
            }
        }
        
        if rootVC?.presentedViewController == nil {
            return rootVC
        }
        
        if let presented = rootVC?.presentedViewController {
            if let navigationController = presented as? UINavigationController {
                return navigationController.viewControllers.last
            }
            
            if let tabBarController = presented as? UITabBarController {
                return tabBarController.selectedViewController
            }
            
            return getVisibleViewController(presented)
        }
        return nil
    }
}
