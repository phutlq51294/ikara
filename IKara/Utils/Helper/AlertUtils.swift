//
//  AlertUtils.swift
//  IKara
//
//  Created by Phien on 25/11/25.
//

import SwiftUI
import UIKit

class AlertUtils {
    
    static func showAlert(
        title: String,
        primaryButtonTitle: String = Localization.ok.localizedString,
        primaryButtonTextColor: Color = ColorDefine.blue19A4FA.color,
        primaryButtonBackgroundColor: Color? = nil,
        onPrimaryButtonTap: @escaping VoidCallBack
    ) {
        guard let root = UIApplication.shared.windows.first?.rootViewController else { return }
        
        let swiftUIView = DialogView(
            title: title,
            primaryButtonTitle: primaryButtonTitle,
            primaryButtonTextColor: primaryButtonTextColor,
            primaryButtonBackgroundColor: primaryButtonBackgroundColor
        ) {
            root.dismiss(animated: false) {
                onPrimaryButtonTap()
            }
        }
        
        let host = UIHostingController(rootView: swiftUIView)
        host.modalPresentationStyle = .overFullScreen
        host.view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        root.present(host, animated: false)
    }
    
    static func showAlertWithTwoButtons(
        title: String,
        primaryButtonTitle: String,
        primaryButtonTextColor: Color = ColorDefine.blue19A4FA.color,
        primaryButtonBackgroundColor: Color? = nil,
        secondaryButtonTitle: String,
        secondaryButtonTextColor: Color = ColorDefine.gray8D8D8D.color,
        secondaryButtonBackgroundColor: Color? = nil,
        onPrimaryButtonTap: @escaping VoidCallBack,
        onSecondaryButtonTap: @escaping VoidCallBack
    ) {
        guard let root = UIApplication.shared.windows.first?.rootViewController else { return }
        
        let swiftUIView = DialogView(
            title: title,
            primaryButtonTitle: primaryButtonTitle,
            primaryButtonTextColor: primaryButtonTextColor,
            primaryButtonBackgroundColor: primaryButtonBackgroundColor,
            secondaryButtonTitle: secondaryButtonTitle,
            secondaryButtonTextColor: secondaryButtonTextColor,
            secondaryButtonBackgroundColor: secondaryButtonBackgroundColor,
            onPrimaryButtonTap: {
                root.dismiss(animated: false) {
                    onPrimaryButtonTap()
                }
            },
            onSecondaryButtonTap: {
                root.dismiss(animated: false) {
                    onSecondaryButtonTap()
                }
            }
        )
        
        let host = UIHostingController(rootView: swiftUIView)
        host.modalPresentationStyle = .overFullScreen
        host.view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        root.present(host, animated: false)
    }
}
