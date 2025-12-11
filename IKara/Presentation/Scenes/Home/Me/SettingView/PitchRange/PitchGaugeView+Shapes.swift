//
//  PitchGaugeView+Shapes.swift
//  IKara
//
//  Created by Codex on 21/02/2025.
//

import SwiftUI

extension PitchGaugeView {
    struct TopHalfMask: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let radius = min(rect.width, rect.height) / 2
            path.addArc(
                center: center,
                radius: radius,
                startAngle: .degrees(-90),
                endAngle: .degrees(90),
                clockwise: false
            )
            path.addLine(to: center)
            path.closeSubpath()
            return path
        }
    }

    struct SemiRingSegment: Shape {
        let startRatio: Double
        let endRatio: Double
        let ringWidth: CGFloat
        let startAngle: Double
        let angleRange: Double

        func path(in rect: CGRect) -> Path {
            guard ringWidth > 0 else { return Path() }
            var path = Path()
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let outerRadius = min(rect.width, rect.height) / 2
            let innerRadius = max(outerRadius - ringWidth, 0)
            guard innerRadius < outerRadius else { return Path() }

            let startAngleValue = Angle(
                degrees: startAngle + angleRange * startRatio
            )
            let endAngleValue = Angle(
                degrees: startAngle + angleRange * endRatio
            )

            path.addArc(
                center: center,
                radius: outerRadius,
                startAngle: startAngleValue,
                endAngle: endAngleValue,
                clockwise: false
            )
            path.addArc(
                center: center,
                radius: innerRadius,
                startAngle: endAngleValue,
                endAngle: startAngleValue,
                clockwise: true
            )
            path.closeSubpath()
            return path
        }
    }

    struct SemiDisk: Shape {
        let startAngle: Double
        let angleRange: Double

        func path(in rect: CGRect) -> Path {
            var path = Path()
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let radius = min(rect.width, rect.height) / 2
            let startAngleValue = Angle(degrees: startAngle)
            let endAngleValue = Angle(degrees: startAngle + angleRange)

            path.addArc(
                center: center,
                radius: radius,
                startAngle: startAngleValue,
                endAngle: endAngleValue,
                clockwise: false
            )
            path.addLine(to: center)
            path.closeSubpath()
            return path
        }
    }

    struct HighlightRingSegment: Shape {
        let startAngle: Double
        let angleRange: Double
        let color: Color
        let lineWidth: CGFloat
        /// Mép ngoài (bán kính), mép trong = outerRadius - width
        let outerDiameter: CGFloat // = 258.h
        let innerDiameter: CGFloat // = 208.h

        func path(in rect: CGRect) -> Path {
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let outerRadius = outerDiameter / 2.0
            let innerRadius = innerDiameter / 2.0
            var path = Path()
            let startAngleValue = Angle(degrees: startAngle)
            let endAngleValue = Angle(degrees: startAngle + angleRange)

            path.addArc(
                center: center,
                radius: outerRadius,
                startAngle: startAngleValue,
                endAngle: endAngleValue,
                clockwise: false
            )
            path.addArc(
                center: center,
                radius: innerRadius,
                startAngle: endAngleValue,
                endAngle: startAngleValue,
                clockwise: true
            )
            path.closeSubpath()
            return path
        }
    }

    struct GaugeNoteArc: Shape {
        let angleCenter: Double // Độ, tính từ -90° (12h)
        let arcLength: CGFloat  // Độ dài vạch theo hướng bán kính (points)
        let radius: CGFloat     // Bán kính trung tâm của vạch

        func path(in rect: CGRect) -> Path {
            var path = Path()
            let center = CGPoint(x: rect.midX, y: rect.midY)
            // Tính góc theo radian
            let rad = angleCenter * Double.pi / 180
            let dir = CGPoint(x: CGFloat(cos(rad)), y: CGFloat(sin(rad)))
            // Vạch ngắn dọc theo bán kính, cân đối quanh bán kính truyền vào
            let halfLen = arcLength / 2
            let startR = max(0, radius - halfLen)
            let endR = radius + halfLen
            let start = CGPoint(x: center.x + dir.x * startR, y: center.y + dir.y * startR)
            let end = CGPoint(x: center.x + dir.x * endR, y: center.y + dir.y * endR)
            path.move(to: start)
            path.addLine(to: end)
            return path
        }
    }

    struct RadialTick: Shape {
        let angleDegrees: Double  // Góc vạch
        let startRadius: CGFloat  // Bắt đầu từ bán kính này
        let endRadius: CGFloat    // Kết thúc tại bán kính này

        func path(in rect: CGRect) -> Path {
            var path = Path()
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let rad = angleDegrees * Double.pi / 180
            let dir = CGPoint(x: CGFloat(cos(rad)), y: CGFloat(sin(rad)))
            let start = CGPoint(x: center.x + dir.x * startRadius, y: center.y + dir.y * startRadius)
            let end = CGPoint(x: center.x + dir.x * endRadius, y: center.y + dir.y * endRadius)
            path.move(to: start)
            path.addLine(to: end)
            return path
        }
    }
}
