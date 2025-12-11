//
//  LessionView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI

struct BreathView: View {
    @EnvironmentObject var viewModel: BreathViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    
    var body: some View {
        ZStack {
            // Nền gradient full màn
            LinearGradient(
                gradient: Gradient(colors: [
                    ColorDefine.blue201355.color,
                    ColorDefine.blue100932.color
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            
            VStack {
                TabHeader(title: Localization.practiceBreath.localizedString)
                // List bài tập
                if viewModel.breathParts.isEmpty {
                    LoadingView()
                        .transition(.opacity)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack {
                            ForEach(viewModel.breathParts, id: \.id) { part in
                                BreathItemView(
                                    breath: part,
                                    isLocked: isLocked(wrapper: part),
                                    onTapStart: {
                                        viewModel.onTapItem(breathPart: part.breathPart)
                                        homeViewModel.hideTabbar = true
                                    }
                                )
                                .padding(.bottom, 22.h)
                                .padding(.horizontal, 24.5.w)
                            }
                        }
                        .padding(.bottom, 70.h)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .navigationDestinationIfAvailable($viewModel.isPresentedDetail, destination: {
            ZStack {
                if let path = viewModel.currentBreathPart {
                    BreathDetailView(
                        viewModel: BreathDetailViewModel(breathPath: path),
                        isPresent: $viewModel.isPresentedDetail
                    )
                    .hiddenNavigationBar()
                    .environmentObject(homeViewModel)
                    .environmentObject(viewModel)
                }
            }
        })
        .hiddenNavigationBar()
        .onAppear {
            viewModel.getBreathParts()
        }
        .edgesIgnoringSafeArea(.all)
    }
    
    func isLocked(wrapper: BreathWrapper) -> Bool {
        if let index = viewModel.breathParts.firstIndex(where: { $0.id == wrapper.id }) {
            // Phần đầu tiên luôn mở
            if index == 0 { return false }
            
            let previousScore = viewModel.breathParts[index - 1].score?.score ?? 0
            return previousScore < 50
        }
        return true
    }
    
    private var contentTopPadding: CGFloat {
        TabHeaderDefaults.contentTopPadding
    }
}

struct BreathItemView: View {
    let breath: BreathWrapper
    let isLocked: Bool
    var onTapStart: () -> Void
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22)
                .fill(ColorDefine.purple29196B.color)
            
            VStack {
                // Title
                Text("Tập thở với \"\(breath.breathPart.type)\" và duy trì trong \(breath.breathPart.duration)s")
                    .font(.roboto(.bold, size: 20))
                    .foregroundColor(isLocked ? ColorDefine.gray7B7B7B.color : .white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 55.w)
                
                let filled = stars(for: breath.score?.score ?? 0)
                
                HStack {
                    ForEach(0..<3) { index in
                        if isLocked {
                            Img.icStarScoreLocked.image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 34, height: 34)
                        } else {
                            if index < filled {
                                Img.icStarScoreActive.image
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 34, height: 34)
                            } else {
                                Img.icStarScoreInactive.image
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 34, height: 34)
                            }
                        }
                    }
                }
                .padding(.top, 22.h)
                
                // Subtitle: "Hãy bắt đầu nào!"
                Text("Hãy bắt đầu nào!")
                    .font(.roboto(.regular, size: 16))
                    .foregroundColor(isLocked ? ColorDefine.gray7B7B7B.color : .white)
                    .multilineTextAlignment(.center)
                    .padding(.top, 22.h)
                
                
                Button(action: isLocked ? {} : onTapStart) {
                    HStack {
                        // Nếu có trạng thái khóa thì mở đoạn này
                        if isLocked {
                            Img.icLock.image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 20.h, height: 20.h)
                        }
                        Text(Localization.start.localizedString)
                            .font(.roboto(.bold, size: 24))
                            .foregroundColor(isLocked ? ColorDefine.gray7B7B7B.color : .white)
                    }
                    .frame(width: 188.w, height: 60.h)
                }
                .background(isLocked ? ColorDefine.blue190E48.color : ColorDefine.blue19A4FA.color)
                .foregroundColor(.white)
                .cornerRadius(50)
                .disabled(isLocked)
                .padding(.top, 20.h)
            }
            .padding(.vertical, 26.h)
        }
    }
    
    private func stars(for score: Int) -> Int {
        switch score {
        case ..<25: return 0
        case 25..<50: return 1
        case 50..<75: return 2
        default: return 3
        }
    }
}
