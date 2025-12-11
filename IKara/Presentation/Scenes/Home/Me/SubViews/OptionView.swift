//
//  OptionView.swift
//  IKara
//
//  Created by Phien on 17/11/25.
//

import SwiftUI
import Foundation

struct OptionView: View {
    var optionViewType: OptionViewType
    let onTap: ValueCallback<OptionViewType>
    
    var body: some View {
        VStack {
            Color.clear
                .frame(
                    width: 20.w,
                    height: 6.h
                )
            HStack {
                optionViewType.image
                    .resizable()
                    .frame(
                        width: 20.w,
                        height: 20.w
                    )
                    .padding(.trailing, 3.w)
                Text(optionViewType.title)
                    .font(
                        .roboto(size: 16)
                        .weight(.regular)
                    )
                    .foregroundColor(.white)
                    .lineLimit(1)
                Spacer()
                if optionViewType.showArrow {
                    Img.icArrowWhite.image
                        .resizable()
                        .frame(
                            width: 10.w,
                            height: 10.w
                        )
                }
            }
            Color.clear
                .frame(
                    width: 20.w,
                    height: 3.h
                )
            
            if optionViewType != .logout {
                Divider()
                    .frame(height: 1)
                    .background(ColorDefine.gray474748.color)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            onTap(optionViewType)
        }
    }
}

#Preview {
    OptionView(
        optionViewType: OptionViewType.reportBug,
        onTap: { _ in
        }
    )
}
enum OptionViewType: CaseIterable {
    case reportBug
    case policy
    case deleteAccount
    case support
    case version
    case logout

    var title: String {
        switch self {
        case .reportBug:
            Localization.reportBug.localizedString
        case .policy:
            Localization.privacyPolicy.localizedString
        case .deleteAccount:
            Localization.cancelAccount.localizedString
        case .version:
            "\(Localization.version.localizedString) \(ConfigKey.appVersion.value)"
        case .logout:
            Localization.logout.localizedString
        case .support:
            Localization.support.localizedString
        }
    }
    
    var showArrow: Bool {
        switch self {
        case .version, .logout:
            return false
        default:
            return true
        }
    }
    
    var image: Image {
        switch self {
        case .reportBug:
            Img.icInfo.image
        case .policy:
            Img.icPolicy.image
        case .deleteAccount:
            Img.icCancelCircle.image
        case .version:
            Img.icVersion.image
        case .logout:
            Img.icLogout.image
        case .support:
            Img.icSupport.image
        }
    }
}
