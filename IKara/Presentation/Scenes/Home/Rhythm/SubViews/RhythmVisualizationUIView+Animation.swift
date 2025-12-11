import UIKit

// MARK: - Animation Extensions
extension RhythmVisualizationUIView {
    // Update manual animations mỗi frame
    func updateManualAnimations() {
        let now = CACurrentMediaTime()
        
        // Tạo animation mới cho perfect userBeat chưa có animation (chỉ 1 lần)
        // Chỉ tạo animation cho perfect beat mới nhất để tránh tạo nhiều animation cùng lúc
        // Trên iPad, có thể cần kiểm tra kỹ hơn về userBeatLayers
        let perfectUserBeats = userBeats.filter { userBeat in
            guard userBeat.isPerfect else { return false }
            guard !animatedUserBeatIds.contains(userBeat.id) else { return false }
            guard activeAnimations[userBeat.id] == nil else { return false }
            guard let layer = userBeatLayers[userBeat.id] else { return false }
            // Kiểm tra layer có frame hợp lệ không (quan trọng cho iPad)
            let frame = layer.frame
            return !frame.isNull && !frame.isInfinite && frame.width > 0 && frame.height > 0
        }
        
        // Không tạo animation mới nếu đã có animation đang chạy (tránh chớp animation)
        guard activeAnimations.isEmpty else {
            // Update các animation đang chạy và return
            updateRunningAnimations(now: now)
            return
        }
        
        // Tìm perfect userBeat mới nhất (theo offset - beat mới nhất sẽ có offset lớn nhất)
        guard let newestPerfectBeat = perfectUserBeats.max(by: { beat1, beat2 in
            beat1.offset < beat2.offset
        }) else {
            return
        }
        
        let id = newestPerfectBeat.id
        
        // Bỏ qua nếu chưa có userBeatLayer (chưa được vẽ)
        guard let userBeatLayer = userBeatLayers[id] else {
            print("[updateManualAnimations] Không có userBeatLayer cho id: \(id.uuidString.prefix(8))")
            return
        }
        
        // Kiểm tra bounds hợp lệ trước khi tạo animation (quan trọng cho iPad)
        guard bounds.width > 0 && bounds.height > 0 else {
            print("[updateManualAnimations] Bounds không hợp lệ: \(bounds)")
            return
        }
        
        // Đảm bảo userBeatLayer có frame hợp lệ
        let userBeatFrame = userBeatLayer.frame
        guard !userBeatFrame.isNull && !userBeatFrame.isInfinite && userBeatFrame.width > 0 && userBeatFrame.height > 0 else {
            print("[updateManualAnimations] userBeatFrame không hợp lệ: \(userBeatFrame), isNull: \(userBeatFrame.isNull), isInfinite: \(userBeatFrame.isInfinite)")
            return
        }
        
        // Tạo animation mới
        let userBeatCenter = CGPoint(x: userBeatFrame.midX, y: userBeatFrame.midY)
        let startSize = userBeatFrame.size
        
        // Lưu animation state với start size
        activeAnimations[id] = BeatAnimState(startTime: now, startSize: startSize)
        
        // Tạo shape layer con trực tiếp của userBeatLayer (không dùng wrapper nữa)
        let shape = CAShapeLayer()
        shape.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        shape.bounds = CGRect(x: 0, y: 0, width: startSize.width, height: startSize.height)
        // Position trong coordinate system của userBeatLayer (center của userBeatLayer)
        shape.position = CGPoint(x: userBeatLayer.bounds.width / 2, y: userBeatLayer.bounds.height / 2)
        shape.path = UIBezierPath(
            roundedRect: CGRect(origin: .zero, size: shape.bounds.size),
            cornerRadius: 4
        ).cgPath
        shape.fillColor = animationColor
        shape.opacity = 0.8
        // Đảm bảo contentsScale cho shape layer (quan trọng cho iPad với tỉ lệ pixel cao)
        shape.contentsScale = UIScreen.main.scale
        
        // Thêm shape layer vào userBeatLayer (không phải userBeatsLayer)
        userBeatLayer.addSublayer(shape)
        
        // Store shape layer
        animationLayers[id] = shape
        
        // Đánh dấu đã animate để không tạo lại
        animatedUserBeatIds.insert(id)
        
        // Update các animation đang chạy
        updateRunningAnimations(now: now)
    }
    
