//
//  PKBattleStates.swift
//  IKara
//
//  Created by Kilo Code on 13/12/2024.
//

import SwiftUI

// MARK: - Lobby View
struct PKLobbyView: View {
    @ObservedObject var viewModel: PKBattleViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 30.h) {
                onlineStatusCard
                
                Text("Chọn bài tập để PK")
                    .font(.roboto(.bold, size: 22.h))
                    .foregroundColor(.white)
                    .padding(.top, 10.h)
                
                exercisesList
                
                findOpponentButton
            }
            .padding(.horizontal, 20.w)
            .padding(.bottom, 30.h)
        }
    }
    
    private var onlineStatusCard: some View {
        HStack(spacing: 15.w) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [ModernColors.electricCyan, ModernColors.neonBlue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60.w, height: 60.w)
                
                Image(systemName: "person.3.fill")
                    .font(.system(size: 28.w))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4.h) {
                Text("Người chơi đang online")
                    .font(.roboto(.regular, size: 14.h))
                    .foregroundColor(.white.opacity(0.7))
                
                HStack(spacing: 8.w) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8.w, height: 8.w)
                    
                    Text("\(viewModel.onlineUsers) người")
                        .font(.roboto(.bold, size: 24.h))
                        .foregroundColor(ModernColors.electricCyan)
                }
            }
            
            Spacer()
        }
        .padding(20.w)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(ModernColors.deepPurple.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [ModernColors.electricCyan.opacity(0.4), ModernColors.neonBlue.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: ModernColors.electricCyan.opacity(0.2), radius: 15, y: 8)
    }
    
    private var exercisesList: some View {
        VStack(spacing: 16.h) {
            ForEach(viewModel.exercises) { exercise in
                exerciseCard(exercise)
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            viewModel.selectExercise(exercise)
                        }
                    }
            }
        }
    }
    
    private func exerciseCard(_ exercise: PKBreathExercise) -> some View {
        HStack(spacing: 15.w) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: exercise.isSelected
                            ? [ModernColors.hotPink, ModernColors.sunsetOrange]
                            : [ModernColors.deepPurple, ModernColors.darkPurple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50.w, height: 50.w)
                
                Image(systemName: exercise.isSelected ? "checkmark.circle.fill" : "wind")
                    .font(.system(size: 24.w))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4.h) {
                Text(exercise.type)
                    .font(.roboto(.bold, size: 18.h))
                    .foregroundColor(.white)
                
                HStack(spacing: 12.w) {
                    HStack(spacing: 4.w) {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 12.w))
                        Text("\(exercise.duration)s")
                            .font(.roboto(.regular, size: 14.h))
                    }
                    
                    HStack(spacing: 4.w) {
                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 12.w))
                        Text(exercise.difficulty)
                            .font(.roboto(.regular, size: 14.h))
                    }
                }
                .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            if exercise.isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 28.w))
                    .foregroundColor(ModernColors.electricCyan)
            }
        }
        .padding(16.w)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    exercise.isSelected
                    ? ModernColors.deepPurple.opacity(0.8)
                    : ModernColors.deepPurple.opacity(0.4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            exercise.isSelected
                            ? LinearGradient(
                                colors: [ModernColors.electricCyan, ModernColors.hotPink],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            : LinearGradient(
                                colors: [Color.white.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: exercise.isSelected ? 2 : 1
                        )
                )
        )
        .shadow(
            color: exercise.isSelected ? ModernColors.electricCyan.opacity(0.3) : .clear,
            radius: exercise.isSelected ? 15 : 0,
            y: exercise.isSelected ? 8 : 0
        )
        .scaleEffect(exercise.isSelected ? 1.02 : 1.0)
    }
    
    private var findOpponentButton: some View {
        Button(action: {
            viewModel.startSearching()
        }) {
            HStack(spacing: 12.w) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 20.w, weight: .bold))
                
                Text("Tìm đối thủ")
                    .font(.roboto(.bold, size: 20.h))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56.h)
            .background(
                Group {
                    if viewModel.selectedExercise != nil {
                        LinearGradient(
                            colors: [ModernColors.hotPink, ModernColors.sunsetOrange],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    } else {
                        ModernColors.darkPurple.opacity(0.5)
                    }
                }
            )
            .cornerRadius(28)
            .shadow(
                color: viewModel.selectedExercise != nil ? ModernColors.hotPink.opacity(0.5) : .clear,
                radius: viewModel.selectedExercise != nil ? 20 : 0,
                y: viewModel.selectedExercise != nil ? 10 : 0
            )
        }
        .disabled(viewModel.selectedExercise == nil)
        .padding(.top, 20.h)
    }
}

