import Foundation

enum PitchValueOfNote: Int, CaseIterable {
    case CNote = 0
    case CsNote = 1
    case DNote = 2
    case DsNote = 3
    case ENote = 4
    case FNote = 5
    case FsNote = 6
    case GNote = 7
    case GsNote = 8
    case ANote = 9
    case AsNote = 10
    case BNote = 11
    case undetermined = -1
    
    static func pitchNote(from midi: Int) -> PitchValueOfNote {
        return PitchValueOfNote(rawValue: midi % 12) ?? .undetermined
    }
}
