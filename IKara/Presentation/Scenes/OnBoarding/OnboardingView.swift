//
//  OnboardingView.swift
//  IKara
//
//  Created by MTDU on 8/7/25.
//

import SwiftUI

// Enum quản lý các stage của Onboarding
enum OnboardingStage {
    case genre
    case target
}

// View cha điều hướng giữa các stage
struct OnboardingView: View {
    @EnvironmentObject var app: Application
    @State private var stage: OnboardingStage = .genre
    @State private var selectedGenres: Set<String> = []
    @State private var selectedTargets: Set<String> = []
    
    var body: some View {
        ZStack {
            // Nền gradient tím
            LinearGradient(
                gradient: Gradient(colors: [
                    ColorDefine.purple201355.color,
                    ColorDefine.purple100932.color
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .edgesIgnoringSafeArea(.all)

            VStack {
                Group {
                    switch stage {
                    case .genre:
                        OnboardingGenreView(selectedGenres: $selectedGenres)
                    case .target:
                        OnboardingTargetView(selectedTargets: $selectedTargets)
                    }
                }
                .padding(.top, 0)
                Spacer()
                
                Button(action: handleNextStage) {
                    Text(Localization.onboardingContinue.localizedString)
                        .font(.roboto(.bold, size: 18.h))
                        .foregroundColor(
                            (stage == .genre ? selectedGenres.isEmpty : selectedTargets.isEmpty)
                            ? ColorDefine.gray8D8D8D.color : Color.white
                        )
                        .frame(width: 342.w, height: 50.h)
                        .background(
                            (stage == .genre ? selectedGenres.isEmpty : selectedTargets.isEmpty)
                            ? ColorDefine.purple211D33.color : ColorDefine.blue19A4FA.color
                        )
                        .cornerRadius(5)
                }
                .buttonStyle(RoundedButtonStyle(
                    disabled: stage == .genre ? selectedGenres.isEmpty : selectedTargets.isEmpty
                ))
                .scaleEffect(1.0)
                .padding(.bottom, 84.h)
                .frame(width: 342.w, height: 50.h)
                .disabled(stage == .genre ? selectedGenres.isEmpty : selectedTargets.isEmpty)
            }
            .padding(.horizontal, 36.w)
            .zIndex(1000)
        }
    }
    
    private func handleNextStage() {
        switch stage {
        case .genre:
            stage = .target
        case .target:
            print("[OnboardingView] Hoàn thành onboarding, chuyển về home")
            UserDefaults.standard.saveOnboardingCompleted()
            app.page = .home
        }
    }
}

struct RoundedButtonStyle: ButtonStyle {
    var disabled: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(disabled ? ColorDefine.gray8D8D8D.color : Color.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(disabled ? ColorDefine.purple211D33.color : ColorDefine.blue19A4FA.color)
            .cornerRadius(5)
    }
}

// View chọn dòng nhạc
struct OnboardingGenreView: View {
    @Binding var selectedGenres: Set<String>
    
    let genres = [
        Localization.onboardingGenreFolk.localizedString,
        Localization.onboardingGenreClassical.localizedString,
        Localization.onboardingGenreRed.localizedString,
        Localization.onboardingGenreYellow.localizedString,
        Localization.onboardingGenrePop.localizedString,
        Localization.onboardingGenreRevolutionary.localizedString,
        Localization.onboardingGenreCountryside.localizedString
    ]
    
    var body: some View {
        ZStack {
            // Ảnh nền riêng cho màn này
            Img.onboardingImg.image
                .resizable()
                .frame(width: 485.4.h, height: 445.5.h)
                .padding(.top, -468.h)
                .padding(.trailing, -266.w)
            
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 34.5.h)
                // Tiêu đề
                Text(Localization.onboardingGenreTitle.localizedString)
                    .font(.roboto(.medium, size: 22.h))
                    .foregroundColor(.white)
                    .offset(x: -0.5.w)
                Spacer().frame(height: 21.h)
                // Mô tả
                Text(Localization.onboardingGenreDescription.localizedString)
                    .font(.roboto(.regular, size: 16.h))
                    .lineSpacing(1.25)
                    .frame(width: 235.w, height: 40.h)
                    .foregroundColor(.white)
                Spacer().frame(height: 83.5.h)
                // Danh sách lựa chọn
                ForEach(genres, id: \.self) { genre in
                    GenreRow(title: genre, isSelected: selectedGenres.contains(genre)) {
                        if selectedGenres.contains(genre) {
                            selectedGenres.remove(genre)
                        } else {
                            selectedGenres.insert(genre)
                        }
                    }
                    Spacer().frame(height: 8.h)
                }
                Spacer()
            }
            .padding(.horizontal, 36.w)
            .padding(.top)
            .zIndex(1000)
        }
    }
}

// View chọn đối tượng (stage 2)
struct OnboardingTargetView: View {
    @Binding var selectedTargets: Set<String>
    
    let targets = [
        Localization.onboardingTargetEntertainment.localizedString,
        Localization.onboardingTargetCompose.localizedString,
        Localization.onboardingTargetCommunity.localizedString,
        Localization.onboardingTargetRhythm.localizedString,
        Localization.onboardingTargetOther.localizedString
    ]
    
    var body: some View {
        ZStack {
            // Ảnh nền riêng cho màn này (ví dụ ảnh khác, kích thước khác)
            Img.onboardingImg2.image
                .resizable()
                .frame(width: 485.4, height: 490.52)
                .padding(.top, -419.h)
                .padding(.trailing, -202.w)
            
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 34.5.h)
                Text(Localization.onboardingTargetTitle.localizedString)
                    .font(.roboto(.medium, size: 22.h))
                    .foregroundColor(.white)
                    .offset(x: 0.5.w)
                Spacer().frame(height: 21.h)
                Text(Localization.onboardingTargetDescription.localizedString)
                    .font(.roboto(.regular, size: 16.h))
                    .kerning(0.4)
                    .lineSpacing(1.25)
                    .frame(width: 296.w, height: 40.h)
                    .foregroundColor(.white)
                Spacer().frame(height: 83.5.h)
                ForEach(targets, id: \.self) { target in
                    GenreRow(title: target, isSelected: selectedTargets.contains(target)) {
                        if selectedTargets.contains(target) {
                            selectedTargets.remove(target)
                        } else {
                            selectedTargets.insert(target)
                        }
                    }
                    Spacer().frame(height: 8.h)
                }
                Spacer()
            }
            .padding(.horizontal, 36.w)
            .padding(.top)
            .zIndex(1000)
        }
    }
}

struct GenreRow: View {
    let title: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                Spacer().frame(width: 19.h)
                Text(title)
                    .font(.roboto(.regular, size: 16.h))
                    .foregroundColor(.white)
                    .offset(y: -0.5.h)
                Spacer()
                if isSelected {
                    Img.icCheck.image
                        .resizable()
                        .frame(width: 19.h, height: 19.h)
                        .offset(y: 0.5)
                } else {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(ColorDefine.purple190F47.color)
                        .frame(width: 19.h, height: 19.h)
                        .offset(y: 0.5.h)
                }
                Spacer().frame(width: 20.w)
            }
            .frame(width: 342.w, height: 60.h)
            .background(ColorDefine.purple281B69.color)
            .cornerRadius(5.h)
            .overlay(
                RoundedRectangle(cornerRadius: 5.h)
                    .stroke(isSelected ? ColorDefine.blue19A4FA.color : Color.clear, lineWidth: 1.h)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(1.0)
    }
}

struct OnboardingGenreView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
    }
}
