//
//  PracticeViewModel.swift
//  IKara
//
//  Created by MTDU on 10/7/25.
//

import SwiftUI
import Combine

class RhythmViewModel: ObservableObject {
    @Injected var rhythmUsecase: RhythmUsecase
    private var cancellables = Set<AnyCancellable>()
    @Published var rhythmParts: [RhythmPart] = []
    @Published var isPresentedDetail: Bool = false
    @Published var rhythmDetailViewModel: RhythmDetailViewModel?
    let user = UserManager.shared.getCurrentUser()
    
    init() {
    }
    
    func getRhythms() {
        rhythmUsecase.getRhythms(facebookId: user?.facebookId)
            .map {
                return $0?.parts ?? []
            }
            .receive(on: DispatchQueue.main)         // cập nhật UI trên main thread
            .sink { completion in
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    print("breathParts error \(error)")
                }
            } receiveValue: { [weak self] rhythms in
                guard let self else { return }
                var updatedRhythms = rhythms
                if updatedRhythms.isNotEmpty {
                    if updatedRhythms[0].status == StatusLesson.locked.rawValue {
                        updatedRhythms[0].status = StatusLesson.ready.rawValue
                    }
                }
                self.rhythmParts = updatedRhythms
            }
            .store(in: &cancellables)
    }
    
    func onTapItem(rhythmPart: RhythmPart) {
        rhythmDetailViewModel = RhythmDetailViewModel(rhythmParts: rhythmParts, rhythmPart: rhythmPart)
        isPresentedDetail = true
    }
}
