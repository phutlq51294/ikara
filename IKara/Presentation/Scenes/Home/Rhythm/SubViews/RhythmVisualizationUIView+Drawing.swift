import UIKit

// MARK: - Drawing Extensions
extension RhythmVisualizationUIView {
    // Vẽ beats và rests
    func drawBeats() {
        // KHÔNG trừ scrollOffset nữa vì lớp cha đã dịch chuyển
        var currentX = baseOffset
        
        for (measureIndex, measure) in measures.enumerated() {
            let mainBeats = Array(measure.beats.enumerated())
                .filter { $0.element == .beat || $0.element == .rest }
            
            for (_, beatType) in mainBeats {
                if beatType == .rest {
                    drawRestLayer(at: currentX)
                } else if beatType == .beat {
                    drawBeatLayer(at: currentX)
                }
                currentX += beatWidth + beatSpacing
            }
        }
        
        // Vẽ beatSub
        for (measureIndex, measure) in measures.enumerated() {
            for (beatIndex, beatType) in measure.beats.enumerated() {
                if beatType == .beatSub {
                    // KHÔNG trừ scrollOffset nữa vì lớp cha đã dịch chuyển
                    let positionX = calculateBeatSubX(
                        measureIndex: measureIndex,
                        beatIndex: beatIndex,
                        measures: measures
                    )
                    drawBeatLayer(at: positionX)
                }
            }
        }
    }
    
    func drawBeatLayer(at x: CGFloat) {
        let beatLayer = CALayer()
        let beatRect = CGRect(
            x: x + (beatWidth - 14.w) / 2,
            y: (bounds.height - 64.w) / 2,
            width: 14.w,
            height: 64.w
        )
        beatLayer.frame = beatRect
        beatLayer.backgroundColor = ColorDefine.D9D9D9.uiColor.cgColor
        beatLayer.cornerRadius = 4
        beatsLayer.addSublayer(beatLayer)
    }
    
    func drawRestLayer(at x: CGFloat) {
        // Vẽ icon rest
        guard let restImage = Img.icRelax.uiImage else { return }
        
        let imageLayer = CALayer()
        let imageRect = CGRect(
            x: x + (beatWidth - 18.w) / 2,
            y: (bounds.height - 64.w) / 2,
            width: 18.w,
            height: 64.w
        )
        imageLayer.frame = imageRect
        imageLayer.contents = restImage.cgImage
        imageLayer.contentsGravity = .resizeAspect
        beatsLayer.addSublayer(imageLayer)
    }
    
    // Vẽ userBeat layers (dùng trong renderAll khi cần vẽ lại tất cả)
    // CHỈ tạo layer mới cho các userBeat chưa có layer, không update các layer đã tồn tại
    // (updateUserBeatPositions() sẽ xử lý việc update position)
    func drawUserBeats() {
        // Xóa userBeat layers của các userBeat không còn tồn tại
        let currentIds = Set(userBeats.map { $0.id })
        let removedIds = Set(userBeatLayers.keys).subtracting(currentIds)
        for id in removedIds {
            // Cleanup animation layers nếu có
            if let animationLayer = animationLayers[id] {
                animationLayer.removeFromSuperlayer()
                animationLayers.removeValue(forKey: id)
            }
            // Cleanup active animations nếu có
            activeAnimations.removeValue(forKey: id)
            animatedUserBeatIds.remove(id)
            // Xóa userBeat layer
            userBeatLayers[id]?.removeFromSuperlayer()
            userBeatLayers.removeValue(forKey: id)
        }
        
        // Wrap tất cả updates trong CATransaction để disable implicit animations
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        
        // CHỈ tạo layer mới cho các userBeat chưa có layer
        for userBeat in userBeats {
            // Bỏ qua nếu đã có layer rồi (updateUserBeatPositions() sẽ xử lý position)
            if userBeatLayers[userBeat.id] != nil {
                continue
            }
            
            // Kiểm tra bounds hợp lệ trước khi tạo layer (quan trọng cho iPad)
            guard bounds.width > 0 && bounds.height > 0 else {
                print("[drawUserBeats] Bounds không hợp lệ: \(bounds), bỏ qua userBeat: \(userBeat.id.uuidString.prefix(8))")
                continue
            }
            
            // KHÔNG trừ scrollOffset nữa vì lớp cha đã dịch chuyển
            // Position là vị trí tuyệt đối trong hệ tọa độ của userBeatsLayer
            let x = baseOffset + userBeat.offset
            let beatX = x + (beatWidth - 14.w) / 2
            let beatY = (bounds.height - 64.w) / 2
            let userBeatWidth = 14.w
            let userBeatHeight = 64.w
            
            // Làm tròn về pixel gần nhất để tránh sub-pixel rendering gây nhòe (giống updateUserBeatPositions)
            let newPosition = CGPoint(
                x: beatX + userBeatWidth / 2,
                y: beatY + userBeatHeight / 2
            )
            let roundedPosition = CGPoint(
                x: round(newPosition.x * UIScreen.main.scale) / UIScreen.main.scale,
                y: round(newPosition.y * UIScreen.main.scale) / UIScreen.main.scale
            )
            
            // Tạo layer mới
            let userBeatLayer = CALayer()
            userBeatLayer.anchorPoint = CGPoint(x: 0.5, y: 0.5)
            userBeatLayer.bounds = CGRect(x: 0, y: 0, width: userBeatWidth, height: userBeatHeight)
            userBeatLayer.position = roundedPosition
            userBeatLayer.backgroundColor = ColorDefine.blue19A4FA.uiColor.cgColor
            userBeatLayer.cornerRadius = 4
            userBeatLayer.actions = ["position": NSNull(), "bounds": NSNull(), "frame": NSNull(), "transform": NSNull()]
            userBeatsLayer.addSublayer(userBeatLayer)
            userBeatLayers[userBeat.id] = userBeatLayer
            
        }
        
        CATransaction.commit()
    }
    
