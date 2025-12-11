//
//  AdaptiveTabView.swift
//  IKara
//
//  Created by admin on 13/11/25.
//

import SwiftUI

struct AdaptiveTabView<Content: View>: View {
    @Binding var selection: TabItem
    @ViewBuilder let content: () -> Content

    var body: some View {
        if #available(iOS 14.0, *) {
            TabView(selection: $selection) {
                content()
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        } else {
            TabView(selection: $selection) {
                content()
            }
        }
    }
}
