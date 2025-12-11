//
//  TabItemView.swift
//  IKara
//
//  Created by Hoang Minh Tien on 11/1/25.
//

import SwiftUI

struct TabItemView: View {
    @ObservedObject var homeViewModel: HomeViewModel
    let tabItem: TabItem

    var body: some View {
        VStack(spacing: 2.w) {
            tabItem.image(isSelected: homeViewModel.selectedTab == tabItem)
                .resizable()
                .scaledToFit()
                .frame(width: 26.w, height: 26.w)
                .frame(alignment: .center)
            Text(tabItem.title)
                .font(.roboto(homeViewModel.selectedTab == tabItem ? .bold : .regular, size: 14.w))
                .kerning(-0.24)
                .foregroundColor(homeViewModel.selectedTab == tabItem ? Color.blue19A4FA : Color.gray9D9D9D)
                .frame(height: 20.w, alignment: .center)
                .lineLimit(1)
                .truncationMode(.tail)
                .multilineTextAlignment(.center)
        }
        .frame(width: ScreenUtils.width / 5, height: 48.w, alignment: .center)
        .onTapGesture {
                homeViewModel.selectedTab = tabItem
        }
    }
}

#Preview {
    TabItemView(homeViewModel: HomeViewModel(), tabItem: TabItem.lesson)
}
