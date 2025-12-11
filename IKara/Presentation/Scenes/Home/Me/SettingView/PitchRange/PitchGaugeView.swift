//
//  PitchGaugeView.swift
//  IKara
//
//  Created by Codex on 16/02/2025.
//

import SwiftUI
import Darwin

struct PitchGaugeView: View {
    let voiceType: VoiceType?
    let currentNote: PitchNote?
    let lowestNote: PitchNote?
    let highestNote: PitchNote?
    let phase: PitchRangePhase
    let example: Bool

    init(
        voiceType: VoiceType?,
        currentNote: PitchNote?,
        lowestNote: PitchNote?,
        highestNote: PitchNote?,
        phase: PitchRangePhase,
        example: Bool = false
    ) {
        self.voiceType = voiceType
        self.currentNote = currentNote
        self.lowestNote = lowestNote
        self.highestNote = highestNote
        self.phase = phase
        self.example = example
    }

    static let referenceMidiRange = 36...83 // C2 đến B5
    private let startAngleDegrees: Double = -90
    private let angleRange: Double = 180

    var body: some View {
        GeometryReader { proxy in
            let containerWidth = proxy.size.width
            let gaugeSize = 396.h
            let ringWidth = 70.h
            let outerRadius = gaugeSize / 2
            // Center cho nửa vòng tròn trên
            let gaugeCenter = CGPoint(x: gaugeSize / 2, y: gaugeSize / 2)
            let metrics = gaugeMetrics()
            let stepRatio = 1.0 / Double(metrics.totalSteps)
            let horizontalOffset = -396.w / 2 - 9.w

            let markerContext = RangeMarkerContext(
                center: gaugeCenter,
                outerRadius: outerRadius,
                ringWidth: ringWidth
            )

            let gaugeContent = ZStack {
                ForEach(0..<metrics.totalSteps, id: \.self) { index in
                    let startRatio = Double(index) * stepRatio
                    let endRatio = Double(index + 1) * stepRatio
                    SemiRingSegment(
                        startRatio: startRatio,
                        endRatio: endRatio,
                        ringWidth: ringWidth,
                        startAngle: startAngleDegrees,
                        angleRange: angleRange
                    )
                    .fill(ColorDefine.D7D1F1.color)
                }
                
                SemiDisk(startAngle: startAngleDegrees, angleRange: angleRange)
                    .fill(ColorDefine.B5E3FF.color)
                    .frame(width: 256.h, height: 256.h)
                    .overlay(
                        SemiDisk(startAngle: startAngleDegrees, angleRange: angleRange)
                            .fill(ColorDefine.purple190F47.color)
                            .frame(width: 208.h, height: 208.h)
                        )
                
                if let highlightRange = highlightMidiRange(),
                    let ratioRange = ratioRange(for: highlightRange, metrics: metrics) {
                    SemiRingSegment(
                        startRatio: ratioRange.start,
                        endRatio: ratioRange.end,
                        ringWidth: ringWidth,
                        startAngle: startAngleDegrees,
                        angleRange: angleRange
                    )
                    .fill(ColorDefine.blue76CBFF.color)
                    .shadow(color: ColorDefine.blue19A4FA.color.opacity(0.35), radius: 8, y: 4)

                    // Lớp highlightRange bổ sung
                    HighlightRingSegment(
                        startAngle: startAngleDegrees + (angleRange * ratioRange.start),
                        angleRange: angleRange * (ratioRange.end - ratioRange.start),
                        color: ColorDefine.blue19A4FA.color,
                        lineWidth: 0, // Không dùng lineWidth, shape này là tô kín
                        outerDiameter: 258.h,
                        innerDiameter: 208.h
                    )
                    .fill(ColorDefine.blue19A4FA.color)
                }
            }
            .frame(width: gaugeSize, height: gaugeSize)
            .compositingGroup()
            .mask(TopHalfMask())
            .drawingGroup()
            // Đầu tiên overlay các tickMarks như hiện tại (vạch trắng)
            .overlay(
                tickMarks(
                    center: gaugeCenter,
                    outerRadius: outerRadius + 10.h,
                    ringWidth: ringWidth,
                    metrics: metrics
                )
            )
            // Sau ZStack các vệt SemiRingSegment, overlay thêm vạch mảnh kéo dài từ bán kính 208 (đường kính) ra ngoài 10px
            .overlay(
                ZStack {
                    let startRadius: CGFloat = 208.h / 2 // bắt đầu tại bán kính của đĩa 208
                    let endRadius: CGFloat = outerRadius + 20.h // lòi ra ngoài thêm ~10px nữa
                    let labelOffset: CGFloat = 20.h // Offset để label không che vạch
                    let labelOffsetX: CGFloat = 30.h // Offset về bên phải
                    let labelOffsetY: CGFloat = 20.h // Offset xuống dưới
                    
                    if let note = lowestNote {
                        let noteAngle = angleDegrees(for: ratio(for: note.midi, metrics: metrics))
                        let noteAngleRad = noteAngle * Double.pi / 180
                        let direction = CGPoint(
                            x: CGFloat(Darwin.cos(noteAngleRad)),
                            y: CGFloat(Darwin.sin(noteAngleRad))
                        )
                        
                        // Vẽ vạch
                        RadialTick(angleDegrees: noteAngle, startRadius: startRadius, endRadius: endRadius)
                            .stroke(ColorDefine.blue19A4FA.color, lineWidth: 2.2)
                            .frame(width: gaugeSize + 40.h, height: gaugeSize + 40.h)
                        
                        // Label ở cuối vạch với offset
                        let labelPosition = CGPoint(
                            x: gaugeCenter.x + direction.x * (endRadius + labelOffset) + labelOffsetX,
                            y: gaugeCenter.y + direction.y * (endRadius + labelOffset) + labelOffsetY
                        )
                        Text(note.label)
                            .font(.roboto(.medium, size: 18.h))
                            .foregroundColor(.white)
                            .position(x: labelPosition.x, y: labelPosition.y)
                    }
                    
                    if let note = highestNote {
                        let noteAngle = angleDegrees(for: ratio(for: note.midi, metrics: metrics))
                        let noteAngleRad = noteAngle * Double.pi / 180
                        let direction = CGPoint(
                            x: CGFloat(Darwin.cos(noteAngleRad)),
                            y: CGFloat(Darwin.sin(noteAngleRad))
                        )
                        
                        // Vẽ vạch
                        RadialTick(angleDegrees: noteAngle, startRadius: startRadius, endRadius: endRadius)
                            .stroke(ColorDefine.blue19A4FA.color, lineWidth: 2.2)
                            .frame(width: gaugeSize + 40.h, height: gaugeSize + 40.h)
                        
                        // Label ở cuối vạch với offset
                        let labelPosition = CGPoint(
                            x: gaugeCenter.x + direction.x * (endRadius + labelOffset) + labelOffsetX,
                            y: gaugeCenter.y + direction.y * (endRadius + labelOffset) + labelOffsetY
                        )
                        Text(note.label)
                            .font(.roboto(.medium, size: 18.h))
                            .foregroundColor(.white)
                            .position(x: labelPosition.x, y: labelPosition.y)
                    }
                }
                .frame(width: gaugeSize + 40.h, height: gaugeSize + 40.h)
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .offset(x: horizontalOffset)

            ZStack(alignment: .topTrailing) {
                gaugeContent
                Image(example ? "DogiongExample" : "DogiongImg")
                    .resizable()
                    .frame(
                        width: example ? 105.h : 139.h,
                        height: example ? 364.h : 385.h
                    )
                    .padding(.trailing, example ? 16.w : 0)
                    .padding(.top, example ? 8.h : 0)
            }
        }
    }
}
extension PitchGaugeView {
    func gaugeMetrics() -> GaugeMetrics {
        let baseRange = Self.referenceMidiRange
        return GaugeMetrics(
            baseMidi: baseRange.lowerBound,
            totalSteps: max(1, baseRange.upperBound - baseRange.lowerBound)
        )
    }