// MARK: - Searching View
struct SearchingView: View {
    @State private var rotationAngle: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 40.h) {
            Spacer()
            
            ZStack {
                ForEach(0..<3) { index in
                    Circle()
                        .stroke(ModernColors.electricCyan.opacity(0.3), lineWidth: 2)
                        .frame(width: 200.w + CGFloat(index) * 40, height: 200.w + CGFloat(index) * 40)
                        .scaleEffect(pulseScale)
                        .opacity(2.0 - pulseScale)
                }
                
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [ModernColors.electricCyan, ModernColors.neonBlue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120.w, height: 120.w)
                        .shadow(color: ModernColors.electricCyan.opacity(0.6), radius: 20, y: 10)
                    
                    Image(systemName: "person.2.fill")
                        .font(.system(size: 50.w))
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(rotationAngle))
                }
            }
            
            VStack(spacing: 12.h) {
                Text("Đang tìm đối thủ...")
                    .font(.roboto(.bold, size: 24.h))
                    .foregroundColor(.white)
                
                Text("Hệ thống đang kết nối với người chơi khác")
                    .font(.roboto(.regular, size: 16.h))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
        }
        .padding(.horizontal, 30.w)
        .onAppear {
            withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                rotationAngle = 360
            }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                pulseScale = 1.5
            }
        }
    }
}

// MARK: - Match Found View
struct MatchFoundView: View {
    let opponent: PKPlayer
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        VStack(spacing: 40.h) {
            Spacer()
            
            VStack(spacing: 30.h) {
                Text("Đã tìm thấy đối thủ!")
                    .font(.roboto(.bold, size: 28.h))
                    .foregroundColor(ModernColors.electricCyan)
                
                VStack(spacing: 16.h) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [ModernColors.hotPink, ModernColors.sunsetOrange],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120.w, height: 120.w)
                        
                        Text(opponent.avatar)
                            .font(.system(size: 60.w))
                    }
                    .shadow(color: ModernColors.hotPink.opacity(0.6), radius: 20, y: 10)
                    
                    Text(opponent.name)
                        .font(.roboto(.bold, size: 24.h))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 20.w) {
                        VStack(spacing: 4.h) {
                            Text("Level")
                                .font(.roboto(.regular, size: 14.h))
                                .foregroundColor(.white.opacity(0.6))
                            Text("\(opponent.level)")
                                .font(.roboto(.bold, size: 20.h))
                                .foregroundColor(ModernColors.electricCyan)
                        }
                        
                        Rectangle()
                            .fill(Color.white.opacity(0.3))
                            .frame(width: 1, height: 40.h)
                        
                        VStack(spacing: 4.h) {
                            Text("Tỷ lệ thắng")
                                .font(.roboto(.regular, size: 14.h))
                                .foregroundColor(.white.opacity(0.6))
                            Text("\(opponent.winRate)%")
                                .font(.roboto(.bold, size: 20.h))
                                .foregroundColor(ModernColors.electricCyan)
                        }
                    }
                }
                .padding(30.w)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(ModernColors.deepPurple.opacity(0.6))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(
                                    LinearGradient(
                                        colors: [ModernColors.electricCyan.opacity(0.6), ModernColors.hotPink.opacity(0.4)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 2
                                )
                        )
                )
                .shadow(color: ModernColors.electricCyan.opacity(0.3), radius: 20, y: 10)
            }
            
            Spacer()
        }
        .padding(.horizontal, 30.w)
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}

// MARK: - Preparing View
struct PreparingView: View {
    let player: PKPlayer
    let opponent: PKPlayer
    @State private var countdown = 3
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 40.h) {
            Spacer()
            
            HStack(spacing: 30.w) {
                playerCard(player: player, isLeft: true)
                
                VStack(spacing: 10.h) {
                    Text("VS")
                        .font(.roboto(.bold, size: 40.h))
                        .foregroundColor(ModernColors.electricCyan)
                        .shadow(color: ModernColors.electricCyan.opacity(0.6), radius: 10)
                    
                    Text("Chuẩn bị...")
                        .font(.roboto(.regular, size: 16.h))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                playerCard(player: opponent, isLeft: false)
            }
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [ModernColors.electricCyan, ModernColors.neonBlue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100.w, height: 100.w)
                    .shadow(color: ModernColors.electricCyan.opacity(0.6), radius: 20)
                
                Text("\(countdown)")
                    .font(.system(size: 50.w, weight: .bold))
                    .foregroundColor(.white)
            }
            .scaleEffect(scale)
            
            Spacer()
        }
        .padding(.horizontal, 20.w)
        .onAppear {
            startCountdown()
        }
    }
    
    private func playerCard(player: PKPlayer, isLeft: Bool) -> some View {
        VStack(spacing: 12.h) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: isLeft
                            ? [ModernColors.neonBlue, ModernColors.electricCyan]
                            : [ModernColors.hotPink, ModernColors.sunsetOrange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80.w, height: 80.w)
                
                Text(player.avatar)
                    .font(.system(size: 40.w))
            }
            
            Text(player.name)
                .font(.roboto(.bold, size: 16.h))
                .foregroundColor(.white)
                .lineLimit(1)
            
            Text("Lv.\(player.level)")
                .font(.roboto(.regular, size: 14.h))
                .foregroundColor(ModernColors.electricCyan)
        }
        .frame(width: 120.w)
    }
    
    private func startCountdown() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                scale = 1.3
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    scale = 1.0
                }
            }
            
            countdown -= 1
            if countdown == 0 {
                timer.invalidate()
            }
        }
    }
}

