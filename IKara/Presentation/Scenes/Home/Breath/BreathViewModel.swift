//
//  PracticeViewModel.swift
//  IKara
//
//  Created by MTDU on 10/7/25.
//

import SwiftUI
import Combine

class BreathViewModel: ObservableObject {
    @Injected var breathUsecase: BreathUsecase
    private var cancellables = Set<AnyCancellable>()
    @Published var breathParts: [BreathWrapper] = []
    @Published var isPresentedDetail: Bool = false
    @Published var loadingState: Bool = false
    var currentBreathPart: BreathPart?
    
    init() {
    }
    
    func getBreathParts() {
        guard breathParts.isEmpty else {
            return
        }
        breathUsecase.getBreaths(userId: UserManager.shared.getCurrentUser()?.facebookId ?? "")
            .receive(on: DispatchQueue.main)
            .sink { completion in
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    print("breathParts error \(error)")
                }
            } receiveValue: { breathParts in
                print("breathParts \(breathParts.count)")
                self.breathParts = breathParts
            }
            .store(in: &cancellables)
    }
    
    func updateScore(id: Int) {
        let userId = UserManager.shared.getCurrentUser()?.facebookId ?? ""
         breathUsecase.getBreathScore(userId: userId, id: id)
            .receive(on: DispatchQueue.main)              // update UI trên main
            .sink { completion in
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    print("[updateScore] ❌ error: \(error)")
                    // nếu muốn fail thì cho score = 0 hay giữ nguyên tuỳ sếp
                }
            } receiveValue: { score in
                print("[updateScore] ✅ score = \(score)")
                if let index = self.breathParts.firstIndex(where: { $0.id == id }) {
                    let breathScore = BreathScore(id: id, score: score)
                    self.breathParts[index].score = breathScore
                }
            }
            .store(in: &cancellables)
    }
    
    func onTapItem(breathPart: BreathPart) {
        currentBreathPart = breathPart
        isPresentedDetail = true
    }
}
