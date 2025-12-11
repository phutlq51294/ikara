//
//  BreathGuideOverlayView.swift
//  IKara
//
//  Created by phutlq on 20/11/25.
//

import SwiftUI

struct BreathGuideOverlayView: View {
    var step: Int
    var type: String
    var onDismiss: () -> Void

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Lớp che toàn màn hình
                Color.black.opacity(0.6)
                    .edgesIgnoringSafeArea(.all, )
                
                VolumeControlView(
                    percent: .constant(0.0),
                    remainingDuration: 0.0,
                    totalDuration: 0.0,
                    isShowCircle: step == 1
                )
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.top, (289 * geometry.size.height / 896))
                
                VStack {
                    // Bubble + triangle
                    VStack(spacing: 0) {
                        // Bubble tím
                        Text(step == 1 ? "Đảm bảo âm thanh \"\(type)\" của bạn đủ lớn để vượt qua đường màu xanh, nếu không máy dò sẽ dừng ghi." : "Cố gắng kiểm soát giọng nói của bạn và duy trì âm lượng không đổi.")
                            .font(.roboto(.regular, size: 14.h))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .frame(width: 318.w)
                            .frame(height: 94.h)
                            .padding(.horizontal, 13.w)
                            .background(ColorDefine.purple672FE4.color)
                            .cornerRadius(16)
                        
                        // Mũi tam giác
                        Triangle()
                            .fill(ColorDefine.purple672FE4.color)
                            .frame(width: 20, height: 10)
                    }
                    .padding(.horizontal, 32.w)
                    
                    // Nút "Đã hiểu" bên phải, ngoài khung tím
                    HStack {
                        Spacer()
                        Button(action: onDismiss) {
                            Text("Đã hiểu")
                                .font(.roboto(.bold, size: 14.h))
                                .foregroundColor(ColorDefine.purple672FE4.color)
                                .frame(width: 86.w)
                                .frame(height: 30.h)
                                .background(Color.white)
                                .cornerRadius(16)
                        }
                    }
                    .frame(width: 338.w)
                    .padding(.top, -12)
                }
                .padding(.top, step == 1 ? (168 * geometry.size.height / 896) : (240 * geometry.size.height / 896))
                .frame(maxHeight: .infinity, alignment: .top)
                
            }
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}
