import SwiftUI
import UIKit

// MARK: - Visualization Configuration
struct VisualizationConfig {
	let cursorScreenX: CGFloat
	let noteHeight: CGFloat
	let pixelsPerSecond: CGFloat
	let firstNoteMidi: Int
	let centerY: CGFloat
	let scaledNoteHeight: CGFloat
}

// MARK: - Animation Properties
struct FlyingNoteAnimationProperties {
	let size: CGFloat
	let angle: CGFloat
	let initialRotation: CGFloat
	let endX: CGFloat
	let endY: CGFloat
}

struct TrailLayerParams {
	let noteImage: UIImage
	let noteLayer: CALayer
	let cursorX: CGFloat
	let cursorY: CGFloat
	let endX: CGFloat
	let endY: CGFloat
	let initialRotation: CGFloat
}

struct TrailAnimationParams {
	let cursorX: CGFloat
	let cursorY: CGFloat
	let endX: CGFloat
	let endY: CGFloat
	let index: Int
	let initialRotation: CGFloat
	let opacityMultiplier: Double
}

// MARK: - MIDI Visualization UIView với CALayer
class MIDIVisualizationUIView: UIView {
	let notesLayer = CALayer()
	let cursorLayer = CALayer()
	let flyingNotesLayer = CALayer()
	
	// 🔹 ViewModel để lấy dữ liệu trực tiếp
	weak var viewModel: PracticeDetailViewModel?
	
	var notes: [PracticeNoteData] = []
	var cursorScreenX: CGFloat = 97
	var noteHeight: CGFloat = 34
	var pixelsPerSecond: CGFloat = 200  // Sẽ được set từ config
	var firstNoteMidi: Int = 0
	var centerY: CGFloat = 0
	var scaledNoteHeight: CGFloat = 34
	
	// 🔹 MIDI range từ viewModel (tuyệt đối, không quy về %12)
	var midiRangeAbsolute: (min: Int, max: Int)?
	
	private var displayLink: CADisplayLink?  // 🔹 DisplayLink chung cho flying notes và cursor smoothing
	private var lastSpawnTime: CFTimeInterval = 0
	var noteImage: UIImage?
	
	// Offset để di chuyển view khi note xa trung tâm
	var yOffset: CGFloat = 0
	var targetYOffset: CGFloat = 0 // Offset mong muốn (để snap)
	
	// 🔹 Smoothing cho cursor để di chuyển mượt mà
	var smoothedCursorY: CGFloat = 0
	var targetCursorY: CGFloat = 0
	
	override init(frame: CGRect) {
		super.init(frame: frame)
		setupLayers()
	}
	
	@available(*, unavailable)
	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
	
	private func setupLayers() {
		backgroundColor = .clear
		layer.addSublayer(notesLayer)
		layer.addSublayer(flyingNotesLayer)
		layer.addSublayer(cursorLayer)
		
		// Load note image
		noteImage = Img.icMusicNoteAnimation.uiImage
		
		// Setup display link chung cho animation và cursor smoothing
		setupDisplayLink()
	}
	
	@objc
	private func handleCurrentTimeUpdate(_ notification: Notification) {
		// 🔹 Không cần lưu currentTime nữa, sẽ lấy trực tiếp từ viewModel trong updateAnimations
		// Chỉ cần trigger render lại
		updateVisualization()
	}
	
