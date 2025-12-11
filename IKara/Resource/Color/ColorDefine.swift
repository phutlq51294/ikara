//
//  ColorDefine.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI

enum ColorDefine: String {
    var desc: String {
        return rawValue
    }
    
    case exampleWhite
    case gray9D9D9D
    case D9D9D9
    case gray8D8D8D
    case gray6D6D6D
    case gray3F3F3F
    case grayA6A6A6
    case grayF6F6F6
    case grayDBE1E1
    case blue211949
    case blue19A4FA
    case blue06327E
    case blue12173F
    case blue14183D
    case black11111
    case blue02D6BD
    case whiteF2F4FA
    case grayEEEEEE
    case grayD8D7D7
    case blue100932
    case blue201355
    case purple672FE4
    case blue26FFFF
    case purple2B1B72
    case purpleB5ACFF
    case blue180E44
    case blueD4EDFF
    case purple100932
    case purple201355
    case purple281B69
    case purple190F47
    case purple211D33
    case purple372191
    case gray7F7F7F
    case D7D1F1
    case B5E3FF
    case blue76CBFF
    case gray524D68
    case purple2F1E73
    case purple3B2A7E
    case purple402E8A
    case purple29196B
    case purple352187
    case green02D65E
    case redF3484A
    case goldEBA550
    case redFF0000
    case green00D700
    case purple340693
    case purple800DAE
    case purple6C12C2
    case A4A4A4
    case redFF005E
    case gray7B7B7B
    case gray777777
    case yellowFFD000
    case gray474748
    case purple170E42
	case purple5228CF
	case purple9364FF
	case pinkEB26FF
	case cyan4FF3FF
    case blue190E48
    case blue1D114F
    case purple1D114E
    case blue1977F3
    case grayB6B6B6
    case blue25A0FD
    
    var color: Color {
        Color(desc)
    }
    
    var uiColor: UIColor {
        UIColor(named: desc) ?? .clear
    }
}
