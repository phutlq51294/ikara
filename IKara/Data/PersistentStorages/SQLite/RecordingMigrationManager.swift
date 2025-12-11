//
//  RecordingMigrationManager.swift
//  IKara
//

import Foundation
import SQLite3
import RealmSwift

class RecordingMigrationManager {

	static let shared = RecordingMigrationManager()
	private var isMigrating = false

	// MARK: - ENTRY POINT
	func migrateIfNeeded() async {
		if isMigrating || UserDefaults.standard.bool(forKey: "did_migrate_recording_sqlite") {
			// Nếu đang migrate, chỉ log trạng thái hiện tại trong Realm cho bạn debug
			do {
				let recordings = try await RealmManager.shared.fetchAll(RMRecording.self)
				print("✅ Realm Recording count = \(recordings.count)")

				let songs = try await RealmManager.shared.fetchAll(RMSong.self)
				print("✅ Realm Song count = \(songs.count)")

				let lyrics = try await RealmManager.shared.fetchAll(RMLyric.self)
				print("✅ Realm Lyric count = \(lyrics.count)")
			} catch {
				print("[MIGRATION][VERIFY] Failed to fetch counts: \(error)")
			}
			return
		}

		isMigrating = true
		print("[MIGRATION] Starting...")

		do {
			let rows = try loadOldSQLiteRows()
			try await importToRealm(rows)

			UserDefaults.standard.set(true, forKey: "did_migrate_recording_sqlite")
			print("[MIGRATION] Completed successfully.")

		} catch {
			print("[MIGRATION] Failed: \(error)")
		}

		isMigrating = false
	}

	// MARK: - LOAD SQLITE
	private func loadOldSQLiteRows() throws -> [SQLRecordingRow] {
		let db = try openOldSQLiteDatabase()
		defer { sqlite3_close(db) }

		logRecordTableColumns(db)

		let results = try fetchRecordingRows(from: db)

		print("[MIGRATION] Loaded \(results.count) rows.")

		// JSON preview cho tester (tối đa 20 bản ghi đầu)
		logJSONPreview(
			Array(results.prefix(20)),
			label: "Record (SQLite → Realm)"
		)
		return results
	}

	private func openOldSQLiteDatabase() throws -> OpaquePointer? {
		let fm = FileManager.default
		guard let docs = fm.urls(for: .documentDirectory, in: .userDomainMask).first else {
			throw NSError(domain: "Documents not found", code: -10)
		}

		let dbURL = docs.appendingPathComponent("iKaraoke.sqlite")

		guard fm.fileExists(atPath: dbURL.path) else {
			throw NSError(domain: "SQLite not found at \(dbURL.path)", code: -1)
		}

		var db: OpaquePointer?
		if sqlite3_open(dbURL.path, &db) != SQLITE_OK {
			throw NSError(domain: "Cannot open SQLite", code: -2)
		}

		return db
	}

	private func logRecordTableColumns(_ db: OpaquePointer?) {
		let pragma = "PRAGMA table_info(Record);"
		var stmt: OpaquePointer?
		if sqlite3_prepare_v2(db, pragma, -1, &stmt, nil) == SQLITE_OK {
			print("=== TABLE Record COLUMNS ===")
			while sqlite3_step(stmt) == SQLITE_ROW {
				let name = String(cString: sqlite3_column_text(stmt, 1))
				print("- \(name)")
			}
		}
		sqlite3_finalize(stmt)
	}

