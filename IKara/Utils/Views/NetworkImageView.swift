//
//  NetworkImageView.swift
//  IKara
//
//  Created by admin on 17/11/25.
//

import Kingfisher
import SwiftUI

struct NetworkImageView: View {
    let url: String
    let width: CGFloat
    let height: CGFloat
    var placeHolderImage: Image?
    var body: some View {
        KFImage(URL(string: url))
            .placeholder {
                if let placeHolderImage {
                    placeHolderImage
                        .resizable()
                        .frame(width: width, height: height)
                } else {
                    Img.imgPlaceHolder.image
                        .resizable()
                        .frame(width: width, height: height)
                }
            }
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: width, height: height)
    }
}
