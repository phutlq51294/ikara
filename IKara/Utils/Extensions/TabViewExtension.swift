//
//  TabViewExtension.swift
//  IKara
//
//  Created by MTDU on 27/5/25.
//
import SwiftUI

extension TabView {
    @ViewBuilder
    func applyPageStyleIfAvailable() -> some View {
        if #available(iOS 14.0, *) {
            self.tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .highPriorityGesture(DragGesture().onChanged { _ in })
        } else {
            self
                .highPriorityGesture(DragGesture().onChanged { _ in })
        }
    }
}