// MARK: - Singing View
struct SingingView: View {
    let player: PKPlayer
    let opponent: PKPlayer
    @State private var playerProgress: CGFloat = 0
    @State private var opponentProgress: CGFloat = 0
    @State private var waveOffset: CGFloat = 0
    @State private var timeRemaining: Int = 30
    @State private var playerCombo: Int = 0
    @State private var opponentCombo: Int = 0
    @State private var showPlayerBoost = false
    @State private var showOpponentBoost = false
    
    var body: some View {
        VStack(spacing: 20.h) {
            // Countdown timer
            countdownTimer
            
            // Score displays with combo
            HStack(spacing: 40.w) {
                scoreDisplay(
                    player: player,
                    score: Int(playerProgress * 100),
                    combo: playerCombo,
                    isLeft: true,
                    showBoost: showPlayerBoost
                )
                
                VStack(spacing: 8.h) {
                    Text("VS")
                        .font(.roboto(.bold, size: 28.h))
                        .foregroundColor(ModernColors.electricCyan)
                    
                    // Battle intensity indicator
                    HStack(spacing: 4.w) {
                        ForEach(0..<5) { index in
                            Rectangle()
                                .fill(
                                    index < Int(max(playerProgress, opponentProgress) * 5)
                                    ? ModernColors.hotPink
                                    : Color.white.opacity(0.3)
                                )
                                .frame(width: 6.w, height: 20.h)
                                .cornerRadius(3)
                        }
                    }
                }
                
                scoreDisplay(
                    player: opponent,
                    score: Int(opponentProgress * 100),
                    combo: opponentCombo,
                    isLeft: false,
                    showBoost: showOpponentBoost
                )
            }
            
            // Wave visualization
            WaveView(offset: waveOffset, color: ModernColors.electricCyan)
                .frame(height: 80.h)
                .padding(.horizontal, 30.w)
            
            // Performance indicators
            performanceIndicators
            
            Spacer()
        }
        .padding(.horizontal, 20.w)
        .padding(.top, 20.h)
        .onAppear {
            startSinging()
            startTimer()
            withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                waveOffset = 400
            }
        }
    }
    
    private var countdownTimer: some View {
        ZStack {
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [ModernColors.electricCyan, ModernColors.neonBlue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 4
                )
                .frame(width: 70.w, height: 70.w)
            
            Circle()
                .trim(from: 0, to: CGFloat(timeRemaining) / 30.0)
                .stroke(
                    LinearGradient(
                        colors: timeRemaining > 10
                        ? [ModernColors.electricCyan, ModernColors.neonBlue]
                        : [ModernColors.hotPink, ModernColors.sunsetOrange],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 4, lineCap: .round)
                )
                .frame(width: 70.w, height: 70.w)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1.0), value: timeRemaining)
            
            VStack(spacing: 2.h) {
                Text("\(timeRemaining)")
                    .font(.system(size: 24.w, weight: .bold))
                    .foregroundColor(.white)
                
                Text("giây")
                    .font(.system(size: 10.w, weight: .regular))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .scaleEffect(timeRemaining <= 5 ? 1.1 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: timeRemaining)
    }
    
    private var performanceIndicators: some View {
        HStack(spacing: 20.w) {
            indicatorCard(icon: "🎵", title: "Độ chính xác", value: "\(Int(playerProgress * 100))%")
            indicatorCard(icon: "🔥", title: "Combo", value: "x\(playerCombo)")
            indicatorCard(icon: "⚡", title: "Năng lượng", value: "\(Int(playerProgress * 100))%")
        }
    }
    
    private func indicatorCard(icon: String, title: String, value: String) -> some View {
        VStack(spacing: 4.h) {
            Text(icon)
                .font(.system(size: 20.w))
            
            Text(title)
                .font(.roboto(.regular, size: 11.h))
                .foregroundColor(.white.opacity(0.7))
            
            Text(value)
                .font(.roboto(.bold, size: 14.h))
                .foregroundColor(ModernColors.electricCyan)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12.h)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(ModernColors.deepPurple.opacity(0.4))
        )
    }
    
    private func scoreDisplay(player: PKPlayer, score: Int, combo: Int, isLeft: Bool, showBoost: Bool) -> some View {
        VStack(spacing: 8.h) {
            ZStack {
                // Boost effect
                if showBoost {
                    Circle()
                        .stroke(
                            isLeft ? ModernColors.electricCyan : ModernColors.hotPink,
                            lineWidth: 3
                        )
                        .frame(width: 85.w, height: 85.w)
                        .scaleEffect(showBoost ? 1.3 : 1.0)
                        .opacity(showBoost ? 0 : 1)
                }
                
                Circle()
                    .fill(
                        LinearGradient(
                            colors: isLeft
                            ? [ModernColors.neonBlue, ModernColors.electricCyan]
                            : [ModernColors.hotPink, ModernColors.sunsetOrange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70.w, height: 70.w)
                
                Text(player.avatar)
                    .font(.system(size: 35.w))
            }
            
            Text(player.name)
                .font(.roboto(.bold, size: 13.h))
                .foregroundColor(.white)
                .lineLimit(1)
            
            // Score with animation
            Text("\(score)")
                .font(.roboto(.bold, size: 28.h))
                .foregroundColor(isLeft ? ModernColors.electricCyan : ModernColors.hotPink)
            
            // Combo indicator
            if combo > 0 {
                HStack(spacing: 4.w) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 12.w))
                        .foregroundColor(.orange)
                    
                    Text("x\(combo)")
                        .font(.roboto(.bold, size: 14.h))
                        .foregroundColor(.orange)
                }
                .padding(.horizontal, 8.w)
                .padding(.vertical, 4.h)
                .background(
                    Capsule()
                        .fill(Color.orange.opacity(0.2))
                )
            }
        }
        .frame(width: 110.w)
    }
    
    private func startTimer() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                timer.invalidate()
            }
        }
    }
    
    private func startSinging() {
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            withAnimation(.linear(duration: 0.1)) {
                let playerIncrease = CGFloat.random(in: 0.01...0.03)
                let opponentIncrease = CGFloat.random(in: 0.01...0.03)
                
                playerProgress = min(playerProgress + playerIncrease, 1.0)
                opponentProgress = min(opponentProgress + opponentIncrease, 1.0)
                
                // Update combos
                if playerIncrease > 0.02 {
                    playerCombo = min(playerCombo + 1, 99)
                    triggerBoost(isPlayer: true)
                }
                
                if opponentIncrease > 0.02 {
                    opponentCombo = min(opponentCombo + 1, 99)
                    triggerBoost(isPlayer: false)
                }
            }
            
            if timeRemaining == 0 || (playerProgress >= 1.0 && opponentProgress >= 1.0) {
                timer.invalidate()
            }
        }
    }
    
    private func triggerBoost(isPlayer: Bool) {
        if isPlayer {
            withAnimation(.easeOut(duration: 0.5)) {
                showPlayerBoost = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showPlayerBoost = false
            }
        } else {
            withAnimation(.easeOut(duration: 0.5)) {
                showOpponentBoost = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showOpponentBoost = false
            }
        }
    }
}

