import SwiftUI
import AVFoundation

struct PracticeDetailView: View {

	@EnvironmentObject var practiceViewModel: PracticeViewModel
	@EnvironmentObject var homeViewModel: HomeViewModel
	@EnvironmentObject var viewModel: PracticeDetailViewModel
	@Binding var isPresent: Bool

	@State private var showDialog = false
	@State private var showDialogPause = false
	@State private var midiAppeared = false
	@State private var buttonAppeared = false

	var body: some View {
		ZStack {
			VStack(spacing: 0) {

				Spacer()

				if !viewModel.midiNotes.isEmpty, !showDialog {
					MIDIVisualizationView(
						viewModel: viewModel
					)
					.frame(height: 200.w)
					.onTapGesture {
						handlePlayPause()
					}
					.opacity(midiAppeared ? 1 : 0)
					.scaleEffect(midiAppeared ? 1 : 0.9)
					.animation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.2), value: midiAppeared)
				}

				Spacer()

				playPauseButton
					.opacity(buttonAppeared ? 1 : 0)
					.scaleEffect(buttonAppeared ? 1 : 0.8)
					.animation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.4), value: buttonAppeared)
			}

			// =======================
			// PAUSE DIALOG
			// =======================
			if showDialogPause {
				BlurBackgroundView(style: .dark)
				Color.black.opacity(0.35)
				PracticePauseDialogView(onContinues: {
                    viewModel.onContinues()
					showDialogPause = false
				}, onRetry: {
                    viewModel.onRetry()
					showDialogPause = false
				}, onFinish: {
                    viewModel.onCloseTutorial()
					showDialogPause = false
					isPresent = false
					homeViewModel.hideTabbar = false
				})
			}

			// =======================
			// TUTORIAL DIALOG
			// =======================
			if showDialog {
				Color.black.opacity(0.4)
					.edgesIgnoringSafeArea(.all)
				PracticeTutorialDialogView(
					practice: viewModel.practice,
					isPlaying: $viewModel.isPlayingTutorital,
					currentTime: $viewModel.currentTimeTutorial,
					duration: viewModel.getMp3TutorialDuration(),
					onClose: {
						showDialog = false
						viewModel.onCloseTutorial()
						initPratice()
					}, onPlayPause: {
						viewModel.isPlayingTutorital.toggle()
						viewModel.onPlayPauseTutorital()
					}, onSeek: { time in
						viewModel.seekTutorial(to: time)
					}
				)
				.transition(.opacity)
			}

			// =======================
			// RESULT DIALOG
			// =======================
            if viewModel.showResult {
				PracticeResultDialogView(
					score: viewModel.score,
					onRetry: {
                        viewModel.showResult = false
					},
					onFinish: {
                       onBack()
					}
				)
			}
		}
		.background(
			(homeViewModel.useModernUI ? ModernColors.bgGradient1() : LinearGradient(
		              gradient: Gradient(colors: [
		                  ColorDefine.blue201355.color,
		                  ColorDefine.blue100932.color
		              ]),
		              startPoint: .top,
		              endPoint: .bottom
		          )).edgesIgnoringSafeArea(.all)
		)
		.onAppear {
		          showTutorialIfNeeded()
			withAnimation {
				midiAppeared = true
				buttonAppeared = true
			}
		}
		.onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { notification in
			guard let userInfo = notification.userInfo,
				  let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
				  let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
				return
			}
			
			if type == .began {
				onBack()
			}
		}
		.onDisappear { cleanup() }
        .edgesIgnoringSafeArea(.all)
	}

	func onBack() {
		viewModel.onCloseTutorial()
		practiceViewModel.fetchPractice()
		viewModel.showResult = false
		isPresent = false
		homeViewModel.hideTabbar = false
	}

	// MARK: - PLAY / PAUSE BUTTON
	private var playPauseButton: some View {
		ZStack {
			// Glow effect for modern UI
			if homeViewModel.useModernUI {
				Circle()
					.fill(
						RadialGradient(
							colors: [
								viewModel.isPracticePlaying
								? ModernColors.sunsetOrange.opacity(0.4)
								: ModernColors.electricCyan.opacity(0.4),
								.clear
							],
							center: .center,
							startRadius: 0,
							endRadius: 60
						)
					)
					.frame(width: 120, height: 120)
					.blur(radius: 20)
			}
			
			// Button background
			Circle()
				.fill(
					homeViewModel.useModernUI
					? LinearGradient(
						colors: viewModel.isPracticePlaying
						? [ModernColors.sunsetOrange, ModernColors.hotPink]
						: [ModernColors.electricCyan, ModernColors.neonBlue],
						startPoint: .topLeading,
						endPoint: .bottomTrailing
					)
					: LinearGradient(colors: [Color.white.opacity(0.2)], startPoint: .top, endPoint: .bottom)
				)
				.frame(width: 70.w, height: 70.w)
				.overlay(
					homeViewModel.useModernUI ?
					Circle()
						.stroke(
							LinearGradient(
								colors: viewModel.isPracticePlaying
								? [ModernColors.sunsetOrange.opacity(0.6), ModernColors.hotPink.opacity(0.4)]
								: [ModernColors.electricCyan.opacity(0.6), ModernColors.neonBlue.opacity(0.4)],
								startPoint: .topLeading,
								endPoint: .bottomTrailing
							),
							lineWidth: 2
						)
					: nil
				)
				.shadow(
					color: homeViewModel.useModernUI
					? (viewModel.isPracticePlaying ? ModernColors.sunsetOrange.opacity(0.6) : ModernColors.electricCyan.opacity(0.6))
					: .clear,
					radius: homeViewModel.useModernUI ? 20 : 0,
					y: homeViewModel.useModernUI ? 8 : 0
				)
			
			// Icon
	           if viewModel.isPracticePlaying {
				Img.icPausePractice.image
					.resizable()
	                   .frame(width: 30.w, height: 30.w)
					.foregroundColor(.white)
			} else {
				Img.icPlayPractice.image
					.resizable()
	                   .frame(width: 30.w, height: 30.w)
					.foregroundColor(.white)
			}
		}
	       .onTapGesture { handlePlayPause() }
	       .frame(width: 70.w, height: 70.w)
	       .padding(.bottom, 78.w)
	}

	// MARK: - HANDLE PLAY / PAUSE
	private func handlePlayPause() {
         PermissionUtils
             .checkRecordPermission(
                 message: Lang.microphonePermission.localizedString
             ) { isGrantedRecord in
                 if isGrantedRecord {
                     if viewModel.isPracticePlaying {
                         // Pause practice
                         showDialogPause = true
                         viewModel.isPracticePlaying = false
                         viewModel.pausePratice()
                     } else {
                         // Start / Resume practice
                         showDialogPause = false
                         viewModel.isPracticePlaying = true
                         viewModel.startPratice()
                     }
                 } else {
                     onBack()
                 }
             }
	}

	private func showTutorialIfNeeded() {
		showDialog = true
		viewModel.isPlayingTutorital = true
        viewModel.startMp3Tutorial()
	}

	// MARK: - RETRY
	private func initPratice() {
		showDialog = false
		viewModel.isPlayingTutorital = false
        viewModel.isPracticePlaying = false
        viewModel.initPratice()
	}

	// MARK: - CLEANUP
	private func cleanup() {
	}
}

