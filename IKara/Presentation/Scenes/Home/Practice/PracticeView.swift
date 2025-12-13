
import SwiftUI

struct PracticeView: View {
	@EnvironmentObject var viewModel: PracticeViewModel
	@EnvironmentObject var homeViewModel: HomeViewModel
	@State private var showLeaderboard = false

	var body: some View {
		ZStack {
			(homeViewModel.useModernUI ? ModernColors.bgGradient1() : LinearGradient(
				gradient: Gradient(colors: [
					ColorDefine.blue201355.color,
					ColorDefine.blue100932.color
				]),
				startPoint: .top,
				endPoint: .bottom
			))
            VStack {
                ZStack(alignment: .top) {
                    TabHeader(
                        title: Localization.practiceSinging.localizedString
                    )
                    
                    if homeViewModel.showNewFeatures {
                        HStack {
                            Spacer()
                            leaderboardButton
                                .padding(.trailing, 16.5.w)
                        }
                        .padding(.top, TabHeaderDefaults.topPadding)
                    }
                }
                if viewModel.fetchState == .loading && viewModel.practiceParts.isEmpty {
                    LoadingView()
                        .transition(.opacity)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    PracticeTabView(
                        viewModel: viewModel,
                        homeViewModel: homeViewModel,
                        onTapPractice: { practice in
                            homeViewModel.hideTabbar = true
                            viewModel.onTapPractice(practice: practice)
                        }
                    )
                    .padding(.bottom, 90.h)
                }
            }
  }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
  .navigationDestinationIfAvailable($viewModel.isPresentedDetail, destination: {
   destinationView
  })
  .navigationDestinationIfAvailable($showLeaderboard, destination: {
   LeaderboardView()
  })
		.edgesIgnoringSafeArea(.all)
		.onAppear {
			viewModel.fetchPractice()
		}
	}
	
