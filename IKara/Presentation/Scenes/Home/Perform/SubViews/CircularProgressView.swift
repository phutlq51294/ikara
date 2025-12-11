//
//  CircularProgressView.swift
//  IKara
//
//  Created by admin on 18/11/25.
//

import SwiftUI

struct CircularProgressView: View {
    let progress: Double
    let lineWidth: Double
    let color: Color
    var body: some View {
        ZStack {
            Circle()
                .stroke(
                    Color.white,
                    lineWidth: CGFloat(lineWidth)
                )
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    color,
                    style: StrokeStyle(
                        lineWidth: CGFloat(lineWidth),
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeOut, value: progress)
        }
    }
}

#Preview {
    CircularProgressView(progress: 0.5, lineWidth: 2, color: .red)
}
