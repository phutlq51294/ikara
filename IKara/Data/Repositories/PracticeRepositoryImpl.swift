//
//  PracticeRepositoryImpl.swift
//  IKara
//
//  Created by Admin on 17/11/25.
//
import Combine
import FirebaseDatabase

final class PracticeRepositoryImpl: PracticeRepository {

	@Injected var firebaseDB: FirebaseDatabaseService

    func getPracticesScore(facebookId: String?) -> AnyPublisher<PracticeListResult?, Error> {
        let endpoint = FirebaseEndpoints.Database.ikaraNew.rawValue
        + FirebaseEndpoints.Database.users.rawValue + "/\(facebookId ?? "")/"
        + FirebaseEndpoints.Database.practices.rawValue
        return firebaseDB.fetchData(at: endpoint)
            .map { (dto: PracticeResponseDTO?) in
                return dto?.toDomain()
            }
            .eraseToAnyPublisher()
    }
    
    func getPracticesTitle() -> AnyPublisher<PracticeListResult?, Error> {
        let endpoint = FirebaseEndpoints.Database.ikaraNew.rawValue + FirebaseEndpoints.Database.practices.rawValue
        return firebaseDB.fetchData(at: endpoint)
            .map { (dto: PracticeResponseDTO?) in
                dto?.toDomain()
            }
            .eraseToAnyPublisher()
    }
    
    func getPractices(facebookId: String?) -> AnyPublisher<PracticeListResult?, Error> {
        // 🔹 Zip getPracticesTitle và getPracticesScore lại, merge ở đây
        let practicesScorePublisher = getPracticesScore(facebookId: facebookId)
            .catch { _ -> AnyPublisher<PracticeListResult?, Error> in
                // Nếu lỗi, trả về nil (không có score/status)
                return Just(nil)
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
        
        return Publishers.Zip(getPracticesTitle(), practicesScorePublisher)
            .map { practicesResult, practicesScoreResult -> PracticeListResult? in
                guard let practices = practicesResult?.parts else {
                    // Nếu không có practices title, trả về nil hoặc practicesScore
                    return practicesScoreResult
                }
                
                // Nếu không có practicesScore, chỉ trả về practices (với score = 0, status = "")
                guard let practicesScore = practicesScoreResult?.parts else {
                    return practicesResult
                }
                
                // Tạo dictionary từ practicesScore để dễ tìm kiếm theo id
                let scoreDict = Dictionary(uniqueKeysWithValues: practicesScore.map { ($0.id, $0) })
                
                // Merge hai danh sách dựa trên id
                var mergedParts: [Practice] = []
                
                // Xử lý các item từ practices (có name, description, mp3Url, midiUrl)
                for practice in practices {
                    if let scorePart = scoreDict[practice.id] {
                        // Nếu tìm thấy trong score, merge score và status
                        mergedParts.append(Practice(
                            id: practice.id,
                            name: practice.name,
                            image: practice.image,
                            description: practice.description,
                            score: scorePart.score,
                            status: scorePart.status,
                            mp3Url: practice.mp3Url,
                            midiUrl: practice.midiUrl
                        ))
                    } else {
                        // Nếu không tìm thấy trong score, giữ nguyên với score = 0 và status = ""
                        mergedParts.append(practice)
                    }
                }
                
                // Không thêm các item từ practicesScore mà không có trong practices
                // Vì practicesScore chỉ có score/status, không có name/description/mp3Url/midiUrl
                
                return PracticeListResult(parts: mergedParts)
            }
            .eraseToAnyPublisher()
    }

	// 4. Save score
	func setPracticeScore(facebookId: String?, practice: Practice?) {
        guard let practice = practice else { return }
		let base = FirebaseEndpoints.Database.ikaraNew.rawValue
		let users = FirebaseEndpoints.Database.users.rawValue
		let practices = FirebaseEndpoints.Database.practices.rawValue
        let partId = practice.id - 1
		let endpoint = "\(base)\(users)/\(facebookId ?? "")/\(practices)/parts/\(partId)"
		let ref = Database.database().reference().child(endpoint)

        ref.observeSingleEvent(of: .value) { snapshot in
            
            // Không có data → tạo mới
            guard snapshot.exists(),
                  let dict = snapshot.value as? [String: Any],
                  let currentScore = dict["score"] as? Int else {

                _ = self.firebaseDB.setData(at: endpoint, data: practice)
                return
            }

            // Nếu điểm hiện tại >= điểm mới → bỏ
            if currentScore >= practice.score {
                print("[PracticeScore] Skip update (new <= old)")
                return
            }
            
            ref.updateChildValues(["score": practice.score])
        }
	}
    
    func setOpenNextPracticePart(facebookId: String?, practice: Practice?) {
        guard let practice = practice else { return }
        let ikaraNew = FirebaseEndpoints.Database.ikaraNew.rawValue
        let users = FirebaseEndpoints.Database.users.rawValue
        let practices = FirebaseEndpoints.Database.practices.rawValue
        let partId = practice.id - 1
        let endpoint = ikaraNew + users + "/\(facebookId ?? "")/" + practices + "/parts/\(partId)"
        _ = firebaseDB.setData(at: endpoint, data: practice)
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
}
