import UIKit

// MARK: - Flying Notes Extension
extension MIDIVisualizationUIView {
	func spawnFlyingNote() {
		guard let noteImage = noteImage,
			  let viewModel = viewModel else { return }
		
		let cursorPosition = calculateCursorPositionForFlyingNote()
		let animationProperties = createFlyingNoteAnimationProperties()
		
		let noteLayer = createMainFlyingNoteLayer(
			noteImage: noteImage,
			cursorX: cursorPosition.x,
			cursorY: cursorPosition.y,
			properties: animationProperties
		)
		flyingNotesLayer.addSublayer(noteLayer)
		
		let trailParams = TrailLayerParams(
			noteImage: noteImage,
			noteLayer: noteLayer,
			cursorX: cursorPosition.x,
			cursorY: cursorPosition.y,
			endX: animationProperties.endX,
			endY: animationProperties.endY,
			initialRotation: animationProperties.initialRotation
		)
		createTrailLayers(params: trailParams)
	}
	
	func calculateCursorPositionForFlyingNote() -> (x: CGFloat, y: CGFloat) {
		guard let viewModel = viewModel else { return (cursorScreenX, centerY) }
		
		let cursorMidi = viewModel.cursorMidi
		let cursorX = cursorScreenX
		let minMIDI = midiRangeAbsolute?.min ?? (notes.map { $0.midi }.min() ?? firstNoteMidi)
		let maxMIDI = midiRangeAbsolute?.max ?? (notes.map { $0.midi }.max() ?? firstNoteMidi)
		let cursorMidiValue = Int(cursorMidi.rounded())
		
		let calculatedCursorY: CGFloat
		if cursorMidiValue >= minMIDI - 9 && cursorMidiValue <= maxMIDI + 9 {
			let midiDifference = cursorMidiValue - firstNoteMidi
			calculatedCursorY = centerY - CGFloat(midiDifference) * scaledNoteHeight
		} else {
			calculatedCursorY = centerY
		}
		
		let cursorY = calculatedCursorY + scaledNoteHeight / 2 - 13 + yOffset
		return (x: cursorX, y: cursorY)
	}
	
	func createFlyingNoteAnimationProperties() -> FlyingNoteAnimationProperties {
		let size = CGFloat.random(in: 20...29)
		let degree = Double.random(in: 100...170)
		let angle = CGFloat(degree * .pi / 180)
		let initialRotation = CGFloat.random(in: -15...15)
		let distance: CGFloat = 100
		let cursorX = cursorScreenX
		let cursorY = centerY
		let endX = cursorX + cos(angle) * distance
		let endY = cursorY + sin(angle) * distance * 0.7
		return FlyingNoteAnimationProperties(
			size: size,
			angle: angle,
			initialRotation: initialRotation,
			endX: endX,
			endY: endY
		)
	}
	
