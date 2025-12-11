//
//  PerformDetailView.swift
//  IKara
//
//  Created by admin on 17/11/25.
//

import SwiftUI

struct PerformDetailView: View {
    @EnvironmentObject var viewModel: PerformDetailViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    @EnvironmentObject var parentViewModel: PerformViewModel
    @Binding var isPresent: Bool
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            backgroundView
            lessonView
        }
        .onAppear {
            viewModel.onInitial()
        }
        .navigationDestinationIfAvailable($viewModel.isPresentAudioView, destination: {
            destinationView
        })
    }
    
    @ViewBuilder var destinationView: some View {
        if let detailViewModel = viewModel.detailViewModel {
            PerformAudioView(
                isPresent: $viewModel.isPresentAudioView
            )
            .hiddenNavigationBar()
            .environmentObject(detailViewModel)
            .environmentObject(viewModel)
            .environmentObject(parentViewModel)
            .environmentObject(homeViewModel)
        } else {
            Color.clear
        }
    }
    
    var lessonView: some View {
        VStack {
            headerView
                
            videoPlayerView
            titleView
            instructView
            Spacer()
            trySingingView
        }
    }
    
    var headerView: some View {
        HStack {
            Img.icBackWhite.image
                .resizable()
                .frame(width: 16.w, height: 16.w)
                .overlay(
                    Color
                        .clear
                        .frame(width: 40.w, height: 40.w)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.stopVideo()
                            parentViewModel.detailViewModel = nil
                            isPresent = false
                            homeViewModel.hideTabbar = false
                        }
                )
            Spacer()
            Text(Lang.perform.localizedString)
                .font(.roboto(.bold, size: 18))
                .foregroundColor(Color.white)
            Spacer()
            Color.clear.frame(width: 1, height: 1)
        }
        .padding(.horizontal, 13.w)
        .padding(.top, 19.h)
    }
    
    var videoPlayerView: some View {
        LessonVideoPlayerView(
            videoURL: viewModel.lesson.teachSingLink,
            videoPlayerManager: viewModel.videoPlayerManager
        )
        .padding(.top, 38.h)
        .frame(width: 414.w, height: 227.w)
    }
    
    var backgroundView: some View {
        LinearGradient.defaultBackground
            .edgesIgnoringSafeArea(.all)
    }
    
    var titleView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 10) {
                Text(viewModel.lesson.teachSingTitle)
                    .foregroundColor(Color.white)
                    .font(.roboto(.medium, size: 18))
                    .frame(height: 8)
                
                Text(viewModel.lesson.singerName)
                    .font(.roboto(.regular, size: 14))
                    .foregroundColor(ColorDefine.gray8D8D8D.color)
            }
            Spacer()
        }
        .padding(.horizontal, 16.w)
        .padding(.top, 35.h)
    }
    
    var instructView: some View {
        Text(viewModel.lesson.teachSingInstruct)
            .font(.roboto(.regular, size: 16))
            .foregroundColor(Color.white)
            .padding(16.w)
            .background(
                ColorDefine.purple281B69.color
                    .cornerRadius(10)
                    .shadow(color: Color.black.opacity(0.06), radius: 16, x: 0, y: 4)
            )

            .padding(.top, 22.h)
            .frame(width: ScreenUtils.width - 29)
    }

    var trySingingView: some View {
        ZStack(alignment: .leading) {
            // Nút nền xám
            Button(action: {
                guard viewModel.progress >= 1.0 else { return }
                viewModel.onTrySinging()
            }) {
                Text(Lang.trySinging.localizedString)
                    .font(.roboto(.semiBold, size: 18))
                    .foregroundColor(.white)
                    .padding(.vertical, 14)
                    .frame(width: 342.w, height: 50)
                    .background(ColorDefine.gray9D9D9D.color)
                    .cornerRadius(5)
            }
            .disabled(viewModel.progress < 1.0)
            
            // Progress bar
            ColorDefine.blue19A4FA.color
                .frame(
                    width: 342.w * min(viewModel.progress, 1.0),
                    height: 50
                )
                .cornerRadius(5)
                .allowsHitTesting(false)
            
            // Text overlay
            Text(Lang.trySinging.localizedString)
                .font(.roboto(.semiBold, size: 18))
                .foregroundColor(.white)
                .frame(width: 342.w, height: 50)
                .allowsHitTesting(false)
        }
        .padding(.bottom, 42.w)
    }
}

#if DEBUG
#Preview {
    let samplePerformance = Performance(
        id: "1",
        karaokeLink: "https://example.com/karaoke.mp3",
        teachSingLink: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
        thumbnailLink: "https://example.com/thumbnail.jpg",
        midiLink: "https://example.com/midi.mid",
        lyricsLink: "https://example.com/lyrics.txt",
        songTitle: "Bài hát mẫu",
        singerName: "Ca sĩ mẫu",
        teachSingTitle: "Học hát bài hát mẫu",
        teachSingInstruct: "Đây là hướng dẫn học hát. Hãy lắng nghe kỹ và thực hành theo từng bước."
    )
    
    let viewModel = PerformDetailViewModel(lesson: samplePerformance)
    let homeViewModel = HomeViewModel()
    
    PerformDetailView(
        isPresent: .constant(true)
    )
    .environmentObject(viewModel)
    .environmentObject(homeViewModel)
    .environmentObject(PerformViewModel())
}
#endif
