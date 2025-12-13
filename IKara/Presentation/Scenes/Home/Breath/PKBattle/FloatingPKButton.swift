//
//  FloatingPKButton.swift
//  IKara
//
//  Created by Kilo Code on 13/12/2024.
//

import SwiftUI

struct FloatingPKButton: View {
    @State private var position = CGPoint(x: ScreenUtils.width - 80.w, y: ScreenUtils.height - 300.h)
    @State private var isDragging = false
    @State private var isPulsing = false
    @State private var starRotation: Double = 0
    @State private var scale: CGFloat = 1.0
    @State private var glowIntensity: CGFloat = 0.3
    @Binding var showPKBattle: Bool
    @EnvironmentObject var homeViewModel: HomeViewModel
    
    var body: some View {
        ZStack {
            // Outer glow rings
            glowRings
            
            mainGlowEffect
            
            buttonBackground
            
            if homeViewModel.useModernUI {
                rotatingStars
            }
            
            buttonContent
        }
        .scaleEffect(isDragging ? 1.15 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isDragging)
        .position(position)
        .gesture(
            DragGesture()
                .onChanged { value in
                    isDragging = true
                    position = value.location
                }
                .onEnded { value in
                    isDragging = false
                    snapToEdge()
                }
        )
        .onTapGesture {
            if !isDragging {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    scale = 1.3
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                        scale = 1.0
                    }
                }
                showPKBattle = true
            }
        }
        .onAppear {
            startAnimations()
        }
    }
    
    private func startAnimations() {
        // Pulse animation
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            isPulsing = true
        }
        
        // Star rotation animation
        withAnimation(.linear(duration: 6.0).repeatForever(autoreverses: false)) {
            starRotation = 360
        }
        
        // Scale breathing animation
        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            scale = 1.1
        }
        
        // Glow intensity animation
        withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
            glowIntensity = 0.6
        }
    }
    
    private var glowRings: some View {
        ForEach(0..<3) { index in
            let ringOpacity = 0.3 - Double(index) * 0.1
            let fallbackOpacity = 0.2 - Double(index) * 0.05
            
            Circle()
                .stroke(
                    homeViewModel.useModernUI
                    ? ModernColors.hotPink.opacity(ringOpacity)
                    : ColorDefine.blue19A4FA.color.opacity(fallbackOpacity),
                    lineWidth: 2
                )
                .frame(width: 80.w + CGFloat(index) * 20, height: 80.w + CGFloat(index) * 20)
                .scaleEffect(isPulsing ? 1.3 : 1.0)
                .opacity(isPulsing ? 0 : 0.8)
        }
    }
    
    private var mainGlowEffect: some View {
        let glowColor = homeViewModel.useModernUI
            ? ModernColors.hotPink.opacity(glowIntensity)
            : ColorDefine.blue19A4FA.color.opacity(0.3)
        
        return Circle()
            .fill(
                RadialGradient(
                    gradient: Gradient(colors: [glowColor, Color.clear]),
                    center: .center,
                    startRadius: 5,
                    endRadius: 50
                )
            )
            .frame(width: 90.w, height: 90.w)
            .blur(radius: 15)
            .scaleEffect(scale)
    }
    
    private var buttonBackground: some View {
        let gradientColors = homeViewModel.useModernUI
            ? [ModernColors.hotPink, ModernColors.sunsetOrange]
            : [ColorDefine.blue19A4FA.color, ColorDefine.blue19A4FA.color.opacity(0.8)]
        
        let shadowColor = homeViewModel.useModernUI
            ? ModernColors.hotPink.opacity(0.6)
            : Color.black.opacity(0.3)
        
        let shadowRadius: CGFloat = homeViewModel.useModernUI ? 20 : 10.w
        let shadowY: CGFloat = homeViewModel.useModernUI ? 10 : 5.h
        
        return Circle()
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: gradientColors),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 64.w, height: 64.w)
            .shadow(color: shadowColor, radius: shadowRadius, x: 0, y: shadowY)
    }
    
    private var buttonContent: some View {
        VStack(spacing: 2.h) {
            Image(systemName: "person.2.fill")
                .font(.system(size: 22.w, weight: .bold))
                .foregroundColor(.white)
            
            Text("PK")
                .font(.system(size: 13.w, weight: .black))
                .foregroundColor(.white)
        }
    }
    
    private var rotatingStars: some View {
        ForEach(0..<8) { index in
            let angle = Double(index) * 45 + starRotation
            let xOffset = cos(angle * .pi / 180) * 45.w
            let yOffset = sin(angle * .pi / 180) * 45.w
            
            StarShape()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [ModernColors.hotPink, ModernColors.sunsetOrange]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 8.w, height: 8.w)
                .offset(x: xOffset, y: yOffset)
        }
    }
    
    private func snapToEdge() {
        let screenWidth = ScreenUtils.width
        let screenHeight = ScreenUtils.height
        let padding: CGFloat = 40.w
        
        var newX = position.x
        var newY = position.y
        
        if position.x < screenWidth / 2 {
            newX = padding
        } else {
            newX = screenWidth - padding
        }
        
        newY = max(padding + 50.h, min(screenHeight - padding - 90.h, newY))
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            position = CGPoint(x: newX, y: newY)
        }
    }
}

// MARK: - Star Shape
struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let innerRadius = outerRadius * 0.4
        let angleIncrement = Double.pi * 2 / 10
        
        for i in 0..<10 {
            let angle = angleIncrement * Double(i) - Double.pi / 2
            let radius = i.isMultiple(of: 2) ? outerRadius : innerRadius
            let x = center.x + cos(angle) * radius
            let y = center.y + sin(angle) * radius
            
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        
        path.closeSubpath()
        return path
    }
}