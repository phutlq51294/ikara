//
//  HomeViewModel.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import Foundation
import Combine

class HomeViewModel: ObservableObject {
    private var cancellables = Set<AnyCancellable>()
    @Published var showDialog = true
    @Published var selectedTab: TabItem = .lesson
    @Published var hideTabbar: Bool = false
    @Injected var homeUsecase: HomeUsecase
    @Published var shouldShowDialogWaitingReview = false
    @Published var shouldShowDialogVersion = false
    @Published var storeUrl : String?
    @Published var publishDate : String?
    @Published var showNewFeatures: Bool = false
    @Published var useModernUI: Bool = true
    
    deinit {
        cancellables.removeAll()
        Logger.debug(message: "\(String(describing: type(of: self))) deinit")
    }
    
    init() {
        homeUsecase.getSetting()
            .receive(on: DispatchQueue.main)
            .sink { completion in
                switch completion {
                case .finished:
                    print("✅ getSetting finished")
                case .failure(let error):
                    print("❌ getSetting error:", error)
                }
            } receiveValue: { setting in
                print("📌 Setting nhận được:", setting)
                // 👉 Logic show dialog chờ bản mới
                // Nếu publish = false → bật popup
                let isPublished = setting.publishInfo?.isV1Published ?? false
                self.shouldShowDialogWaitingReview = isPublished
                print("🎯 shouldShowDialog =", self.shouldShowDialogWaitingReview)
                self.publishDate = setting.publishInfo?.date
                
                // 👉 Logic 2: Check version
                let serverVersion = setting.version?.currentVersion ?? ""
                let localVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0"
                
                print("📌 Server version =", serverVersion)
                print("📌 App version    =", localVersion)
                
                if serverVersion.isVersionGreater(than: localVersion) {
                    self.shouldShowDialogVersion = true
                    print("🚨 Có bản cập nhật mới → show dialog")
                } else {
                    self.shouldShowDialogVersion = false
                    print("✅ App đang ở phiên bản mới nhất")
                }
                
                self.storeUrl = setting.version?.storeUrl ?? ""
                
                self.showNewFeatures = setting.status
                print("🎯 showNewFeatures =", self.showNewFeatures)
                
                self.useModernUI = setting.status
                print("🎨 useModernUI =", self.useModernUI)
            }
            .store(in: &cancellables)
    }
}


extension String {
    /// So sánh version dạng "1.2.3" — trả về true nếu self > other
    func isVersionGreater(than other: String) -> Bool {
        let v1 = self.split(separator: ".").compactMap { Int($0) }
        let v2 = other.split(separator: ".").compactMap { Int($0) }
        
        for i in 0..<max(v1.count, v2.count) {
            let a = i < v1.count ? v1[i] : 0
            let b = i < v2.count ? v2[i] : 0
            if a != b { return a > b }
        }
        return false
    }
}


// MARK: - Modern Design System
import SwiftUI

struct ModernColors {
    // Vibrant Primary Colors - Màu chính sống động
    static let neonBlue = Color(hex: "00E5FF")        // Xanh neon sáng hơn
    static let electricPurple = Color(hex: "B24BF3")  // Tím điện sáng hơn
    static let electricCyan = Color(hex: "00FFF0")    // Cyan điện
    static let hotPink = Color(hex: "FF2E97")         // Hồng nóng
    static let cosmicPurple = Color(hex: "8B5CF6")    // Tím vũ trụ
    static let neonPink = Color(hex: "FF10F0")        // Hồng neon
    
    // Accent Colors - Màu nhấn
    static let limeGreen = Color(hex: "84CC16")
    static let sunsetOrange = Color(hex: "FF6B35")    // Cam hoàng hôn sáng hơn
    static let goldenYellow = Color(hex: "FFD700")    // Vàng kim
    
    // Deep Colors - Màu đậm cho background
    static let deepPurple = Color(hex: "6B21A8")      // Tím đậm hơn
    static let darkPurple = Color(hex: "1E0A3C")      // Tím tối hơn
    static let midnightBlue = Color(hex: "0F172A")    // Xanh đêm
    
    // Glass Effect Colors
    static let glassWhite = Color.white.opacity(0.12)
    static let glassBorder = Color.white.opacity(0.2)
    static let glassHighlight = Color.white.opacity(0.3)
    
