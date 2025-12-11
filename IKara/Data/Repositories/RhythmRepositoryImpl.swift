//
//  LessonRepositoryImpl.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Combine
import FirebaseDatabase

struct RhythmRepositoryImpl: RhythmRepository {
    
    @Injected var apiClient: NetworkService
    @Injected var firebaseDB: FirebaseDatabaseService
    
    func getRhythmsTitle() -> AnyPublisher<RhythmPartResult?, Error> {
        let endpoint = FirebaseEndpoints.Database.ikaraNew.rawValue + FirebaseEndpoints.Database.rhythms.rawValue
        return firebaseDB.fetchData(at: endpoint)
            .map { (dto: RhythmPartResultDTO?) in
                dto?.toDomain()
            }
            .eraseToAnyPublisher()
    }
    
    func getRhythmsScore(facebookId: String?) -> AnyPublisher<RhythmPartResult?, Error> {
        let endpoint = FirebaseEndpoints.Database.ikaraNew.rawValue
        + FirebaseEndpoints.Database.users.rawValue + "/\(facebookId ?? "")/"
        + FirebaseEndpoints.Database.rhythms.rawValue
        return firebaseDB.fetchData(at: endpoint)
            .map { (dto: RhythmPartResultDTO?) in
                return dto?.toDomain()
            }
            .eraseToAnyPublisher()
    }
    
    func setRhythmScore(facebookId: String?, rhythmPart: RhythmPart?) {
        guard let rhythmPart = rhythmPart else { return }
        let ikaraNew = FirebaseEndpoints.Database.ikaraNew.rawValue
        let users = FirebaseEndpoints.Database.users.rawValue
        let rhythms = FirebaseEndpoints.Database.rhythms.rawValue
        let partId = rhythmPart.id - 1
        let endpoint = ikaraNew + users + "/\(facebookId ?? "")/" + rhythms + "/parts/\(partId)"
        let ref = Database.database().reference().child(endpoint)
        // Listen thẳng 1 lần
        ref.observeSingleEvent(of: .value) { snapshot in
            
            // Không có data → tạo mới
            guard snapshot.exists(),
                  let dict = snapshot.value as? [String: Any],
                  let currentScore = dict["score"] as? Int else {

                _ = firebaseDB.setData(at: endpoint, data: rhythmPart)
                return
            }

            // Nếu điểm hiện tại >= điểm mới → bỏ
            if currentScore >= rhythmPart.score {
                print("[RhythmScore] Skip update (new <= old)")
                return
            }
            
            ref.updateChildValues(["score": rhythmPart.score])
        }
    }
    
    func setOpenNextRhythmPart(facebookId: String?, rhythmPart: RhythmPart?) {
        guard let rhythmPart = rhythmPart else { return }
        let ikaraNew = FirebaseEndpoints.Database.ikaraNew.rawValue
        let users = FirebaseEndpoints.Database.users.rawValue
        let rhythms = FirebaseEndpoints.Database.rhythms.rawValue
        let partId = rhythmPart.id - 1
        let endpoint = ikaraNew + users + "/\(facebookId ?? "")/" + rhythms + "/parts/\(partId)"
        _ = firebaseDB.setData(at: endpoint, data: rhythmPart)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        print("[setOpenNextRhythmPart] Error: \(error)")
                    }
                },
                receiveValue: { _ in
                    print("[setOpenNextRhythmPart] Success:")
                }
            )
    }
    
    func getRhythms(facebookId: String?) -> AnyPublisher<RhythmPartResult?, Error> {
        // Nếu getRhythmsScore lỗi, vẫn trả về getRhythmsTitle
        let rhythmsScorePublisher = getRhythmsScore(facebookId: facebookId)
            .catch { _ -> AnyPublisher<RhythmPartResult?, Error> in
                // Nếu lỗi, trả về nil
                return Just(nil)
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        
        return Publishers.Zip(getRhythmsTitle(), rhythmsScorePublisher)
            .map { rhythmsResult, rhythmsScoreResult -> RhythmPartResult? in
                guard let rhythms = rhythmsResult?.parts else {
                    return rhythmsResult ?? rhythmsScoreResult
                }
                
                // Nếu không có rhythmsScore, chỉ trả về rhythms
                guard let rhythmsScore = rhythmsScoreResult?.parts else {
                    return rhythmsResult
                }
                
                // Tạo dictionary từ rhythmsScore để dễ tìm kiếm theo id
                let scoreDict = Dictionary(uniqueKeysWithValues: rhythmsScore.map { ($0.id, $0) })
                // Tạo dictionary từ rhythms để kiểm tra id đã tồn tại
                let rhythmsDict = Dictionary(uniqueKeysWithValues: rhythms.map { ($0.id, $0) })
                
                // Merge hai danh sách dựa trên id
                var mergedParts: [RhythmPart] = []
                
                // Xử lý các item từ rhythms (có title, pattern)
                for rhythm in rhythms {
                    if let scorePart = scoreDict[rhythm.id] {
                        // Nếu tìm thấy trong score, merge các field
                        mergedParts.append(RhythmPart(
                            id: rhythm.id,
                            title: rhythm.title,
                            pattern: rhythm.pattern,
                            score: scorePart.score,
                            status: scorePart.status
                        ))
                    } else {
                        // Nếu không tìm thấy, giữ nguyên với score và status rỗng
                        mergedParts.append(rhythm)
                    }
                }
                
                return RhythmPartResult(parts: mergedParts)
            }
            .eraseToAnyPublisher()
    }
}
