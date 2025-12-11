import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel = HomeViewModel()
    @EnvironmentObject var mainViewModel: Application
    @ObservedObject var lessonViewModel = LessonViewModel()
    @ObservedObject var breathViewModel = BreathViewModel()
    @ObservedObject var performViewModel = PerformViewModel()
    @ObservedObject var rhythmViewModel = RhythmViewModel()
    @ObservedObject var practiceViewModel = PracticeViewModel()
    @State private var showEditProfile = false
    @State private var editProfileViewModel: EditProfileViewModel?
    @State private var meViewModel = MeViewModel()
    
    var body: some View {
        ZStack {
            TabBarControllerWrapper(
                selection: $viewModel.selectedTab,
                hideTabbar: $viewModel.hideTabbar,
                lessonViewModel: lessonViewModel,
                practiceViewModel: practiceViewModel,
                breathViewModel: breathViewModel,
                rhythmViewModel: rhythmViewModel,
                performViewModel: performViewModel,
                homeViewModel: viewModel
            )
            .overlay(tabBarOverlay, alignment: .bottom)
            .edgesIgnoringSafeArea(.all)
            
            DialogWaitingNewVersion(
                isPresented: $viewModel.shouldShowDialogWaitingReview,
                date: $viewModel.publishDate
            )
            
            // Popup cập nhật phiên bản
            DialogNewVersion(
                isPresented: $viewModel.shouldShowDialogVersion,
                storeUrl: $viewModel.storeUrl
            )
        }
    }
    
    private var tabBarOverlay: some View {
        Rectangle()
            .fill(Color.black)
            .frame(height: 90.h)
            .shadow(
                color: Color(red: 0.14, green: 0.16, blue: 0.42, opacity: 0.10),
                radius: 6.w
            )
            .overlay(
                HStack(alignment: .center, spacing: 0) {
                    TabItemView(homeViewModel: viewModel, tabItem: .lesson)
                    TabItemView(homeViewModel: viewModel, tabItem: .pratice)
                    TabItemView(homeViewModel: viewModel, tabItem: .breath)
                    TabItemView(homeViewModel: viewModel, tabItem: .rhythm)
                    TabItemView(homeViewModel: viewModel, tabItem: .perform)
                }
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top, 9.h)
            )
            .offset(y: viewModel.hideTabbar ? 120 : 0)
            .animation(.easeOut(duration: 0.25), value: viewModel.hideTabbar)
    }
    
    private var backgroundColor: Color {
        viewModel.selectedTab == .breath ? Color.white : Color.black
    }
}

// MARK: - UITabBarController Wrapper
struct TabBarControllerWrapper: UIViewControllerRepresentable {
    @Binding var selection: TabItem
    @Binding var hideTabbar: Bool
    
    let lessonViewModel: LessonViewModel
    let practiceViewModel: PracticeViewModel
    let breathViewModel: BreathViewModel
    let rhythmViewModel: RhythmViewModel
    let performViewModel: PerformViewModel
    let homeViewModel: HomeViewModel
    
    func makeUIViewController(context: Context) -> UITabBarController {
        let tabBarController = UITabBarController()
        if #available(iOS 17.0, *) {
            tabBarController.traitOverrides.horizontalSizeClass = .compact
        }
        tabBarController.tabBar.isHidden = true // Ẩn UITabBar vì dùng custom overlay
        
        // Tạo các view controllers cho từng tab
        let lessonVC = UIHostingController(
            rootView: NavigationContainer {
                LessonsView()
                    .environmentObject(lessonViewModel)
                    .environmentObject(homeViewModel)
            }
        )
        
        let practiceVC = UIHostingController(
            rootView: NavigationContainer {
                PracticeView()
                    .environmentObject(practiceViewModel)
                    .environmentObject(homeViewModel)
            }
        )
        
        let breathVC = UIHostingController(
            rootView: NavigationContainer {
                BreathView()
                    .environmentObject(breathViewModel)
                    .environmentObject(homeViewModel)
            }
        )
        
        let rhythmVC = UIHostingController(
            rootView: NavigationContainer {
                RhythmView()
                    .environmentObject(rhythmViewModel)
                    .environmentObject(homeViewModel)
            }
        )
        
        let performVC = UIHostingController(
            rootView: NavigationContainer {
                PerformView()
                    .environmentObject(performViewModel)
                    .environmentObject(homeViewModel)
            }
        )
        
        // Set view controllers theo thứ tự TabItem.rawValue
        // TabItem: lesson(0), pratice(1), perform(2), breath(3), rhythm(4)
        tabBarController.viewControllers = [
            lessonVC,      // .lesson (0)
            practiceVC,    // .pratice (1)
            performVC,     // .perform (2)
            breathVC,      // .breath (3)
            rhythmVC       // .rhythm (4)
        ]
        
        // Set selected index ban đầu
        tabBarController.selectedIndex = selection.rawValue
        
        // Set delegate để theo dõi thay đổi tab
        tabBarController.delegate = context.coordinator
        
        return tabBarController
    }
    
    func updateUIViewController(_ tabBarController: UITabBarController, context: Context) {
        // Cập nhật selected index khi selection thay đổi
        if tabBarController.selectedIndex != selection.rawValue {
            tabBarController.selectedIndex = selection.rawValue
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITabBarControllerDelegate {
        let parent: TabBarControllerWrapper
        
        init(_ parent: TabBarControllerWrapper) {
            self.parent = parent
        }
        
        func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
            // Cập nhật selection khi user tap tab
            if let index = tabBarController.viewControllers?.firstIndex(of: viewController),
               let tabItem = TabItem(rawValue: index) {
                parent.selection = tabItem
            }
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(Application())
        .environment(\.locale, Locale(identifier: "vi"))
}
