//
//  FontDefine.swift
//  IKara
//
//  Created by Hoang Minh Tien on 6/1/25.
//
import SwiftUI
import UIKit

extension Font {
    enum FontWeight: String {
        case black
        case bold
        case semiBold
        case light
        case medium
        case regular
        case thin
        
        var roboto: String {
            switch self {
            case .black:
                return "Roboto-Black"
            case .bold:
                return "Roboto-Bold"
            case .semiBold:
                return "Roboto-SemiBold"
            case .light:
                return "Roboto-Light"
            case .medium:
                return "Roboto-Medium"
            case .regular:
                return "Roboto-Regular"
            case .thin:
                return "Roboto-Thin"
            }
        }
    }
    
    static func roboto(
        _ weight: FontWeight = .regular,
        size: CGFloat = 17,
        isLockIncreaseSize: Bool = true
    ) -> Font {
        let baseFont = UIFont(name: weight.roboto, size: size) ?? .systemFont(ofSize: size)
        let maximumPointSize = size * (isLockIncreaseSize ? 1.0 : 1.25)
        let metrics = UIFontMetrics(forTextStyle: .body)
        let scaledFont = metrics.scaledFont(for: baseFont, maximumPointSize: maximumPointSize)
        let finalFont = scaledFont.pointSize < size ? baseFont : scaledFont
        return Font(finalFont)
    }
}

extension UIFont {
    static func roboto(
        _ weight: Font.FontWeight = .regular,
        size: CGFloat = 17,
        isLockIncreaseSize: Bool = true
    ) -> UIFont {
        let baseFont = UIFont(name: weight.roboto, size: size) ?? .systemFont(ofSize: size)
        let maximumPointSize = size * (isLockIncreaseSize ? 1.0 : 1.25)
        let metrics = UIFontMetrics(forTextStyle: .body)
        let scaledFont = metrics.scaledFont(for: baseFont, maximumPointSize: maximumPointSize)
        let finalFont = scaledFont.pointSize < size ? baseFont : scaledFont
        return finalFont
    }
}
