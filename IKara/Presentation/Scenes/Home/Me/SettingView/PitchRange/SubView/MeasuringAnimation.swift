//
//  MeasuringAnimation.swift
//  IKara
//
//  Created by Phien on 25/11/25.
//

import SwiftUI

struct MeasuringAnimation: View {
    @State private var isAnimating = false
    
    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.white)
                .frame(width: 8.w, height: 26.h)
                .scaleEffect(y: isAnimating ? 1 : 0.7, anchor: .center)
                .animation(
                    Animation.easeInOut(duration: 0.4)
                        .repeatForever(autoreverses: true),
                    value: isAnimating
                ).padding(.trailing, 4)
            
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.white)
                .frame(width: 8.w, height: 26.h)
                .scaleEffect(y: isAnimating ? 0.7 : 1, anchor: .center)
                .animation(
                    Animation.easeInOut(duration: 0.4)
                        .repeatForever(autoreverses: true),
                    value: isAnimating
                )
        }
        .onAppear {
            isAnimating = true
        }
    }
}

// Preview
struct MeasuringAnimation_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.blue
            MeasuringAnimation()
        }
    }
}