	private func fetchRecordingRows(from db: OpaquePointer?) throws -> [SQLRecordingRow] {
		let query = """
		SELECT
			idSong,
			songName,
			singerName,
			date,
			size,
			upload,
			songUrl,
			lyric,
			localUrl,
			onlineRecordingUrl,
			yourName,
			yourMessage,
			privateId,
			onlineVocalUrl,
			deplay,
			selectedLyric,
			NoLike,
			viewCounter,
			NoCmt,
			musicVolume,
			vocalVolume,
			echo,
			treble,
			duration,
			toneShift,
			bass,
			originalRecording,
			thumnailUrl,
			recordDevice
		FROM Record;
		"""

		var statement: OpaquePointer?
		if sqlite3_prepare_v2(db, query, -1, &statement, nil) != SQLITE_OK {
			throw NSError(domain: "Invalid SQL query", code: -3)
		}

		var results: [SQLRecordingRow] = []

		func col(_ i: Int32) -> String? {
			guard let c = sqlite3_column_text(statement, i) else { return nil }
			return String(cString: c)
		}

		func colInt(_ i: Int32) -> Int? {
			sqlite3_column_type(statement, i) == SQLITE_NULL
			? nil :  Int(sqlite3_column_int64(statement, i))
		}

		func colDouble(_ i: Int32) -> Double? {
			sqlite3_column_type(statement, i) == SQLITE_NULL
			? nil : sqlite3_column_double(statement, i)
		}

		while sqlite3_step(statement) == SQLITE_ROW {

			let row = SQLRecordingRow(
				idSong:             colInt(0),
				songName:           col(1),
				singerName:         col(2),
				date:               col(3),
				size:               col(4),
				upload:             col(5),
				songUrl:            col(6),
				lyric:              col(7),
				localUrl:           col(8),
				onlineRecordingUrl: col(9),
				yourName:           col(10),
				yourMessage:        col(11),
				privateId:          col(12),
				onlineVocalUrl:     col(13),
				deplay:             colDouble(14),
				selectedLyric:      col(15),
				noLike:             colInt(16),
				viewCounter:        colInt(17),
				noCmt:              colInt(18),
				musicVolume:        colInt(19),
				vocalVolume:        colInt(20),
				echo:               colInt(21),
				treble:             colInt(22),
				duration:           colInt(23),
				toneShift:          colInt(24),
				bass:               colInt(25),
				originalRecording:  col(26),
				thumbnailUrl:       col(27),
				recordDevice:       col(28)
			)

			results.append(row)
		}

		sqlite3_finalize(statement)
		return results
	}

	// MARK: - DEBUG JSON
	private func logJSONPreview<T: Encodable>(
		_ value: T,
		label: String
	) {
		let encoder = JSONEncoder()
		encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
		guard
			let data = try? encoder.encode(value),
			let json = String(data: data, encoding: .utf8)
		else {
			print("[MIGRATION][JSON][\(label)] encode failed")
			return
		}

		print("[MIGRATION][JSON][\(label)]\n\(json)")
	}

	private func exportRecordingJSON(_ rows: [SQLRecordingRow]) {
		let encoder = JSONEncoder()
		encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

		do {
			let data = try encoder.encode(rows)
			guard let documentsURL = FileManager.default.urls(
				for: .documentDirectory,
				in: .userDomainMask
			).first else {
				print("[MIGRATION][JSON][Record Export] documentsDirectory not found")
				return
			}

			let fileURL = documentsURL.appendingPathComponent("record_migration.json")
			try data.write(to: fileURL, options: .atomic)

			print("[MIGRATION][JSON][Record Export] Saved to \(fileURL.path)")
		} catch {
			print("[MIGRATION][JSON][Record Export] Failed: \(error)")
		}
	}

	// MARK: - IMPORT REALM
	private func importToRealm(_ rows: [SQLRecordingRow]) async throws {

		for sql in rows {

			let rm = RMRecording()

			// IDs
			rm.recordingIDLocal = sql.idSong
			if sql.upload == "YES" {
				rm.recordingId = sql.privateId
			}else {
				rm.songId  = sql.idSong
			}

			// Song info
			rm.songName         = sql.songName
			rm.singerName       = sql.singerName
			rm.thumbnailImageUrl = sql.thumbnailUrl

			// Files
			rm.vocalUrl            = sql.localUrl
			rm.songUrl = sql.songUrl
			rm.onlineVocalUrl      = sql.onlineVocalUrl
			rm.onlineRecordingUrl  = sql.onlineRecordingUrl
			rm.originalRecording   = sql.originalRecording

			// Metadata
			rm.recordingTime    = sql.date
			rm.selectedLyric    = sql.selectedLyric
			rm.duration         = sql.duration
			rm.yourName         = sql.yourName
			rm.recordDevice     = sql.recordDevice
			rm.performanceType = sql.lyric
			if let deplay = sql.deplay {
				rm.delay = Int(deplay)
			}

			// Social
			rm.noLike        = sql.noLike
			rm.noComment     = sql.noCmt
			rm.viewCounter   = sql.viewCounter

			// Status
			rm.status        = sql.upload == "YES" ? 1 : 0

			// Effect
			let fx = RMEffect()
			fx.musicVolume = sql.musicVolume
			fx.vocalVolume = sql.vocalVolume
			fx.echo        = sql.echo
			fx.treble      = sql.treble
			fx.bass        = sql.bass ?? 0
			fx.toneShift   = sql.toneShift ?? 0

			rm.effect = fx

			// User message
			rm.message = sql.yourMessage

			try await RealmManager.shared.addOrUpdate(rm)
		}

		print("[MIGRATION] Imported \(rows.count) recordings into Realm.")

		// DEBUG: verify count in Realm after migration
		let all = try await RealmManager.shared.fetchAll(RMRecording.self)
		print("[MIGRATION][VERIFY] RMRecording count in Realm = \(all.count)")
	}
}
