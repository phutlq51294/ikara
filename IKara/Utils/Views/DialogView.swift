//
//  DialogView.swift
//  IKara
//
//  Created by MTDU on 19/11/25.
//

import SwiftUI

struct DialogView: View {
    let title: String
    let primaryButtonTitle: String
    let primaryButtonTextColor: Color
    let primaryButtonBackgroundColor: Color?
    let secondaryButtonTitle: String?
    let secondaryButtonTextColor: Color?
    let secondaryButtonBackgroundColor: Color?
    let onPrimaryButtonTap: () -> Void
    let onSecondaryButtonTap: (() -> Void)?
    
    init(
        title: String,
        primaryButtonTitle: String,
        primaryButtonTextColor: Color,
        primaryButtonBackgroundColor: Color? = nil,
        secondaryButtonTitle: String? = nil,
        secondaryButtonTextColor: Color? = nil,
        secondaryButtonBackgroundColor: Color? = nil,
        onPrimaryButtonTap: @escaping () -> Void,
        onSecondaryButtonTap: (() -> Void)? = nil
    ) {
        self.title = title
        self.primaryButtonTitle = primaryButtonTitle
        self.primaryButtonTextColor = primaryButtonTextColor
        self.primaryButtonBackgroundColor = primaryButtonBackgroundColor
        self.secondaryButtonTitle = secondaryButtonTitle
        self.secondaryButtonTextColor = secondaryButtonTextColor
        self.secondaryButtonBackgroundColor = secondaryButtonBackgroundColor
        self.onPrimaryButtonTap = onPrimaryButtonTap
        self.onSecondaryButtonTap = onSecondaryButtonTap
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    // Chặn tương tác với background
                }
            
            VStack(spacing: 0) {
                Text(title)
                    .font(.roboto(.bold, size: 18.h))
                    .offset(y: -11.h)
                    .foregroundColor(.black)
                    .lineSpacing(5)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 5.h)
                    .padding(.horizontal, 20.w)
                
                if let secondaryTitle = secondaryButtonTitle,
                   let secondaryTextColor = secondaryButtonTextColor {
                    // Hiển thị 2 nút
                    HStack(spacing: 50.w) {
                        Button(action: {
                            withAnimation(.easeInOut) {
                                onSecondaryButtonTap?()
                            }
                        }) {
                            Text(secondaryTitle)
                                .font(.roboto(.medium, size: 16.h))
                                .foregroundColor(secondaryTextColor)
                                .frame(width: 100.w, height: 30.h)
                                .background(secondaryButtonBackgroundColor ?? Color.clear)
                        }
                        
                        Button(action: {
                            onPrimaryButtonTap()
                        }) {
                            Text(primaryButtonTitle)
                                .font(.roboto(.medium, size: 16.h))
                                .foregroundColor(primaryButtonTextColor)
                                .frame(width: 100.w, height: 30.h)
                                .background(primaryButtonBackgroundColor ?? Color.clear)
                        }
                    }
                    .offset(x: -10.w, y: 10.h)
                } else {
                    // Hiển thị 1 nút
                    Button(action: {
                        onPrimaryButtonTap()
                    }) {
                        Text(primaryButtonTitle)
                            .font(.roboto(.medium, size: 16.h))
                            .foregroundColor(primaryButtonTextColor)
                            .frame(width: 100.w, height: 30.h)
                            .background(primaryButtonBackgroundColor ?? Color.clear)
                    }
                    .offset(y: 10.h)
                }
            }
            .frame(width: 326.w, height: 138.h)
            .background(Color.white)
            .cornerRadius(15)
        }
        .zIndex(10)
    }
}

#if DEBUG
struct DialogView_Previews: PreviewProvider {
    // Biến cho dialog 2 nút
    static let titleTwoButtons = "Bạn chắc chắn muốn kết thúc không?"
    static let primaryButtonTitleTwoButtons = "Xác nhận"
    static let primaryButtonTextColorTwoButtons = ColorDefine.blue19A4FA.color
    static let secondaryButtonTitleTwoButtons = "Hủy"
    static let secondaryButtonTextColorTwoButtons = ColorDefine.gray8D8D8D.color
    
    // Biến cho dialog 1 nút
    static let titleOneButton = "Có lỗi xảy ra! Vui lòng kiểm tra lại\nkết nối internet của bạn!"
    static let primaryButtonTitleOneButton = "Đóng"
    static let primaryButtonTextColorOneButton = ColorDefine.blue19A4FA.color
    
    static var previews: some View {
        Group {
            // Preview dialog 2 nút
            ZStack {
                Color.gray
                DialogView(
                    title: titleTwoButtons,
                    primaryButtonTitle: primaryButtonTitleTwoButtons,
                    primaryButtonTextColor: primaryButtonTextColorTwoButtons,
                    secondaryButtonTitle: secondaryButtonTitleTwoButtons,
                    secondaryButtonTextColor: secondaryButtonTextColorTwoButtons,
                    onPrimaryButtonTap: {
                        print("Primary tapped")
                    },
                    onSecondaryButtonTap: {
                        print("Secondary tapped")
                    }
                )
            }
            .previewDisplayName("Dialog 2 nút")
            
            // Preview dialog 1 nút
            ZStack {
                Color.gray
                DialogView(
                    title: titleOneButton,
                    primaryButtonTitle: primaryButtonTitleOneButton,
                    primaryButtonTextColor: primaryButtonTextColorOneButton,
                    onPrimaryButtonTap: {
                        print("Primary tapped")
                    }
                )
            }
            .previewDisplayName("Dialog 1 nút")
        }
    }
}
#endif