	private func setupDisplayLink() {
		displayLink = CADisplayLink(target: self, selector: #selector(updateAnimations))
		displayLink?.add(to: .main, forMode: .common)
		lastSpawnTime = CACurrentMediaTime()
	}
	
	/// 🔹 Update tất cả animations: flying notes và cursor smoothing
	@objc
	private func updateAnimations() {
		guard let viewModel = viewModel else { return }
		
        let currentTime = CACurrentMediaTime()
        if !viewModel.isPracticePlaying {
            viewModel.cursorMidi = 0
        }
        // 1. Update flying notes
        if currentTime - lastSpawnTime >= 0.35 {
            spawnFlyingNote()
            lastSpawnTime = currentTime
        }
        cleanupFlyingNotes()
        
        // 2. 🔹 Lấy dữ liệu mới nhất từ viewModel
        notes = viewModel.midiNotes
        updateTargetCursorY()
        
        // 3. Update cursor với smoothing (mỗi frame)
        updateCursorLayerOnly()
        
        // 4. Update visualization với currentTime từ viewModel
        updateVisualization()
	}
	
	override func willMove(toSuperview newSuperview: UIView?) {
		super.willMove(toSuperview: newSuperview)
		// 🔹 Hủy displayLink khi view bị remove khỏi superview
		if newSuperview == nil {
			displayLink?.invalidate()
			displayLink = nil
		}
	}
	
	deinit {
		displayLink?.invalidate()
		displayLink = nil
	}
	
	override func layoutSubviews() {
		super.layoutSubviews()
		notesLayer.frame = bounds
		flyingNotesLayer.frame = bounds
		cursorLayer.frame = bounds
		// Cập nhật centerY khi layout thay đổi
		if bounds.height > 0 {
			centerY = (bounds.height - noteHeight) / 2
		}
		updateVisualization()
	}
	
	func update(
		viewModel: PracticeDetailViewModel,
		config: VisualizationConfig
	) {
		// 🔹 Lưu viewModel để lấy dữ liệu trực tiếp trong CADisplayLink
		self.viewModel = viewModel
		self.notes = viewModel.midiNotes
		self.cursorScreenX = config.cursorScreenX
		self.noteHeight = config.noteHeight
		self.pixelsPerSecond = config.pixelsPerSecond
		self.firstNoteMidi = config.firstNoteMidi
		self.centerY = config.centerY
		self.scaledNoteHeight = config.scaledNoteHeight
		
		// 🔹 Cập nhật midiRangeAbsolute từ viewModel
		self.midiRangeAbsolute = viewModel.midiRangeAbsolute
		
		updateVisualization()
	}
	
	private func updateVisualization() {
		guard bounds.width > 0 && bounds.height > 0 else { return }
		
		// Tính toán offset để đưa note vào giữa nếu quá xa
		calculateYOffset()
		
		// Xóa các layer cũ
		notesLayer.sublayers?.forEach { $0.removeFromSuperlayer() }
		
		// Vẽ notes (yOffset sẽ được tính trong drawNoteLayer)
		for (index, note) in notes.enumerated() {
			drawNoteLayer(index: index, note: note)
		}
		
		// 🔹 Chỉ update targetCursorY, cursor sẽ được vẽ bởi cursorDisplayLink với smoothing
		updateTargetCursorY()
	}
}

// MARK: - UIView Representable
struct MIDIVisualizationUIViewRepresentable: UIViewRepresentable {
	let viewModel: PracticeDetailViewModel
	
	private let noteHeight: CGFloat = 34

	func makeUIView(context: Context) -> MIDIVisualizationUIView {
		let view = MIDIVisualizationUIView()
		return view
	}
	
	func updateUIView(_ uiView: MIDIVisualizationUIView, context: Context) {
		let cursorScreenX: CGFloat = 97
		let pixelsPerSecond: CGFloat = 200  // Thống nhất với MIDIVisualizationUIView
		let scaledNoteHeight = noteHeight
		let firstNoteMidi = viewModel.midiNotes.first?.midi ?? 0
		
		let centerY = (uiView.bounds.height > 0)
			? (uiView.bounds.height - noteHeight) / 2
			: 0
		
		let config = VisualizationConfig(
			cursorScreenX: cursorScreenX,
			noteHeight: noteHeight,
			pixelsPerSecond: pixelsPerSecond,
			firstNoteMidi: firstNoteMidi,
			centerY: centerY,
			scaledNoteHeight: scaledNoteHeight
		)
		
		// 🔹 Truyền viewModel vào để lấy dữ liệu trực tiếp trong CADisplayLink
		uiView.update(
			viewModel: viewModel,
			config: config
		)
	}
}

// MARK: - SwiftUI View
struct MIDIVisualizationView: View {
	let viewModel: PracticeDetailViewModel
	
	var body: some View {
		GeometryReader { geo in
			MIDIVisualizationUIViewRepresentable(
				viewModel: viewModel
			)
			.frame(width: geo.size.width, height: geo.size.height)
		}
	}
}

extension Int {
	var isEven: Bool { self.isMultiple(of: 2) }
}

// Helper function để lấy tên note từ MIDI number
private func getNoteName(from midi: Int) -> String {
	let noteNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
	let noteIndex = midi % 12
	let octave = (midi / 12) - 1
	return "\(noteNames[noteIndex])\(octave)"
}
