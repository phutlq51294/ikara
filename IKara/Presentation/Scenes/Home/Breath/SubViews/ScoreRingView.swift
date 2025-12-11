//
//  ScoreRingView.swift
//  IKara
//
//  Created by phutlq on 20/11/25.
//
import SwiftUI

struct ScoreRingView: View {
    let progress: CGFloat   // 0...1
    let current: Int
    let total: Int
    
    var body: some View {
        ZStack {
            // vòng ngoài xám
            Circle()
                .stroke(ColorDefine.D9D9D9.color.opacity(0.3), lineWidth: 8)
            
            // progress vàng
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    ColorDefine.yellowFFD000.color,
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))    // bắt đầu từ trên
            
            // text 30/100
            Text("\(current)/\(total)")
                .font(.roboto(.medium, size: 20))
                .foregroundColor(.white)
        }
        .frame(width: 110.h, height: 110.h)
    }
}
