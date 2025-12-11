import UIKit

// MARK: - Position Update Extensions
extension RhythmVisualizationUIView {
    // Dịch chuyển các lớp cha theo scrollOffset để mô phỏng cuộn
    func updateUserBeatsLayerPosition() {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        userBeatsLayer.frame = CGRect(
            x: -scrollOffset,
            y: bounds.origin.y,
            width: bounds.width + scrollOffset,
            height: bounds.height
        )
        CATransaction.commit()
    }
    
    func updateBeatsLayerPosition() {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        beatsLayer.frame = CGRect(
            x: -scrollOffset,
            y: bounds.origin.y,
            width: bounds.width + scrollOffset,
            height: bounds.height
        )
        CATransaction.commit()
    }
    
    func updateMeasureLinesLayerPosition() {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        measureLinesLayer.frame = CGRect(
            x: -scrollOffset,
            y: bounds.origin.y,
            width: bounds.width + scrollOffset,
            height: bounds.height
        )
        CATransaction.commit()
    }
    
    func updateNumbersLayerPosition() {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        numbersLayer.frame = CGRect(
            x: -scrollOffset,
            y: bounds.origin.y,
            width: bounds.width + scrollOffset,
            height: bounds.height
        )
        CATransaction.commit()
    }
    
    func updateUserBeatPositions() {
        // Wrap tất cả updates trong CATransaction để disable implicit animations
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        
        for userBeat in userBeats {
            guard let userBeatLayer = userBeatLayers[userBeat.id] else { continue }
            
            // KHÔNG trừ scrollOffset nữa vì lớp cha đã dịch chuyển
            // Position là vị trí tuyệt đối trong hệ tọa độ của userBeatsLayer
            let x = baseOffset + userBeat.offset
            let beatX = x + (beatWidth - 14.w) / 2
            let beatY = (bounds.height - 64.w) / 2
            let userBeatWidth = 14.w
            let userBeatHeight = 64.w
            
            // Làm tròn về pixel gần nhất để tránh sub-pixel rendering gây nhòe
            let newPosition = CGPoint(
                x: beatX + userBeatWidth / 2,
                y: beatY + userBeatHeight / 2
            )
            let roundedPosition = CGPoint(
                x: round(newPosition.x * UIScreen.main.scale) / UIScreen.main.scale,
                y: round(newPosition.y * UIScreen.main.scale) / UIScreen.main.scale
            )
            
            userBeatLayer.anchorPoint = CGPoint(x: 0.5, y: 0.5)
            userBeatLayer.position = roundedPosition
        }
        
        CATransaction.commit()
    }
}

