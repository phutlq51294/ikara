//
//  RMEffect.swift
//  IKara
//

import RealmSwift

class RMEffect: Object {
	@Persisted var musicVolume: Int?
	@Persisted var vocalVolume: Int?
	@Persisted var echo: Int?
	@Persisted var treble: Int?
	@Persisted var bass: Int?
	@Persisted var toneShift: Int?
}
