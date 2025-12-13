//
//  PracticeTabView.swift
//  IKara
//
//  Created by MTDU on 21/5/25.
//
import SwiftUI

struct PracticeTabView: View {
	@ObservedObject var viewModel: PracticeViewModel
	@ObservedObject var homeViewModel: HomeViewModel
	let onTapPractice: (Practice) -> Void

	var body: some View {
		ScrollView(showsIndicators: false) {
            VStack(spacing: 32.h) {
                ForEach(viewModel.practiceParts, id: \.id) { item in
					PracticeTabItemView(
						title: item.name,
						backgroundImage: getBackgroundImage(for: item.image),
						score: item.score,
						isLocked: item.status == StatusLesson.locked.rawValue,
						useModernUI: homeViewModel.useModernUI,
						onStartButtonTapped: {
					                       if item.status == StatusLesson.ready.rawValue {
					                           onTapPractice(item)
					                       }
						}
					)
                }
            }
            .padding(.horizontal, 16.w)
		}
	}

	private func getBackgroundImage(for name: String) -> Image {
		return name == "practiceBackGround"
		? Img.practiceBackGround.image
		: Img.practiceBackGround2.image
	}
}