	@ViewBuilder var destinationView: some View {
		if let detailViewModel = viewModel.practiceDetailViewModel {
			PracticeDetailView(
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
	
	private var leaderboardButton: some View {
		Button(action: {
			showLeaderboard = true
		}) {
			HStack(spacing: 6) {
				Text("🏆")
					.font(.system(size: 18))
				
				VStack(alignment: .leading, spacing: 0) {
					Text("Top")
						.font(.system(size: 14, weight: .bold))
						.foregroundColor(.white)
					
					Text("10")
						.font(.system(size: 8, weight: .medium))
						.foregroundColor(.white.opacity(0.9))
				}
			}
			.padding(.horizontal, 10)
			.padding(.vertical, 6)
			.background(
				homeViewModel.useModernUI
				? LinearGradient(
					gradient: Gradient(colors: [
						ModernColors.electricPurple,
						ModernColors.neonBlue
					]),
					startPoint: .topLeading,
					endPoint: .bottomTrailing
				)
				: LinearGradient(
					gradient: Gradient(colors: [
						Color.purple.opacity(0.9),
						Color.blue.opacity(0.9)
					]),
					startPoint: .topLeading,
					endPoint: .bottomTrailing
				)
			)
			.cornerRadius(18)
			.shadow(
				color: homeViewModel.useModernUI ? ModernColors.electricPurple.opacity(0.5) : Color.purple.opacity(0.5),
				radius: 6,
				x: 0,
				y: 3
			)
		}
	}
}


struct LeaderboardPlayer: Identifiable {
	let id = UUID()
	let rank: Int
	let name: String
	let avatar: String
	let score: Int
	let accuracy: Double
	let songsCompleted: Int
	let streak: Int
	let isCurrentUser: Bool
	
	var rankEmoji: String {
		switch rank {
		case 1: return "🥇"
		case 2: return "🥈"
		case 3: return "🥉"
		default: return "\(rank)"
		}
	}
	
	var rankColor: Color {
		switch rank {
		case 1: return Color(red: 1.0, green: 0.84, blue: 0.0)
		case 2: return Color(red: 0.75, green: 0.75, blue: 0.75)
		case 3: return Color(red: 0.8, green: 0.5, blue: 0.2)
		default: return .white.opacity(0.6)
		}
	}
}

enum LeaderboardPeriod: String, CaseIterable {
	case daily = "Hôm nay"
	case weekly = "Tuần này"
	case allTime = "Mọi lúc"
}

struct LeaderboardData {
	static func getSampleData(for period: LeaderboardPeriod) -> [LeaderboardPlayer] {
		switch period {
		case .daily:
			return [
				LeaderboardPlayer(rank: 1, name: "Minh Anh", avatar: "🎤", score: 9850, accuracy: 98.5, songsCompleted: 25, streak: 15, isCurrentUser: false),
				LeaderboardPlayer(rank: 2, name: "Thu Hà", avatar: "🎵", score: 9720, accuracy: 97.2, songsCompleted: 23, streak: 12, isCurrentUser: false),
				LeaderboardPlayer(rank: 3, name: "Hoàng Long", avatar: "🎸", score: 9680, accuracy: 96.8, songsCompleted: 22, streak: 10, isCurrentUser: false),
				LeaderboardPlayer(rank: 4, name: "Lan Anh", avatar: "🎹", score: 9550, accuracy: 95.5, songsCompleted: 21, streak: 8, isCurrentUser: false),
				LeaderboardPlayer(rank: 5, name: "Đức Minh", avatar: "🎧", score: 9420, accuracy: 94.2, songsCompleted: 20, streak: 7, isCurrentUser: false),
				LeaderboardPlayer(rank: 6, name: "Phương Anh", avatar: "🎼", score: 9380, accuracy: 93.8, songsCompleted: 19, streak: 6, isCurrentUser: false),
				LeaderboardPlayer(rank: 7, name: "Tuấn Anh", avatar: "🎺", score: 9250, accuracy: 92.5, songsCompleted: 18, streak: 5, isCurrentUser: false),
				LeaderboardPlayer(rank: 8, name: "Mai Ly", avatar: "🎻", score: 9180, accuracy: 91.8, songsCompleted: 17, streak: 4, isCurrentUser: false),
				LeaderboardPlayer(rank: 9, name: "Hải Nam", avatar: "🥁", score: 9050, accuracy: 90.5, songsCompleted: 16, streak: 3, isCurrentUser: false),
				LeaderboardPlayer(rank: 10, name: "Quỳnh Anh", avatar: "🎙️", score: 8920, accuracy: 89.2, songsCompleted: 15, streak: 2, isCurrentUser: false)
			]
		case .weekly:
			return [
				LeaderboardPlayer(rank: 1, name: "Thu Hà", avatar: "🎵", score: 28500, accuracy: 95.0, songsCompleted: 85, streak: 7, isCurrentUser: false),
				LeaderboardPlayer(rank: 2, name: "Minh Anh", avatar: "🎤", score: 27800, accuracy: 92.7, songsCompleted: 82, streak: 7, isCurrentUser: false),
				LeaderboardPlayer(rank: 3, name: "Hoàng Long", avatar: "🎸", score: 26900, accuracy: 89.7, songsCompleted: 78, streak: 6, isCurrentUser: false),
				LeaderboardPlayer(rank: 4, name: "Lan Anh", avatar: "🎹", score: 26200, accuracy: 87.3, songsCompleted: 75, streak: 6, isCurrentUser: false),
				LeaderboardPlayer(rank: 5, name: "Đức Minh", avatar: "🎧", score: 25800, accuracy: 86.0, songsCompleted: 72, streak: 5, isCurrentUser: false),
				LeaderboardPlayer(rank: 6, name: "Phương Anh", avatar: "🎼", score: 25200, accuracy: 84.0, songsCompleted: 70, streak: 5, isCurrentUser: false),
				LeaderboardPlayer(rank: 7, name: "Tuấn Anh", avatar: "🎺", score: 24800, accuracy: 82.7, songsCompleted: 68, streak: 4, isCurrentUser: false),
				LeaderboardPlayer(rank: 8, name: "Mai Ly", avatar: "🎻", score: 24200, accuracy: 80.7, songsCompleted: 65, streak: 4, isCurrentUser: false),
				LeaderboardPlayer(rank: 9, name: "Hải Nam", avatar: "🥁", score: 23500, accuracy: 78.3, songsCompleted: 62, streak: 3, isCurrentUser: false),
				LeaderboardPlayer(rank: 10, name: "Quỳnh Anh", avatar: "🎙️", score: 22800, accuracy: 76.0, songsCompleted: 60, streak: 2, isCurrentUser: false)
			]
		case .allTime:
			return [
				LeaderboardPlayer(rank: 1, name: "Minh Anh", avatar: "🎤", score: 125000, accuracy: 93.5, songsCompleted: 450, streak: 180, isCurrentUser: false),
				LeaderboardPlayer(rank: 2, name: "Thu Hà", avatar: "🎵", score: 118500, accuracy: 91.2, songsCompleted: 420, streak: 165, isCurrentUser: false),
				LeaderboardPlayer(rank: 3, name: "Hoàng Long", avatar: "🎸", score: 112000, accuracy: 88.8, songsCompleted: 390, streak: 150, isCurrentUser: false),
				LeaderboardPlayer(rank: 4, name: "Lan Anh", avatar: "🎹", score: 98500, accuracy: 82.1, songsCompleted: 350, streak: 120, isCurrentUser: false),
				LeaderboardPlayer(rank: 5, name: "Đức Minh", avatar: "🎧", score: 95000, accuracy: 79.2, songsCompleted: 330, streak: 110, isCurrentUser: false),
				LeaderboardPlayer(rank: 6, name: "Phương Anh", avatar: "🎼", score: 88500, accuracy: 73.8, songsCompleted: 310, streak: 95, isCurrentUser: false),
				LeaderboardPlayer(rank: 7, name: "Tuấn Anh", avatar: "🎺", score: 82000, accuracy: 68.3, songsCompleted: 290, streak: 80, isCurrentUser: false),
				LeaderboardPlayer(rank: 8, name: "Mai Ly", avatar: "🎻", score: 75500, accuracy: 63.0, songsCompleted: 270, streak: 65, isCurrentUser: false),
				LeaderboardPlayer(rank: 9, name: "Hải Nam", avatar: "🥁", score: 68000, accuracy: 56.7, songsCompleted: 250, streak: 50, isCurrentUser: false),
				LeaderboardPlayer(rank: 10, name: "Quỳnh Anh", avatar: "🎙️", score: 62500, accuracy: 52.1, songsCompleted: 230, streak: 40, isCurrentUser: false)
			]
		}
	}
}

struct LeaderboardView: View {
	@Environment(\.presentationMode) var presentationMode
	@State private var selectedPeriod: LeaderboardPeriod = .daily
	@State private var players: [LeaderboardPlayer] = []
	@State private var animateRanks = false
	
	var body: some View {
		ZStack {
			backgroundGradient
			
			VStack(spacing: 0) {
				headerView
				periodSelector
				
				ScrollView(showsIndicators: false) {
					VStack(spacing: 20) {
						podiumView
						rankingsList
					}
					.padding(.horizontal, 20)
					.padding(.bottom, 40)
				}
			}
		}
		.navigationBarTitle("Bảng xếp hạng", displayMode: .inline)
		.navigationBarBackButtonHidden(false)
		.onAppear {
			loadLeaderboard()
			configureNavigationBar()
			withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3)) {
				animateRanks = true
			}
		}
	}
	
	private var backgroundGradient: some View {
		ModernColors.bgGradient1()
			.edgesIgnoringSafeArea(.all)
	}
	
	private func loadLeaderboard() {
		players = LeaderboardData.getSampleData(for: selectedPeriod)
	}
	
	private func configureNavigationBar() {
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
}

extension LeaderboardView {
	var headerView: some View {
		VStack(spacing: 12) {
			Text("🏆")
				.font(.system(size: 60))
			Text("Bảng Xếp Hạng")
				.font(.system(size: 28, weight: .bold))
				.foregroundColor(.white)
			Text("Cạnh tranh với các ca sĩ khác")
				.font(.system(size: 14, weight: .medium))
				.foregroundColor(.white.opacity(0.7))
		}
		.padding(.top, 20)
		.padding(.bottom, 24)
	}
	
	var periodSelector: some View {
		HStack(spacing: 0) {
			ForEach(LeaderboardPeriod.allCases, id: \.self) { period in
				Button(action: {
					withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
						selectedPeriod = period
						animateRanks = false
					}
					loadLeaderboard()
					DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
						withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
							animateRanks = true
						}
					}
				}) {
					Text(period.rawValue)
						.font(.system(size: 14, weight: .semibold))
						.foregroundColor(selectedPeriod == period ? .white : .white.opacity(0.5))
						.frame(maxWidth: .infinity)
						.padding(.vertical, 12)
						.background(
							RoundedRectangle(cornerRadius: 12)
								.fill(selectedPeriod == period ? Color.purple.opacity(0.6) : Color.clear)
						)
				}
			}
		}
		.padding(4)
		.background(
			RoundedRectangle(cornerRadius: 14)
				.fill(Color.white.opacity(0.05))
				.overlay(
					RoundedRectangle(cornerRadius: 14)
						.stroke(Color.white.opacity(0.1), lineWidth: 1)
				)
		)
		.padding(.horizontal, 20)
		.padding(.bottom, 24)
	}
	
	var podiumView: some View {
		VStack(spacing: 16) {
			if players.count >= 3 {
				HStack(alignment: .bottom, spacing: 12) {
					podiumCard(player: players[1], height: 200)
						.offset(y: animateRanks ? 0 : 50)
						.opacity(animateRanks ? 1 : 0)
					
					podiumCard(player: players[0], height: 220)
						.offset(y: animateRanks ? 0 : 50)
						.opacity(animateRanks ? 1 : 0)
					
					podiumCard(player: players[2], height: 180)
						.offset(y: animateRanks ? 0 : 50)
						.opacity(animateRanks ? 1 : 0)
				}
			}
		}
	}
	
	func podiumCard(player: LeaderboardPlayer, height: CGFloat) -> some View {
		VStack(spacing: 6) {
			ZStack {
				Circle()
					.fill(
						LinearGradient(
							gradient: Gradient(colors: [
								player.rankColor.opacity(0.3),
								player.rankColor.opacity(0.1)
							]),
							startPoint: .topLeading,
							endPoint: .bottomTrailing
						)
					)
					.frame(width: 60, height: 60)
				
				Circle()
					.fill(player.rankColor.opacity(0.2))
					.frame(width: 50, height: 50)
				
				Text(player.avatar)
					.font(.system(size: 26))
			}
			
			Text(player.rankEmoji)
				.font(.system(size: 22))
				.padding(.top, 2)
			
			Text(player.name)
				.font(.system(size: 13, weight: .bold))
				.foregroundColor(.white)
				.lineLimit(1)
				.minimumScaleFactor(0.8)
				.padding(.horizontal, 8)
			
			Text("\(player.score)")
				.font(.system(size: 15, weight: .bold))
				.foregroundColor(player.rankColor)
				.padding(.top, 2)
			
			HStack(spacing: 3) {
				Text("🎯")
					.font(.system(size: 9))
				Text("\(String(format: "%.1f", player.accuracy))%")
					.font(.system(size: 10, weight: .medium))
					.foregroundColor(.white.opacity(0.8))
			}
			.padding(.top, 1)
		}
		.padding(.vertical, 16)
		.padding(.horizontal, 8)
		.frame(maxWidth: .infinity)
		.frame(height: height)
		.background(
			RoundedRectangle(cornerRadius: 16)
				.fill(
					LinearGradient(
						gradient: Gradient(colors: [
							Color.white.opacity(0.08),
							Color.white.opacity(0.03)
						]),
						startPoint: .top,
						endPoint: .bottom
					)
				)
				.overlay(
					RoundedRectangle(cornerRadius: 16)
						.stroke(player.rankColor.opacity(0.4), lineWidth: 2)
				)
		)
	}
	
	var rankingsList: some View {
		VStack(spacing: 12) {
			ForEach(Array(players.enumerated()), id: \.element.id) { index, player in
				if index >= 3 {
					rankCard(player: player, index: index)
						.offset(x: animateRanks ? 0 : -50)
						.opacity(animateRanks ? 1 : 0)
						.animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(index) * 0.05), value: animateRanks)
				}
			}
		}
	}
	
	func rankCard(player: LeaderboardPlayer, index: Int) -> some View {
		HStack(spacing: 14) {
			ZStack {
				Circle()
					.fill(Color.white.opacity(0.05))
					.frame(width: 36, height: 36)
				
				Text("\(player.rank)")
					.font(.system(size: 16, weight: .bold))
					.foregroundColor(.white.opacity(0.7))
			}
			
			ZStack {
				Circle()
					.fill(
						LinearGradient(
							gradient: Gradient(colors: [
								Color.white.opacity(0.08),
								Color.white.opacity(0.03)
							]),
							startPoint: .topLeading,
							endPoint: .bottomTrailing
						)
					)
					.frame(width: 48, height: 48)
				
				Text(player.avatar)
					.font(.system(size: 22))
			}
			
			VStack(alignment: .leading, spacing: 6) {
				Text(player.name)
					.font(.system(size: 15, weight: .semibold))
					.foregroundColor(.white)
					.lineLimit(1)
				
				HStack(spacing: 10) {
					HStack(spacing: 3) {
						Text("🎵")
							.font(.system(size: 9))
						Text("\(player.songsCompleted)")
							.font(.system(size: 11, weight: .medium))
							.foregroundColor(.white.opacity(0.6))
					}
					
					HStack(spacing: 3) {
						Text("🎯")
							.font(.system(size: 9))
						Text(String(format: "%.0f%%", player.accuracy))
							.font(.system(size: 11, weight: .medium))
							.foregroundColor(.white.opacity(0.6))
					}
					
					HStack(spacing: 3) {
						Text("🔥")
							.font(.system(size: 9))
						Text("\(player.streak)")
							.font(.system(size: 11, weight: .medium))
							.foregroundColor(.white.opacity(0.6))
					}
				}
			}
			
			Spacer(minLength: 8)
			
			VStack(alignment: .trailing, spacing: 3) {
				Text("\(player.score)")
					.font(.system(size: 17, weight: .bold))
					.foregroundColor(.white)
				
				Text("điểm")
					.font(.system(size: 10, weight: .medium))
					.foregroundColor(.white.opacity(0.4))
			}
		}
		.padding(.horizontal, 14)
		.padding(.vertical, 14)
		.background(
			RoundedRectangle(cornerRadius: 14)
				.fill(
					LinearGradient(
						gradient: Gradient(colors: [
							Color.white.opacity(0.06),
							Color.white.opacity(0.02)
						]),
						startPoint: .topLeading,
						endPoint: .bottomTrailing
					)
				)
				.overlay(
					RoundedRectangle(cornerRadius: 14)
						.stroke(Color.white.opacity(0.1), lineWidth: 1)
				)
		)
	}
}

struct PracticeView_Previews: PreviewProvider {
	static var previews: some View {
		let mockPracticeList = [
			Practice(
				id: 1,
				name: "1. Humming flute",
				image: "practiceBackGround",
				description: "Khởi động bằng thổi sáo",
				score: 0,
				status: "",
				mp3Url: "1-Humming-flute.mp3",
				midiUrl: "1.mid"
			),
			Practice(
				id: 2,
				name: "2. Humming April",
				image: "practiceBackGround2",
				description: "Tiếp tục luyện tập thổi sáo",
				score: 0,
				status: "",
				mp3Url: "2-Humming-April.mp3",
				midiUrl: "2.mid"
			),
			Practice(
				id: 3,
				name: "3. Tongue trill high jump",
				image: "practiceBackGround",
				description: "Nhảy quãng cao",
				score: 0,
				status: "",
				mp3Url: "3-Tongue-trill-high-jump.mp3",
				midiUrl: "3.mid"
			)
		]

		let mockViewModel = PracticeViewModel()
		mockViewModel.practiceParts = mockPracticeList

		return PracticeView().environmentObject(mockViewModel)
			.environmentObject(HomeViewModel())
			.statusBar(hidden: false)
	}
}
