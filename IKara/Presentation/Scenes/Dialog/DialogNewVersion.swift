//
//  WaitingNewVersionDialog.swift
//  IKara
//
//  Created by phutlq on 8/12/25.
//

import SwiftUI

struct DialogNewVersion: View {
    @Binding var isPresented: Bool
    @Binding var storeUrl: String?
    
    var body: some View {
        // Không render gì khi không show → không block touch
        if isPresented {
            ZStack {
                // Dim background
                Color.black.opacity(0.4)
                    .edgesIgnoringSafeArea(.all, )
                    .transition(.opacity)
                
                // Popup
                NewVersionPopup(
                    onSkip: {
                        withAnimation {
                            isPresented = false
                        }
                    },
                    onUpdate: {
                        openStoreLink()
                        withAnimation {
                            isPresented = false
                        }
                    },
                    storeUrl: storeUrl,
                )
                .transition(.scale(scale: 0.9).combined(with: .opacity))
            }
            .animation(.easeInOut(duration: 0.25), value: isPresented)
        }
    }
    
    private func openStoreLink() {
        let urlString = storeUrl ?? ""
        print("🔗 Opening store link: \(urlString)")
        
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
}



struct NewVersionPopup: View {
    var onSkip: () -> Void
    var onUpdate: () -> Void
    let storeUrl: String?
    
    var body: some View {
        VStack {
            
            Text("Hiện tại đã có phiên bản mới. Bạn có muốn cập nhật không?")
                .font(.roboto(.bold, size: 18))
                .multilineTextAlignment(.center)
                .foregroundColor(.black)
                .padding(.horizontal, 20.w)
                .padding(.top, 20.w)
            
            HStack {
                
                Button(action: onSkip) {
                    Text("Bỏ qua")
                        .font(.roboto(.medium, size: 16))
                        .foregroundColor(ColorDefine.gray8D8D8D.color)
                }
                .padding(.leading, 57)
                Spacer()
                Button(action: onUpdate) {
                    Text("Cập nhật")
                        .font(.roboto(.medium, size: 16))
                        .foregroundColor(ColorDefine.blue25A0FD.color)
                }
                .padding(.trailing, 49)
            }
            .padding(.bottom, 20.w)
            .padding(.top, 20.w)
        }
        .frame(maxWidth: 326.w)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.white)
        )
        .shadow(color: .black.opacity(0.1), radius: 6, y: 3)
    }
}
