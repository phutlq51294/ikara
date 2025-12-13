
import SwiftUI

struct LessonsView: View {
    @EnvironmentObject var viewModel: LessonViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    var lessonDetailViewModel: LessonViewModel?
    @State private var showStreakView = false
    @State private var showAIChat = false
    
    var body: some View {
        ZStack {
            (homeViewModel.useModernUI ? ModernColors.bgGradient1() : LinearGradient.defaultBackground)
                .edgesIgnoringSafeArea(.all)
            VStack(spacing: 0) {
                ZStack(alignment: .top) {
                    TabHeader(title: Localization.lesson.localizedString)
                    
                    if homeViewModel.showNewFeatures {
                        HStack {
                            Spacer()
                            streakButton
                                .padding(.trailing, 16.5.w)
                        }
                        .padding(.top, TabHeaderDefaults.topPadding)
                    }
                }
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
            
            if homeViewModel.showNewFeatures {
                FloatingAIButton(showAIChat: $showAIChat)
                    .environmentObject(homeViewModel)
                    .zIndex(999)
            }
        }
        .sheet(isPresented: $showAIChat) {
            NavigationView {
                AiChatView()
                    .environmentObject(homeViewModel)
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
                                .foregroundColor(
                                    homeViewModel.useModernUI
                                    ? ModernColors.electricCyan.opacity(0.7)
                                    : .gray
                                )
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
        .navigationDestinationIfAvailable($showStreakView, destination: {
            DailyStreakView()
        })
        .onAppear {
            viewModel.getLesson()
            viewModel.getLessonProgress()
        }
        .edgesIgnoringSafeArea(.all)
    }
    
    private var streakButton: some View {
        Button(action: {
            showStreakView = true
        }) {
            HStack(spacing: 6) {
                Text("🔥")
                    .font(.system(size: 16))
                
                VStack(alignment: .leading, spacing: 0) {
                    Text("0")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("ngày")
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                homeViewModel.useModernUI
                ? LinearGradient(
                    gradient: Gradient(colors: [
                        ModernColors.sunsetOrange,
                        ModernColors.hotPink
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                : LinearGradient(
                    gradient: Gradient(colors: [
                        Color.orange.opacity(0.9),
                        Color.red.opacity(0.9)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(22)
            .shadow(
                color: homeViewModel.useModernUI ? ModernColors.sunsetOrange.opacity(0.5) : Color.orange.opacity(0.5),
                radius: 6,
                x: 0,
                y: 3
            )
        }
    }
    
    private var contentTopPadding: CGFloat {
        TabHeaderDefaults.contentTopPadding
    }
    
}

private struct LessonsContentView: View {
    @ObservedObject var viewModel: LessonViewModel
    @ObservedObject var homeViewModel: HomeViewModel
    @State private var sectionsAppeared: Set<Int> = []
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack {
                if viewModel.lessonParts.isEmpty {
                    EmptyView()
                } else {
                    ForEach(1...viewModel.lessonParts.count, id: \.self) { partNumber in
                        partSection(for: partNumber)
                            .opacity(sectionsAppeared.contains(partNumber) ? 1 : 0)
                            .offset(y: sectionsAppeared.contains(partNumber) ? 0 : 30)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(partNumber - 1) * 0.15), value: sectionsAppeared)
                            .onAppear {
                                sectionsAppeared.insert(partNumber)
                            }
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
        ZStack {
            // Glow effect background
            if homeViewModel.useModernUI {
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        RadialGradient(
                            colors: [ModernColors.electricPurple.opacity(0.4), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 150
                        )
                    )
                    .blur(radius: 20)
            }
            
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
                    RoundedRectangle(cornerRadius: homeViewModel.useModernUI ? 20 : 10)
                        .fill(
                            homeViewModel.useModernUI
                            ? LinearGradient(
                                colors: [ModernColors.electricPurple, ModernColors.neonBlue.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            : LinearGradient(
                                colors: [ColorDefine.purple672FE4.color, ColorDefine.purple672FE4.color],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            homeViewModel.useModernUI ?
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(
                                    LinearGradient(
                                        colors: [ModernColors.neonBlue.opacity(0.6), ModernColors.electricPurple.opacity(0.4)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 2
                                )
                            : nil
                        )
                )
                .shadow(
                    color: homeViewModel.useModernUI ? ModernColors.electricPurple.opacity(0.5) : .clear,
                    radius: homeViewModel.useModernUI ? 20 : 0,
                    y: homeViewModel.useModernUI ? 10 : 0
                )
        }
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
                    progress: viewModel.progressValue(for: lessonIndex),
                    useModernUI: homeViewModel.useModernUI
                )
            } else if viewModel.isLessonInProgress(lessonIndex) {
                LessonItemViewInActive(
                    image: getLessonImage(for: lessonIndex),
                    title: getLessonTitle(for: lessonIndex),
                    progress: viewModel.progressValue(for: lessonIndex),
                    useModernUI: homeViewModel.useModernUI
                )
            } else {
                LessonItemView(
                    image: getLessonImage(for: lessonIndex),
                    title: getLessonTitle(for: lessonIndex),
                    progress: viewModel.progressValue(for: lessonIndex),
                    useModernUI: homeViewModel.useModernUI
                )
            }
        }
        .disabled(!viewModel.canAccessLesson(lessonIndex))
    }
    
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



struct DailyMission: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let progress: Int
    let total: Int
    let reward: String
    
    var isCompleted: Bool {
        progress >= total
    }
    
    var progressPercentage: Double {
        Double(progress) / Double(total)
    }
}

struct StreakData {
    var currentStreak: Int
    var longestStreak: Int
    var totalDays: Int
    var weekProgress: [DayProgress]
    var monthProgress: [MonthDay]
    var achievements: [StreakAchievement]
    var dailyMissions: [DailyMission]
    
    static var sample: StreakData {
        StreakData(
            currentStreak: 0,
            longestStreak: 0,
            totalDays: 0,
            weekProgress: [
                DayProgress(day: "T2", date: "09/12", completed: false),
                DayProgress(day: "T3", date: "10/12", completed: false),
                DayProgress(day: "T4", date: "11/12", completed: false, isToday: true),
                DayProgress(day: "T5", date: "12/12", completed: false),
                DayProgress(day: "T6", date: "13/12", completed: false),
                DayProgress(day: "T7", date: "14/12", completed: false),
                DayProgress(day: "CN", date: "15/12", completed: false)
            ],
            monthProgress: generateMonthProgress(),
            achievements: [
                StreakAchievement(
                    title: "Người mới bắt đầu",
                    description: "Hoàn thành 3 ngày liên tiếp",
                    icon: "🎯",
                    unlocked: false,
                    color: .green
                ),
                StreakAchievement(
                    title: "Tuần đầu tiên",
                    description: "Hoàn thành 7 ngày liên tiếp",
                    icon: "🔥",
                    unlocked: false,
                    color: .orange
                ),
                StreakAchievement(
                    title: "Hai tuần liên tiếp",
                    description: "Hoàn thành 14 ngày liên tiếp",
                    icon: "⭐",
                    unlocked: false,
                    color: .blue
                ),
                StreakAchievement(
                    title: "Tháng hoàn hảo",
                    description: "Hoàn thành 30 ngày liên tiếp",
                    icon: "🏆",
                    unlocked: false,
                    color: .purple
                )
            ],
            dailyMissions: [
                DailyMission(
                    title: "Hoàn thành 1 bài học",
                    description: "Học ít nhất 1 bài trong ngày",
                    icon: "📚",
                    progress: 0,
                    total: 1,
                    reward: "+10 XP"
                ),
                DailyMission(
                    title: "Luyện tập 15 phút",
                    description: "Dành 15 phút luyện giọng mỗi ngày",
                    icon: "⏱️",
                    progress: 0,
                    total: 15,
                    reward: "+20 XP"
                ),
                DailyMission(
                    title: "Thực hiện 5 bài tập thở",
                    description: "Hoàn thành 5 bài tập hơi thở",
                    icon: "🌬️",
                    progress: 0,
                    total: 5,
                    reward: "+15 XP"
                ),
                DailyMission(
                    title: "Hát 3 bài hát",
                    description: "Thực hiện 3 bài hát bất kỳ",
                    icon: "🎤",
                    progress: 0,
                    total: 3,
                    reward: "+25 XP"
                )
            ]
        )
    }
    
    static func generateMonthProgress() -> [MonthDay] {
        var days: [MonthDay] = []
        let calendar = Calendar.current
        let today = Date()
        
        let components = calendar.dateComponents([.year, .month], from: today)
        guard let firstDay = calendar.date(from: components) else { return [] }
        
        let range = calendar.range(of: .day, in: .month, for: today)!
        let numDays = range.count
        
        let firstWeekday = calendar.component(.weekday, from: firstDay)
        let emptyDays = (firstWeekday + 5) % 7
        for _ in 0..<emptyDays {
            days.append(MonthDay(day: 0, completed: false, isToday: false))
        }
        
        let currentDay = calendar.component(.day, from: today)
        for day in 1...numDays {
            let completed = false
            let isToday = day == currentDay
            days.append(MonthDay(day: day, completed: completed, isToday: isToday))
        }
        
        return days
    }
}

struct DayProgress: Identifiable {
    let id = UUID()
    let day: String
    let date: String
    let completed: Bool
    var isToday: Bool = false
}

struct MonthDay: Identifiable {
    let id = UUID()
    let day: Int
    let completed: Bool
    let isToday: Bool
}

struct StreakAchievement: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let unlocked: Bool
    let color: Color
}

struct DailyStreakView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var streakData = StreakData.sample
    @State private var selectedTab: Int = 0
    
    private var tabOptions: [String] {
        ["Lịch tháng", "Nhiệm vụ", "Thành tích"]
    }
    
    var body: some View {
        ZStack {
            backgroundGradient
            contentScrollView
        }
        .navigationBarTitle("Daily Streak", displayMode: .inline)
        .navigationBarBackButtonHidden(false)
        .onAppear { configureNavigationBar() }
    }
    
    private var backgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.2, green: 0.15, blue: 0.35),
                Color(red: 0.15, green: 0.1, blue: 0.25)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .edgesIgnoringSafeArea(.all)
    }
    
    private var contentScrollView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                headerStatsView
                weekProgressView
                segmentedControl
                
                if selectedTab == 0 {
                    monthCalendarView
                } else if selectedTab == 1 {
                    dailyMissionsView
                } else {
                    achievementsView
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 40)
        }
    }
    
}

extension DailyStreakView {
    var headerStatsView: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(LinearGradient(gradient: Gradient(colors: [Color.orange.opacity(0.3), Color.red.opacity(0.3)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 120, height: 120)
                VStack(spacing: 8) {
                    Text("🔥").font(.system(size: 50))
                    Text("\(streakData.currentStreak)").font(.system(size: 36, weight: .bold)).foregroundColor(.white)
                    Text("ngày liên tiếp").font(.system(size: 14, weight: .medium)).foregroundColor(.white.opacity(0.7))
                }
            }
            HStack(spacing: 20) {
                statCard(title: "Kỷ lục", value: "\(streakData.longestStreak)", icon: "⭐", color: .yellow)
                statCard(title: "Tổng ngày", value: "\(streakData.totalDays)", icon: "📊", color: .blue)
            }
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.05)).overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1)))
    }
    
    var weekProgressView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tuần này").font(.system(size: 18, weight: .bold)).foregroundColor(.white)
            HStack(spacing: 8) {
                ForEach(streakData.weekProgress) { day in
                    VStack(spacing: 8) {
                        Text(day.day).font(.system(size: 12, weight: .medium)).foregroundColor(.white.opacity(0.6))
                        ZStack {
                            Circle().fill(day.completed ? Color.green : Color.white.opacity(0.1)).frame(width: 40, height: 40)
                            if day.isToday { Circle().stroke(Color.orange, lineWidth: 3).frame(width: 44, height: 44) }
                            if day.completed { Image(systemName: "checkmark").foregroundColor(.white).font(.system(size: 16, weight: .bold)) }
                        }
                        Text(day.date).font(.system(size: 10, weight: .medium)).foregroundColor(.white.opacity(0.4))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.05)).overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.1), lineWidth: 1)))
    }
    
    var segmentedControl: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabOptions.count, id: \.self) { index in
                Button(action: { selectedTab = index }) {
                    Text(tabOptions[index]).font(.system(size: 14, weight: .semibold)).foregroundColor(selectedTab == index ? .white : .white.opacity(0.5)).frame(maxWidth: .infinity).padding(.vertical, 12).background(RoundedRectangle(cornerRadius: 12).fill(selectedTab == index ? Color.purple.opacity(0.6) : Color.clear))
                }
            }
        }
        .padding(4)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.05)).overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.1), lineWidth: 1)))
    }
}

