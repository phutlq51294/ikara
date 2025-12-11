//
//  FirebaseDatabaseService.swift
//  IKara
//
//  Created by admin on 12/11/25.
//

import Foundation
import Combine
import FirebaseDatabase

protocol FirebaseDatabaseService {
    func fetchData<T: Decodable>(at path: String) -> AnyPublisher<T, Error>
    func setData<T: Encodable>(at path: String, data: T) -> AnyPublisher<Void, Error>
    func observeData<T: Decodable>(at path: String) -> AnyPublisher<T, Error>
    func removeObserver(at path: String, handle: DatabaseHandle)
    func uploadDataFromJSON<T: Decodable & Encodable>(
        type: T.Type,
        from filename: String,
        to path: String
    ) -> AnyPublisher<Void, Error>
    func uploadJSONFileDirectly(
        from filename: String,
        to path: String
    ) -> AnyPublisher<Void, Error>
    func getFirebaseId() -> String?
}

final class FirebaseDatabaseServiceImpl: FirebaseDatabaseService {
    
    private let database = Database.database().reference()
    private var observationHandles: [String: DatabaseHandle] = [:]

    func fetchData<T: Decodable>(at path: String) -> AnyPublisher<T, Error> {
        Future { [weak self] promise in
            guard let self = self else { return }

            self.database.child(path).observeSingleEvent(of: .value) { snapshot in
                do {
                    guard snapshot.exists(),
                          let value = snapshot.value,
                          !(value is NSNull) else {
                        throw NSError(domain: "No data", code: 0)
                    }
                    let decoded: T = try JsonHelper.decodeFromFirebaseSnapshot(value)
                    promise(.success(decoded))
                } catch {
					print("fetchData path \(path) error: \(error)")
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }

    func setData<T: Encodable>(at path: String, data: T) -> AnyPublisher<Void, Error> {
        Future { [weak self] promise in
            guard let self = self else { return }

            do {
                let jsonObject = try JsonHelper.jsonObject(from: data)
                self.database.child(path).setValue(jsonObject) { error, _ in
                    if let error = error {
                        promise(.failure(error))
                    } else {
                        promise(.success(()))
                    }
                }
            } catch {
                promise(.failure(error))
            }
        }
        .eraseToAnyPublisher()
    }

    func observeData<T: Decodable>(at path: String) -> AnyPublisher<T, Error> {
        let subject = PassthroughSubject<T, Error>()

        let handle = database.child(path).observe(.value) { snapshot in
            do {
                guard snapshot.exists(),
                      let value = snapshot.value,
                      !(value is NSNull) else {
                    throw NSError(domain: "No data", code: 0)
                }
                let decoded: T = try JsonHelper.decodeFromFirebaseSnapshot(value)
                subject.send(decoded)
            } catch {
                subject.send(completion: .failure(error))
            }
        }

        observationHandles[path] = handle

        return subject
            .handleEvents(receiveCancel: { [weak self] in
                self?.removeObserver(at: path, handle: handle)
            })
            .eraseToAnyPublisher()
    }

    func removeObserver(at path: String, handle: DatabaseHandle) {
        database.child(path).removeObserver(withHandle: handle)
        observationHandles.removeValue(forKey: path)
    }
    
    func getFirebaseId() -> String? {
        return database.childByAutoId().key
    }

    func uploadDataFromJSON<T: Decodable & Encodable>(
        type: T.Type,
        from filename: String,
        to path: String
    ) -> AnyPublisher<Void, Error> {
        Future<Void, Error> { [weak self] promise in
            guard let self = self else { return }
            
            do {
                let jsonObject = try JsonHelper.decodeToJSONObject(type: type, from: filename)
                
                self.database.child(path).setValue(jsonObject) { error, _ in
                    if let error = error {
                        promise(.failure(error))
                    } else {
                        promise(.success(()))
                    }
                }
            } catch {
                promise(.failure(error))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func uploadJSONFileDirectly(
        from filename: String,
        to path: String
    ) -> AnyPublisher<Void, Error> {
        Future<Void, Error> { [weak self] promise in
            guard let self = self else { return }
            do {
                let jsonObject = try JsonHelper.loadJSONObject(from: filename)
                self.database.child(path).setValue(jsonObject) { error, _ in
                    if let error = error {
                        promise(.failure(error))
                    } else {
                        promise(.success(()))
                    }
                }
            } catch {
                promise(.failure(error))
            }
        }
        .eraseToAnyPublisher()
    }
}
