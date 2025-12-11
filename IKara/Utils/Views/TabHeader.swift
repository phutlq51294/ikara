//
//  TabHeader.swift
//  IKara
//
//  Created by MTDU on 28/11/25.
//

import SwiftUI

struct TabHeader: View {
    let title: String
    var topPadding: CGFloat = TabHeaderDefaults.topPadding
    var leadingPadding: CGFloat = TabHeaderDefaults.leadingPadding
    var bottomPadding: CGFloat = TabHeaderDefaults.bottomPadding
    var titleHeight: CGFloat = TabHeaderDefaults.titleHeight
    
    init(
        title: String,
        topPadding: CGFloat = TabHeaderDefaults.topPadding,
        leadingPadding: CGFloat = TabHeaderDefaults.leadingPadding,
        bottomPadding: CGFloat = TabHeaderDefaults.bottomPadding,
        titleHeight: CGFloat = TabHeaderDefaults.titleHeight
    ) {
        self.title = title
        self.topPadding = topPadding
        self.leadingPadding = leadingPadding
        self.bottomPadding = bottomPadding
        self.titleHeight = titleHeight
    }
    
    var body: some View {
        Text(title)
            .font(.roboto(.bold, size: 20.h))
            .foregroundColor(.white)
            .kerning(-0.24)
            .frame(height: titleHeight)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, topPadding)
            .padding(.leading, leadingPadding)
            .padding(.bottom, bottomPadding)
            .padding(.trailing, leadingPadding)
    }
}

enum TabHeaderDefaults {
    static var topPadding: CGFloat { 62.h }
    static var leadingPadding: CGFloat { 16.5.w }
    static var bottomPadding: CGFloat { 37.h }
    static var titleHeight: CGFloat { 20.h }
    static var contentTopPadding: CGFloat {
        topPadding + bottomPadding + titleHeight
    }
}
