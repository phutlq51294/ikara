//
//  NoteView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 26/11/25.
//

import SwiftUI

// MARK: - NOTE VIEW
struct NoteView: View {
    let note: Note
    let pixelsPerSecond: CGFloat
    let hitInfo: HitInfo? // Một HitInfo duy nhất (đã merge)
    let xOffset: CGFloat // xOffset được tính từ bên ngoài
    let containerHeight: CGFloat
    let pitchMin: Int
    let pitchMax: Int
    
    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: height / 2)
                .fill(Color.gray.opacity(0.9))
                .frame(width: totalWidth, height: height)
            
            // Vẽ tất cả positions từ HitInfo bằng UIView để tối ưu performance
            if let hit = hitInfo, !hit.positions.isEmpty {
                // Chuyển đổi positions từ absolute time sang relative time (từ note.startTime)
                let relativePositions = hit.positions.map { position in
                    Position(
                        start: position.start - note.startTime,
                        end: position.end - note.startTime
                    )
                }
                
                HitInfoUIViewRepresentable(
                    positions: relativePositions,
                    pixelsPerSecond: pixelsPerSecond,
                    height: height,
                    totalDuration: note.duration
                )
                .frame(width: totalWidth, height: height)
            }
        }
        .offset(x: xOffset, y: yOffset)
    }
    
    private var totalWidth: CGFloat {
        CGFloat(note.duration) * pixelsPerSecond
    }
    
    private var yOffset: CGFloat {
        yPosition(for: note.pitch, containerHeight: containerHeight, pitchMin: pitchMin, pitchMax: pitchMax)
    }
    
    private var height: CGFloat {
        containerHeight / CGFloat(pitchMax - pitchMin)
    }
}

func yPosition(for pitch: Int, containerHeight: CGFloat, pitchMin: Int, pitchMax: Int) -> CGFloat {
    guard pitchMax > pitchMin else { return 0 }
    let total = pitchMax - pitchMin
    let step = containerHeight / CGFloat(total)
    let clamped = max(min(pitch, pitchMax), pitchMin)
    // Pitch cao ở trên (y nhỏ), pitch thấp ở dưới (y lớn)
    return CGFloat(pitchMax - clamped) * step
}