// MARK: - PREVIEW
struct PracticeVocalView_Previews: PreviewProvider {

	struct Container: View {
		@State var isPresent: Bool = true

		var body: some View {
            PracticeDetailView(isPresent: $isPresent)
				.environmentObject(mockPracticeViewModel)
				.environmentObject(HomeViewModel())
				.environmentObject(mockVocalViewModel)
		}
	}

	// MARK: - MOCK PRACTICE LIST VM
	static var mockPracticeViewModel: PracticeViewModel = {
		let vm = PracticeViewModel()
		vm.practiceParts = [
			Practice(
				id: 1,
				name: "Humming flute",
				image: "practiceBackGround",
				description: "Khởi động bằng thổi sáo",
				score: 0,
				status: "",
				mp3Url: "1-Humming-flute.mp3",
				midiUrl: "1.mid"
			)
		]
		return vm
	}()

	// MARK: - MOCK VOCAL VIEWMODEL
	static var mockVocalViewModel: PracticeDetailViewModel = {
		let practice = Practice(
			id: 1,
			name: "Humming flute",
			image: "practiceBackGround",
			description: "Khởi động bằng thổi sáo",
			score: 0,
			status: "",
			mp3Url: "1-Humming-flute.mp3",
			midiUrl: "1.mid"
		)

		let vm = PracticeDetailViewModel(practice: practice, practiceParts: [])

		// Fake MIDI notes — tránh crash
		vm.midiNotes = [
			PracticeNoteData( midi: 60, startTime: 0, duration: 1, realDuration: 1, velocity: 64),
			PracticeNoteData(midi: 62, startTime: 1, duration: 1, realDuration: 1, velocity: 64),
			PracticeNoteData(midi: 64, startTime: 2, duration: 1, realDuration: 1, velocity: 64)
		]
		vm.cursorMidi = 60

		return vm
	}()

	static var previews: some View {
		Container()
			.previewDevice("iPhone 15 Pro")
			.preferredColorScheme(.dark)
			.statusBar(hidden: false)
	}
}
