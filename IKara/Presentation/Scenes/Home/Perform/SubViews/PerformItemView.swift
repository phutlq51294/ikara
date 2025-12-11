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

    var body: some View {
        VStack(alignment: .leading, spacing: 8.w) {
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
            ).padding(.bottom, 8.h)
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
                .lineLimit(1)
                .frame(height: 12)
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.gray)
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
        subtitle: "1.2k Trình diễn"
    )
    .background(Color.gray)
}
