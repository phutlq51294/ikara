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
    @State private var headerAppeared = false
    @State private var videoAppeared = false
    @State private var titleAppeared = false
    @State private var instructAppeared = false
    @State private var buttonAppeared = false
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Group {
                if homeViewModel.useModernUI {
                    ModernColors.bgGradient1()
                } else {
                    backgroundView
                }
            }
            lessonView
        }
        .onAppear {
            viewModel.onInitial()
            withAnimation {
                headerAppeared = true
                videoAppeared = true
                titleAppeared = true
                instructAppeared = true
                buttonAppeared = true
            }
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
            ZStack {
                if homeViewModel.useModernUI {
                    Circle()
                        .fill(ModernColors.darkPurple.opacity(0.6))
                        .frame(width: 40, height: 40)
                        .overlay(
                            Circle()
                                .stroke(ModernColors.electricCyan.opacity(0.3), lineWidth: 1)
                        )
                }
                Img.icBackWhite.image
                    .resizable()
                    .frame(width: 16.w, height: 16.w)
            }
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
                .shadow(
                    color: homeViewModel.useModernUI ? ModernColors.electricCyan.opacity(0.3) : .clear,
                    radius: homeViewModel.useModernUI ? 8 : 0
                )
            Spacer()
            Color.clear.frame(width: 1, height: 1)
        }
        .padding(.horizontal, 13.w)
        .padding(.top, 19.h)
        .offset(y: headerAppeared ? 0 : -50)
        .opacity(headerAppeared ? 1 : 0)
        .animation(.spring(response: 0.6, dampingFraction: 0.7), value: headerAppeared)
    }
    
    var videoPlayerView: some View {
        LessonVideoPlayerView(
            videoURL: viewModel.lesson.teachSingLink,
            videoPlayerManager: viewModel.videoPlayerManager
        )
        .padding(.top, 38.h)
        .frame(width: 414.w, height: 227.w)
        .opacity(videoAppeared ? 1 : 0)
        .scaleEffect(videoAppeared ? 1 : 0.95)
        .animation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.2), value: videoAppeared)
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
                    .foregroundColor(
                        homeViewModel.useModernUI
                        ? ModernColors.electricCyan.opacity(0.7)
                        : ColorDefine.gray8D8D8D.color
                    )
            }
            Spacer()
        }
        .padding(.horizontal, 16.w)
        .padding(.top, 35.h)
        .opacity(titleAppeared ? 1 : 0)
        .offset(x: titleAppeared ? 0 : -30)
        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.4), value: titleAppeared)
    }
    
    var instructView: some View {
        Text(viewModel.lesson.teachSingInstruct)
            .font(.roboto(.regular, size: 16))
            .foregroundColor(Color.white)
            .padding(16.w)
            .background(
                RoundedRectangle(cornerRadius: homeViewModel.useModernUI ? 20 : 10)
                    .fill(
                        homeViewModel.useModernUI
                        ? LinearGradient(
                            colors: [ModernColors.deepPurple.opacity(0.8), ModernColors.darkPurple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        : LinearGradient(colors: [ColorDefine.purple281B69.color], startPoint: .top, endPoint: .bottom)
                    )
                    .overlay(
                        homeViewModel.useModernUI ?
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [ModernColors.electricPurple.opacity(0.5), ModernColors.neonBlue.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                        : nil
                    )
                    .shadow(
                        color: homeViewModel.useModernUI ? ModernColors.electricPurple.opacity(0.3) : Color.black.opacity(0.06),
                        radius: homeViewModel.useModernUI ? 15 : 16,
                        x: 0,
                        y: homeViewModel.useModernUI ? 8 : 4
                    )
            )
            .padding(.top, 22.h)
            .frame(width: ScreenUtils.width - 29)
            .opacity(instructAppeared ? 1 : 0)
            .offset(y: instructAppeared ? 0 : 30)
            .animation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.5), value: instructAppeared)
    }

    var trySingingView: some View {
        ZStack(alignment: .leading) {
            // Nút nền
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
                    .cornerRadius(homeViewModel.useModernUI ? 25 : 5)
            }
            .disabled(viewModel.progress < 1.0)
            
            // Progress bar với gradient
            (homeViewModel.useModernUI
             ? LinearGradient(
                colors: [ModernColors.electricCyan, ModernColors.neonBlue],
                startPoint: .leading,
                endPoint: .trailing
             )
             : LinearGradient(colors: [ColorDefine.blue19A4FA.color], startPoint: .leading, endPoint: .trailing)
            )
            .frame(
                width: 342.w * min(viewModel.progress, 1.0),
                height: 50
            )
            .cornerRadius(homeViewModel.useModernUI ? 25 : 5)
            .shadow(
                color: homeViewModel.useModernUI ? ModernColors.electricCyan.opacity(0.5) : .clear,
                radius: homeViewModel.useModernUI ? 15 : 0,
                y: homeViewModel.useModernUI ? 8 : 0
            )
            .allowsHitTesting(false)
            
            // Text overlay
            Text(Lang.trySinging.localizedString)
                .font(.roboto(.semiBold, size: 18))
                .foregroundColor(.white)
                .frame(width: 342.w, height: 50)
                .allowsHitTesting(false)
        }
        .padding(.bottom, 42.w)
        .opacity(buttonAppeared ? 1 : 0)
        .offset(y: buttonAppeared ? 0 : 30)
        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.7), value: buttonAppeared)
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
