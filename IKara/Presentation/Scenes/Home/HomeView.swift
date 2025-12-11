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
    @State private var showAIChat = false
    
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
            
            DialogNewVersion(
                isPresented: $viewModel.shouldShowDialogVersion,
                storeUrl: $viewModel.storeUrl
            )
            
            if viewModel.showNewFeatures {
                FloatingAIButton(showAIChat: $showAIChat)
                    .zIndex(999)
            }
        }
        .sheet(isPresented: $showAIChat) {
            NavigationView {
                AiChatView()
                    .navigationBarTitleDisplayMode(.inline)
                    .navigationBarItems(
                        leading: Text(Localization.aiChatTitle.localizedString)
                            .font(.roboto(.bold, size: 18.h))
                            .foregroundColor(.white),
                        trailing: Button(action: {
                            showAIChat = false
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 24.w))
                                .foregroundColor(.gray)
                        }
                    )
                    .background(
                        NavigationConfigurator { nav in
                            nav.navigationBar.barTintColor = UIColor.black
                            nav.navigationBar.isTranslucent = false
                        }
                    )
            }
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
        
        tabBarController.viewControllers = [
            lessonVC,      // .lesson (0)
            practiceVC,    // .pratice (1)
            performVC,     // .perform (2)
            breathVC,      // .breath (3)
            rhythmVC       // .rhythm (4)
        ]
        
        tabBarController.selectedIndex = selection.rawValue
        
        tabBarController.delegate = context.coordinator
        
        return tabBarController
    }
    
    func updateUIViewController(_ tabBarController: UITabBarController, context: Context) {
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
            if let index = tabBarController.viewControllers?.firstIndex(of: viewController),
               let tabItem = TabItem(rawValue: index) {
                parent.selection = tabItem
            }
        }
    }
}

struct FloatingAIButton: View {
    @State private var position = CGPoint(x: ScreenUtils.width - 80.w, y: ScreenUtils.height - 200.h)
    @State private var isDragging = false
    @Binding var showAIChat: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            ColorDefine.blue19A4FA.color.opacity(0.3),
                            Color.clear
                        ]),
                        center: .center,
                        startRadius: 5,
                        endRadius: 35
                    )
                )
                .frame(width: 70.w, height: 70.w)
                .blur(radius: 5)
            
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            ColorDefine.blue19A4FA.color,
                            ColorDefine.blue19A4FA.color.opacity(0.8)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 60.w, height: 60.w)
                .shadow(color: Color.black.opacity(0.3), radius: 8.w, x: 0, y: 4.h)
            
            VStack(spacing: 2.h) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 24.w, weight: .semibold))
                    .foregroundColor(.white)
                Text("AI")
                    .font(.system(size: 10.w, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .scaleEffect(isDragging ? 1.1 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isDragging)
        .position(position)
        .gesture(
            DragGesture()
                .onChanged { value in
                    isDragging = true
                    position = value.location
                }
                .onEnded { value in
                    isDragging = false
                    snapToEdge()
                }
        )
        .onTapGesture {
            if !isDragging {
                showAIChat = true
            }
        }
    }
    
    private func snapToEdge() {
        let screenWidth = ScreenUtils.width
        let screenHeight = ScreenUtils.height
        let padding: CGFloat = 40.w
        
        var newX = position.x
        var newY = position.y
        
        if position.x < screenWidth / 2 {
            newX = padding
        } else {
            newX = screenWidth - padding
        }
        
        newY = max(padding + 50.h, min(screenHeight - padding - 90.h, newY))
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            position = CGPoint(x: newX, y: newY)
        }
    }
}

struct NavigationConfigurator: UIViewControllerRepresentable {
    var configure: (UINavigationController) -> Void = { _ in }
    
    func makeUIViewController(context: Context) -> UIViewController {
        UIViewController()
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        if let nav = uiViewController.navigationController {
            configure(nav)
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(Application())
        .environment(\.locale, Locale(identifier: "vi"))
}
