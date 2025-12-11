//
//  SongLyricMigrationManager.swift
//  IKara
//

import Foundation
import SQLite3

class SongLyricMigrationManager {

	static let shared = SongLyricMigrationManager()
	private var isMigrating = false

	// MARK: - ENTRY POINT
	func migrateIfNeeded() async {
		if isMigrating { return }

		if UserDefaults.standard.bool(forKey: "did_migrate_song_lyric_sqlite") {
			print("[MIGRATION-SONG-LYRIC] Already migrated.")
			return
		}

		isMigrating = true
		print("[MIGRATION-SONG-LYRIC] Starting...")

		do {
			let (songRows, lyricRows) = try loadOldSQLiteRows()
			try await importSongsToRealm(songRows)
			try await importLyricsToRealm(lyricRows)

			UserDefaults.standard.set(true, forKey: "did_migrate_song_lyric_sqlite")
			print("[MIGRATION-SONG-LYRIC] Completed successfully.")

		} catch {
			print("[MIGRATION-SONG-LYRIC] Failed: \(error)")
		}

		isMigrating = false
	}

	// MARK: - LOAD SQLITE
	private func loadOldSQLiteRows() throws -> ([SQLSongRow], [SQLLyricRow]) {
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

		defer { sqlite3_close(db) }

		let songs = try loadSongRows(from: db)
		let lyrics = try loadLyricRows(from: db)

		// JSON preview cho tester (tối đa 20 bản ghi đầu)
		logJSONPreview(
			Array(songs.prefix(20)),
			label: "Song (SQLite → Realm)"
		)
		logJSONPreview(
			Array(lyrics.prefix(20)),
			label: "Lyric (SQLite → Realm)"
		)

		return (songs, lyrics)
	}

	private func loadSongRows(from db: OpaquePointer?) throws -> [SQLSongRow] {
		// DEBUG: show Song columns
		let pragma = "PRAGMA table_info(Song);"
		var infoStmt: OpaquePointer?
		if sqlite3_prepare_v2(db, pragma, -1, &infoStmt, nil) == SQLITE_OK {
			print("=== TABLE Song COLUMNS ===")
			while sqlite3_step(infoStmt) == SQLITE_ROW {
				let name = String(cString: sqlite3_column_text(infoStmt, 1))
				print("- \(name)")
			}
		}
		sqlite3_finalize(infoStmt)

		let query = """
		SELECT
			ids,
			songName,
			singerName,
			songUrl,
			idLyric,
			status,
			viewCounter,
			selectedLyric,
			NoLike,
			NoCmt,
			videoId,
			likeCounter,
			dislikeCounter,
			thumbnailUrl,
			duration,
			nameKoDau,
			owner
		FROM Song;
		"""

		var statement: OpaquePointer?
		if sqlite3_prepare_v2(db, query, -1, &statement, nil) != SQLITE_OK {
			throw NSError(domain: "Invalid SQL query (Song)", code: -3)
		}

		defer { sqlite3_finalize(statement) }

		var results: [SQLSongRow] = []

		func col(_ i: Int32) -> String? {
			guard let c = sqlite3_column_text(statement, i) else { return nil }
			return String(cString: c)
		}

		func colInt(_ i: Int32) -> Int? {
			sqlite3_column_type(statement, i) == SQLITE_NULL
			? nil : Int(sqlite3_column_int64(statement, i))
		}

		while sqlite3_step(statement) == SQLITE_ROW {
			let row = SQLSongRow(
				ids:           colInt(0),
				songName:      col(1),
				singerName:    col(2),
				songUrl:       col(3),
				idLyric:       colInt(4),
				status:        colInt(5),
				viewCounter:   colInt(6),
				selectedLyric: col(7),
				noLike:        colInt(8),
				noCmt:         colInt(9),
				videoId:       col(10),
				likeCounter:   colInt(11),
				dislikeCounter: colInt(12),
				thumbnailUrl:  col(13),
				duration:      colInt(14),
				nameKoDau:     col(15),
				owner:         col(16)
			)

			results.append(row)
		}

		print("[MIGRATION-SONG-LYRIC] Loaded \(results.count) songs.")
		return results
	}

