//
//  LinearGradient.swift
//  IKara
//
//  Created by admin on 17/11/25.
//

import SwiftUI

extension LinearGradient {
    static var defaultBackground: Self {
        LinearGradient(
            stops: [
                .init(color: ColorDefine.purple201355.color, location: 0),
                .init(color: ColorDefine.purple100932.color, location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
