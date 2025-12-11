//
//  BreathWrapper.swift
//  IKara
//
//  Created by phutlq on 21/11/25.
//

struct BreathWrapper {
    let id: Int
    let breathPart: BreathPart            // từ getBreaths()
    var score: BreathScore?         // từ getBreathsScore(), optional nếu chưa có điểm
}
