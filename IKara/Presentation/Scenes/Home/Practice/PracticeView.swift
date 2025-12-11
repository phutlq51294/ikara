//
//  PracticeView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI

struct PracticeView: View {
	@EnvironmentObject var viewModel: PracticeViewModel
	@EnvironmentObject var homeViewModel: HomeViewModel

	var body: some View {
		ZStack {
			LinearGradient(
				gradient: Gradient(colors: [
					ColorDefine.blue201355.color,
					ColorDefine.blue100932.color
				]),
				startPoint: .top,
				endPoint: .bottom
			)
            VStack {
                TabHeader(
                    title: Localization.practiceSinging.localizedString
                )
                if viewModel.fetchState == .loading && viewModel.practiceParts.isEmpty {
                    LoadingView()
                        .transition(.opacity)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    PracticeTabView(
                        viewModel: viewModel,
                        onTapPractice: { practice in
                            homeViewModel.hideTabbar = true
                            viewModel.onTapPractice(practice: practice)
                        }
                    )
                    .padding(.bottom, 90.h)
                }
            }
		}
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
		.navigationDestinationIfAvailable($viewModel.isPresentedDetail, destination: {
			destinationView
		})
		.edgesIgnoringSafeArea(.all)
		.onAppear {
			viewModel.fetchPractice()
		}
	}
	
	@ViewBuilder var destinationView: some View {
		if let detailViewModel = viewModel.practiceDetailViewModel {
			PracticeDetailView(
				isPresent: $viewModel.isPresentedDetail
			)
			.hiddenNavigationBar()
			.environmentObject(homeViewModel)
			.environmentObject(viewModel)
			.environmentObject(detailViewModel)
		} else {
			Color.clear
		}
	}
	
	private var contentTopPadding: CGFloat {
		TabHeaderDefaults.contentTopPadding
	}
}

struct PracticeView_Previews: PreviewProvider {
	static var previews: some View {
		let mockPracticeList = [
			Practice(
				id: 1,
				name: "1. Humming flute",
				image: "practiceBackGround",
				description: "Khởi động bằng thổi sáo",
				score: 0,
				status: "",
				mp3Url: "1-Humming-flute.mp3",
				midiUrl: "1.mid"
			),
			Practice(
				id: 2,
				name: "2. Humming April",
				image: "practiceBackGround2",
				description: "Tiếp tục luyện tập thổi sáo",
				score: 0,
				status: "",
				mp3Url: "2-Humming-April.mp3",
				midiUrl: "2.mid"
			),
			Practice(
				id: 3,
				name: "3. Tongue trill high jump",
				image: "practiceBackGround",
				description: "Nhảy quãng cao",
				score: 0,
				status: "",
				mp3Url: "3-Tongue-trill-high-jump.mp3",
				midiUrl: "3.mid"
			)
		]

		let mockViewModel = PracticeViewModel()
		mockViewModel.practiceParts = mockPracticeList

		return PracticeView().environmentObject(mockViewModel)
			.environmentObject(HomeViewModel())
			.statusBar(hidden: false)
	}
}
