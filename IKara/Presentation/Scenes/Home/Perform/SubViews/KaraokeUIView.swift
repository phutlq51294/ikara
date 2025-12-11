//
//  KaraokeUIView.swift
//  IKara
//
//  Optimized 60 FPS version by ChatGPT
//

import UIKit
import SwiftUI

final class KaraokeUIView: UIView {
    
    // MARK: - Layers
    private let notesContainerLayer = CALayer()
    private let playheadLayer = CALayer()
    
    // MARK: - Data
    private var notes: [Note] = []
    private var hitInfos: [UUID: HitInfo] = [:]
    
    private var currentTime: TimeInterval = 0
    
    private var pixelsPerSecond: CGFloat = 200
    private var playheadX: CGFloat = 0
    private var pitchMin: Int = 40
    private var pitchMax: Int = 80
    let blueCGColor = ColorDefine.blue19A4FA.uiColor.cgColor
    
    // MARK: - Computed
    private var noteHeight: CGFloat {
        guard pitchMax > pitchMin else { return 1 }
        return bounds.height / CGFloat(pitchMax - pitchMin)
    }
    
    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = true
        setupLayers()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Setup
extension KaraokeUIView {
    private func setupLayers() {
        layer.addSublayer(notesContainerLayer)
        layer.addSublayer(playheadLayer)
        playheadLayer.backgroundColor = UIColor.clear.cgColor
    }
}

// MARK: - Public Update API
extension KaraokeUIView {
    func update(state: KaraokeState) {
        // NOTES CHANGED?
        if notes.isEmpty {
            notes = state.notes
            pitchMin = state.pitchMin
            pitchMax = state.pitchMax
            playheadX = state.playheadX
            pixelsPerSecond = state.pixelsPerSecond
            rebuildNotes()
            
            if !state.notes.isEmpty {
                playheadLayer.backgroundColor = ColorDefine.blue19A4FA.uiColor.cgColor
            }
        }
        
        // HIT INFO CHANGE
        if hitInfos != state.hitInfos {
            hitInfos = state.hitInfos
            updateHitLayers()
        }
        
        // TIME - currentTime đã được tính toán từ ViewModel
        // Update khi thời gian thay đổi (chỉ cho phép tiến về trước)
        if state.currentTime > currentTime {
            currentTime = state.currentTime
            updateContainerOffset()
        } else if state.currentTime == 0 && currentTime > 0 {
            // Xử lý restart: khi currentTime về 0 từ giá trị > 0
            currentTime = 0
            updateContainerOffset()
        }
    }
}

// MARK: - Build Notes (chỉ 1 lần duy nhất)
extension KaraokeUIView {
    
    private func rebuildNotes() {
        notesContainerLayer.sublayers?.removeAll()
        
        for note in notes {
            notesContainerLayer.addSublayer(makeNoteLayer(for: note))
        }
        
        updatePlayhead()
    }
    
    private func makeNoteLayer(for note: Note) -> CALayer {
        let noteLayer = CALayer()
        
        let bg = CALayer()
        bg.cornerRadius = noteHeight / 2
        bg.backgroundColor = UIColor.white.withAlphaComponent(0.5).cgColor
        bg.frame = CGRect(
            x: 0,
            y: 0,
            width: CGFloat(note.duration) * pixelsPerSecond,
            height: noteHeight
        )
        noteLayer.addSublayer(bg)
        
        noteLayer.frame = CGRect(
            x: CGFloat(note.startTime) * pixelsPerSecond + playheadX,
            y: yPosition(for: note.pitch),
            width: bg.frame.width,
            height: noteHeight
        )
        
        return noteLayer
    }
}

// MARK: - Hit Layers
extension KaraokeUIView {
    private func updateHitLayers() {
        guard let layers = notesContainerLayer.sublayers else { return }
        
        for (index, note) in notes.enumerated() {
            guard let noteLayer = layers[safe: index] else { continue }
            
            // Remove old hit layers (dưới index 0 = background)
            noteLayer.sublayers?
                .dropFirst()
                .forEach { $0.removeFromSuperlayer() }
            
            // Add new hit layers
            if let hit = hitInfos[note.id] {
                noteLayer.addSublayer(makeHitLayer(hit, note))
            }
        }
    }
    
    private func makeHitLayer(_ hit: HitInfo, _ note: Note) -> CALayer {
        let container = CALayer()
        
        for pos in hit.positions {
            let start = CGFloat(pos.start - note.startTime) * pixelsPerSecond
            let width = CGFloat(pos.end - pos.start) * pixelsPerSecond
            
            guard width > 0 else { continue }
            
            let layer = CALayer()
            layer.cornerRadius = noteHeight / 2
            layer.backgroundColor = blueCGColor
            layer.frame = CGRect(x: start, y: 0, width: width, height: noteHeight)
            container.addSublayer(layer)
        }
        
        return container
    }
}

// MARK: - Playhead
extension KaraokeUIView {
    private func updatePlayhead() {
        let playheadHeight = bounds.height
        playheadLayer.frame = CGRect(
            x: playheadX - 2,
            y: 0,
            width: 4,
            height: playheadHeight
        )
        playheadLayer.cornerRadius = 2
        playheadLayer.maskedCorners = [
            .layerMinXMinYCorner,
            .layerMaxXMinYCorner,
            .layerMinXMaxYCorner,
            .layerMaxXMaxYCorner
        ]
    }
}

// MARK: - Container Translation
extension KaraokeUIView {
    
    private func updateContainerOffset() {
        let offsetX = -CGFloat(currentTime) * pixelsPerSecond
        // Disable implicit animation để tránh "xích tới trước" khi pause
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        notesContainerLayer.transform = CATransform3DMakeTranslation(offsetX, 0, 0)
        CATransaction.commit()
    }
}

// MARK: - Helpers
extension KaraokeUIView {
    
    private func yPosition(for pitch: Int) -> CGFloat {
        let clamped = max(min(pitch, pitchMax), pitchMin)
        let diff = pitchMax - clamped
        return CGFloat(diff) * noteHeight
    }
}

// MARK: - Array Safe Access
extension Array {
    subscript(safe index: Int) -> Element? {
        (indices.contains(index)) ? self[index] : nil
    }
}

// MARK: - UIViewRepresentable
struct KaraokeUIViewRepresentable: UIViewRepresentable {
    
    let state: KaraokeState
    
    func makeUIView(context: Context) -> KaraokeUIView {
        KaraokeUIView()
    }
    
    func updateUIView(_ uiView: KaraokeUIView, context: Context) {
        uiView.update(state: state)
    }
}

struct KaraokeState {
    let notes: [Note]
    let hitInfos: [UUID: HitInfo]
    let currentTime: TimeInterval
    let currentPitch: Int
    let pixelsPerSecond: CGFloat
    let playheadX: CGFloat
    let pitchMin: Int
    let pitchMax: Int
}
