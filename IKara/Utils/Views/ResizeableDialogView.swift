//
//  ResizeableDialogView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 4/12/25.
//

import SwiftUI

struct ResizeableDialogView: View {
    let title: String
    let primaryButtonTitle: String
    let primaryButtonTextColor: Color
    let backgroundColor: Color
    let secondaryButtonTitle: String?
    let secondaryButtonTextColor: Color?
    let onPrimaryButtonTap: VoidCallBack
    let onSecondaryButtonTap: VoidCallBack?
    let onTapOutside: VoidCallBack?
    
    init(
        title: String,
        primaryButtonTitle: String = Lang.confirm.localizedString,
        primaryButtonTextColor: Color = ColorDefine.blue19A4FA.color,
        secondaryButtonTitle: String? = nil,
        secondaryButtonTextColor: Color? = ColorDefine.gray8D8D8D.color,
        backgroundColor: Color = Color.clear,
        onPrimaryButtonTap: @escaping VoidCallBack,
        onSecondaryButtonTap: VoidCallBack? = nil,
        onTapOutside: VoidCallBack? = nil
    ) {
        self.title = title
        self.primaryButtonTitle = primaryButtonTitle
        self.primaryButtonTextColor = primaryButtonTextColor
        self.secondaryButtonTitle = secondaryButtonTitle
        self.secondaryButtonTextColor = secondaryButtonTextColor
        self.onPrimaryButtonTap = onPrimaryButtonTap
        self.onSecondaryButtonTap = onSecondaryButtonTap
        self.backgroundColor = backgroundColor
        self.onTapOutside = onTapOutside
    }
    
    var body: some View {
        ZStack {
            backgroundColor
                .contentShape(Rectangle())
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    onTapOutside?()
                }
            
            VStack(spacing: 25) {
                Text(title)
                    .font(.roboto(.bold, size: 18))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .padding(.top, 20)
                    .padding(.horizontal, 10)
                
                if let secondaryTitle = secondaryButtonTitle,
                   let secondaryTextColor = secondaryButtonTextColor {
                    // Hiển thị 2 nút
                    HStack(spacing: 50) {
                        Button(action: {
                            onSecondaryButtonTap?()
                        }) {
                            Text(secondaryTitle)
                                .font(.roboto(.medium, size: 16))
                                .foregroundColor(secondaryTextColor)
                                .frame(width: 100, height: 30)
                        }
                        
                        Button(action: {
                            onPrimaryButtonTap()
                        }) {
                            Text(primaryButtonTitle)
                                .font(.roboto(.medium, size: 16))
                                .frame(width: 100, height: 30)
                        }
                    }
                } else {
                    // Hiển thị 1 nút
                    Button(action: {
                        onPrimaryButtonTap()
                    }) {
                        Text(primaryButtonTitle)
                            .font(.roboto(.medium, size: 16))
                            .foregroundColor(primaryButtonTextColor)
                            .frame(width: 100, height: 30)
                    }
                }
            }
            .padding(.bottom, 20)
            .frame(width: 326)
            .frame(minHeight: 138)
            .background(Color.white)
            .cornerRadius(15)
        }
    }
}
