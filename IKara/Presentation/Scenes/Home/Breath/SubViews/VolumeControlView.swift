//
//  VolumeControlView.swift
//  IKara
//
//  Created by phutlq on 20/11/25.
//

import SwiftUI

struct VolumeControlView: View {
    @Binding var percent: Double?
    let remainingDuration: Double // milliseconds
    let totalDuration: Double // milliseconds
    var isShowCircle: Bool = true // milliseconds
    
    private let numberOfBars = 9
    private let circleRadius: CGFloat = 150.w
    private let barWidth: CGFloat = 54.w
    private let barSpacing: CGFloat = 6.w
    private let barHeight: CGFloat = 16.w
    
    var body: some View {
        ZStack {
            // Vòng tròn lớn màu xám nhạt (phần chính)
            CircleProgressShape(
                radius: circleRadius,
                startAngle: .degrees(-90),
                endAngle: .degrees(270)
            )
            .stroke(
                ColorDefine.gray9D9D9D.color.opacity(isShowCircle ? 0.5 : 0.1),
                style: StrokeStyle(lineWidth: 8.w, lineCap: .round, lineJoin: .round)
            )
            
            // Phần trắng trên vòng tròn (progress indicator)
            let progress = totalDuration > 0 ? (totalDuration - remainingDuration) / totalDuration : 0
            let endAngle = -90 + progress * 360
            CircleProgressShape(
                radius: circleRadius,
                startAngle: .degrees(-90),
                endAngle: .degrees(endAngle)
            )
            .stroke(
                Color.white,
                style: StrokeStyle(lineWidth: 8.w, lineCap: .round, lineJoin: .round)
            )
            
            // Các thanh volume
            VolumeBarsView(
                numberOfBars: numberOfBars,
                barWidth: barWidth,
                barHeight: barHeight,
                barSpacing: barSpacing,
                volume: $percent
            )
            .offset(y: -10.w)
            
            // Text "Âm lượng"
            GeometryReader { geometry in
                Text(Localization.volume.localizedString)
                    .foregroundColor(.white)
                    .font(.system(size: 16, weight: .medium))
                    .position(x: geometry.size.width / 2,
                              y: geometry.size.height - 45.w)
            }
        }
        .frame(width: 318.w, height: 318.w, alignment: .center)
    }
}
