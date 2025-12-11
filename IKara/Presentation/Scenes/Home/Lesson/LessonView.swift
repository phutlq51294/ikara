//
//  LessionView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI

struct LessonsView: View {
    @EnvironmentObject var viewModel: LessonViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    var lessonDetailViewModel: LessonViewModel?
    
    var body: some View {
        ZStack {
            // Gradient nền toàn màn hình
            backgroundView.edgesIgnoringSafeArea(.all)
            VStack {
                TabHeader(title: Localization.lesson.localizedString)
                ZStack {
                    if viewModel.fetchState == .loading {
                        LoadingView()
                            .transition(.opacity)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    } else {
                        LessonsContentView(
                            viewModel: viewModel,
                            homeViewModel: homeViewModel
                        )
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .navigationDestinationIfAvailable($viewModel.isPresentedDetail, destination: {
            ZStack {
                if let selectedLesson = viewModel.selectedLesson,
                   let detailViewModel = viewModel.detailViewModel {
                    LessonDetailView(
                        progress: selectedLesson.progress,
                        isPresent: $viewModel.isPresentedDetail,
                        image: selectedLesson.image
                    )
                    .hiddenNavigationBar()
                    .environmentObject(homeViewModel)
                    .environmentObject(viewModel)
                    .environmentObject(detailViewModel)
                } else {
                    EmptyView()
                }
            }
        })
        .onAppear {
            viewModel.getLesson()
            viewModel.getLessonProgress()
        }
        .edgesIgnoringSafeArea(.all)
    }
    
    private var contentTopPadding: CGFloat {
        TabHeaderDefaults.contentTopPadding
    }
    
    var backgroundView: some View {
        LinearGradient.defaultBackground
            .edgesIgnoringSafeArea(.all)
    }
}

private struct LessonsContentView: View {
    @ObservedObject var viewModel: LessonViewModel
    @ObservedObject var homeViewModel: HomeViewModel
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack {
                if viewModel.lessonParts.isEmpty {
                    EmptyView()
                } else {
                    ForEach(1...viewModel.lessonParts.count, id: \.self) { partNumber in
                        partSection(for: partNumber)
                    }
                }
            }
            .padding(.bottom, 90.h)
        }
    }
    
    @ViewBuilder
    private func partSection(for partNumber: Int) -> some View {
        sectionHeader(for: partNumber)
            .padding(.top, partNumber == 1 ? 0.h : 26.h)
            .padding(.bottom, 46.h)
        
        ForEach(getLessonIndicesForPart(partNumber), id: \.self) { lessonIndex in
            lessonButton(for: lessonIndex)
                .id(lessonIndex)
            
            if isNotLastLessonInPart(lessonIndex, partNumber) {
                DotLine()
                    .frame(height: 44.h)
                Spacer()
                    .frame(height: 4.h)
            }
        }
    }
    
    private func sectionHeader(for partNumber: Int) -> some View {
        Text(getHeaderTitleForPart(partNumber))
            .font(.roboto(.bold, size: 24.h))
            .foregroundColor(.white)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
            .frame(width: 270.w, alignment: .center)
            .padding(.vertical, 16.h)
            .frame(width: 342.w)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(ColorDefine.purple672FE4.color)
            )
    }
    
    private func lessonButton(for lessonIndex: Int) -> some View {
        Button(action: {
            guard viewModel.canAccessLesson(lessonIndex) else { return }
            let canPresent = viewModel.selectLesson(lessonIndex)
            guard canPresent else { return }
            homeViewModel.hideTabbar = true
            viewModel.isPresentedDetail = true
        }) {
            if !viewModel.canAccessLesson(lessonIndex) {
                LessonItemViewLocked(
                    image: getLessonImage(for: lessonIndex),
                    title: getLessonTitle(for: lessonIndex),
                    progress: viewModel.progressValue(for: lessonIndex)
                )
            } else if viewModel.isLessonInProgress(lessonIndex) {
                LessonItemViewInActive(
                    image: getLessonImage(for: lessonIndex),
                    title: getLessonTitle(for: lessonIndex),
                    progress: viewModel.progressValue(for: lessonIndex)
                )
            } else {
                LessonItemView(
                    image: getLessonImage(for: lessonIndex),
                    title: getLessonTitle(for: lessonIndex),
                    progress: viewModel.progressValue(for: lessonIndex)
                )
            }
        }
        .disabled(!viewModel.canAccessLesson(lessonIndex))
    }
    
    // MARK: - Helper Functions
    private func getHeaderTitleForPart(_ partNumber: Int) -> String {
        viewModel.getPartTitle(for: partNumber)
    }
    
    private func getLessonIndicesForPart(_ partNumber: Int) -> [Int] {
        viewModel.getLessonIndicesForPart(partNumber)
    }
    
    private func isNotLastLessonInPart(_ lessonIndex: Int, _ partNumber: Int) -> Bool {
        let lessonIndices = getLessonIndicesForPart(partNumber)
        return lessonIndex != lessonIndices.last
    }
    
    private func getLessonImage(for lessonIndex: Int) -> String {
        return "lesson\(lessonIndex + 1)"
    }
    
    private func getLessonTitle(for lessonIndex: Int) -> String {
        viewModel.getLessonTitleForView(at: lessonIndex)
    }
}

// Extension để dùng .if cho view
extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

struct DotLine: View {
    var body: some View {
        Img.DotLine.image
            .resizable()
            .frame(width: 2.w, height: 33.h)
            .scaledToFit()
    }
}