    func measuredMidiRange() -> ClosedRange<Int>? {
        guard let low = lowestNote?.midi, let high = highestNote?.midi else { return nil }
        return min(low, high)...max(low, high)
    }

    func highlightMidiRange() -> ClosedRange<Int>? {
        guard let measured = measuredMidiRange() else { return nil }
        let lower = max(measured.lowerBound, Self.referenceMidiRange.lowerBound)
        let upper = min(measured.upperBound, Self.referenceMidiRange.upperBound)
        guard upper >= lower else { return nil }
        return lower...upper
    }

    func ratio(for midi: Int, metrics: GaugeMetrics) -> Double {
        let clamped = max(metrics.baseMidi, min(metrics.upperMidi, midi))
        let remaining = metrics.upperMidi - clamped
        // MIDI cao → ratio thấp (đỉnh 12h), MIDI thấp → ratio cao (đáy 6h)
        return Double(remaining) / Double(metrics.totalSteps)
    }

    func ratioRange(for range: ClosedRange<Int>, metrics: GaugeMetrics) -> (start: Double, end: Double)? {
        let trimmedStart = max(range.lowerBound, metrics.baseMidi)
        let trimmedEnd = min(range.upperBound, metrics.upperMidi)
        guard trimmedEnd >= trimmedStart else { return nil }
        let startRatio = ratio(for: trimmedStart, metrics: metrics)
        let endRatio = ratio(for: trimmedEnd, metrics: metrics)
        return (min(startRatio, endRatio), max(startRatio, endRatio))
    }

    func angleDegrees(for ratio: Double) -> Double {
        startAngleDegrees + angleRange * ratio
    }