extension DailyStreakView {
    var monthCalendarView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tháng 12/2024").font(.system(size: 18, weight: .bold)).foregroundColor(.white)
            HStack(spacing: 4) {
                ForEach(["T2", "T3", "T4", "T5", "T6", "T7", "CN"], id: \.self) { day in
                    Text(day).font(.system(size: 12, weight: .medium)).foregroundColor(.white.opacity(0.5)).frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 8)
            let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(streakData.monthProgress) { monthDay in
                    if monthDay.day == 0 {
                        Color.clear.frame(height: 44)
                    } else {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8).fill(monthDay.completed ? Color.green.opacity(0.3) : monthDay.isToday ? Color.orange.opacity(0.2) : Color.white.opacity(0.05))
                            if monthDay.isToday { RoundedRectangle(cornerRadius: 8).stroke(Color.orange, lineWidth: 2) }
                            Text("\(monthDay.day)").font(.system(size: 14, weight: .medium)).foregroundColor(monthDay.isToday ? .orange : monthDay.completed ? .green : .white.opacity(0.6))
                        }
                        .frame(height: 44)
                    }
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.05)).overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.1), lineWidth: 1)))
    }
    
    var dailyMissionsView: some View {
        VStack(spacing: 12) {
            ForEach(streakData.dailyMissions) { mission in
                dailyMissionCard(mission)
            }
        }
    }
    
    var achievementsView: some View {
        VStack(spacing: 12) {
            ForEach(streakData.achievements) { achievement in
                achievementCard(achievement)
            }
        }
    }
}

