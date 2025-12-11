//
//  FileImageView.swift
//  IKara
//
//  Created by Phien on 23/11/25.
//

import SwiftUI

struct FileImageView: View {
    let filePath: String
    let width: CGFloat
    let height: CGFloat
    var placeHolderImage: Image?
    
    var body: some View {
        if let uiImage = UIImage(contentsOfFile: filePath) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: width, height: height)
        } else {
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
    }
}
