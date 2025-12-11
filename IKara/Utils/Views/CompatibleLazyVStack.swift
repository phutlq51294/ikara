//
//  CompatibleLazyVStack.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 8/12/25.
//

import SwiftUI

struct CompatibleLazyVStack<Content: View>: View {
    let alignment: HorizontalAlignment
    let spacing: CGFloat?
    @ViewBuilder let content: () -> Content

    init(
        alignment: HorizontalAlignment = .center,
        spacing: CGFloat? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.alignment = alignment
        self.spacing = spacing
        self.content = content
    }

    var body: some View {
        if #available(iOS 14.0, *), !UIDevice.isOlderIphone8 {
            LazyVStack(alignment: alignment, spacing: spacing, content: content)
        } else {
            VStack(alignment: alignment, spacing: spacing, content: content)
        }
    }
}
