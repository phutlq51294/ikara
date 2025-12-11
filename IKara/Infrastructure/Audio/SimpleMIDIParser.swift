//
//  SimpleMIDIParser.swift
//  IKara
//
//  Created on 01/12/2025.
//

import Foundation

struct ParsedMIDIEvent {
	let deltaTicks: Int
	let noteNumber: UInt8?
	let velocity: UInt8
	let isNoteOn: Bool
	let isNoteEvent: Bool
}

class SimpleMIDIParser {
	private let midiData: Data
	private let ppq: Int
	private var offset: Int = 0
	
	init(midiData: Data, ppq: Int) {
		self.midiData = midiData
		self.ppq = ppq
	}
	
	func parse() -> [[ParsedMIDIEvent]] {
		var tracks: [[ParsedMIDIEvent]] = []
		offset = 0
		
		// Đọc header
		guard readHeader() else {
			return tracks
		}
		
		// Đọc các tracks
		while offset < midiData.count {
			if let trackEvents = readTrack() {
				tracks.append(trackEvents)
			} else {
				break
			}
		}
		
		return tracks
	}
	
	private func readHeader() -> Bool {
		// Đọc "MThd"
		guard readString(4) == "MThd" else {
			return false
		}
		
		// Đọc header length (phải là 6)
		let headerLength = readInt32()
		guard headerLength == 6 else {
			return false
		}
		
		// Bỏ qua format, numTracks, timeDivision
		offset += 6
		
		return true
	}
	
	private func readTrack() -> [ParsedMIDIEvent]? {
		// Đọc "MTrk"
		guard readString(4) == "MTrk" else {
			return nil
		}
		
		// Đọc track length
		let trackLength = readInt32()
		let trackEnd = offset + trackLength
		
		var events: [ParsedMIDIEvent] = []
		var runningStatus: UInt8 = 0
		
		while offset < trackEnd {
			let deltaTicks = readVLQ()
			let statusByte = readUInt8()
			
			// Bỏ qua meta events và system exclusive
			if shouldSkipEvent(statusByte: statusByte) {
				continue
			}
			
			let eventStatus = determineEventStatus(
				statusByte: statusByte,
				runningStatus: &runningStatus
			)
			
			if let event = processMIDIEvent(
				deltaTicks: deltaTicks,
				eventStatus: eventStatus
			) {
				events.append(event)
			}
		}
		
		return events
	}
	
	private func shouldSkipEvent(statusByte: UInt8) -> Bool {
		if statusByte == 0xFF {
			// Meta event - bỏ qua
			let metaType = readUInt8()
			let metaLength = readVLQ()
			offset += metaLength
			return true
		}
		
		if statusByte == 0xF0 || statusByte == 0xF7 {
			// System exclusive - bỏ qua
			let length = readVLQ()
			offset += length
			return true
		}
		
		return false
	}
	
	private func determineEventStatus(statusByte: UInt8, runningStatus: inout UInt8) -> UInt8 {
		if statusByte >= 0x80 && statusByte <= 0xEF {
			// Status byte mới
			runningStatus = statusByte
			return statusByte
		} else {
			// Running status
			// Đưa byte này về lại để đọc như data
			offset -= 1
			return runningStatus
		}
	}
	
	private func processMIDIEvent(deltaTicks: Int, eventStatus: UInt8) -> ParsedMIDIEvent? {
		let statusType = eventStatus & 0xF0
		var noteNumber: UInt8?
		var velocity: UInt8 = 0
		var isNoteOn = false
		var isNoteEvent = false
		
		if statusType == 0x90 || statusType == 0x80 {
			// Note On hoặc Note Off
			isNoteEvent = true
			noteNumber = readUInt8()
			velocity = readUInt8()
			isNoteOn = (statusType == 0x90)
		} else {
			// Các event khác - skip data bytes
			skipEventData(statusType: statusType)
		}
		
		return ParsedMIDIEvent(
			deltaTicks: deltaTicks,
			noteNumber: noteNumber,
			velocity: velocity,
			isNoteOn: isNoteOn,
			isNoteEvent: isNoteEvent
		)
	}
	
	private func skipEventData(statusType: UInt8) {
		switch statusType {
		case 0xA0, 0xB0, 0xE0:
			// Polyphonic Key Pressure, Control Change, Pitch Bend
			offset += 2
		case 0xC0, 0xD0:
			// Program Change, Channel Pressure
			offset += 1
		default:
			break
		}
	}
	
	private func readVLQ() -> Int {
		var value = 0
		var byte: UInt8
		repeat {
			byte = readUInt8()
			value = (value << 7) | Int(byte & 0x7F)
		} while (byte & 0x80) != 0
		return value
	}
	
	private func readUInt8() -> UInt8 {
		guard offset < midiData.count else {
			return 0
		}
		let value = midiData[offset]
		offset += 1
		return value
	}
	
	private func readInt32() -> Int {
		guard offset + 4 <= midiData.count else {
			return 0
		}
		let value = (Int(midiData[offset]) << 24) |
					(Int(midiData[offset + 1]) << 16) |
					(Int(midiData[offset + 2]) << 8) |
					Int(midiData[offset + 3])
		offset += 4
		return value
	}
	
	private func readString(_ length: Int) -> String {
		guard offset + length <= midiData.count else {
			return ""
		}
		let data = midiData.subdata(in: offset..<offset + length)
		offset += length
		return String(data: data, encoding: .ascii) ?? ""
	}
}
