import UIKit

// MARK: - Cursor Extension
extension MIDIVisualizationUIView {
	func drawCursorLayer() {
		// Tính targetCursorY từ cursorMidi
		updateTargetCursorY()
		
		// Vẽ cursor layer
		updateCursorLayerOnly()
	}
	
	/// Tính toán targetCursorY từ cursorMidi (không có smoothing)
	func updateTargetCursorY() {
		guard !notes.isEmpty,
			  let viewModel = viewModel else {
			targetCursorY = centerY
			print("🎯 Cursor: No notes or viewModel")
			return
		}
		
		// 🔹 Lấy cursorMidi trực tiếp từ viewModel
		let cursorMidi = viewModel.cursorMidi
		
		// 🔹 Dùng midiRangeAbsolute từ viewModel thay vì tính lại
		let minMIDI = midiRangeAbsolute?.min ?? (notes.map { $0.midi }.min() ?? firstNoteMidi)
		let maxMIDI = midiRangeAbsolute?.max ?? (notes.map { $0.midi }.max() ?? firstNoteMidi)
		
		// Tính cursor y position mục tiêu
		let cursorMidiValue = Int(cursorMidi.rounded())
		let calculatedCursorY: CGFloat
		
		// Kiểm tra nếu cursorMidi nằm trong phạm vi hợp lý (±12 semitones từ range)
		// Cho phép giọng nam trầm hát thấp hơn range nhưng không quá thấp
		let validMinMIDI = minMIDI - 9  // Cho phép giọng nam trầm hát thấp hơn range
		let validMaxMIDI = maxMIDI + 9  // Cho phép giọng cao hát cao hơn range
		
		if cursorMidiValue >= validMinMIDI && cursorMidiValue <= validMaxMIDI {
			let midiDifference = cursorMidiValue - firstNoteMidi
			calculatedCursorY = centerY - CGFloat(midiDifference) * scaledNoteHeight
		} else {
			// Noise, giữ y ở centerY (đi ngang)
			calculatedCursorY = centerY
		}
		
		// 🔹 Cập nhật targetCursorY (vị trí mục tiêu)
		let oldTargetY = targetCursorY
		targetCursorY = calculatedCursorY + scaledNoteHeight / 2 - 13
		
		if abs(targetCursorY - oldTargetY) > 5.0 {
			print("🎯 Cursor: TargetY changed - old: \(String(format: "%.2f", oldTargetY)), new: \(String(format: "%.2f", targetCursorY)), diff: \(String(format: "%.2f", abs(targetCursorY - oldTargetY)))")
		}
	}
	
	/// Update cursor layer với smoothing (được gọi liên tục bởi displayLink)
	func updateCursorLayerOnly() {
		guard bounds.width > 0 && bounds.height > 0 else { return }
		
		// 🔹 Smoothing: di chuyển smoothedCursorY về targetCursorY một cách mượt mà
		// Sử dụng linear interpolation (lerp) với smoothing factor
		let smoothingFactor: CGFloat = 0.4  // Tăng từ 0.2 lên 0.4 để cursor phản hồi nhanh hơn
		
		// Nếu chưa khởi tạo, set ngay lập tức
		if smoothedCursorY == 0 && targetCursorY != 0 {
			smoothedCursorY = targetCursorY
		} else {
			// Lerp: smoothedCursorY = smoothedCursorY + (targetCursorY - smoothedCursorY) * smoothingFactor
			let diff = targetCursorY - smoothedCursorY
			smoothedCursorY += diff * smoothingFactor
		}
		
		// Tính cursor position cuối cùng (có tính yOffset)
		let cursorX = cursorScreenX
		let cursorY = smoothedCursorY + yOffset
		
		// Xóa cursor layer cũ nếu có
		cursorLayer.sublayers?.forEach { $0.removeFromSuperlayer() }
		
		// Tạo cursor layer mới
		let circleLayer = CALayer()
		circleLayer.frame = CGRect(x: cursorX - 13, y: cursorY, width: 26, height: 26)
		circleLayer.backgroundColor = ColorDefine.pinkEB26FF.uiColor.cgColor
		circleLayer.cornerRadius = 13
		
		// Shadow
		circleLayer.shadowColor = ColorDefine.pinkEB26FF.uiColor.withAlphaComponent(0.7).cgColor
		circleLayer.shadowOffset = CGSize(width: 0, height: 0)
		circleLayer.shadowRadius = 8
		circleLayer.shadowOpacity = 1.0
		
		cursorLayer.addSublayer(circleLayer)
	}
}
