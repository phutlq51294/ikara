//
//  HomeRepositoryImpl.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Combine
import FirebaseDatabase

struct HomeRepositoryImpl: HomeRepository {
    
    @Injected var apiClient: NetworkService
   
    func getSetting() -> AnyPublisher<Setting, Error> {
        let ikaraNew  = FirebaseEndpoints.Database.ikaraNew.rawValue
        let setting   = FirebaseEndpoints.Database.setting.rawValue
        let endpoint  = ikaraNew + setting

        let ref = Database.database().reference().child(endpoint)

        return Future<Setting, Error> { promise in
            ref.observeSingleEvent(of: .value) { snapshot in
                guard let dict = snapshot.value as? [String: Any] else {
                    return promise(.failure(
                        NSError(domain: "", code: -1,
                                userInfo: [NSLocalizedDescriptionKey: "Snapshot không phải dictionary"])
                    ))
                }

                do {
                    let data = try JSONSerialization.data(withJSONObject: dict)
                    let setting = try JSONDecoder().decode(Setting.self, from: data)
                    promise(.success(setting))

                } catch {
                    print("❌ Decode Setting error:", error)
                    promise(.failure(error))
                }

            } withCancel: { error in
                print("[Setting] Firebase error:", error)
                promise(.failure(error))
            }

        }.eraseToAnyPublisher()
    }

    
}
