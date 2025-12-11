import UIKit
import SwiftUI

// MARK: - Beat Animation State
struct BeatAnimState {
    let startTime: CFTimeInterval
    let duration: CFTimeInterval = 0.2
    let startSize: CGSize // Lưu start size để không bị ảnh hưởng bởi scroll
}

// MARK: - Rhythm Visualization UIView với CALayer
class RhythmVisualizationUIView: UIView {
    // Layers
    let beatsLayer = CALayer()
    let userBeatsLayer = CALayer()
    let measureLinesLayer = CALayer()
    let cursorLayer = CALayer()
    let numbersLayer = CALayer()
    
    // ViewModel để lấy dữ liệu
    weak var viewModel: RhythmDetailViewModel?
    
    // Data
    var measures: [Measure] = []
    var userBeats: [UserBeat] = []
    var scrollOffset: CGFloat = 0
    var beatSpacing: CGFloat = 86.w
    
    // DisplayLink để update animation và scrollOffset
    private var displayLink: CADisplayLink?
    private var startTime: Date?
    private var lastUpdateTime: CFTimeInterval = 0
    
    var userBeatLayers: [UUID: CALayer] = [:] // UserBeat layer
    var animationLayers: [UUID: CAShapeLayer] = [:] // Animation shape layer (con của userBeatLayer)
    var activeAnimations: [UUID: BeatAnimState] = [:] // Track animation state để manual update
    var animatedUserBeatIds: Set<UUID> = [] // Track userBeat đã được animate để không tạo lại
    var measureLineLayers: [Int: CALayer] = [:] // Cache measure line layers để tránh vẽ lại
    var cachedMeasuresCount: Int = 0 // Track số lượng measures để biết khi nào cần vẽ lại
    
    // Constants
    let baseOffset: CGFloat = 84.w - 8.w
    let animationColor: CGColor = ColorDefine.blue19A4FA.uiColor.cgColor
    var cursorX: CGFloat {
        return baseOffset + beatWidth / 2
    }
    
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
        layer.addSublayer(beatsLayer)
        layer.addSublayer(userBeatsLayer)
        layer.addSublayer(measureLinesLayer)
        layer.addSublayer(numbersLayer)
        layer.addSublayer(cursorLayer) // Cursor layer trên cùng
        
        // Đảm bảo cursor layer hiển thị trên cùng
        cursorLayer.zPosition = 1000
        userBeatsLayer.zPosition = 500
        
        // Disable implicit animations cho các container layers
        beatsLayer.actions = ["position": NSNull(), "bounds": NSNull(), "frame": NSNull()]
        userBeatsLayer.actions = ["position": NSNull(), "bounds": NSNull(), "frame": NSNull()]
        measureLinesLayer.actions = ["position": NSNull(), "bounds": NSNull(), "frame": NSNull()]
        numbersLayer.actions = ["position": NSNull(), "bounds": NSNull(), "frame": NSNull()]
        cursorLayer.actions = ["position": NSNull(), "bounds": NSNull(), "frame": NSNull()]
        
