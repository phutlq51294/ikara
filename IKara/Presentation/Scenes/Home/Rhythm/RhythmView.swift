//
//  LessionView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI

struct RhythmView: View {
    @EnvironmentObject var viewModel: RhythmViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    
    var body: some View {
        ZStack {
            // Gradient nền toàn màn hình
            LinearGradient(
                gradient: Gradient(colors: [
                    ColorDefine.blue201355.color,
                    ColorDefine.blue100932.color
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            VStack {
                TabHeader(title: Localization.rhythm.localizedString)
                if viewModel.rhythmParts.isEmpty {
                    LoadingView()
                        .transition(.opacity)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    // Nội dung cuộn - mở rộng để chiếm toàn bộ không gian còn lại
                    ScrollView(showsIndicators: false) {
                        VStack {
                            ForEach(viewModel.rhythmParts, id: \.id) { part in
                                RhythmItemView(
                                    rhythmPart: part,
                                    onTapStart: {
                                        homeViewModel.hideTabbar = true
                                        viewModel.onTapItem(rhythmPart: part)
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
            destinationView
        })
        .edgesIgnoringSafeArea(.all)
        .onAppear {
            viewModel.getRhythms()
        }
    }
    
    @ViewBuilder var destinationView: some View {
        if let detailViewModel = viewModel.rhythmDetailViewModel {
            RhythmDetailView(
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

struct RhythmItemView: View {
    let rhythmPart: RhythmPart
    var onTapStart: () -> Void
    
    var body: some View {
        ZStack {
            let locked = rhythmPart.status == StatusLesson.locked.rawValue
            RoundedRectangle(cornerRadius: 22)
                .fill(ColorDefine.purple29196B.color)
            
            VStack {
                // Title
                Text(rhythmPart.title)
                    .font(.roboto(.bold, size: 20))
                    .foregroundColor(locked ? ColorDefine.gray7B7B7B.color : .white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 55.w)
                
                // Stars (tạm thời fix 1 sao vàng, 2 sao xám như design)
                HStack {
                    if locked {
                        Img.icStarScoreLocked.image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 34, height: 34)
                        
                        Img.icStarScoreLocked.image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 34, height: 34)
                        
                        Img.icStarScoreLocked.image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 34, height: 34)
                    } else {
                        if rhythmPart.score >= 25 {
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
                        
                        if rhythmPart.score >= 50 {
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
                        
                        if rhythmPart.score >= 75 {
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
                .padding(.top, 22.h)
                
                // Subtitle: "Hãy bắt đầu nào!"
                Text(Localization.letStart.localizedString)
                    .font(.roboto(.regular, size: 16))
                    .foregroundColor(locked ? ColorDefine.gray7B7B7B.color : .white)
                    .multilineTextAlignment(.center)
                    .padding(.top, 22.h)
                
                Button(action: locked ? {} : onTapStart) {
                    HStack {
                        // Nếu có trạng thái khóa thì mở đoạn này
                         if locked {
                             Img.icLock.image
                                 .resizable()
                                 .aspectRatio(contentMode: .fit)
                                 .frame(width: 20.h, height: 20.h)
                         }
                        Text(Localization.start.localizedString)
                            .font(.roboto(.bold, size: 24))
                            .foregroundColor(locked ? ColorDefine.gray7B7B7B.color : .white)
                    }
                    .frame(width: 188.w, height: 60.h)        //
                }
                .background(locked ? ColorDefine.purple190F47.color : ColorDefine.blue19A4FA.color)
                .cornerRadius(50.h)
                .padding(.top, 20.h)
            }
            .padding(.vertical, 26.h)
        }
    }
}

#Preview {
    RhythmView()
}