    // Cập nhật measure lines (chỉ cập nhật position, không vẽ lại)
    func updateMeasureLines() {
        // Kiểm tra xem có cần vẽ lại measure lines không (khi measures thay đổi)
        if cachedMeasuresCount != measures.count {
            // Xóa tất cả measure line layers cũ
            measureLineLayers.values.forEach { $0.removeFromSuperlayer() }
            measureLineLayers.removeAll()
            
            // Vẽ lại measure lines
            // KHÔNG trừ scrollOffset nữa vì lớp cha đã dịch chuyển
            for measureIndex in 1..<measures.count {
                let linePosition = calculateLinePosition(for: measureIndex)
                let lineLayer = createMeasureLineLayer(at: linePosition)
                measureLinesLayer.addSublayer(lineLayer)
                measureLineLayers[measureIndex] = lineLayer
            }
            
            // Vẽ line cuối cùng
            if !measures.isEmpty {
                let lastLinePosition = calculateLinePosition(for: measures.count)
                let lineLayer = createMeasureLineLayer(at: lastLinePosition)
                measureLinesLayer.addSublayer(lineLayer)
                measureLineLayers[measures.count] = lineLayer
            }
            
            cachedMeasuresCount = measures.count
        } else {
            // KHÔNG cần update position nữa vì lớp cha đã dịch chuyển
            // Position của measure line layers là tuyệt đối, không đổi
        }
    }
    
    func createMeasureLineLayer(at x: CGFloat) -> CALayer {
        let lineLayer = CALayer()
        lineLayer.frame = CGRect(x: x, y: 0, width: 3.w, height: bounds.height)
        lineLayer.backgroundColor = UIColor.white.withAlphaComponent(0.5).cgColor
        return lineLayer
    }
    
    // Vẽ cursor line
    func drawCursor() {
        // Cursor cố định trên màn hình, không trừ scrollOffset
        let cursorXPos = cursorX
        
        // Vẽ cursor line (top rounded rectangle) dùng CAShapeLayer
        let cursorShape = CAShapeLayer()
        let cursorRect = CGRect(x: cursorXPos - 3.w, y: 0, width: 6.w, height: bounds.height)
        cursorShape.frame = cursorRect
        
        // Tạo path với top rounded corners
        let path = UIBezierPath()
        let radius: CGFloat = 3.w
        let rect = CGRect(origin: .zero, size: cursorRect.size)
        
        // Top left corner
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + radius))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + radius, y: rect.minY),
            controlPoint: CGPoint(x: rect.minX, y: rect.minY)
        )
        
        // Top edge
        path.addLine(to: CGPoint(x: rect.maxX - radius, y: rect.minY))
        
        // Top right corner
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + radius),
            controlPoint: CGPoint(x: rect.maxX, y: rect.minY)
        )
        
        // Right edge
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        
        // Bottom edge
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        
        // Left edge
        path.close()
        
        cursorShape.path = path.cgPath
        cursorShape.fillColor = ColorDefine.blue19A4FA.uiColor.withAlphaComponent(0.6).cgColor
        self.cursorLayer.addSublayer(cursorShape)
        
        // Vẽ line ở bottom (nét liền)
        let bottomLine = CAShapeLayer()
        let linePath = UIBezierPath()
        linePath.move(to: CGPoint(x: 0, y: bounds.height - 1.w))
        linePath.addLine(to: CGPoint(x: bounds.width, y: bounds.height - 1.w))
        bottomLine.path = linePath.cgPath
        bottomLine.strokeColor = UIColor.white.withAlphaComponent(0.5).cgColor
        bottomLine.lineWidth = 1.w
        bottomLine.frame = bounds
        self.cursorLayer.addSublayer(bottomLine)
    }
    
    // Vẽ numbers
    func drawNumbers() {
        // KHÔNG trừ scrollOffset nữa vì lớp cha đã dịch chuyển
        var currentX = baseOffset
        
        for measure in measures {
            let mainBeats = Array(measure.beats.enumerated())
                .filter { $0.element == .beat || $0.element == .rest }
            
            // Mỗi measure bắt đầu lại từ 1
            for (displayIndex, _) in mainBeats.enumerated() {
                let numberText = "\(displayIndex + 1)"
                drawNumberLayer(text: numberText, at: currentX)
                currentX += beatWidth + beatSpacing
            }
        }
    }
    
    func drawNumberLayer(text: String, at x: CGFloat) {
        let textLayer = CATextLayer()
        textLayer.string = text
        textLayer.font = UIFont.roboto(.regular, size: 14)
        textLayer.fontSize = 14
        textLayer.foregroundColor = UIColor.white.cgColor
        textLayer.alignmentMode = .center
        textLayer.frame = CGRect(
            x: x,
            y: bounds.height - 30.w,
            width: beatWidth,
            height: 20.w
        )
        textLayer.contentsScale = UIScreen.main.scale
        numbersLayer.addSublayer(textLayer)
    }
}

