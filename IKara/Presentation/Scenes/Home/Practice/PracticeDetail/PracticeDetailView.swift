import SwiftUI
import AVFoundation

struct PracticeDetailView: View {

	@EnvironmentObject var practiceViewModel: PracticeViewModel
	@EnvironmentObject var homeViewModel: HomeViewModel
	@EnvironmentObject var viewModel: PracticeDetailViewModel
	@Binding var isPresent: Bool

	@State private var showDialog = false
	@State private var showDialogPause = false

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
				}

				Spacer()

				playPauseButton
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
            LinearGradient(
                gradient: Gradient(colors: [
                    ColorDefine.blue201355.color,
                    ColorDefine.blue100932.color
                ]),
                startPoint: .top,
                endPoint: .bottom
            ).edgesIgnoringSafeArea(.all)
		)
		.onAppear {
            showTutorialIfNeeded()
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
            if viewModel.isPracticePlaying {
				Img.icPausePractice.image
					.resizable()
                    .frame(width: 50.w, height: 50.w)
			} else {
				Img.icPlayPractice.image
					.resizable()
                    .frame(width: 50.w, height: 50.w)
			}
		}
        .onTapGesture { handlePlayPause() }
        .frame(width: 50.w, height: 50.w)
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
