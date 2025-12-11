import SwiftUI

struct MusicNoteView: View {

	@State  var notes: [FlyingNote] = [
		FlyingNote(delay: 0.0),
		FlyingNote(delay: 0.25),
		FlyingNote(delay: 0.50)
	]

	private let timer = Timer.publish(every: 0.016, on: .main, in: .common).autoconnect()

	var body: some View {
		ZStack {

			ForEach(notes.indices, id: \.self) { index in
				let note = notes[index]

				// MAIN NOTE
				Img.icMusicNoteAnimation.image
					.resizable()
					.frame(width: note.size, height: note.size)
					.rotationEffect(.degrees(note.rotate))
					.opacity(note.opacity)
					.offset(x: note.positionX, y: note.positionY)

				// ─── MOTION BLUR (FAKE TRAIL) ───
				Img.icMusicNoteAnimation.image
					.resizable()
					.frame(width: note.size, height: note.size)
					.rotationEffect(.degrees(note.rotate))
					.opacity(note.opacity * 0.30)
					.offset(x: note.positionX * 0.85, y: note.positionY * 0.85)

				Img.icMusicNoteAnimation.image
					.resizable()
					.frame(width: note.size, height: note.size)
					.rotationEffect(.degrees(note.rotate))
					.opacity(note.opacity * 0.15)
					.offset(x: note.positionX * 0.65, y: note.positionY * 0.65)
			}

			// Main circle - vẽ bằng code theo design spec
			// Width: 26px, Height: 26px, Color: #EB26FF
			// Drop shadow: X: 0, Y: 0, Blur: 8, Spread: 0, Color: #EB26FF opacity 70%
			Circle()
				.fill(ColorDefine.pinkEB26FF.color)
				.frame(width: 26, height: 26)
				.shadow(color: ColorDefine.pinkEB26FF.color.opacity(0.7), radius: 8, x: 0, y: 0)
		}
		.onAppear { startAll() }
		.onReceive(timer) { _ in updateAll() }
	}

	private func startAll() {
		for index in notes.indices {
			notes[index].resetWithDelay()
		}
	}

	private func updateAll() {
		for index in notes.indices {
			notes[index].update()
		}
	}
}

struct FlyingNote {

	// current animation states
	var positionX: CGFloat = 0
	var positionY: CGFloat = 0
	var opacity: Double = 0
	var rotate: Double = 0

	// random profile
	var size: CGFloat = CGFloat.random(in: 22...32)
	var speed: CGFloat = 0.9
	var angle: CGFloat = 0
	var waveAmp: CGFloat = 0
	var waveSpeed: CGFloat = 0

	// delay before spawning → giúp không bị chồng
	let delay: Double
	var spawnTimer: Double = 0

	// reset with delay
	mutating func resetWithDelay() {
		positionX = 0
		positionY = 0
		opacity = 0
		spawnTimer = delay * 60 // convert seconds → frame ticks

		speed = CGFloat.random(in: 0.8...1.6)   // perceptually slower
		size = CGFloat.random(in: 20...29)

		// backward cone 160°–220°
		let degree = Double.random(in: 100...170)
		angle = CGFloat(degree * .pi / 180)

		// wave movement
		waveAmp = CGFloat.random(in: 4...10)
		waveSpeed = CGFloat.random(in: 0.04...0.08)

		rotate = Double.random(in: -15...15)
	}

	mutating func update() {
		// waiting for its turn to spawn
		if spawnTimer > 0 {
			spawnTimer -= 1
			return
		}

		// ACTIVATE
		if opacity == 0 {
			opacity = 1.0
		}

		// main move
		positionX += cos(angle) * speed
		positionY += sin(angle) * speed * 0.7

		// wave (curve)
		positionY += sin(positionX * waveSpeed) * waveAmp

		// rotate slowly while flying
		rotate += 0.3

		// fade
		opacity -= 0.010

		// reset
		if opacity <= 0 {
			resetWithDelay()
		}
	}
}

struct MusicNoteContainer: View {
	var body: some View {
		MusicNoteView()
	}
}
