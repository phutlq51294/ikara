//
//  PerformView.swift
//  IKara
//
//  Created by MTDU on 15/5/25.
//

import SwiftUI

struct PerformView: View {
    @EnvironmentObject var viewModel: PerformViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    
    var body: some View {
        ZStack {
            // Gradient nền toàn màn hình
            backgroundView
            
            VStack {
                ZStack(alignment: .topLeading) {
                    TabHeader(
                        title: Localization.perform.localizedString
                    )
                    HStack {
                        Spacer()
                        ZStack {
                            if let profileImageLink = UserManager.shared.getCurrentUser()?.profileImageLink {
                                NetworkImageView(
                                    url: profileImageLink,
                                    width: 25.w,
                                    height: 25.w,
                                    placeHolderImage: Img.Defauftavatar.image
                                )
                                .clipShape(.circle)
                            } else {
                                Img.icPersonCircle.image
                                    .resizable()
                                    .frame(width: 20.w, height: 20.w)
                            }
                        }
                        .padding(.bottom, 4.h)
                        .padding(.trailing, TabHeaderDefaults.leadingPadding)
                        .onTapGesture {
                            homeViewModel.hideTabbar = true
                            viewModel.isPresentedDetail = true
                            viewModel.navigationPerformType = .profile
                            viewModel.meViewModel = MeViewModel()
                        }
                    }
                    .padding(.top, TabHeaderDefaults.topPadding)
                }
                if viewModel.fetchState == .loading {
                    LoadingView()
                        .transition(.opacity)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    // Nội dung cuộn
                    PerformListView(
                        items: viewModel.performanceLessons,
                        onTapItem: { item in
                            homeViewModel.hideTabbar = true
                            viewModel.onTapItem(lesson: item)
                        }
                    )
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .navigationDestinationIfAvailable($viewModel.isPresentedDetail, destination: {
            destinationView
        }).edgesIgnoringSafeArea(.all)
        
            .onAppear {
                viewModel.getLesssons()
            }
    }
    
    @ViewBuilder var destinationView: some View {
        ZStack {
            switch viewModel.navigationPerformType {
            case .performDetail:
                if let detailViewModel = viewModel.detailViewModel {
                    PerformDetailView(
                        isPresent: $viewModel.isPresentedDetail
                    )
                    .hiddenNavigationBar()
                    .environmentObject(homeViewModel)
                    .environmentObject(viewModel)
                    .environmentObject(detailViewModel)
                } else {
                    Color.clear
                }
            case .profile:
                if let meviewModel = viewModel.meViewModel {
                    MeView(onBack: {
                        viewModel.meViewModel = nil
                        viewModel.isPresentedDetail = false
                        homeViewModel.hideTabbar = false
                    })
                    .hiddenNavigationBar()
                    .environmentObject(meviewModel)
                } else {
                    Color.clear
                }
            default:
                Color.clear
            }
        }
    }
    
    private var contentTopPadding: CGFloat {
        TabHeaderDefaults.contentTopPadding
    }
    
    var backgroundView: some View {
        LinearGradient.defaultBackground
    }
}

struct PerformListView: View {
    let items: [Performance]
    let columns = 2
    let onTapItem: ValueCallback<Performance>
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            CompatibleLazyVStack(spacing: 16) {
                ForEach(items.chunked(into: 2), id: \.self) { rowItems in
                    HStack(spacing: 16) {
                        ForEach(rowItems) { item in
                            PerformItemView(
                                imageURL: item.thumbnailLink,
                                title: item.songTitle,
                                subtitle: item.singerName
                            )
                            .onTapGesture {
                                onTapItem(item)
                            }
                        }
                        // Nếu chỉ có 1 item trong hàng, thêm khoảng trắng để căn đều
                        if rowItems.count == 1 {
                            Spacer()
                        }
                    }
                }
            }
            .padding(.bottom, 90.h)
        }
    }
    
    private var rowCount: Int {
        (items.count + columns - 1) / columns
    }
}
enum NavigationPerformType {
    case performDetail
    case profile
}

#Preview {
    PerformView()
        .environmentObject(PerformViewModel())
}