    func point(for ratio: Double, radius: CGFloat, center: CGPoint) -> CGPoint {
        let angle = angleDegrees(for: ratio) * Double.pi / 180
        let cx = CGFloat(Darwin.cos(angle)) * radius, cy = CGFloat(Darwin.sin(angle)) * radius
        return CGPoint(x: center.x + cx, y: center.y + cy)
    }

    func tickMarks(center: CGPoint, outerRadius: CGFloat, ringWidth: CGFloat, metrics: GaugeMetrics) -> some View {
        let marks = gaugeTickMarks(metrics: metrics)
        let tickExtension = 5.h
        let labelRadius = outerRadius + tickExtension + ringWidth * 0.35
        let labelMarks = marks.compactMap { mark -> GaugeTickMark? in mark.label != nil ? mark : nil }
        return ZStack {
            ForEach(marks) { mark in
                let outerPoint = point(for: mark.ratio, radius: outerRadius + tickExtension, center: center)
                let tickRadius = outerRadius - tickInset(for: mark, ringWidth: ringWidth)
                let innerPoint = point(for: mark.ratio, radius: tickRadius, center: center)
                Path { path in
                    path.move(to: innerPoint)
                    path.addLine(to: outerPoint)
                }
                .stroke(Color.white, lineWidth: tickLineWidth(for: mark))
            }
        }
    }

    @ViewBuilder
    fileprivate func rangeMarkers(
        context: RangeMarkerContext,
        metrics: GaugeMetrics
    ) -> some View {
        let markers = [
            lowestNote.map { RangeMarker(note: $0, style: .lowest) },
            highestNote.map { RangeMarker(note: $0, style: .highest) }
        ].compactMap { $0 }

        ForEach(markers) { marker in
            let labelRadius = context.outerRadius + context.ringWidth * marker.labelOutsetFactor
            let labelConfig = GaugeNoteLabelConfig(
                note: marker.note,
                labelColor: marker.labelColor,
                radius: labelRadius,
                textOffset: 15,
                directionPadding: context.ringWidth * marker.directionPaddingFactor,
                orientation: .horizontal
            )
            noteLabel(config: labelConfig, center: context.center, metrics: metrics)
        }
    }

    fileprivate func noteLabel(config: GaugeNoteLabelConfig, center: CGPoint, metrics: GaugeMetrics) -> some View {
        let ratioValue = ratio(for: config.note.midi, metrics: metrics)
        let angle = angleDegrees(for: ratioValue) * Double.pi / 180
        let direction = CGPoint(
            x: CGFloat(Darwin.cos(angle)),
            y: CGFloat(Darwin.sin(angle))
        )
        let baseRadius = config.radius + config.textOffset
        let basePoint = point(for: ratioValue, radius: baseRadius, center: center)
        // Khi orientation = .horizontal, offset y luôn hướng xuống (dương) để tránh overlap
        // Khi orientation = .radial, offset theo hướng direction
        let offsetY: CGFloat = config.orientation == .horizontal 
            ? config.directionPadding  // Luôn dương, đẩy text xuống
            : direction.y * config.directionPadding
        let offset = CGSize(
            width: direction.x * config.directionPadding,
            height: offsetY
        )
        let position = CGPoint(
            x: basePoint.x + offset.width,
            y: basePoint.y + offset.height
        )
        var adjustedAngle = angle
        if config.orientation == .radial {
            let pi = Double.pi
            if angle > pi / 2, angle < 3 * pi / 2 {
                adjustedAngle -= pi
            }
        }
        let rotation = config.orientation == .radial ? Angle(radians: adjustedAngle) : .zero
        return Text(config.note.label)
            .font(.roboto(.medium, size: 18.h))
            .foregroundColor(config.labelColor)
            .position(x: position.x, y: position.y)
            .rotationEffect(rotation)
    }
}

struct GaugeMetrics {
    let baseMidi: Int
    let totalSteps: Int

    var upperMidi: Int {
        baseMidi + totalSteps
    }
}

private struct GaugeNoteLabelConfig {
    let note: PitchNote
    let labelColor: Color
    let radius: CGFloat
    let textOffset: CGFloat
    let directionPadding: CGFloat
    let orientation: GaugeNoteLabelOrientation
}

private enum GaugeNoteLabelOrientation {
    case radial
    case horizontal
}

private struct RangeMarkerContext {
    let center: CGPoint
    let outerRadius: CGFloat
    let ringWidth: CGFloat
}

private struct RangeMarker: Identifiable {
    enum Style {
        case lowest
        case highest
    }

    let note: PitchNote
    let style: Style

    var id: String {
        switch style {
        case .lowest: return "low-\(note.midi)"
        case .highest: return "high-\(note.midi)"
        }
    }

    var labelColor: Color { .white }

    var labelOutsetFactor: CGFloat {
        0.20
    }

    var directionPaddingFactor: CGFloat {
        0.12
    }
}

private extension VoiceType {
    var recommendedMidiRange: ClosedRange<Int> {
        switch self {
        case .male: return 45...62
        case .female: return 57...74
        }
    }
}
