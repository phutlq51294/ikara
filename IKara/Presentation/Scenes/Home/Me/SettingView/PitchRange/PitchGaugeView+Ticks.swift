//
//  PitchGaugeView+Ticks.swift
//  IKara
//
//  Created by Codex on 21/02/2025.
//

import SwiftUI

extension PitchGaugeView {
    struct GaugeTickMark: Identifiable {
        let midi: Int
        let ratio: Double
        let label: String?
        let isNatural: Bool
        let isOctave: Bool

        var id: Int { midi }
    }

    struct GaugeNoteComponents {
        let name: String
        let octave: Int
        let isNatural: Bool
        let indexInOctave: Int
    }

    func gaugeTickMarks(metrics: GaugeMetrics) -> [GaugeTickMark] {
        PitchGaugeView.referenceMidiRange.map { midi in
            let ratioValue = ratio(for: midi, metrics: metrics)
            let components = noteComponents(for: midi)
            let labelValue = components.isNatural ? "\(components.name)\(components.octave)" : nil
            let isOctave = components.isNatural && components.indexInOctave == 0
            return GaugeTickMark(
                midi: midi,
                ratio: ratioValue,
                label: labelValue,
                isNatural: components.isNatural,
                isOctave: isOctave
            )
        }
    }

    func noteComponents(for midi: Int) -> GaugeNoteComponents {
        let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        let index = (midi % 12 + 12) % 12
        let name = names[index]
        let octave = (midi / 12) - 1
        let isNatural = !name.contains("#")
        return GaugeNoteComponents(name: name, octave: octave, isNatural: isNatural, indexInOctave: index)
    }

    func tickLineWidth(for mark: GaugeTickMark) -> CGFloat {
        if mark.isOctave { return 2.2 }
        if mark.isNatural { return 1.2 }
        return 0.8
    }

    func tickOpacity(for mark: GaugeTickMark) -> Double {
        if mark.isOctave { return 0.95 }
        if mark.isNatural { return 0.55 }
        return 0.2
    }

    func tickInset(for mark: GaugeTickMark, ringWidth: CGFloat) -> CGFloat {
        if mark.isOctave { return ringWidth * 0.6 }
        if mark.isNatural { return ringWidth * 0.45 }
        return ringWidth * 0.3
    }
}
