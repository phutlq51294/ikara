//
//  PerformAudioView.swift
//  IKara
//
//  Created by admin on 18/11/25.
//

import SwiftUI

struct PerformAudioView: View {
    
    @EnvironmentObject var viewModel: PerformAudioViewModel
    @EnvironmentObject var parentViewModel: PerformDetailViewModel
    @EnvironmentObject var performViewModel: PerformViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    @Binding var isPresent: Bool
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                pitchView(geometry: geometry)
                
                if viewModel.isShowOverlayView {
                    ZStack {
                        overlayView
                        if viewModel.dialogType != .hidden {
                            dialogView(type: viewModel.dialogType)
                        }
                    }
                } else {
                    pauseView
                }
                
                if viewModel.score != nil {
                    resultView(geometry: geometry)
                }
            }
        }
        .background(
            backgroundView
        )
        .onAppear {
            viewModel.initialize()
        }
    }
    
    func dialogView(type: PerformDialog) -> some View {
        ResizeableDialogView(
            title: type.title,
            secondaryButtonTitle: Lang.cancel.localizedString,
            secondaryButtonTextColor: ColorDefine.gray8D8D8D.color,
            onPrimaryButtonTap: {
                switch viewModel.dialogType {
                case .exit:
                    exit()
                case .restart:
                    viewModel.onRestart()
                default: break
                }
            },
            onSecondaryButtonTap: {
                viewModel.dialogType = .hidden
            }
        )
    }
    
    func pitchView(geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            KaraokeView()
                .environmentObject(viewModel)
                .edgesIgnoringSafeArea(.all)
                .frame(height: geometry.size.height * 300 / 414)
                .padding(.top, 16)
            if !viewModel.lyricsGroups.isEmpty {
                LyricsView(lyricsGroups: viewModel.lyricsGroups, currentTime: viewModel.currentTime)
            } else {
                Spacer()
            }
        }
    }
    
    var overlayView: some View {
        ZStack(alignment: .topLeading) {
            Color.black.opacity(0.4)
                .edgesIgnoringSafeArea(.all)
            
            HStack(spacing: 0) {
                resumeView
                    .frame(width: 80)
                recordAgainView
                    .frame(width: 80)
                exitView
                    .frame(width: 80)
            }
            .padding(.top, 32)
            .padding(.leading, 38)
        }
    }
    
    var pauseView: some View {
        Button(action: {
            viewModel.pause()
        }, label: {
            Img.icPauseRecord.image
                .resizable()
                .frame(width: 60, height: 60)
        })
        .padding(.top, 32)
        .padding(.leading, 48)
    }
    
    var resumeView: some View {
        VStack(spacing: 6) {
            Button(action: {
                viewModel.play()
            }, label: {
                Img.icPlayRecord.image
                    .resizable()
                    .frame(width: 60, height: 60)
            })
            
            Text(Lang.onboardingContinue.localizedString)
                .foregroundColor(.white)
                .font(.roboto(.medium, size: 16))
        }
    }
    
    var recordAgainView: some View {
        VStack(spacing: 6) {
            Button(action: {
                viewModel.dialogType = .restart
            }, label: {
                Img.icRestart.image
                    .resizable()
                    .frame(width: 60, height: 60)
            })
            
            Text(Lang.recordAgain.localizedString)
                .foregroundColor(.white)
                .font(.roboto(.medium, size: 16))
        }
    }
    
    var exitView: some View {
        VStack(spacing: 6) {
            Button(action: {
                viewModel.dialogType = .exit
            }, label: {
                Img.icExit.image
                    .resizable()
                    .frame(width: 60, height: 60)
            })
            
            Text(Lang.exit.localizedString)
                .foregroundColor(.white)
                .font(.roboto(.medium, size: 16))
        }
    }
    
    func resultView(geometry: GeometryProxy) -> some View {
        let containerHeight = geometry.size.height
        let imgHeight: CGFloat = (334 / 414.0) * containerHeight
        return ZStack {
            backgroundView
            ZStack {
                Img.scoreEffectBg.image
                    .resizable()
                    .frame(width: imgHeight, height: imgHeight)
                
                scoreView
                
                concludeView(containerHeight: imgHeight)
            }
            .edgesIgnoringSafeArea(.all)
            .frame(width: containerHeight, height: containerHeight)
        }
    }
    
    var scoreView: some View {
        ZStack {
            Circle()
                .fill(ColorDefine.blue19A4FA.color)
                .frame(width: 160, height: 160)
            
            Circle()
                .fill(ColorDefine.purple1D114E.color)
                .frame(width: 154, height: 154)
            
            Text("\(viewModel.score ?? 0)")
                .font(.roboto(.bold, size: 70))
                .foregroundColor(ColorDefine.blue26FFFF.color)
        }
    }
    
    func concludeView(containerHeight: CGFloat) -> some View {
        return VStack {
            VStack(spacing: 5) {
                Text(Lang.yourScore.localizedString)
                    .font(.roboto(.bold, size: 24))
                    .foregroundColor(.white)
                // MARK: - Message
                Text(viewModel.description)
                    .font(.roboto(.regular, size: 16))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            Button(action: {
                exit()
            }) {
                Text(Lang.conclude.localizedString)
                    .font(.roboto(.bold, size: 18))
                    .foregroundColor(.white)
                    .frame(width: containerHeight, height: 50)
                    .background(ColorDefine.blue19A4FA.color)
                    .cornerRadius(5)
            }
        }
        .frame(height: containerHeight)
    }
    
    func exit() {
        OrientationManager.shared.forceLandscape = false
        AppOrientation.updateOrientation(.portrait)
        viewModel.onExit()
        parentViewModel.detailViewModel = nil
        performViewModel.detailViewModel = nil
        isPresent = false
        parentViewModel.isPresentAudioView = false
        performViewModel.isPresentedDetail = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.homeViewModel.hideTabbar = false
        }
    }
    
    var backgroundView: some View {
        LinearGradient.defaultBackground
            .edgesIgnoringSafeArea(.all)
    }
}

#Preview {
    let dummyURL = URL(fileURLWithPath: "/tmp/dummy")
    PerformAudioView(isPresent: .constant(false))
        .environmentObject(PerformAudioViewModel(lesson: .empty, midiPath: dummyURL, karaokePath: dummyURL))
}