	func createMainFlyingNoteLayer(
		noteImage: UIImage,
		cursorX: CGFloat,
		cursorY: CGFloat,
		properties: FlyingNoteAnimationProperties
	) -> CALayer {
		let noteLayer = CALayer()
		noteLayer.frame = CGRect(
			x: cursorX - properties.size / 2,
			y: cursorY - properties.size / 2,
			width: properties.size,
			height: properties.size
		)
		noteLayer.contents = noteImage.cgImage
		noteLayer.contentsGravity = .resizeAspect
		noteLayer.opacity = 1.0
		
		let animations = createFlyingNoteAnimations(
			cursorX: cursorX,
			cursorY: cursorY,
			endX: properties.endX,
			endY: properties.endY,
			initialRotation: properties.initialRotation
		)
		noteLayer.add(animations, forKey: "flying")
		
		DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak noteLayer] in
			noteLayer?.removeFromSuperlayer()
		}
		
		return noteLayer
	}
	
	func createFlyingNoteAnimations(
		cursorX: CGFloat,
		cursorY: CGFloat,
		endX: CGFloat,
		endY: CGFloat,
		initialRotation: CGFloat
	) -> CAAnimationGroup {
		let positionAnim = CABasicAnimation(keyPath: "position")
		positionAnim.fromValue = CGPoint(x: cursorX, y: cursorY)
		positionAnim.toValue = CGPoint(x: endX, y: endY)
		positionAnim.duration = 1.0
		positionAnim.timingFunction = CAMediaTimingFunction(name: .easeOut)
		
		let rotationAnim = CABasicAnimation(keyPath: "transform.rotation.z")
		rotationAnim.fromValue = initialRotation * .pi / 180
		rotationAnim.toValue = (initialRotation + 45) * .pi / 180
		rotationAnim.duration = 1.0
		
		let scaleAnim = CABasicAnimation(keyPath: "transform.scale")
		scaleAnim.fromValue = 1.0
		scaleAnim.toValue = 0.3
		scaleAnim.duration = 1.0
		
		let opacityAnim = CABasicAnimation(keyPath: "opacity")
		opacityAnim.fromValue = 1.0
		opacityAnim.toValue = 0.0
		opacityAnim.duration = 1.0
		
		let group = CAAnimationGroup()
		group.animations = [positionAnim, rotationAnim, scaleAnim, opacityAnim]
		group.duration = 1.0
		group.fillMode = .forwards
		group.isRemovedOnCompletion = false
		return group
	}
	
	func createTrailLayers(params: TrailLayerParams) {
		for (index, opacityMultiplier) in [0.3, 0.15].enumerated() {
			let trailLayer = CALayer()
			trailLayer.frame = params.noteLayer.frame
			trailLayer.contents = params.noteImage.cgImage
			trailLayer.contentsGravity = .resizeAspect
			trailLayer.opacity = Float(opacityMultiplier)
			
			let animationParams = TrailAnimationParams(
				cursorX: params.cursorX,
				cursorY: params.cursorY,
				endX: params.endX,
				endY: params.endY,
				index: index,
				initialRotation: params.initialRotation,
				opacityMultiplier: opacityMultiplier
			)
			let trailAnimations = createTrailAnimations(params: animationParams)
			trailLayer.add(trailAnimations, forKey: "trail")
			
			DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak trailLayer] in
				trailLayer?.removeFromSuperlayer()
			}
			
			flyingNotesLayer.addSublayer(trailLayer)
		}
	}
	
	func createTrailAnimations(params: TrailAnimationParams) -> CAAnimationGroup {
		let trailPositionAnim = CABasicAnimation(keyPath: "position")
		trailPositionAnim.fromValue = CGPoint(x: params.cursorX, y: params.cursorY)
		trailPositionAnim.toValue = CGPoint(
			x: params.endX * (0.85 - CGFloat(params.index) * 0.2),
			y: params.endY * (0.85 - CGFloat(params.index) * 0.2)
		)
		trailPositionAnim.duration = 1.0
		trailPositionAnim.timingFunction = CAMediaTimingFunction(name: .easeOut)
		
		let trailRotationAnim = CABasicAnimation(keyPath: "transform.rotation.z")
		trailRotationAnim.fromValue = params.initialRotation * .pi / 180
		trailRotationAnim.toValue = (params.initialRotation + 45) * .pi / 180
		trailRotationAnim.duration = 1.0
		
		let trailScaleAnim = CABasicAnimation(keyPath: "transform.scale")
		trailScaleAnim.fromValue = 1.0
		trailScaleAnim.toValue = 0.3
		trailScaleAnim.duration = 1.0
		
		let trailOpacityAnim = CABasicAnimation(keyPath: "opacity")
		trailOpacityAnim.fromValue = params.opacityMultiplier
		trailOpacityAnim.toValue = 0.0
		trailOpacityAnim.duration = 1.0
		
		let trailGroup = CAAnimationGroup()
		trailGroup.animations = [trailPositionAnim, trailRotationAnim, trailScaleAnim, trailOpacityAnim]
		trailGroup.duration = 1.0
		trailGroup.fillMode = .forwards
		trailGroup.isRemovedOnCompletion = false
		return trailGroup
	}
	
	func cleanupFlyingNotes() {
		guard let sublayers = flyingNotesLayer.sublayers else { return }
		
		for layer in sublayers where layer.opacity <= 0.01 {
			layer.removeFromSuperlayer()
		}
	}
}