    // Status Colors
    static let success = Color(hex: "10B981")
    static let warning = Color(hex: "F59E0B")
    static let error = Color(hex: "EF4444")
    static let info = Color(hex: "3B82F6")
    
    // Gradient Functions - Các gradient đẹp
    static func bgGradient1() -> LinearGradient {
        LinearGradient(
            colors: [
                Color(hex: "0F0C29"),  // Tím đen
                Color(hex: "302B63"),  // Tím đậm
                Color(hex: "24243E")   // Xanh tím
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static func cardGradient() -> LinearGradient {
        LinearGradient(
            colors: [
                electricPurple.opacity(0.25),
                neonBlue.opacity(0.15),
                hotPink.opacity(0.1)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static func progressGradient() -> LinearGradient {
        LinearGradient(
            colors: [neonBlue, electricCyan, neonPink],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
    
    static func buttonGradient() -> LinearGradient {
        LinearGradient(
            colors: [electricPurple, hotPink],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct ModernButton: View {
    let title: String
    let icon: String?
    let gradient: [Color]
    let action: () -> Void
    
    @State private var isPressed = false
    
    init(title: String, icon: String? = nil, gradient: [Color], action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.gradient = gradient
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .bold))
                }
                
                Text(title)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 32)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: gradient,
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(Capsule())
            .shadow(
                color: gradient.first?.opacity(0.5) ?? .clear,
                radius: isPressed ? 10 : 20,
                y: isPressed ? 5 : 10
            )
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

struct ModernCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.1))
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.black.opacity(0.3))
                        .blur(radius: 10)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(ModernColors.glassBorder, lineWidth: 1.5)
                )
            
            content
        }
    }
}

struct ModernStarRating: View {
    let score: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<3) { index in
                ZStack {
                    if index < stars {
                        Circle()
                            .fill(ModernColors.sunsetOrange.opacity(0.3))
                            .frame(width: 40, height: 40)
                            .blur(radius: 8)
                    }
                    
                    Image(systemName: index < stars ? "star.fill" : "star")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(
                            index < stars ? ModernColors.sunsetOrange : Color.white.opacity(0.3)
                        )
                }
                .scaleEffect(index < stars ? 1.2 : 1.0)
                .animation(.spring(response: 0.4, dampingFraction: 0.6).delay(Double(index) * 0.1), value: stars)
            }
        }
    }
    
    private var stars: Int {
        switch score {
        case ..<25: return 0
        case 25..<50: return 1
        case 50..<75: return 2
        default: return 3
        }
    }
}

struct AnimatedGradientBackground: View {
    @State private var animateGradient = false
    
    var body: some View {
        LinearGradient(
            colors: [
                ModernColors.electricPurple.opacity(0.3),
                ModernColors.neonBlue.opacity(0.2),
                ModernColors.hotPink.opacity(0.3)
            ],
            startPoint: animateGradient ? .topLeading : .bottomLeading,
            endPoint: animateGradient ? .bottomTrailing : .topTrailing
        )
        .blur(radius: 30)
        .onAppear {
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                animateGradient.toggle()
            }
        }
    }
}

struct ShimmerView: View {
    @State private var phase: CGFloat = 0
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        .white.opacity(0.05),
                        .white.opacity(0.15),
                        .white.opacity(0.05)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .mask(
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.clear, .white, .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .offset(x: phase)
            )
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    phase = 400
                }
            }
    }
}

// MARK: - Modern Action Button Component
struct ModernActionButton: View {
    let title: String
    let useModernUI: Bool
    let isPrimary: Bool
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .foregroundColor(.white)
                .font(.roboto(.bold, size: 18))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
        }
        .background(
            Group {
                if useModernUI {
                    if isPrimary {
                        LinearGradient(
                            colors: [ModernColors.electricCyan, ModernColors.neonBlue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    } else {
                        ModernColors.darkPurple.opacity(0.6)
                    }
                } else {
                    if isPrimary {
                        ColorDefine.blue19A4FA.color
                    } else {
                        ColorDefine.A4A4A4.color.opacity(0.4)
                    }
                }
            }
        )
        .cornerRadius(useModernUI ? 25 : 5)
        .shadow(
            color: (isPrimary && useModernUI) ? ModernColors.electricCyan.opacity(0.5) : .clear,
            radius: (isPrimary && useModernUI) ? (isPressed ? 8 : 15) : 0,
            y: (isPrimary && useModernUI) ? (isPressed ? 3 : 8) : 0
        )
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}
