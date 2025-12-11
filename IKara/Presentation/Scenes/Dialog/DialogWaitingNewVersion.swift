//
//  WaitingNewVersionDialog.swift
//  IKara
//
//  Created by phutlq on 8/12/25.
//

import SwiftUI

struct DialogWaitingNewVersion: View {
    @Binding var isPresented: Bool
    @Binding var date: String?
    
    var body: some View {
        // Không render gì khi không show → không block touch
        if isPresented {
            ZStack {
                // Dim background
                Color.black.opacity(0.4)
                    .edgesIgnoringSafeArea(.all, )
                    .transition(.opacity)
                
                // Popup
                NotificationPopup(
                    date: date,
                    onClose: {
                        withAnimation(.spring(response: 0.25)) {
                            isPresented = false
                        }
                    }
                )
                .transition(.scale(scale: 0.9).combined(with: .opacity))
            }
            .animation(.easeInOut(duration: 0.25), value: isPresented)
        }
    }
}



struct NotificationPopup: View {
    let date: String?
    var onClose: () -> Void
    
    var body: some View {
        VStack {
            // Icon vòng tròn
            Img.icAppIconRound.image
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 106.w, height: 106.w)
                .padding(.top, 24.w)
            
            Text("Thông báo")
                .font(.roboto(.medium, size: 20))
                .foregroundColor(.black)
                .padding(.top, 24.w)
            
            VStack {
                (
                    Text("Phiên bản hiện tại tạm gỡ chức năng Hát và Thu âm để được duyệt. Chúng tôi sẽ cập nhật lại phiên bản đầy đủ vào ngày ")
                        .font(.roboto(.regular, size: 14))
                        .foregroundColor(.black)
                    + Text(date ?? "")
                        .font(.roboto(.regular, size: 14))
                        .foregroundColor(ColorDefine.blue25A0FD.color)
                    + Text(". Xin hãy đợi iKara trở lại thật rực rỡ. Cảm ơn bạn đã đồng hành!")
                        .font(.roboto(.regular, size: 14))
                        .foregroundColor(.black)
                )
                .multilineTextAlignment(.center)
            }
            .padding(.top, 8.w)
            .padding(.horizontal, 18.w)
            .frame(maxWidth: .infinity, alignment: .center)
            
            // Nút
            Button(action: onClose) {
                Text("Đã hiểu")
                    .font(.roboto(.medium, size: 16))
                    .foregroundColor(.white)
                    .frame(width: 156.w, height: 36.w)   // Đặt trước
                    .background(
                        ColorDefine.blue25A0FD.color
                            .clipShape(RoundedRectangle(cornerRadius: 32))
                    )
            }
            .padding(.top, 24.w)
            
            
        }
        .padding(.vertical, 30)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)       // Lớp nền trắng phía dưới
                .overlay(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: ColorDefine.blue25A0FD.color.opacity(0.5), location: 0.0),
                            .init(color: ColorDefine.blue25A0FD.color.opacity(0.0), location: 1.0)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                )
        )
        .frame(maxWidth: 356)
    }
}
