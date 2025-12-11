//
//  OverviewComponent.swift
//  IKara
//
//  Created by Hoang Minh Tien on 13/1/25.
//

import SwiftUI

struct OverviewComponent: View {
    let amountOfItem: Int
    let title: Localization
    let itemIcon: Image
    let iconWidth: CGFloat
    let iconHeight: CGFloat

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Background
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(lineWidth: 1)
                .frame(width: 184.w, height: 80.w)
                .foregroundColor(.gray9D9D9D)
            // Icon
                itemIcon.resizable()
                    .scaledToFit()
                    .frame(width: iconWidth.w, height: iconHeight.w)
                    .padding(.leading, 25.w)
                    .padding(.top, 18.w)
            // Amount
                Text("\(amountOfItem)")
                    .font(.roboto(.bold, size: 22.w))
                    .kerning(-0.24)
                    .frame(height: 26.w)
                    .foregroundColor(.black11111)
                    .padding(.leading, 52.w)
                    .padding(.top, 15.w)
            // Title
                Text(title.localizedString)
                    .font(.roboto(.regular, size: 16.w))
                    .kerning(-0.24)
                    .frame(height: 19.w)
                    .foregroundColor(.gray9D9D9D)
                    .padding(.leading, 25.w)
                    .padding(.top, 46.w)
        }
        .frame(width: 184.w, height: 80.w)
    }
}

#Preview {
    OverviewComponent(
        amountOfItem: 10,
        title: Localization.completedLessons,
        itemIcon: Img.icBlueMusic.image,
        iconWidth: 18.63,
        iconHeight: 20
    )
}
