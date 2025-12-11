//
//  PitchDotView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 26/11/25.
//

import SwiftUI

// MARK: - CHẤM TRẮNG
struct PitchDotView: View {
    let pitch: Int
    let playheadX: CGFloat
    let containerHeight: CGFloat
    let pitchMin: Int
    let pitchMax: Int
    
    var body: some View {
        let yOffset = yPosition(for: pitch, containerHeight: containerHeight, pitchMin: pitchMin, pitchMax: pitchMax)
        let noteHeight = containerHeight / CGFloat(pitchMax - pitchMin)
        // Đặt pitch dot ở chính giữa thanh note (yOffset là top, cộng thêm một nửa chiều cao note)
        let centerY = yOffset + noteHeight / 2
        
        ZStack {
            // Bong bóng màu xanh tạo trail phía sau chấm trắng
            // Tạo cảm giác chấm trắng đang di chuyển về phía trước
            let bubbleYOffsets: [CGFloat] = [
                -8, -4, 0, 4, 8, -6, 6, -2, 2, -7, 7, -3
            ]
            
            ForEach(0..<12, id: \.self) { index in
                BubbleView(
                    delay: Double(index) * 0.1,
                    yOffset: bubbleYOffsets[index]
                )
                .id(index)
            }
            
            // Chấm tròn trắng (phía trước, di chuyển về phía trước)
            Circle()
                .fill(Color.white)
                .frame(width: noteHeight, height: noteHeight)
        }
        .position(x: playheadX, y: centerY)
        .animation(.linear(duration: 0.1), value: pitch)
    }
}

// MARK: - BONG BÓNG MÀU XANH
struct BubbleView: View {
    @State private var xPosition: CGFloat = -20
    @State private var opacity: Double = 0.8
    @State private var scale: CGFloat = 0.5
    let delay: Double
    let yOffset: CGFloat
    
    var body: some View {
        Circle()
            .fill(ColorDefine.blue19A4FA.color.opacity(opacity))
            .frame(width: 21, height: 21)
            .offset(x: xPosition, y: yOffset)
            .scaleEffect(scale)
            .onAppear {
                // Bắt đầu từ phía sau chấm trắng, di chuyển về phía trước (trái)
                withAnimation(
                    Animation.linear(duration: 1.2)
                        .repeatForever(autoreverses: false)
                        .delay(delay)
                ) {
                    xPosition = -60
                    opacity = 0.2
                    scale = 0.8
                }
            }
    }
}
