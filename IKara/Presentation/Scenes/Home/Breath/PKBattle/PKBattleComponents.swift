//
//  PKBattleComponents.swift
//  IKara
//
//  Created by Kilo Code on 13/12/2024.
//

import SwiftUI

// MARK: - Wave View
struct WaveView: View {
    let offset: CGFloat
    let color: Color
    
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                let width = geometry.size.width
                let height = geometry.size.height
                let midHeight = height / 2
                
                path.move(to: CGPoint(x: 0, y: midHeight))
                
                for x in stride(from: 0, through: width, by: 1) {
                    let relativeX = x / 50
                    let sine = sin(relativeX + offset / 50)
                    let y = midHeight + sine * 20
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
            .stroke(color, lineWidth: 3)
        }
    }
}

// MARK: - Confetti View
struct ConfettiView: View {
    @State private var confettiPieces: [ConfettiPiece] = []
    
    var body: some View {
        ZStack {
            ForEach(confettiPieces) { piece in
                Circle()
                    .fill(piece.color)
                    .frame(width: piece.size, height: piece.size)
                    .position(x: piece.x, y: piece.y)
                    .opacity(piece.opacity)
            }
        }
        .onAppear {
            generateConfetti()
        }
    }
    
    private func generateConfetti() {
        let colors: [Color] = [
            ModernColors.electricCyan,
            ModernColors.hotPink,
            ModernColors.sunsetOrange,
            .yellow,
            .green
        ]
        
        for _ in 0..<50 {
            let piece = ConfettiPiece(
                color: colors.randomElement()!,
                x: CGFloat.random(in: 0...ScreenUtils.width),
                y: -50,
                size: CGFloat.random(in: 8...16),
                opacity: 1.0
            )
            confettiPieces.append(piece)
        }
        
        animateConfetti()
    }
    
    private func animateConfetti() {
        for index in confettiPieces.indices {
            withAnimation(.linear(duration: Double.random(in: 2...4)).delay(Double.random(in: 0...0.5))) {
                confettiPieces[index].y = ScreenUtils.height + 50
                confettiPieces[index].opacity = 0
            }
        }
    }
}

struct ConfettiPiece: Identifiable {
    let id = UUID()
    let color: Color
    var x: CGFloat
    var y: CGFloat
    let size: CGFloat
    var opacity: Double
}