    func updateRunningAnimations(now: CFTimeInterval) {
        
        // Update các animation đang chạy
        // Sử dụng snapshot của keys để tránh modification during iteration
        let animationIds = Array(activeAnimations.keys)
        for id in animationIds {
            guard let state = activeAnimations[id] else { continue }
            guard let shape = animationLayers[id] else {
                // Cleanup nếu shape layer không tồn tại
                activeAnimations.removeValue(forKey: id)
                animatedUserBeatIds.remove(id)
                continue
            }
            guard let beatLayer = userBeatLayers[id] else {
                // Cleanup nếu userBeatLayer không tồn tại
                shape.removeFromSuperlayer()
                animationLayers.removeValue(forKey: id)
                activeAnimations.removeValue(forKey: id)
                animatedUserBeatIds.remove(id)
                continue
            }
            
            var progress = (now - state.startTime) / state.duration
            if progress >= 1 {
                // Clamp progress về 1.0 để đảm bảo frame cuối cùng vẫn được update đúng
                progress = 1.0
            }
            
            // Easing (easeOut cubic)
            let t = 1 - pow(1 - progress, 3)
            
            // Lấy center và size của userBeatLayer.frame (đã vẽ) làm chuẩn cho animation
            // QUAN TRỌNG: Luôn query lại frame trong mỗi frame để sync với scrollOffset
            let userBeatFrame = beatLayer.frame
            
            // Kiểm tra bounds của beatLayer hợp lệ (quan trọng cho iPad)
            guard beatLayer.bounds.width > 0 && beatLayer.bounds.height > 0 else {
                // Cleanup nếu bounds không hợp lệ
                shape.removeFromSuperlayer()
                animationLayers.removeValue(forKey: id)
                activeAnimations.removeValue(forKey: id)
                animatedUserBeatIds.remove(id)
                continue
            }
            
            // QUAN TRỌNG: Dùng startSize từ state, KHÔNG query từ frame hiện tại
            // Frame có thể thay đổi khi scroll, nhưng startSize phải giữ nguyên
            let startW = state.startSize.width
            let startH = state.startSize.height
            
            let endW: CGFloat = 22.w
            let endH: CGFloat = 72.w
            
            // Tính size hiện tại dựa trên progress (không dùng transform, update bounds trực tiếp)
            let currentW = startW + (endW - startW) * t
            let currentH = startH + (endH - startH) * t
            
            // Wrap tất cả updates trong 1 CATransaction để disable implicit animations
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            
            // 1. Reset transform về identity (không dùng transform nữa)
            shape.transform = CATransform3DIdentity
            
            // 2. Update bounds trực tiếp với size hiện tại (thay vì dùng transform)
            shape.bounds = CGRect(x: 0, y: 0, width: currentW, height: currentH)
            shape.anchorPoint = CGPoint(x: 0.5, y: 0.5)
            
            // 3. Position luôn ở center của userBeatLayer (không cần sync nữa vì là con của userBeatLayer)
            shape.position = CGPoint(x: beatLayer.bounds.width / 2, y: beatLayer.bounds.height / 2)
            
            // 4. Update path với size mới
            shape.path = UIBezierPath(
                roundedRect: CGRect(origin: .zero, size: shape.bounds.size),
                cornerRadius: 4
            ).cgPath
            
            // Opacity fade từ 0.8 → 0.6 với ease-out quadratic để fade đẹp và mượt
            // Giảm opacity để không đè màu đậm lên userBeat
            let opacityT = 1 - pow(1 - progress, 2) // Ease-out quadratic
            shape.opacity = Float(0.8 - 0.2 * opacityT)
            
            // Xóa animation khi progress >= 1 (sau khi đã update frame cuối cùng)
            if progress >= 1 {
                // Remove layer TRƯỚC khi commit transaction
                shape.removeFromSuperlayer()
                animationLayers.removeValue(forKey: id)
                activeAnimations.removeValue(forKey: id)
                // KHÔNG xóa khỏi animatedUserBeatIds để tránh tạo lại animation cho cùng 1 beat
                // Commit transaction SAU khi đã remove layer
                CATransaction.commit()
                continue
            }
            
            // Commit transaction nếu chưa xóa animation (progress < 0.9 và progress < 1.0)
            CATransaction.commit()
        }
    }
}