	private func loadLyricRows(from db: OpaquePointer?) throws -> [SQLLyricRow] {
		// DEBUG: show Lyric columns
		let pragma = "PRAGMA table_info(Lyric);"
		var infoStmt: OpaquePointer?
		if sqlite3_prepare_v2(db, pragma, -1, &infoStmt, nil) == SQLITE_OK {
			print("=== TABLE Lyric COLUMNS ===")
			while sqlite3_step(infoStmt) == SQLITE_ROW {
				let name = String(cString: sqlite3_column_text(infoStmt, 1))
				print("- \(name)")
			}
		}
		sqlite3_finalize(infoStmt)

		let query = """
		SELECT
			key,
			privatedId,
			ownerId,
			url,
			content,
			openningNo,
			totalRating,
			ratingCount,
			date,
			yourRating,
			type,
			songId
		FROM Lyric;
		"""

		var statement: OpaquePointer?
		if sqlite3_prepare_v2(db, query, -1, &statement, nil) != SQLITE_OK {
			throw NSError(domain: "Invalid SQL query (Lyric)", code: -4)
		}

		defer { sqlite3_finalize(statement) }

		var results: [SQLLyricRow] = []

		func col(_ i: Int32) -> String? {
			guard let c = sqlite3_column_text(statement, i) else { return nil }
			return String(cString: c)
		}

		func colInt(_ i: Int32) -> Int? {
			sqlite3_column_type(statement, i) == SQLITE_NULL
			? nil : Int(sqlite3_column_int64(statement, i))
		}

		while sqlite3_step(statement) == SQLITE_ROW {
			let row = SQLLyricRow(
				key:         col(0),
				privatedId:  colInt(1),
				ownerId:     col(2),
				url:         col(3),
				content:     col(4),
				openningNo:  colInt(5),
				totalRating: colInt(6),
				ratingCount: colInt(7),
				date:        col(8),
				yourRating:  colInt(9),
				type:        colInt(10),
				songId:      colInt(11)
			)

			results.append(row)
		}

		print("[MIGRATION-SONG-LYRIC] Loaded \(results.count) lyrics.")
		return results
	}

	// MARK: - IMPORT REALM
	private func importSongsToRealm(_ rows: [SQLSongRow]) async throws {
		for sql in rows {
			let rm = RMSong()
			rm.songId       = sql.ids
			rm.songName     = sql.songName
			rm.singerName   = sql.singerName
			rm.thumbnailUrl = sql.thumbnailUrl
			rm.songUrl       = sql.songUrl
			rm.status     = sql.status
			rm.counter   = sql.viewCounter
			rm.likeCounter = sql.likeCounter
			rm.dislikeCounter      = sql.dislikeCounter
			rm.owner     = sql.owner
			rm.duration   = sql.duration
			try await RealmManager.shared.addOrUpdate(rm)
		}

		print("[MIGRATION-SONG-LYRIC] Imported \(rows.count) songs into Realm.")

		// DEBUG: verify count in Realm after migration (Song)
		let allSongs = try await RealmManager.shared.fetchAll(RMSong.self)
		print("[MIGRATION-SONG-LYRIC][VERIFY] RMSong count in Realm = \(allSongs.count)")
	}

	private func importLyricsToRealm(_ rows: [SQLLyricRow]) async throws {
		for sql in rows {
			let rm = RMLyric()

			rm.key         = sql.key
			rm.privatedId  = sql.privatedId
			rm.ownerId     = sql.ownerId
			rm.url         = sql.url
			rm.content     = sql.content
			rm.openningNo  = sql.openningNo
			rm.totalRating = sql.totalRating
			rm.ratingCount = sql.ratingCount
			rm.date        = sql.date
			rm.yourRating  = sql.yourRating
			rm.type        = sql.type
			rm.songId      = sql.songId

			try await RealmManager.shared.addOrUpdate(rm)
		}

		print("[MIGRATION-SONG-LYRIC] Imported \(rows.count) lyrics into Realm.")

		// DEBUG: verify count in Realm after migration (Lyric)
		let allLyrics = try await RealmManager.shared.fetchAll(RMLyric.self)
		print("[MIGRATION-SONG-LYRIC][VERIFY] RMLyric count in Realm = \(allLyrics.count)")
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
			print("[MIGRATION-SONG-LYRIC][JSON][\(label)] encode failed")
			return
		}

		print("[\(label)]\n\(json)")
	}

	private func exportSongLyricJSON(
		songs: [SQLSongRow],
		lyrics: [SQLLyricRow]
	) {
		struct Payload: Codable {
			let songs: [SQLSongRow]
			let lyrics: [SQLLyricRow]
		}

		let payload = Payload(songs: songs, lyrics: lyrics)

		let encoder = JSONEncoder()
		encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

		do {
			let data = try encoder.encode(payload)
			guard let documentsURL = FileManager.default.urls(
				for: .documentDirectory,
				in: .userDomainMask
			).first else {
				print("[MIGRATION-SONG-LYRIC][JSON][Export] documentsDirectory not found")
				return
			}

			let fileURL = documentsURL.appendingPathComponent("song_lyric_migration.json")
			try data.write(to: fileURL, options: .atomic)

			print("[MIGRATION-SONG-LYRIC][JSON][Export] Saved to \(fileURL.path)")
		} catch {
			print("[MIGRATION-SONG-LYRIC][JSON][Export] Failed: \(error)")
		}
	}
}


