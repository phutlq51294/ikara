//
//  OverView.swift
//  IKara
//
//  Created by Hoang Minh Tien on 6/1/25.
//

import SwiftUI

struct OverView: View {
    let completedLesson: Int
    let range: Int
    var body: some View {
        HStack(spacing: 14.w) {
            OverviewComponent(
                amountOfItem: completedLesson,
                title: Localization.completedLessons,
                itemIcon: Img.icBlueMusic.image,
                iconWidth: 18.63,
                iconHeight: 20
            )
            OverviewComponent(
                amountOfItem: range,
                title: Localization.topOfTheCharts,
                itemIcon: Img.icYellowMedal.image,
                iconWidth: 20,
                iconHeight: 22
            )
        }
    }
}

#Preview {
    OverView(completedLesson: 10, range: 26)
}
