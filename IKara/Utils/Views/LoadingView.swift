//
//  LoadingView.swift
//  IKara
//
//  Created by MTDU on 19/6/25.
//

import SwiftUI

struct LoadingView: View {
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        ZStack {
            // Image loading xoay
            Img.icLoading.image
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 40, height: 40)
                .rotationEffect(.degrees(rotationAngle))
                .onAppear {
                    startRotation()
                }
        }
    }
    
    private func startRotation() {
        withAnimation(.linear(duration: 1.0).repeatForever(autoreverses: false)) {
            rotationAngle = 360
        }
    }
}

#if DEBUG
struct LoadingView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Preview với background để thấy rõ LoadingView
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [
                        ColorDefine.blue201355.color,
                        ColorDefine.blue100932.color
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .edgesIgnoringSafeArea(.all)
                
                LoadingView()
            }
            .previewDisplayName("LoadingView với background")
            
            // Preview đơn giản
            LoadingView()
                .previewDisplayName("LoadingView")
        }
    }
}
#endif
