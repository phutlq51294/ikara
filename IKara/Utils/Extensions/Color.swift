//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import SwiftUI
import UIKit

public extension Color {
    /// Quiz Background Color First
    static let cACB6E5 = Color(hex: 0xACB6E5)
    /// Quiz Background Color Second
    static let c86FDE8 = Color(hex: 0x86FDE8)
    /// Quiz Pie Chart Red Color
    static let cFE4E43 = Color(hex: 0xFE4E43)
    /// Quiz Pie Chart Gray Color
    static let cBDBABF = Color(hex: 0xBDBABF)
    /// Quiz Progress Bar Blue Color
    static let c567BFF = Color(hex: 0x567BFF)
    /// Qiz Progress Bar Red Color
    static let cE5401C = Color(hex: 0xE5401C)
    /// #FF3D25
    static let cFF3D25 = Color(hex: 0xFF3D25)
    /// #DF2021
    static let cDF2021 = Color(hex: 0xDF2021)
    /// #44B0A3
    static let c44B0A3 = Color(hex: 0x44B0A3)
    /// #5F6772
    static let c5F6772 = Color(hex: 0x5F6772)
    /// #xE83600
    static let cE83600 = Color(hex: 0xE83600)
    /// #xD9D9D9
    static let cD9D9D9 = Color(hex: 0xD9D9D9)
    /// #x959595
    static let c959595 = Color(hex: 0x959595)

    /// #x047BFF
    static let c047BFF = Color(hex: 0x047BFF)
    /// #E6EDF7
    static let cE6EDF7 = Color(hex: 0xE6EDF7)
    /// #FFF7C3
    static let cFFF7C3 = Color(hex: 0xFFF7C3)
    /// #FAA328
    static let cFAA328 = Color(hex: 0xFAA328)
    /// #4c4c4
    static let c4c4c4 = Color(hex: 0xc4c4c4)
    /// #6c7480
    static let c6c7480 = Color(hex: 0x6c7480)
    /// #FFE6DE
    static let cFFE6DE = Color(hex: 0xFFE6DE)
    /// #007AFF - textColorButton Action Sheet
    static let textColorButtonActionSheet = Color(hex: 0x007AFF)
    /// #f7f7f7b3 - backgroundButtonConfirmColorActionSheet
    static let backgroundButtonConfirmActionSheet = Color(hex: 0xF5F5F5)
    /// 3C3C43
    static let titleTextColorActionSheet = Color(hex: 0x3C3C43, alpha: 0.6)
    /// Backgroud white clear
    static let backgroudWhiteClear = Color(hex: 0xFFFFFF, alpha: 0.01)
    /// #474747
    static let c474747 = Color(hex: 0x474747)

    /// Deep Green
    struct DeepGreen {
        /// DeepGreen50
        public static let deepGreen50 = Color(hex: 0xE7FBF8)
        /// DeepGreen100
        public static let deepGreen100 = Color(hex: 0xD9F0F0)
        /// DeepGreen500
        public static let deepGreen500 = Color(hex: 0x289CAA)
        /// DeepGreen700
        public static let deepGreen700 = Color(hex: 0x337881)
    }

    /// Light Orange
    struct LigthOrange {
        /// LightOrange100
        public static let lightOrange100 = Color(hex: 0xFFF5EC)
        /// LightOrange300
        public static let lightOrange300 = Color(hex: 0xFFBC76)
    }

    /// Orange
    struct Orange {
        /// Orange500
        public static let orange500 = Color(hex: 0xFF8C13)
        /// Orange700
        public static let orange700 = Color(hex: 0xF56F18)
    }

    /// Gray
    struct Gray {
        /// Gray0
        public static let gray0 = Color(hex: 0xFFFFFF)
        /// Gray50
        public static let gray50 = Color(hex: 0xFAF9FA)
        /// Gray100
        public static let gray100 = Color(hex: 0xF5F4F5)
        /// Gray150
        public static let gray150 = Color(hex: 0xF6F9F9)
        /// Gray200
        public static let gray200 = Color(hex: 0xEDECEE)
        /// Gray300
        public static let gray300 = Color(hex: 0xE0DFE2)
        /// Gray400
        public static let gray400 = Color(hex: 0xBDBABF)
        /// Gray500
        public static let gray500 = Color(hex: 0xA29DA4)
        /// Gray600
        public static let gray600 = Color(hex: 0x767378)
        /// Gray700
        public static let gray700 = Color(hex: 0x615F63)
        /// Gray800
        public static let gray800 = Color(hex: 0x484649)
        /// Gray900
        public static let gray900 = Color(hex: 0x212022)
        /// Gray1000
        public static let gray1000 = Color(hex: 0x000000)
    }

    /// color initalizer
    /// - Parameters:
    ///   - hex: UInt
    ///   - alpha: Double = 1
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 08) & 0xff) / 255,
            blue: Double((hex >> 00) & 0xff) / 255,
            opacity: alpha
        )
    }
}
