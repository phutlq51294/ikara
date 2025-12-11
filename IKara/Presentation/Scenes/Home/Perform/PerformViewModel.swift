//
//  PerformViewModel.swift
//  IKara
//
//  Created by admin on 17/11/25.
//

import Foundation
import Combine

class PerformViewModel: ObservableObject {
    
    // MARK: - Usecases
    @Injected var performUseCase: PerformUsecase
    
    @Published var fetchState: AppFetchState = .idle
    @Published var performanceLessons: [Performance] = []
    @Published var isPresentedDetail: Bool = false
    @Published var detailViewModel: PerformDetailViewModel?
    @Published var meViewModel: MeViewModel?
    @Published var navigationPerformType: NavigationPerformType?
    
    private var cancellables = Set<AnyCancellable>()
    
    func getLesssons() {
        guard fetchState == .idle else { return }
        fetchState = .loading
        performUseCase.getPerformanceLessons()
            .map {
                return $0?.performanceLessons ?? []
            }
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] lessons in
                    self?.performanceLessons = lessons
                    self?.fetchState = .fetched
                }
            )
            .store(in: &cancellables)
    }
    
    func onTapItem(lesson: Performance) {
        detailViewModel = PerformDetailViewModel(lesson: lesson)
        isPresentedDetail = true
        navigationPerformType = .performDetail
    }
    
    func onTapProfile() {
        isPresentedDetail = true
        meViewModel = MeViewModel()
        navigationPerformType = .profile
    }
    
    deinit {
        cancellables.removeAll()
        Logger.debug(message: "\(String(describing: type(of: self))) deinit")
    }
}
