//
//  InwardLeftCutShape.swift
//  IKara
//
//  Created by admin on 18/11/25.
//

import SwiftUI

struct InwardLeftCutShape: Shape {
    var radius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()

        let center = CGPoint(x: 0, y: rect.midY) // Tâm cung nằm bên trái
        let startPoint = CGPoint(x: radius, y: 0)

        // Bắt đầu từ điểm sau phần cung tròn
        path.move(to: startPoint)
        path.addLine(to: CGPoint(x: rect.width, y: 0))          // Top right
        path.addLine(to: CGPoint(x: rect.width, y: rect.height)) // Bottom right
        path.addLine(to: CGPoint(x: radius, y: rect.height))    // Bottom left before arc

        // Vẽ cung tròn lõm vào bên trái
        path.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(90),
            endAngle: .degrees(-90),
            clockwise: true
        )

        path.closeSubpath()
        return path
    }
}
