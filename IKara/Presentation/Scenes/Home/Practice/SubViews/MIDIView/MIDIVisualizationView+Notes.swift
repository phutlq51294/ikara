import UIKit

// MARK: - Notes Drawing Extension
extension MIDIVisualizationUIView {
	func calculateYOffset() {
		// Không có note hoặc chưa layout xong thì reset
		guard !notes.isEmpty, bounds.height > 0, let viewModel = viewModel else {
			yOffset = 0
			targetYOffset = 0
			return
		}
		
		// 🔹 Lấy currentTime trực tiếp từ viewModel
		let currentTime = viewModel.getRecorderPosition()
		
		// 1. Tìm note đang active (theo time)
		let activeNote = notes.first { note in
			let endTime = note.startTime + note.duration
			return currentTime >= note.startTime && currentTime <= endTime
		}
		
		// Nếu không có active thì lấy note gần nhất theo thời gian
		let targetNote = activeNote ?? notes.min {
			abs($0.startTime - currentTime) < abs($1.startTime - currentTime)
		}
		
		guard let note = targetNote else {
			yOffset = 0
			targetYOffset = 0
			return
		}
		
		// 2. Vị trí Y "nguyên bản" của note (chưa cộng offset)
		let midiDifference = note.midi - firstNoteMidi
		let baseY = centerY - CGFloat(midiDifference) * scaledNoteHeight
		
		// 3. Vị trí Y thực tế trên màn với offset hiện tại
		let currentY = baseY + yOffset
		
		// 4. Định nghĩa "vùng an toàn" của camera (note nằm trong vùng này thì KHÔNG kéo màn hình)
		//    Ví dụ: từ 35% tới 65% chiều cao view
		let topSafe = bounds.height * 0.35
		let bottomSafe = bounds.height * 0.65
		
		var desiredOffset = yOffset
		
		if currentY < topSafe {
			// Note chuẩn bị đụng mép trên → kéo xuống một đoạn để note nằm lại trong vùng safe
			let delta = topSafe - currentY
			desiredOffset = yOffset + delta
		} else if currentY > bottomSafe {
			// Note chuẩn bị đụng mép dưới → kéo lên
			let delta = currentY - bottomSafe
			desiredOffset = yOffset - delta
		} else {
			// Note đang trong vùng an toàn → không đổi offset,
			// hoặc cho offset "trôi" rất nhẹ về 0 nếu bạn muốn đỡ lệch lâu
			let decay: CGFloat = 0.02
			desiredOffset = yOffset * (1 - decay)
		}
		
		// Cập nhật targetYOffset để debug / chỉnh sau nếu cần
		targetYOffset = desiredOffset
		
		// 5. Smoothing: yOffset tiến dần về desiredOffset cho mượt
		let smoothing: CGFloat = 0.12  // tăng lên 0.18 nếu muốn theo nhanh hơn
		yOffset += (targetYOffset - yOffset) * smoothing
	}
	
	func drawNoteLayer(index: Int, note: PracticeNoteData) {
		// 🔹 Lấy currentTime từ viewModel
		guard let viewModel = viewModel else { return }
		
		// Độ dài note theo duration
		let noteDuration = note.duration
		let noteWidth = CGFloat(noteDuration) * pixelsPerSecond
		
		// 🔹 Tính x position
		// Logic: x = (note.startTime - currentTime) * pixelsPerSecond + cursorScreenX
		// Khi currentTime == note.startTime ⇒ x = cursorScreenX (đầu note chạm cursor)
		// note.startTime giữ nguyên từ ticks (không normalize)
		let currentTime = viewModel.getRecorderPosition()
		let timeDiff = note.startTime - currentTime
		let noteX = CGFloat(timeDiff) * pixelsPerSecond + cursorScreenX
		
		// Tính y position (có tính yOffset để di chuyển view khi note xa center)
		let midiDifference = note.midi - firstNoteMidi
		let noteY = centerY - CGFloat(midiDifference) * scaledNoteHeight + yOffset
		
		// Tính noteInOctave để chọn màu
		let noteInOctave = note.midi % 12
		let baseColor = noteInOctave.isEven 
			? ColorDefine.purple9364FF.uiColor.cgColor
			: ColorDefine.purple5228CF.uiColor.cgColor
		
		// 🔹 Dùng smoothedCursorY từ Cursor extension (giống như cursor được vẽ)
		// Cursor Y thực tế = smoothedCursorY + yOffset (từ updateCursorLayerOnly)
		// Cursor frame: CGRect(x: cursorX - 13, y: cursorY, width: 26, height: 26)
		let cursorY = smoothedCursorY + yOffset
		let cursorMinY = cursorY
		let cursorMaxY = cursorY + 26
		
		// Y MATCH - Kiểm tra cursor Y có đi qua note không
		let noteMinY = noteY
		let noteMaxY = noteY + noteHeight
		let isCursorYOverNote = cursorMaxY >= noteMinY && cursorMinY <= noteMaxY
		
		// X MATCH - Kiểm tra cursor X có đè lên note không
		let noteMinX = noteX
		let noteMaxX = noteMinX + noteWidth
		let isCursorXOverNote = cursorScreenX >= noteMinX && cursorScreenX <= noteMaxX
		
		// Chỉ highlight khi cursor thực sự đè lên note cả X và Y
		let shouldHighlight = isCursorYOverNote && isCursorXOverNote
		
		// Highlight width - chỉ tính khi cursor đè lên note
		let highlightWidth: CGFloat = shouldHighlight ? max(0, min(cursorScreenX - noteMinX, noteWidth)) : 0

		// 🔍 Log để so sánh cursor với note (chỉ log khi note gần cursor hoặc đang active)
		let noteEndTime = note.startTime + note.duration
	
		// Gửi % scoring
		if shouldHighlight {
			let percent = Double(highlightWidth / noteWidth)
			PracticeScoreManager.shared.updateProgress(noteIndex: index, percent: percent)
		}
		
		// Tạo base note layer
		let noteLayer = CALayer()
		noteLayer.frame = CGRect(x: noteX, y: noteY, width: noteWidth, height: noteHeight)
		noteLayer.backgroundColor = baseColor
		noteLayer.cornerRadius = 6
		notesLayer.addSublayer(noteLayer)
		
		// Vẽ highlight nếu cần (noteY cũng có yOffset)
		if highlightWidth > 0 {
			let highlightLayer = CAGradientLayer()
			highlightLayer.frame = CGRect(x: noteX, y: noteY, width: highlightWidth, height: noteHeight)
			highlightLayer.colors = [
				ColorDefine.cyan4FF3FF.uiColor.cgColor,
				ColorDefine.cyan4FF3FF.uiColor.withAlphaComponent(0.6).cgColor
			]
			highlightLayer.startPoint = CGPoint(x: 0, y: 0.5)
			highlightLayer.endPoint = CGPoint(x: 1, y: 0.5)
			highlightLayer.cornerRadius = 6
			notesLayer.addSublayer(highlightLayer)
		}
	}
}
