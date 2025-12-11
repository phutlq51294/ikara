//
//  CustomCornerRadius.swift
//  IKara
//
//  Created by admin on 17/11/25.
//

import SwiftUI

struct CustomCornerRadius: InsettableShape {
    var topLeft: CGFloat = 0
    var topRight: CGFloat = 0
    var bottomLeft: CGFloat = 0
    var bottomRight: CGFloat = 0
    var insetAmount: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let insetRect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        var path = Path()

        let width = insetRect.size.width
        let height = insetRect.size.height

        let tr = min(min(self.topRight, height / 2), width / 2)
        let tl = min(min(self.topLeft, height / 2), width / 2)
        let bl = min(min(self.bottomLeft, height / 2), width / 2)
        let br = min(min(self.bottomRight, height / 2), width / 2)

        path.move(to: CGPoint(x: width / 2.0 + insetRect.origin.x, y: insetRect.origin.y))
        path.addLine(to: CGPoint(x: width - tr + insetRect.origin.x, y: insetRect.origin.y))
        path.addArc(
            center: CGPoint(x: width - tr + insetRect.origin.x, y: tr + insetRect.origin.y),
            radius: tr,
            startAngle: Angle(degrees: -90),
            endAngle: Angle(degrees: 0),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: width + insetRect.origin.x, y: height - br + insetRect.origin.y))
        path.addArc(
            center: CGPoint(x: width - br + insetRect.origin.x, y: height - br + insetRect.origin.y),
            radius: br,
            startAngle: Angle(degrees: 0),
            endAngle: Angle(degrees: 90),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: bl + insetRect.origin.x, y: height + insetRect.origin.y))
        path.addArc(
            center: CGPoint(x: bl + insetRect.origin.x, y: height - bl + insetRect.origin.y),
            radius: bl,
            startAngle: Angle(degrees: 90),
            endAngle: Angle(degrees: 180),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: insetRect.origin.x, y: tl + insetRect.origin.y))
        path.addArc(
            center: CGPoint(x: tl + insetRect.origin.x, y: tl + insetRect.origin.y),
            radius: tl,
            startAngle: Angle(degrees: 180),
            endAngle: Angle(degrees: 270),
            clockwise: false
        )
        path.closeSubpath()

        return path
    }

    func inset(by amount: CGFloat) -> some InsettableShape {
        var shape = self
        shape.insetAmount += amount
        return shape
    }
}
