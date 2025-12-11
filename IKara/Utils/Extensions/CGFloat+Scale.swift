//
//  CGFloat+Scale.swift
//  IKara
//
//  Created by MTDU on 15/5/25.
//
import UIKit
// swiftlint:disable identifier_name
extension CGFloat {
    var w: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        return self * (screenWidth / 414)
    }

    var h: CGFloat {
        let screenHeight = UIScreen.main.bounds.height
        return self * (screenHeight / 896)
    }
}

extension Int {
    var w: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        return CGFloat(self) * (screenWidth / 414)
    }

    var h: CGFloat {
        let screenHeight = UIScreen.main.bounds.height
        return CGFloat(self) * (screenHeight / 896)
    }
}

extension Double {
    var w: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        return CGFloat(self) * (screenWidth / 414)
    }

    var h: CGFloat {
        let screenHeight = UIScreen.main.bounds.height
        return CGFloat(self) * (screenHeight / 896)
    }
}
// swiftlint:enable identifier_name