        setupDisplayLink()
    }
    
    private func setupDisplayLink() {
        displayLink = CADisplayLink(target: self, selector: #selector(updateVisualization))
        displayLink?.add(to: .main, forMode: .common)
    }
    
    @objc
    private func updateVisualization() {
        guard let viewModel = viewModel else { return }
        
        // Cập nhật dữ liệu từ viewModel
        measures = viewModel.measures
        userBeats = viewModel.userBeats
        beatSpacing = viewModel.beatSpacing
        
        // Tăng scrollOffset theo displayLink nếu đang chạy
        if viewModel.phase == .start {
            // Khởi tạo startTime nếu chưa có hoặc reset nếu viewModel.startTime thay đổi
            if startTime == nil {
                startTime = viewModel.startTime ?? Date()
                lastUpdateTime = CACurrentMediaTime()
            } else if let vmStartTime = viewModel.startTime, startTime != vmStartTime {
                // Reset nếu viewModel.startTime thay đổi
                startTime = vmStartTime
                lastUpdateTime = CACurrentMediaTime()
            }
            
            // Tính elapsed time
            guard let startTime = startTime else { return }
            let elapsedTime = Date().timeIntervalSince(startTime)
            
            // Tăng scrollOffset
            let newOffset = CGFloat(elapsedTime) * viewModel.pixelsPerSecond
            viewModel.scrollOffset = newOffset
            let targetStopOffset = calculateTargetStopOffset()
            if let target = targetStopOffset, newOffset >= target {
                viewModel.handleFinish()
            } else {
                scrollOffset = newOffset
                
                // Gọi processTimerTick mỗi frame
                processTimerTick(elapsedTime: elapsedTime)
                
                updateUserBeatsLayerPosition()
                updateBeatsLayerPosition()
                updateMeasureLinesLayerPosition()
                updateNumbersLayerPosition()
                updateUserBeatPositions()
                
                // Update manual animations mỗi frame
                updateManualAnimations()
            }
        } else {
            // Reset khi không chạy (phase = .ready, .retry, .completed)
            startTime = nil
            scrollOffset = viewModel.scrollOffset
            
            // Reset animation states khi phase thay đổi
            if viewModel.phase == .ready || viewModel.phase == .retry {
                // Xóa tất cả userBeat layers
                for (_, layer) in userBeatLayers {
                    layer.removeFromSuperlayer()
                }
                userBeatLayers.removeAll()
                // Xóa tất cả animation layers (wrapper layers)
                for (_, shape) in animationLayers {
                    shape.removeFromSuperlayer()
                }
                animationLayers.removeAll()
                activeAnimations.removeAll()
                animatedUserBeatIds.removeAll()
                // Reset measure lines cache để vẽ lại
                measureLineLayers.values.forEach { $0.removeFromSuperlayer() }
                measureLineLayers.removeAll()
                cachedMeasuresCount = 0
            }
            renderAll()
        }
    }
    
    private func calculateTargetStopOffset() -> CGFloat? {
        guard !measures.isEmpty else { return nil }
        
        // 1. Tọa độ X tuyệt đối của Vạch Chia Nhịp Cuối cùng (X_Target)
        // Hàm này trả về vị trí X của line cuối cùng: baseOffset + Total Width - 5.w
        let finalLineOffset = calculateLinePosition(for: measures.count)
        
        // 2. Tọa độ X tuyệt đối của Tâm Con Trỏ (X_Cursor)
        // cursorX = baseOffset + beatWidth / 2
        let cursorXPosition = cursorX // Sử dụng thuộc tính đã tính
        
        // 3. Tính Scroll Offset Dừng Chính Xác
        // TargetScrollOffset = X_Vạch_Cuối (Absolute) - X_Cursor (Absolute)
        // Logic này triệt tiêu baseOffset và chỉ còn lại phần Total Width - 5.w - (beatWidth / 2)
        let targetScrollOffset = finalLineOffset - cursorXPosition
        
        return targetScrollOffset + 5.w
    }
    
    private func processTimerTick(elapsedTime: TimeInterval) {
        guard let viewModel = viewModel else { return }
        
        // Play beat nếu cần
        viewModel.processTimerTick(elapsedTime: elapsedTime)
        
        // Check missed beats
        viewModel.checkMissedBeats(currentOffset: scrollOffset)
    }
    
    private func cleanupResources() {
        // Invalidate displayLink
        displayLink?.invalidate()
        displayLink = nil
        
        // Remove tất cả layers khỏi superlayer
        animationLayers.values.forEach { $0.removeFromSuperlayer() }
        userBeatLayers.values.forEach { $0.removeFromSuperlayer() }
        measureLineLayers.values.forEach { $0.removeFromSuperlayer() }
        
        // Clear dictionaries
        animationLayers.removeAll()
        userBeatLayers.removeAll()
        activeAnimations.removeAll()
        animatedUserBeatIds.removeAll()
        measureLineLayers.removeAll()
        
        // Clear data
        measures.removeAll()
        userBeats.removeAll()
        scrollOffset = 0
        beatSpacing = 86.w
        startTime = nil
        lastUpdateTime = 0
        cachedMeasuresCount = 0
        
        // Clear viewModel reference
        viewModel = nil
    }
    
    override func willMove(toSuperview newSuperview: UIView?) {
        super.willMove(toSuperview: newSuperview)
        if newSuperview == nil {
            cleanupResources()
        }
    }
    
    deinit {
        // Invalidate displayLink
        displayLink?.invalidate()
        displayLink = nil
        
        // Remove tất cả layers khỏi superlayer
        animationLayers.values.forEach { $0.removeFromSuperlayer() }
        userBeatLayers.values.forEach { $0.removeFromSuperlayer() }
        measureLineLayers.values.forEach { $0.removeFromSuperlayer() }
        
        // Clear dictionaries
        animationLayers.removeAll()
        userBeatLayers.removeAll()
        activeAnimations.removeAll()
        animatedUserBeatIds.removeAll()
        measureLineLayers.removeAll()
        
        // Clear data
        measures.removeAll()
        userBeats.removeAll()
        scrollOffset = 0
        beatSpacing = 86.w
        startTime = nil
        lastUpdateTime = 0
        cachedMeasuresCount = 0
        
        // Clear viewModel reference
        viewModel = nil
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        // Disable actions khi update frame của container layers để tránh implicit animation
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        // Các lớp cha sẽ được dịch chuyển theo scrollOffset trong updateVisualization
        // Không set frame = bounds ở đây để giữ nguyên scrollOffset
        beatsLayer.frame = CGRect(
            x: -scrollOffset,
            y: bounds.origin.y,
            width: bounds.width + scrollOffset,
            height: bounds.height
        )
        userBeatsLayer.frame = CGRect(
            x: -scrollOffset,
            y: bounds.origin.y,
            width: bounds.width + scrollOffset,
            height: bounds.height
        )
        measureLinesLayer.frame = CGRect(
            x: -scrollOffset,
            y: bounds.origin.y,
            width: bounds.width + scrollOffset,
            height: bounds.height
        )
        numbersLayer.frame = CGRect(
            x: -scrollOffset,
            y: bounds.origin.y,
            width: bounds.width + scrollOffset,
            height: bounds.height
        )
        // cursorLayer cố định trên màn hình, không dịch chuyển
        cursorLayer.frame = bounds
        CATransaction.commit()
        renderAll()
    }
    
    func update(
        viewModel: RhythmDetailViewModel
    ) {
        self.viewModel = viewModel
        self.measures = viewModel.measures
        self.userBeats = viewModel.userBeats
        self.scrollOffset = viewModel.scrollOffset
        self.beatSpacing = viewModel.beatSpacing
        renderAll()
    }
    
    private func renderAll() {
        guard bounds.width > 0 && bounds.height > 0 else { return }
        
        // Disable actions cho toàn bộ render để tránh implicit animations
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        
        // Xóa các layer cũ (trừ userBeat layers đang tồn tại để tránh nháy)
        beatsLayer.sublayers?.forEach { $0.removeFromSuperlayer() }
        // Chỉ xóa các layer không phải userBeat layer và animation wrapper layer
        userBeatsLayer.sublayers?.forEach { layer in
            let isUserBeatLayer = userBeatLayers.values.contains { $0 == layer }
            // Kiểm tra xem layer có phải là animation shape layer không
            let isAnimationLayer = animationLayers.values.contains { $0 == layer }
            if !isUserBeatLayer && !isAnimationLayer {
                layer.removeFromSuperlayer()
            }
        }
        cursorLayer.sublayers?.forEach { $0.removeFromSuperlayer() }
        numbersLayer.sublayers?.forEach { $0.removeFromSuperlayer() }
        
        // Xóa userBeat layers của các userBeat không còn tồn tại
        let currentIds = Set(userBeats.map { $0.id })
        let removedIds = Set(userBeatLayers.keys).subtracting(currentIds)
        for id in removedIds {
            userBeatLayers[id]?.removeFromSuperlayer()
            userBeatLayers.removeValue(forKey: id)
        }
        
        // Vẽ các thành phần
        drawBeats()
        drawUserBeats()
        updateMeasureLines() // Chỉ cập nhật position, không vẽ lại
        drawCursor()
        drawNumbers()

        updateManualAnimations()
        CATransaction.commit()
    }
}

// MARK: - UIView Representable
struct RhythmVisualizationUIViewRepresentable: UIViewRepresentable {
    @ObservedObject var viewModel: RhythmDetailViewModel
    
    func makeUIView(context: Context) -> RhythmVisualizationUIView {
        let view = RhythmVisualizationUIView()
        return view
    }
    
    func updateUIView(_ uiView: RhythmVisualizationUIView, context: Context) {
        uiView.update(viewModel: viewModel)
    }
}
