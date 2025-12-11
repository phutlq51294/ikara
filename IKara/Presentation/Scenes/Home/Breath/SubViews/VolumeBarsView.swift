//
//  VolumeBarsView.swift
//  IKara
//
//  Created by phutlq on 20/11/25.
//

import SwiftUI

struct VolumeBarsView: View {
    let numberOfBars: Int
    let barWidth: CGFloat
    let barHeight: CGFloat
    let barSpacing: CGFloat
    @Binding var volume: Double? // 0 - 32767
    
    var body: some View {
        GeometryReader { geometry in
            let currentVolume = volume ?? 0
            let totalBarsHeight = CGFloat(numberOfBars) * barHeight
            + CGFloat(numberOfBars - 1) * barSpacing
            let startX = geometry.size.width / 2
            let startY = (geometry.size.height + totalBarsHeight) / 2 - barHeight / 2
            
            let maxVolume: Double = 32_767
            let totalItemsToShow = (currentVolume / maxVolume) * Double(numberOfBars)
            let fullItemsCount = Int(totalItemsToShow)
            let partialItemPercent = totalItemsToShow - Double(fullItemsCount)
            
            ForEach(0..<numberOfBars, id: \.self) { index in
                let barY = startY - CGFloat(index) * (barHeight + barSpacing)
                
                let secondBarHeight: CGFloat = {
                    if index < fullItemsCount {
                        return barHeight
                    } else if index == fullItemsCount && partialItemPercent > 0 {
                        return barHeight * CGFloat(partialItemPercent)
                    } else {
                        return 0
                    }
                }()
                
                Group {
                    RoundedRectangle(cornerRadius: 0)
                        .fill(ColorDefine.D9D9D9.color.opacity(0.4))
                        .frame(width: barWidth, height: barHeight)
                        .position(x: startX, y: barY)
                    
                    if secondBarHeight > 0 {
                        let secondBarY = barY + (barHeight - secondBarHeight) / 2
                        RoundedRectangle(cornerRadius: 0)
                            .fill(ColorDefine.D9D9D9.color.opacity(0.8))
                            .frame(width: barWidth, height: secondBarHeight)
                            .position(x: startX, y: secondBarY)
                    }
                }
            }
            
            let highlightBarY = startY - CGFloat(1) * (barHeight + barSpacing)
            RoundedRectangle(cornerRadius: 0)
                .fill(ColorDefine.blue19A4FA.color)
                .frame(width: barWidth, height: 3)
                .position(x: startX, y: highlightBarY)
        }
    }
}
