//
//  PerformResultView.swift
//  IKara
//
//  Created by admin on 17/11/25.
//

import SwiftUI

struct PerformResultView: View {
    let score: Int
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // MARK: - Title
            Text(Lang.yourScore.localizedString)
                .font(.roboto(.bold, size: 24.h))
                .foregroundColor(.white)
                .padding(.bottom, 8)
            // MARK: - Message
            Text(Lang.needToTryHarder.localizedString)
                .font(.roboto(.regular, size: 16.h))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.bottom, 52)
            // MARK: - Score ring
            PerformScoreRingView(
                current: score
            )
            
            Spacer().frame(height: 276.h)
            
            // MARK: - Finish Button
            Button(action: onDismiss) {
                Text(Lang.conclude.localizedString)
                    .font(.roboto(.bold, size: 18))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50.h)
                    .background(ColorDefine.blue19A4FA.color)
                    .cornerRadius(5.h)
            }
            .padding(.horizontal, 36.w)
            .padding(.bottom, 42)
        }
    }
}

// Vòng tròn điểm số
struct PerformScoreRingView: View {
    let current: Int
    var body: some View {
        ZStack {
            // Background image
            Img.imgPerformBackground.image
                .resizable()
                .scaledToFit()
                .frame(width: 343.54.h, height: 343.54.h)
                
            Circle()
                .fill(Color(hex: 0x1D114E))
                .frame(width: 155.h, height: 155.h)
                .overlay(
                    Circle()
                        .stroke(
                            ColorDefine.blue19A4FA.color,
                            lineWidth: 6.h
                        )
                )
            // Text điểm số lớn
            Text("\(current)")
                .font(.roboto(.bold, size: 70.h))
                .foregroundColor(ColorDefine.blue26FFFF.color)
        }
        .frame(width: 200.h, height: 200.h)
    }
}

#if DEBUG
#Preview {
    ZStack {
        LinearGradient.defaultBackground
            .edgesIgnoringSafeArea(.all)
        
        PerformResultView(
            score: 70,
            onDismiss: {}
        )
    }
}
#endif
