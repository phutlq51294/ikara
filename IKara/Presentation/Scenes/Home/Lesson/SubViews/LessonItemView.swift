//
//  LessonItemView.swift
//  IKara
//
//  Created by MTDU on 20/5/25.
//

import SwiftUI

struct LessonItemView: View {
    let image: String
    let title: String
    let progress: Double
    let useModernUI: Bool

    private var normalizedProgress: CGFloat {
        CGFloat(min(max(progress, 0), 100) / 100)
    }

    private var formattedTitle: String {
        var result = title
        if let range = result.range(of: " - ") {
            result.replaceSubrange(range, with: "\n")
        } else if let range = result.range(of: "- ") {
            result.replaceSubrange(range, with: "\n")
        } else if let range = result.range(of: " -") {
            result.replaceSubrange(range, with: "\n")
        }
        return result
    }

    var body: some View {
        VStack {
            ZStack {
                // Glow effect cho modern UI
                if useModernUI {
                    RoundedRectangle(cornerRadius: 26)
                        .fill(
                            LinearGradient(
                                colors: [ModernColors.electricPurple.opacity(0.3), ModernColors.neonBlue.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 165.h, height: 165.h)
                        .blur(radius: 20)
                }
                
                RoundedRectangle(cornerRadius: 26)
                    .stroke(
                        useModernUI ?
                            LinearGradient(
                                colors: [ModernColors.cosmicPurple, ModernColors.deepPurple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ) :
                            LinearGradient(
                                colors: [ColorDefine.purple672FE4.color],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                        style: StrokeStyle(lineWidth: 7.h, lineCap: .round)
                    )
                    .frame(width: 165.h, height: 165.h)
                
                RoundedRectangle(cornerRadius: 26)
                    .trim(from: 0, to: normalizedProgress)
                    .stroke(
                        useModernUI ?
                            LinearGradient(
                                colors: [ModernColors.neonBlue, ModernColors.electricCyan, ModernColors.neonPink],
                                startPoint: .leading,
                                endPoint: .trailing
                            ) :
                            LinearGradient(
                                colors: [ColorDefine.blue26FFFF.color],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                        style: StrokeStyle(lineWidth: 7.h, lineCap: .round)
                    )
                    .frame(width: 165.h, height: 165.h)
                    .rotationEffect(.degrees(-90))
                    .shadow(
                        color: useModernUI ? ModernColors.neonBlue.opacity(0.6) : .clear,
                        radius: useModernUI ? 8 : 0
                    )
                    .animation(.easeInOut(duration: 0.5), value: normalizedProgress)
                
                // Ảnh bài học
                Image(image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 140.h, height: 140.h)
                    .background(Color.black)
                    .cornerRadius(16)
                    .overlay(
                        useModernUI ?
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                LinearGradient(
                                    colors: [ModernColors.electricPurple.opacity(0.3), .clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                        : nil
                    )
            }
            Text(formattedTitle)
                .font(.roboto(size: 18.h))
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.center)
                .foregroundColor(.white)
                .padding(.top, 12.h)
        }
        .frame(width: 414.w)
        .padding(.top, 1.5.h)
    }
}

struct LessonItemViewInActive: View {
    let image: String
    let title: String
    let progress: Double
    let useModernUI: Bool

    private var normalizedProgress: CGFloat {
        CGFloat(min(max(progress, 0), 100) / 100)
    }

    private var formattedTitle: String {
        var result = title
        if let range = result.range(of: " - ") {
            result.replaceSubrange(range, with: "\n")
        } else if let range = result.range(of: "- ") {
            result.replaceSubrange(range, with: "\n")
        } else if let range = result.range(of: " -") {
            result.replaceSubrange(range, with: "\n")
        }
        return result
    }

    var body: some View {
        VStack {
            ZStack {
                // Glow effect lớn hơn cho item active
                if useModernUI {
                    RoundedRectangle(cornerRadius: 33)
                        .fill(
                            LinearGradient(
                                colors: [ModernColors.electricPurple.opacity(0.4), ModernColors.neonBlue.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 216.5.h, height: 216.5.h)
                        .blur(radius: 30)
                }
                
                RoundedRectangle(cornerRadius: 33)
                    .stroke(
                        useModernUI ?
                            LinearGradient(
                                colors: [ModernColors.cosmicPurple, ModernColors.deepPurple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ) :
                            LinearGradient(
                                colors: [ColorDefine.purple672FE4.color],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                        style: StrokeStyle(lineWidth: 9.5.h, lineCap: .round)
                    )
                    .frame(width: 216.5.h, height: 216.5.h)
                
                RoundedRectangle(cornerRadius: 33)
                    .trim(from: 0, to: normalizedProgress)
                    .stroke(
                        useModernUI ?
                            LinearGradient(
                                colors: [ModernColors.neonBlue, ModernColors.electricCyan, ModernColors.neonPink],
                                startPoint: .leading,
                                endPoint: .trailing
                            ) :
                            LinearGradient(
                                colors: [ColorDefine.blue26FFFF.color],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                        style: StrokeStyle(lineWidth: 9.5.h, lineCap: .round)
                    )
                    .frame(width: 216.5.h, height: 216.5.h)
                    .rotationEffect(.degrees(-90))
                    .shadow(
                        color: useModernUI ? ModernColors.neonBlue.opacity(0.8) : .clear,
                        radius: useModernUI ? 12 : 0
                    )
                    .animation(.easeInOut(duration: 0.5), value: normalizedProgress)
                
                // Ảnh bài học
                Image(image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 183.71.h, height: 183.71.h)
                    .background(Color.black)
                    .cornerRadius(16)
                    .overlay(
                        useModernUI ?
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                LinearGradient(
                                    colors: [ModernColors.electricPurple.opacity(0.4), .clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                        : nil
                    )
            }
            Text(formattedTitle)
                .font(.roboto(size: 18.h))
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundColor(.white)
                .padding(.top, 13.h)
        }
        .frame(width: 414.w)
        .padding(.top, 3.h)
    }
}

struct LessonItemViewLocked: View {
    let image: String
    let title: String
    let progress: Double
    let useModernUI: Bool

    private var normalizedProgress: CGFloat {
        CGFloat(min(max(progress, 0), 100) / 100)
    }

    private var formattedTitle: String {
        var result = title
        if let range = result.range(of: " - ") {
            result.replaceSubrange(range, with: "\n")
        } else if let range = result.range(of: "- ") {
            result.replaceSubrange(range, with: "\n")
        } else if let range = result.range(of: " -") {
            result.replaceSubrange(range, with: "\n")
        }
        return result
    }

    var body: some View {
        VStack {
            ZStack {
                // Viền nền (màu tím đậm)
                RoundedRectangle(cornerRadius: 26)
                    .stroke(
                        ColorDefine.gray8D8D8D.color,
                        style: StrokeStyle(lineWidth: 7.h, lineCap: .round)
                    )
                    .frame(width: 165.h, height: 165.h)
                // Ảnh bài học
                ZStack {
                    Image(image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 140.h, height: 140.h)
                        .background(Color.black)
                        .cornerRadius(16)
                    // Overlay với nền opacity 0.4 và icon khóa
                    Color.black.opacity(0.4)
                        .frame(width: 140.h, height: 140.h)
                        .cornerRadius(16)
                    Img.icLockWhite.image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 30.h, height: 30.h)
                }
            }
            Text(formattedTitle)
                .font(.roboto(size: 18.h))
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundColor(ColorDefine.gray8D8D8D.color)
                .padding(.top, 13.h)
        }
        .frame(width: 414.w)
        .padding(.top, 3.h)
    }
}

#Preview {
    LessonItemViewInActive(image: "lesson2", title: "Lấy hơi nhanh và nhiều - Lấy hơi nhanh và nhiều ", progress: 50, useModernUI: true)
        .background(Color.black)
}
