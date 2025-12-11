//
//  LessonRepositoryImpl.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Combine
import FirebaseDatabase

struct LessonRepositoryImpl: LessonRepository {
    
    @Injected var apiClient: NetworkService
    @Injected var firebaseDB: FirebaseDatabaseService
    
    func getLessons() -> AnyPublisher<LessonPartResult?, Error> {
        let endpoint = FirebaseEndpoints.Database.ikaraNew.rawValue + FirebaseEndpoints.Database.lessons.rawValue
        return firebaseDB.fetchData(at: endpoint)
            .map { (dto: LessonPartResultDTO?) in
                dto?.toDomain()
            }
            .eraseToAnyPublisher()
    }
    
    func uploadLessons(fileName: String) -> AnyPublisher<Void, Error> {
        let endpoint = FirebaseEndpoints.Database.ikaraNew.rawValue + FirebaseEndpoints.Database.lessons.rawValue
        return firebaseDB.uploadJSONFileDirectly(from: fileName, to: endpoint)
            .eraseToAnyPublisher()
    }
    
    func getLessonProgress(facebookId: String?) -> AnyPublisher<LessonProcessPart?, Error> {
        let endpoint = FirebaseEndpoints.Database.ikaraNew.rawValue
        + FirebaseEndpoints.Database.users.rawValue + "/\(facebookId ?? "")/"
        + FirebaseEndpoints.Database.lessons.rawValue
        
        return firebaseDB.fetchData(at: endpoint)
            .eraseToAnyPublisher()
    }
    
    func setLessonProgress(facebookId: String?, lesson: LessonProcess?) {
        guard let lesson = lesson else { return }
        let ikaraNew = FirebaseEndpoints.Database.ikaraNew.rawValue
        let users = FirebaseEndpoints.Database.users.rawValue
        let lessons = FirebaseEndpoints.Database.lessons.rawValue
        let partId = lesson.id - 1
        let endpoint = ikaraNew + users + "/\(facebookId ?? "")/" + lessons + "/parts/\(partId)"
        let ref = Database.database().reference().child(endpoint)
        let databaseService = firebaseDB
        
        ref.observeSingleEvent(of: .value) { snapshot in
            
            guard snapshot.exists(),
                  let dict = snapshot.value as? [String: Any],
                  let currentProcess = dict["process"] as? Int else {
                
                _ = databaseService.setData(at: endpoint, data: lesson)
                return
            }
            
            if currentProcess >= lesson.process {
                print("[LessonProgress] Skip update (new <= old)")
                return
            }
            
            ref.updateChildValues([
                "process": lesson.process,
                "status": lesson.status
            ])
        }
    }
}
