//
//  RealmManager.swift
//  IKara
//
//  Created by admin on 12/11/25.
//

import RealmSwift

// MARK: - RealmManager

actor RealmManager {
	private var realm: Realm?

	static let shared = RealmManager()

	// MARK: - Private
	private func realmInstance() async throws -> Realm {
		if let realm {
			return realm
		}

		let instance = try await Realm(configuration: .iKara, actor: self)
		realm = instance
		return instance
	}

	// MARK: - Utility
	func isEmpty<T: Object>(_ type: T.Type) async throws -> Bool {
		let realm = try await realmInstance()
		return realm.objects(type).isEmpty
	}

	// MARK: - READ
	func fetchAll<T: Object>(_ type: T.Type) async throws -> [T] {
		let realm = try await realmInstance()
		return Array(realm.objects(type))
	}

	func fetch<T: Object>(
		_ type: T.Type,
		filter: NSPredicate? = nil
	) async throws -> [T] {
		let realm = try await realmInstance()
		var results = realm.objects(type)
		if let filter {
			results = results.filter(filter)
		}
		return Array(results)
	}

	// MARK: - WRITE (Async)
	func add<T: Object>(
		_ object: T,
		update: Realm.UpdatePolicy = .modified
	) async throws {
		let realm = try await realmInstance()
		try await realm.asyncWrite {
			realm.add(object, update: update)
		}
	}

	func delete<T: Object>(_ object: T) async throws {
		let realm = try await realmInstance()
		try await realm.asyncWrite {
			realm.delete(object)
		}
	}

	func deleteAll() async throws {
		let realm = try await realmInstance()
		try await realm.asyncWrite {
			realm.deleteAll()
		}
	}

	// MARK: - UPDATE (Async)
	/// Cập nhật toàn bộ object (insert hoặc update)
	func addOrUpdate<T: Object>(_ object: T) async throws {
		let realm = try await realmInstance()
		try await realm.asyncWrite {
			realm.add(object, update: .modified)
		}
	}

	/// Cập nhật một số trường cụ thể bằng primary key
	func update<T: Object>(
		_ type: T.Type,
		key: Any,
		with values: [String: Any]
	) async throws {
		let realm = try await realmInstance()
		try await realm.asyncWrite {
			realm.create(
				type,
				value: values.merging(["id": key]) { $1 },
				update: .modified
			)
		}
	}

	/// Cập nhật theo closure (thay đổi trực tiếp object)
	func update<T: Object>(
		_ type: T.Type,
		key: Any,
		_ changes: (T) -> Void
	) async throws {
		let realm = try await realmInstance()
		guard let object = realm.object(ofType: type, forPrimaryKey: key) else { return }
		try await realm.asyncWrite {
			changes(object)
		}
	}

	// MARK: - COMMON WRITE (Generic)
	/// ✅ Hàm dùng chung để chạy transaction Realm tùy ý (batch import, update, delete,...)
	func performBatchWrite(_ block: (Realm) -> Void) async throws {
		let realm = try await realmInstance()
		try await realm.asyncWrite {
			block(realm)
		}
	}
}

extension Realm.Configuration {
    static var iKara: Realm.Configuration {
        var config = Realm.Configuration.defaultConfiguration
        if var fileURL = config.fileURL {
            fileURL.deleteLastPathComponent()
            fileURL.appendPathComponent("iKara")
            fileURL.appendPathExtension("realm")
            config.fileURL = fileURL
        }
		// Tăng version mỗi khi thay đổi schema (ví dụ: thêm field delay, originalRecording)
		config.schemaVersion = 2
		config.migrationBlock = { _, oldSchemaVersion in
			// Với các field optional mới (delay, originalRecording, ...) Realm tự thêm,
			// ta chỉ cần bump schemaVersion, không cần transform dữ liệu thủ công.
			if oldSchemaVersion < 2 {
				// Giữ trống nếu không cần transform dữ liệu
			}
		}
        return config
    }
}