extension DailyStreakView {
    func dailyMissionCard(_ mission: DailyMission) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                ZStack {
                    Circle().fill(mission.isCompleted ? Color.green.opacity(0.2) : Color.white.opacity(0.05)).frame(width: 60, height: 60)
                    Text(mission.icon).font(.system(size: 30)).grayscale(mission.isCompleted ? 0 : 0.5).opacity(mission.isCompleted ? 1 : 0.6)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(mission.title).font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                    Text(mission.description).font(.system(size: 13, weight: .regular)).foregroundColor(.white.opacity(0.6)).lineLimit(2)
                }
                Spacer()
                VStack(spacing: 4) {
                    if mission.isCompleted {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.green).font(.system(size: 24))
                    } else {
                        Text(mission.reward).font(.system(size: 12, weight: .bold)).foregroundColor(.yellow)
                    }
                }
            }
            .padding(16)
            if !mission.isCompleted {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("\(mission.progress)/\(mission.total)").font(.system(size: 12, weight: .medium)).foregroundColor(.white.opacity(0.7))
                        Spacer()
                        Text("\(Int(mission.progressPercentage * 100))%").font(.system(size: 12, weight: .bold)).foregroundColor(.purple)
                    }
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4).fill(Color.white.opacity(0.1)).frame(height: 8)
                            RoundedRectangle(cornerRadius: 4).fill(LinearGradient(gradient: Gradient(colors: [Color.purple, Color.blue]), startPoint: .leading, endPoint: .trailing)).frame(width: geometry.size.width * CGFloat(mission.progressPercentage), height: 8)
                        }
                    }
                    .frame(height: 8)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .background(RoundedRectangle(cornerRadius: 16).fill(mission.isCompleted ? Color.green.opacity(0.1) : Color.white.opacity(0.05)).overlay(RoundedRectangle(cornerRadius: 16).stroke(mission.isCompleted ? Color.green.opacity(0.3) : Color.white.opacity(0.1), lineWidth: 1)))
    }
    
    func achievementCard(_ achievement: StreakAchievement) -> some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().fill(achievement.unlocked ? achievement.color.opacity(0.2) : Color.white.opacity(0.05)).frame(width: 60, height: 60)
                Text(achievement.icon).font(.system(size: 30)).grayscale(achievement.unlocked ? 0 : 1).opacity(achievement.unlocked ? 1 : 0.3)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title).font(.system(size: 16, weight: .bold)).foregroundColor(achievement.unlocked ? .white : .white.opacity(0.4))
                Text(achievement.description).font(.system(size: 13, weight: .regular)).foregroundColor(.white.opacity(0.6)).lineLimit(2)
            }
            Spacer()
            if achievement.unlocked {
                Image(systemName: "checkmark.circle.fill").foregroundColor(.green).font(.system(size: 24))
            } else {
                Image(systemName: "lock.fill").foregroundColor(.white.opacity(0.3)).font(.system(size: 20))
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(achievement.unlocked ? achievement.color.opacity(0.1) : Color.white.opacity(0.05)).overlay(RoundedRectangle(cornerRadius: 16).stroke(achievement.unlocked ? achievement.color.opacity(0.3) : Color.white.opacity(0.1), lineWidth: 1)))
    }
}

extension DailyStreakView {
    func configureNavigationBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = .clear
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 18, weight: .bold)
        ]
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }
    
    func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Text(icon).font(.system(size: 32))
            Text(value).font(.system(size: 28, weight: .bold)).foregroundColor(color)
            Text(title).font(.system(size: 12, weight: .medium)).foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(RoundedRectangle(cornerRadius: 16).fill(color.opacity(0.1)))
    }
}
