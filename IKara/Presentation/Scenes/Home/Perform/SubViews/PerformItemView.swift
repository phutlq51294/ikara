//
//  PerformItemView.swift
//  IKara
//
//  Created by MTDU on 28/5/25.
//
import SwiftUI

struct PerformItemView: View {
    let imageURL: String
    let title: String
    let subtitle: String
    let useModernUI: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8.w) {
            ZStack {
                // Glow effect background
                if useModernUI {
                    CustomCornerRadius(
                        topLeft: 20.w,
                        topRight: 40.w,
                        bottomLeft: 40.w,
                        bottomRight: 20.w
                    )
                    .fill(
                        LinearGradient(
                            colors: [ModernColors.electricPurple.opacity(0.3), ModernColors.neonBlue.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 184.w, height: 184.w)
                    .blur(radius: 20)
                }
                
                NetworkImageView(
                    url: imageURL,
                    width: 184.w,
                    height: 184.w
                )
                .clipShape(
                    CustomCornerRadius(
                        topLeft: 20.w,
                        topRight: 40.w,
                        bottomLeft: 40.w,
                        bottomRight: 20.w
                    )
                )
                .overlay(
                    useModernUI ?
                    CustomCornerRadius(
                        topLeft: 20.w,
                        topRight: 40.w,
                        bottomLeft: 40.w,
                        bottomRight: 20.w
                    )
                    .stroke(
                        LinearGradient(
                            colors: [ModernColors.cosmicPurple.opacity(0.6), ModernColors.neonBlue.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
                    : nil
                )
                .shadow(
                    color: useModernUI ? ModernColors.neonBlue.opacity(0.4) : .clear,
                    radius: useModernUI ? 15 : 0,
                    y: useModernUI ? 8 : 0
                )
            }
            .padding(.bottom, 8.h)
            
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
                .lineLimit(1)
                .frame(height: 12)
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(useModernUI ? ModernColors.electricCyan.opacity(0.7) : .gray)
                .lineLimit(1)
        }
        .frame(width: 184.w)
        .padding(.bottom, 5.h)
    }
}

#Preview {
    PerformItemView(
        imageURL: "imgIC",
        title: "Người Lạ Tháng Qua",
        subtitle: "1.2k Trình diễn",
        useModernUI: true
    )
    .background(Color.gray)
}
