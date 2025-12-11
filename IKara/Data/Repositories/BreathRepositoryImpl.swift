//
//  BreathRepositoryImpl.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Combine
import FirebaseDatabase

struct BreathRepositoryImpl: BreathRepository {
   
    @Injected var apiClient: NetworkService
    @Injected var firebaseDB: FirebaseDatabaseService
    private var cancellables = Set<AnyCancellable>()
    
    func getBreathScore(userId: String, id: Int) -> AnyPublisher<Int, Error> {
        let ikaraNew = FirebaseEndpoints.Database.ikaraNew.rawValue
        let users    = FirebaseEndpoints.Database.users.rawValue
        let breaths  = FirebaseEndpoints.Database.breaths.rawValue
        
        // 0 = id - 1
        let partIndex = id - 1
        guard partIndex >= 0 else {
            // id sai thì trả luôn 0
            return Just(0)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
        
        // Đi thẳng vào node score
        let endpoint = ikaraNew + users + "/\(userId)/" + breaths + "/parts/\(partIndex)/score"
        let ref = Database.database().reference().child(endpoint)
        print("[getBreathScore] 🟣 Fetching at:", endpoint)
        
        return Future<Int, Error> { promise in
            ref.observeSingleEvent(of: .value, with: { snapshot in
                // 2 case: score nằm trong dict["score"], hoặc score là Int trực tiếp
                var resultScore: Int = 0
                
                if let dict = snapshot.value as? [String: Any],
                   let score = dict["score"] as? Int {
                    resultScore = score
                } else if let score = snapshot.value as? Int {
                    resultScore = score
                } else {
                    // Không có data hoặc sai format → để 0
                    print("[BreathScore] No score data → return 0")
                }
                
                print("[BreathScore] Current score =", resultScore)
                promise(.success(resultScore))
            }, withCancel: { error in
                print("[BreathScore] Firebase error:", error)
                promise(.failure(error))
            })
        }
        .eraseToAnyPublisher()
    }

    func getBreaths() -> AnyPublisher<BreathPartResult?, Error> {
        let endpoint = FirebaseEndpoints.Database.ikaraNew.rawValue +
        FirebaseEndpoints.Database.breaths.rawValue
        
        print("[getBreaths] 🔵 Fetching at: \(endpoint)")
        
        return firebaseDB.fetchData(at: endpoint)
            .handleEvents(receiveOutput: { (dto: BreathPartResultDTO?) in
                print("[getBreaths] 🔵 Raw DTO:", dto as Any)
            }, receiveCompletion: { completion in
                print("[getBreaths] 🔵 Completion:", completion)
            })
            .map { (dto: BreathPartResultDTO?) in
                let converted = dto?.toDomain()
                print("[getBreaths] 🔵 Converted to domain:", converted as Any)
                return converted
            }
            .eraseToAnyPublisher()
    }
    
    func getBreathsScore(userId: String) -> AnyPublisher<BreathScoreResult?, Error> {
        let ikaraNew = FirebaseEndpoints.Database.ikaraNew.rawValue
        let users   = FirebaseEndpoints.Database.users.rawValue
        let breaths = FirebaseEndpoints.Database.breaths.rawValue
        
        let endpoint = ikaraNew + users + "/\(userId)/" + breaths + "/parts"
        print("[getBreathsScore] 🟣 Fetching at:", endpoint)

        return firebaseDB.fetchData(at: endpoint)
            .tryMap { (arr: [BreathScore]) -> BreathScoreResult in
                let sorted = arr.sorted { $0.id < $1.id }
                return BreathScoreResult(parts: sorted)
            }
            .map { Optional($0) }
            .catch { error -> AnyPublisher<BreathScoreResult?, Error> in
                let nsError = error as NSError

                // ⛔️ Nếu lỗi là No data → trả list rỗng
                if nsError.domain == "No data" {
                    print("[getBreathsScore] ⚠️ No data → return empty list")
                    return Just(BreathScoreResult(parts: []))
                        .setFailureType(to: Error.self)
                        .eraseToAnyPublisher()
                }

                // ⚠️ Các lỗi khác → throw ngược
                return Fail(error: error)
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }

    func getBreathsWithScore(userId: String) -> AnyPublisher<[BreathWrapper], Error> {
        
        print("[getBreathsWithScore] 🟢 CombineLatest starting")
        
        return Publishers.CombineLatest(getBreaths(), getBreathsScore(userId: userId))
            .handleEvents(receiveOutput: { breathPartsResult, breathScoreResult in
                print("[getBreathsWithScore] 🟢 Received Parts:", breathPartsResult as Any)
                print("[getBreathsWithScore] 🟢 Received Scores:", breathScoreResult as Any)
            })
            .map { breathPartsResult, breathScoreResult -> [BreathWrapper] in
                
                guard let partResult = breathPartsResult else {
                    print("[getBreathsWithScore] 🟢 No part result → return empty")
                    return []
                }
                
                let parts = partResult.parts
                let scores = breathScoreResult?.parts ?? []
                
                print("[getBreathsWithScore] 🟢 Parts count:", parts.count)
                print("[getBreathsWithScore] 🟢 Scores count:", scores.count)
                
                let scoreDict = Dictionary(uniqueKeysWithValues: scores.map { ($0.id, $0) })
                
                let wrappers = parts.map { part -> BreathWrapper in
                    let score = scoreDict[part.id]
                    print("[getBreathsWithScore] 🟢 Part \(part.id) matched score:", score as Any)
                    return BreathWrapper(id: part.id, breathPart: part, score: score)
                }
                
                print("[getBreathsWithScore] 🟢 Final wrapper count:", wrappers.count)
                
                return wrappers
            }
            .handleEvents(receiveCompletion: { completion in
                print("[getBreathsWithScore] 🟢 Completion:", completion)
            })
            .eraseToAnyPublisher()
    }
    
    func setBreathScore(userId: String, breathScore: BreathScore?) {
        guard let breathScore = breathScore else { return }
        
        let ikaraNew = FirebaseEndpoints.Database.ikaraNew.rawValue
        let users   = FirebaseEndpoints.Database.users.rawValue
        let breaths = FirebaseEndpoints.Database.breaths.rawValue
        let partId  = breathScore.id - 1
        
        let endpoint = ikaraNew + users + "/\(userId)/" + breaths + "/parts/\(partId)"
        let ref = Database.database().reference().child(endpoint)
        print("[BreathScore] \(breathScore.score)")
        // Listen thẳng 1 lần
        ref.observeSingleEvent(of: .value) { snapshot in
            
            // Không có data → tạo mới
            guard snapshot.exists(),
                  let dict = snapshot.value as? [String: Any],
                  let currentScore = dict["score"] as? Int else {
                
                print("[BreathScore] No data → CREATE")
                ref.setValue([
                    "id": breathScore.id,
                    "score": breathScore.score
                ])
                return
            }
            
            // Có data rồi → so sánh
            print("[BreathScore] Current score =", currentScore)
            
            // Nếu điểm hiện tại >= điểm mới → bỏ
            if currentScore >= breathScore.score {
                print("[BreathScore] Skip update (new <= old)")
                return
            }
            
            // Update điểm mới
            print("[BreathScore] UPDATE")
            ref.updateChildValues(["score": breathScore.score])
        }
    }
}
