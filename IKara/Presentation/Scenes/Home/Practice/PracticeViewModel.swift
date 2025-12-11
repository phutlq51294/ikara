//
//  PracticeViewModel.swift
//  IKara
//
//  Created by MTDU on 10/7/25.
//
import SwiftUI
import Combine

struct SelectedPractice {
	let stars: Binding<Int>
	let title: String
	let backgroundImage: String
}

@MainActor
class PracticeViewModel: ObservableObject {
    @Published var practiceParts: [Practice] = []
	@Published var isPresentedDetail: Bool = false
    @Published var practiceDetailViewModel: PracticeDetailViewModel?
	@Published var fetchState: AppFetchState = .idle

	@Injected var practiceUsecase: PracticeUsecase

	let user = UserManager.shared.getCurrentUser()

	private var cancellables = Set<AnyCancellable>()

	func fetchPractice() {
        fetchState = .loading
        practiceUsecase.getPractices(facebookId: user?.facebookId)
            .map {
                return $0?.parts ?? []
            }
            .receive(on: DispatchQueue.main)         // cập nhật UI trên main thread
            .sink { completion in
                switch completion {
                case .finished:
                    self.fetchState = .fetched
                case .failure(let error):
                    self.fetchState = .failed("Lỗi khi tải dữ liệu")
                    print("breathParts error \(error)")
                }
            } receiveValue: { [weak self] practiceParts in
                guard let self else { return }
                var practiceParts = practiceParts
                if practiceParts.isNotEmpty {
                    if practiceParts[0].status == StatusLesson.locked.rawValue {
                        practiceParts[0].status = StatusLesson.ready.rawValue
                    }
                }
                self.practiceParts = practiceParts
            }
            .store(in: &cancellables)
	}

    func onTapPractice(practice: Practice) {
        practiceDetailViewModel = PracticeDetailViewModel(practice: practice, practiceParts: practiceParts)
		isPresentedDetail = true
	}
}
