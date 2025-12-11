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
    let progress: Double // phần trăm từ 0 đến 100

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
                        ColorDefine.purple672FE4.color,
                        style: StrokeStyle(lineWidth: 7.h, lineCap: .round)
                    )
                    .frame(width: 165.h, height: 165.h)
                // Viền sáng (màu xanh) chạy theo % hoàn thành
                RoundedRectangle(cornerRadius: 26)
                    .trim(from: 0, to: normalizedProgress)
                    .stroke(
                        ColorDefine.blue26FFFF.color,
                        style: StrokeStyle(lineWidth: 7.h, lineCap: .round)
                    )
                    .frame(width: 165.h, height: 165.h)
                    .rotationEffect(.degrees(-90))
                // Ảnh bài học
                Image(image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 140.h, height: 140.h)
                    .background(Color.black)
                    .cornerRadius(16)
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
    let progress: Double // phần trăm từ 0 đến 100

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
                RoundedRectangle(cornerRadius: 33)
                    .stroke(
                        ColorDefine.purple672FE4.color,
                        style: StrokeStyle(lineWidth: 9.5.h, lineCap: .round)
                    )
                    .frame(width: 216.5.h, height: 216.5.h)
                // Viền sáng (màu xanh) chạy theo % hoàn thành
                RoundedRectangle(cornerRadius: 33)
                    .trim(from: 0, to: normalizedProgress)
                    .stroke(
                        ColorDefine.blue26FFFF.color,
                        style: StrokeStyle(lineWidth: 9.5.h, lineCap: .round)
                    )
                    .frame(width: 216.5.h, height: 216.5.h)
                    .rotationEffect(.degrees(-90))
                // Ảnh bài học
                Image(image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 183.71.h, height: 183.71.h)
                    .background(Color.black)
                    .cornerRadius(16)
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
    let progress: Double // phần trăm từ 0 đến 100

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
    LessonItemViewInActive(image: "lesson2", title: "Lấy hơi nhanh và nhiều - Lấy hơi nhanh và nhiều ", progress: 50)
        .background(Color.black)
}
