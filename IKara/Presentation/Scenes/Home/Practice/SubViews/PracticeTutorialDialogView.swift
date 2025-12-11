import SwiftUI
import AVFoundation

struct PracticeTutorialDialogView: View {
    var practice: Practice
	@Binding var isPlaying: Bool
	@Binding var currentTime: Double
	var duration: Double
	var onClose: () -> Void
    var onPlayPause: () -> Void
	var onSeek: (Double) -> Void

	var body: some View {
		VStack(spacing: 0) {
			VStack(spacing: 0) {
				Spacer().frame(height: 14.h)
				Text(Localization.tutorialTitle.localizedString)
					.font(.roboto(.bold, size: 16.h))
					.foregroundColor(.black)

				Spacer().frame(height: 10.h)

				// IMAGE STATIC THAY CHO VIDEO
				ZStack {
                    Img.practiceIntro(id: practice.id)?.image
						.resizable()
						.scaledToFill()
						.frame(height: 199.h)
						.clipped()
						.cornerRadius(10)
						.padding(.horizontal, 15.w)

					playPauseOverlay()
					audioTimeOverlay()
				}
				Spacer().frame(height: 16.h)
				ZStack {
					ColorDefine.purple2B1B72.color
						.frame(width: 352.w, height: 88.h)
					JustifiedText(
						text: Localization.introTutorial.localizedString,
						font: .roboto(.regular, size: 16.h),
						characterSpacing: -0.24,
						lineSpacing: 2.h,
						textColor: .white
					)
					.frame(width: 320.w, height: 66.h)
				}
				.cornerRadius(10)
				.padding(.horizontal, 15.w)

				Spacer().frame(height: 18.h)
			}
			.frame(width: 382.w, height: 365.h)
			.background(Color.white)
			.cornerRadius(10)
			.padding(.horizontal, 16.w)

			Spacer().frame(height: 30.h)

			// CLOSE BUTTON
			ZStack {
				Color.clear.frame(width: 42.w, height: 42.w)
				Img.icClose.image
					.resizable()
					.frame(width: 42.w, height: 42.w)
					.onTapGesture {
						onClose()
					}
					.transition(.opacity)
			}
		}
		.onAppear {
		}
	}

	// PLAY / PAUSE
	@ViewBuilder
	private func playPauseOverlay() -> some View {
		Button(action: togglePlayPause) {
			(isPlaying
			 ? Img.icPauseVideo.image
			 : Img.icPlayVideo.image)
			.frame(width: 32.w, height: 32.h)
		}
		.opacity(0.9)
	}

	// TIMER + SLIDER
	@ViewBuilder
	private func audioTimeOverlay() -> some View {
		VStack(spacing: 0) {
			Spacer()
			Slider(
				value: Binding(
					get: { currentTime },
					set: { newValue in
						currentTime = newValue
						onSeek(newValue)
					}
				),
				in: 0...duration
			) { _ in }
			.accentColor(.white)
			.padding(.horizontal, 20.w)
			.onAppear {
				setupSliderAppearance()
			}
			HStack {
				Text(formatTime(currentTime))
                    .foregroundColor(ColorDefine.D9D9D9.color)
                    .font(.roboto(.regular, size: 14))

				Spacer()

				Text(formatTime(duration))
					.foregroundColor(ColorDefine.D9D9D9.color)
                    .font(.roboto(.regular, size: 14))
			}
            .offset(y: -7)
			.padding(.horizontal, 20.w)

			Spacer().frame(height: 10.h)
		}
		.padding(.horizontal, 15.w)
	}
	
	private func setupSliderAppearance() {
		let thumbSize = CGSize(width: 6, height: 6)
		let renderer = UIGraphicsImageRenderer(size: thumbSize)
		let thumbImage = renderer.image { context in
			UIColor.white.setFill()
			context.cgContext.fillEllipse(in: CGRect(origin: .zero, size: thumbSize))
		}
		UISlider.appearance().setThumbImage(thumbImage, for: .normal)
		UISlider.appearance().minimumTrackTintColor = .white
		UISlider.appearance().maximumTrackTintColor = .gray
	}

	private func togglePlayPause() {
        onPlayPause()
	}

	private func formatTime(_ time: Double) -> String {
		let minutes = Int(time) / 60
		let seconds = Int(time) % 60
		return String(format: "%d:%02d", minutes, seconds)
	}
}
