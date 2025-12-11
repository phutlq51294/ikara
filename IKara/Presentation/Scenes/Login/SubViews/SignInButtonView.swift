//
//  SignInButtonView.swift
//  IKara
//
//  Created by MTDU on 7/5/25.
//

import SwiftUI

enum SignInButtonType: CaseIterable {
    case mobile
    case facebook
    case google
    case apple

    var icon: Image {
        switch self {
        case .mobile:
            return Img.icMobile.image
        case .facebook:
            return Img.icFB.image
        case .google:
            return Img.icGoogle.image
        case .apple:
            return Img.icApple.image
        }
    }

    var title: String {
        switch self {
        case .mobile:
            return Localization.loginWithMobile.localizedString
        case .facebook:
            return Localization.loginWithFB.localizedString
        case .google:
            return Localization.loginWithGoogle.localizedString
        case .apple:
            return Localization.loginWithApple.localizedString
        }
    }

    var backgroundColor: Color {
        switch self {
        case .mobile:
            return ColorDefine.blue02D6BD.color
        case .facebook:
            return ColorDefine.blue1977F3.color
        case .google, .apple:
            return .white
        }
    }

    var textColor: Color {
        switch self {
        case .google, .apple:
            return .black
        default:
            return .white
        }
    }

    var iconSize: CGSize {
        switch self {
        case .mobile:
            return CGSize(width: 13.44.h, height: 22.4.h)
        case .facebook:
            return CGSize(width: 28.11.h, height: 28.h)
        case .google:
            return CGSize(width: 27.44.h, height: 28.h)
        case .apple:
            return CGSize(width: 24.02.h, height: 28.h)
        }
    }
    
    var iconLeftSpacing: CGFloat {
        switch self {
        case .mobile:
            return 20.w
        case .facebook, .google:
            return 13.w
        case .apple:
            return 15.w
        }
    }
}

struct SignInButton: View {
    let type: SignInButtonType
    let action: () -> Void
    let isRecent: Bool
    
    var body: some View {
        ZStack(alignment: .trailing) {
            Button(action: action) {
                ZStack {
                    Text(type.title)
                        .font(.roboto(size: 16.h))
                        .fontWeight(.semibold)
                        .foregroundColor(type.textColor)
                        .frame(height: 20.h)
                    
                    HStack {
                        Spacer().frame(width: type.iconLeftSpacing)
                        type.icon
                            .resizable()
                            .frame(width: type.iconSize.width, height: type.iconSize.height)
                        Spacer()
                    }
                }
                .frame(width: 326.h, height: 54.h)
                .background(type.backgroundColor)
                .cornerRadius(27.h)
            }
            
            if isRecent {
                ZStack {
                    Text(Localization.loginRecentBadge.localizedString)
                        .font(.roboto(size: 12.h))
                        .fontWeight(.medium)
                        .kerning(0.24)
                        .foregroundColor(.black)
                        .frame(width: 67.h, height: 24.h)
                        .background(Color.white)
                        .cornerRadius(20)
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(ColorDefine.D9D9D9.color, lineWidth: 1)
                        .frame(width: 67.h, height: 24.h)
                }
                .padding(.trailing, 12.w)
            }
        }
        .frame(width: 326.h, height: 54.h)
    }
}

#Preview {
    VStack(spacing: 16) {
        SignInButton(type: .mobile, action: {}, isRecent: false)
        SignInButton(type: .facebook, action: {}, isRecent: true)
        SignInButton(type: .google, action: {}, isRecent: false)
        SignInButton(type: .apple, action: {}, isRecent: false)
    }
    .padding()
    .background(Color.gray.opacity(0.1))
}
