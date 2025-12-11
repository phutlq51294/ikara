//
//  LogoutDialogView.swift
//  IKara
//
//  Created by MTDU on 1/7/25.
//

import SwiftUI

struct LogoutDialogView: View {
    let onCancel: () -> Void
    let onConfirm: () -> Void
    
    var body: some View {
        ZStack {
            // Overlay xám toàn màn hình
            Color.black.opacity(0.4)
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    // Không làm gì khi tap vào overlay để tránh đóng dialog
                }
            // Dialog ở giữa
            VStack(alignment: .center, spacing: 0) {
                Text(Localization.reminder.localizedString)
                    .font(.roboto(.medium, size: 14.h))
                    .foregroundColor(.black)
                    .padding(.top, -4.h)
                    .offset(y: -1.5.h)
                Text(Localization.logoutConfirm.localizedString)
                    .font(.roboto(.regular, size: 14.h))
                    .foregroundColor(.black)
                    .padding(.top, 22.h)
                HStack(spacing: 12.w) {
                    Button(action: onCancel) {
                        Text(Localization.no.localizedString)
                            .font(.roboto(.regular, size: 14.h))
                            .frame(width: 137.w, height: 40.h)
                            .offset(x: -0.5.w)
                            .background(Color.white)
                            .foregroundColor(.blue)
                            .overlay(
                                RoundedRectangle(cornerRadius: 23)
                                    .stroke(Color.blue, lineWidth: 2)
                            )
                            .cornerRadius(23)
                    }
                    Button(action: onConfirm) {
                        Text(Localization.confirm.localizedString)
                            .font(.roboto(.regular, size: 14.h))
                            .frame(width: 137.w, height: 40.h)
                            .offset(x: -0.5.w, y: -1.h)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(23)
                    }
                }
                .padding(.top, 26.h)
                .offset(y: 0.5.h)
            }
            .frame(width: 348.w, height: 182.h)
            .background(Color.white)
            .cornerRadius(10)
        }
    }
}

#Preview {
    LogoutDialogView(
        onCancel: {},
        onConfirm: {}
    )
}