// MARK: - Evaluating View
struct EvaluatingView: View {
    @State private var rotationAngle: Double = 0
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 40.h) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [ModernColors.electricPurple, ModernColors.neonBlue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120.w, height: 120.w)
                    .shadow(color: ModernColors.electricPurple.opacity(0.6), radius: 20)
                    .scaleEffect(scale)
                
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 50.w))
                    .foregroundColor(.white)
                    .rotationEffect(.degrees(rotationAngle))
            }
            
            VStack(spacing: 12.h) {
                Text("AI đang đánh giá...")
                    .font(.roboto(.bold, size: 24.h))
                    .foregroundColor(.white)
                
                Text("Phân tích kỹ thuật thanh nhạc và độ chính xác")
                    .font(.roboto(.regular, size: 16.h))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
        }
        .padding(.horizontal, 30.w)
        .onAppear {
            withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                rotationAngle = 360
            }
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                scale = 1.2
            }
        }
    }
}

// MARK: - Result View
struct ResultView: View {
    let player: PKPlayer
    let opponent: PKPlayer
    let winner: PKPlayer?
    @State private var showConfetti = false
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            VStack(spacing: 30.h) {
                Spacer()
                
                if let winner = winner {
                    VStack(spacing: 20.h) {
                        Text(winner.id == player.id ? "🎉 Chiến thắng! 🎉" : "😔 Thất bại")
                            .font(.roboto(.bold, size: 32.h))
                            .foregroundColor(winner.id == player.id ? ModernColors.electricCyan : ModernColors.hotPink)
                        
                        Text(winner.id == player.id ? "Bạn đã thắng!" : "\(winner.name) đã thắng!")
                            .font(.roboto(.regular, size: 18.h))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                HStack(spacing: 40.w) {
                    resultCard(player: player, isWinner: winner?.id == player.id)
                    
                    VStack(spacing: 8.h) {
                        Text("VS")
                            .font(.roboto(.bold, size: 24.h))
                            .foregroundColor(.white.opacity(0.5))
                        
                        Image(systemName: winner?.id == player.id ? "chevron.right" : "chevron.left")
                            .font(.system(size: 20.w, weight: .bold))
                            .foregroundColor(ModernColors.electricCyan)
                    }
                    
                    resultCard(player: opponent, isWinner: winner?.id == opponent.id)
                }
                
                aiFeedbackCard
                
                Spacer()
            }
            .padding(.horizontal, 20.w)
            .scaleEffect(scale)
            .opacity(opacity)
            
            if showConfetti && winner?.id == player.id {
                ConfettiView()
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1.0
            }
            if winner?.id == player.id {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showConfetti = true
                }
            }
        }
    }
    
    private func resultCard(player: PKPlayer, isWinner: Bool) -> some View {
        VStack(spacing: 16.h) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: isWinner
                            ? [ModernColors.electricCyan, ModernColors.neonBlue]
                            : [ModernColors.darkPurple, ModernColors.deepPurple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 90.w, height: 90.w)
                
                Text(player.avatar)
                    .font(.system(size: 45.w))
                
                if isWinner {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 24.w))
                        .foregroundColor(.yellow)
                        .offset(y: -50.h)
                }
            }
            
            Text(player.name)
                .font(.roboto(.bold, size: 16.h))
                .foregroundColor(.white)
                .lineLimit(1)
            
            VStack(spacing: 4.h) {
                Text("Điểm số")
                    .font(.roboto(.regular, size: 12.h))
                    .foregroundColor(.white.opacity(0.6))
                
                Text("\(player.score)")
                    .font(.roboto(.bold, size: 28.h))
                    .foregroundColor(isWinner ? ModernColors.electricCyan : .white)
            }
        }
        .frame(width: 130.w)
        .padding(.vertical, 20.h)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(ModernColors.deepPurple.opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            isWinner
                            ? LinearGradient(
                                colors: [ModernColors.electricCyan, ModernColors.neonBlue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            : LinearGradient(
                                colors: [Color.white.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: isWinner ? 3 : 1
                        )
                )
        )
        .shadow(
            color: isWinner ? ModernColors.electricCyan.opacity(0.4) : .clear,
            radius: isWinner ? 20 : 0,
            y: isWinner ? 10 : 0
        )
    }
    
    private var aiFeedbackCard: some View {
        VStack(alignment: .leading, spacing: 16.h) {
            HStack(spacing: 12.w) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 24.w))
                    .foregroundColor(ModernColors.electricCyan)
                
                Text("Nhận xét từ AI")
                    .font(.roboto(.bold, size: 18.h))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 12.h) {
                feedbackItem(icon: "🎵", title: "Độ chính xác cao", value: "\(player.score)%")
                feedbackItem(icon: "🎤", title: "Kỹ thuật thanh nhạc", value: "Tốt")
                feedbackItem(icon: "⏱️", title: "Nhịp điệu", value: "Ổn định")
                feedbackItem(icon: "💪", title: "Hơi thở", value: "Mạnh mẽ")
            }
        }
        .padding(20.w)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(ModernColors.deepPurple.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [ModernColors.electricCyan.opacity(0.4), ModernColors.electricPurple.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
    }
    
    private func feedbackItem(icon: String, title: String, value: String) -> some View {
        HStack {
            Text(icon)
                .font(.system(size: 20.w))
            
            Text(title)
                .font(.roboto(.regular, size: 14.h))
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.roboto(.bold, size: 14.h))
                .foregroundColor(ModernColors.electricCyan)
        }
    }
}