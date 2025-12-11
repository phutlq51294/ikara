//
//  StarRatingView.swift
//  IKara
//
//  Created by Admin on 18/11/25.
//

import SwiftUI

struct StarRatingView: View {
    let score: Int

    var body: some View {
        if score > 0 {
            HStack(spacing: 2.h) {
                if score >= 25 {
                    Img.icStarActive.image
                        .resizable()
                        .frame(width: 24.h, height: 24.h)
                } else {
                    ZStack {
                        Color.clear.frame(width: 24.h, height: 24.h)
                        Img.icStarInactive.image
                            .resizable()
                            .frame(width: 16.h, height: 16.h)
                    }
                }
                if score >= 50 {
                    Img.icStarActive.image
                        .resizable()
                        .frame(width: 24.h, height: 24.h)
                } else {
                    ZStack {
                        Color.clear.frame(width: 24.h, height: 24.h)
                        Img.icStarInactive.image
                            .resizable()
                            .frame(width: 16.h, height: 16.h)
                    }
                }
                if score >= 75 {
                    Img.icStarActive.image
                        .resizable()
                        .frame(width: 24.h, height: 24.h)
                } else {
                    ZStack {
                        Color.clear.frame(width: 24.h, height: 24.h)
                        Img.icStarInactive.image
                            .resizable()
                            .frame(width: 16.h, height: 16.h)
                    }
                }
            }
			.frame(width: 86.h, height: 26.h)
            .background(ColorDefine.blue180E44.color)
            .cornerRadius(20.h)
        }
    }
}
