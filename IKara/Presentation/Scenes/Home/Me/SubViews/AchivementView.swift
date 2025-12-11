//
//  AchivementView.swift
//  IKara
//
//  Created by Hoang Minh Tien on 6/1/25.
//

import SwiftUI

struct AchivementView: View {
    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 10.w)
                .strokeBorder(lineWidth: 1.w)
                .foregroundColor(.gray9D9D9D)
            HStack(spacing: 28.w) {
                Img.icGrayMedal.medalCollectionImage
                    .frame(width: 96.w, height: 96.w)
                    .scaledToFill()
                Img.icGrayMedal.medalCollectionImage
                    .frame(width: 96.w, height: 96.w)
                    .scaledToFit()
                Img.icGrayMedal.medalCollectionImage
                    .frame(width: 96.w, height: 96.w)
                    .scaledToFit()
            }
            .padding(.top, 22.w)
            .padding(.leading, 19.w)
            .padding(.trailing, 19.w)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .frame(width: 382.w, height: 140.w)
    }
}

#Preview {
    AchivementView()
}
