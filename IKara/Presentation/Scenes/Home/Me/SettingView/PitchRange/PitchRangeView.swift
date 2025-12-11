//
//  PitchRangeView.swift
//  IKara
//
//  Created by Codex on 18/1/25.
//

import SwiftUI

struct PitchRangeView: View {
    @ObservedObject private var viewModel: PitchRangeViewModel
    
    @Environment(\.presentationMode)
    private var presentationMode

    private let maxDuration: TimeInterval = 15.0
    var onSave: ((PitchRange, VoiceType) -> Void)?
    var onDismiss: VoidCallBack?
    var onBack: VoidCallBack?

    init(
        viewModel: PitchRangeViewModel = PitchRangeViewModel(),
        onSave: ((PitchRange, VoiceType) -> Void)? = nil,
        onDismiss: VoidCallBack? = nil,
        onBack: VoidCallBack? = nil
    ) {
        self.onSave = onSave
        self.onDismiss = onDismiss
        _viewModel = ObservedObject(wrappedValue: viewModel)
        self.onBack = onBack
    }

    var body: some View {
        ZStack(alignment: .top) {
            backgroundGradient
                .edgesIgnoringSafeArea(.all)
            if viewModel.phase != .measuring {
                HStack {
                    Button(action: {
                        onBack?()
                    }) {
                        Img.icBackWhiteBG.image
                            .resizable()
                            .frame(width: 16.w, height: 16.w)
                            .foregroundColor(.white)
                            .padding(.leading, 16.w)
                            .padding(.top, 15.w)
                    }
                    Spacer()
                }
                .padding(.top, ScreenUtils.legacyStackTopInset)
            }
            VStack {
                Color.clear.frame(height: 37.h)
                headlineSection
                gaugeContainerSection
                Spacer()
                if viewModel.phase != .selectingVoiceType {
                    if viewModel.phase != .completed {
                        statusSection
                            .padding(.horizontal, 24.w)
                    Spacer().frame(height: 36.h)
                        controlSection
                            .padding(.horizontal, 24.w)
                    }
                    Color.clear.frame(height: 28.h)
                }
            }
            .padding(.top, ScreenUtils.legacyStackTopInset)

            if viewModel.phase == .selectingVoiceType {
                voiceTypeSelectionOverlay
            }

            if viewModel.phase == .completed {
                VStack {
                    Spacer()
                    resultSection
                        .padding(.bottom, 10.h)
                }
            }
        }
        .self.navigationBarTitle("")
        .self.navigationBarHidden(true)
        .onAppear {
            if viewModel.selectedVoiceType == nil {
                viewModel.phase = .selectingVoiceType
            }
        }
    }
}

private extension PitchRangeView {
    var gaugeContainerSection: some View {
        ZStack {
            if viewModel.phase == .selectingVoiceType {
                selectingGaugePreviewSection
            } else {
                gaugeSection
            }
        }
    }

    var backgroundGradient: some View {
        LinearGradient.defaultBackground
.edgesIgnoringSafeArea(.all)
    }

    var headlineSection: some View {
        HStack {
            Text(rangeHeadlineText)
                .font(.roboto(.bold, size: 24.h))
                .foregroundColor(ColorDefine.blue19A4FA.color)
        }
    }

    var gaugeSection: some View {
        PitchGaugeView(
            voiceType: viewModel.selectedVoiceType,
            currentNote: viewModel.currentNote,
            lowestNote: viewModel.lowestNote,
            highestNote: viewModel.highestNote,
            phase: viewModel.phase
        )
        .frame(height: 396.h)
    }

    var selectingGaugePreviewSection: some View {
        VStack(spacing: 12.h) {
            PitchGaugeView(
                voiceType: .male,
                currentNote: PitchNote(midi: 81, frequency: 261.6),
                lowestNote: PitchNote(midi: 57, frequency: 164.8),
                highestNote: PitchNote(midi: 81, frequency: 523.2),
                phase: .completed,
                example: true
            )
        }
    }

    var statusSection: some View {
        VStack(spacing: 12.h) {
            Text(Localization.showHighestAndLowestNotes.localizedString)
                .font(.roboto(.medium, size: 18.h))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineSpacing(3.h)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    var controlSection: some View {
        VStack(spacing: 16.h) {
            if viewModel.phase == .measuring {
                Button(action: { viewModel.stopDetection() }) {
                    ZStack {
                        Img.icMeasuring.image
                            .resizable()
                            .frame(width: 74.w, height: 74.w)
                        MeasuringAnimation()
                    }
                }
            } else {
                Button(action: { viewModel.startDetection() }) {
                    Img.icStartMeasure.image
                        .resizable()
                        .frame(width: 74.w, height: 74.w)
                }
                .disabled(viewModel.selectedVoiceType == nil || viewModel.phase == .processing)
                .opacity(viewModel.selectedVoiceType == nil || viewModel.phase == .processing ? 0.5 : 1)
            }
        }
    }

    var resultSection: some View {
        VStack(alignment: .center, spacing: 0) {
            Text(resultDescription)
                .font(.roboto(.regular, size: 16.h))
                .lineSpacing(5.h)
                .frame(width: 308.w, height: 103.h)
                .multilineTextAlignment(.center)
                .foregroundColor(.white)
                .padding(.bottom, 27.h)

            VStack(spacing: 14.h) {
                Button(action: saveAndDismiss) {
                    Text(Localization.save.localizedString)
                        .font(.roboto(.bold, size: 18.h))
                        .foregroundColor(.white)
                        .frame(width: 342.w, height: 50.h)
                        .background(ColorDefine.blue19A4FA.color)
                        .cornerRadius(5)
                }
                .disabled(viewModel.result == nil)
                .opacity(viewModel.result == nil ? 0.5 : 1.0)

                Button(action: { viewModel.tryAgain() }) {
                    Text(Localization.tryAgain.localizedString)
                        .font(.roboto(.bold, size: 18.h))
                        .foregroundColor(.white)
                        .frame(width: 342.w, height: 50.h)
                        .background(ColorDefine.gray524D68.color)
                        .cornerRadius(5)
                }
            }
            .padding(.bottom, 8.h)
        }
    }

    var voiceTypeSelectionOverlay: some View {
        ZStack {
            VStack(spacing: 35.h) {
                Spacer(minLength: 0)

                VStack(spacing: 17.h) {
                    VStack(spacing: 12.h) {
                        Text(Localization.selectVoiceType.localizedString)
                            .font(.roboto(.medium, size: 18.h))
                            .foregroundColor(.black)

                        Text(Localization.selectVoiceTypeForAccuracy.localizedString)
                            .font(.roboto(.regular, size: 18.h))
                            .frame(width: 357.w)
                            .foregroundColor(ColorDefine.gray8D8D8D.color)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, -48.h)

                    HStack(spacing: 10.w) {
                        ForEach(VoiceType.allCases) { type in
                            Button(action: { viewModel.selectVoiceType(type) }) {
                                VStack(spacing: 12.h) {
                                    Text(type.title)
                                        .font(.roboto(.medium, size: 18.h))
                                        .foregroundColor(.black)
                                }
                                .frame(width: 186.w, height: 108.h)
                                .background(Color.white)
                                .cornerRadius(5)
                                .shadow(
                                    color: Color.black.opacity(0.08),
                                    radius: 12,
                                    y: 6
                                )
                            }
                        }
                    }
                    .padding(.top, 35.h)
                    .offset(y: -7.h)
                }
                .frame(width: 414.w, height: 328.h)
                .background(Color.white.opacity(0.9))
                .cornerRadius(20, corners: [.topLeft, .topRight])
                .shadow(color: Color.black.opacity(0.15), radius: 20, y: 8)
                .edgesIgnoringSafeArea(.bottom)
            }
        }
        .edgesIgnoringSafeArea(.bottom)
    }
}

// MARK: - Helpers

private extension PitchRangeView {
    var rangeHeadlineText: String {
        if let lowest = viewModel.lowestNote, let highest = viewModel.highestNote {
            return "\(lowest.label)-\(highest.label)"
        }
        return " "
    }

    var rangeSubtitleText: String {
        if let type = viewModel.selectedVoiceType {
            return type.recommendedRangeText
        }
        return Localization.selectVoiceTypeDescription.localizedString
    }

    var resultDescription: String {
        guard let result = viewModel.result else {
            return Localization.voiceRangeNotDetected.localizedString
        }

        let lowestMidi = result.lowest.pitchNote.midi
        let highestMidi = result.highest.pitchNote.midi

        switch viewModel.selectedVoiceType {
        case .male, .female:
            let detectedRange = VoiceRangeDetector.detectVoiceRange(
                lowestMidi: lowestMidi,
                highestMidi: highestMidi,
                isMale: viewModel.selectedVoiceType == .male
            )
            return detectedRange.description
        case .none:
            return String(format: Localization.voiceRangeApproximately.localizedString, result.spanDescription)
        }
    }

    func saveAndDismiss() {
        // Gọi onSave với kết quả nếu có
        if let result = viewModel.result {
            let voiceType = viewModel.selectedVoiceType ?? VoiceType.male
            print("[PitchRangeView] Gọi onSave với result: \(result), voiceType: \(voiceType)")
            let lowestMidi = result.lowest.pitchNote.midi
            let highestMidi = result.highest.pitchNote.midi
            let detectedRange = VoiceRangeDetector.detectVoiceRange(
                lowestMidi: lowestMidi,
                highestMidi: highestMidi,
                isMale: viewModel.selectedVoiceType == .male
            )
            let value = PitchRange(
                gender: viewModel.selectedVoiceType?.id ?? "",
                pitchRange: detectedRange.name
            )

            viewModel.pitchRange = value
            viewModel.setPitchRange()
            onSave?(value, voiceType)
        } else {
            print("[PitchRangeView] Không có result để lưu")
        }
        
        // Sau đó mới dismiss (chỉ nếu có onDismiss hoặc presentationMode)
        if let onDismiss = onDismiss {
            print("[PitchRangeView] Gọi onDismiss")
            onDismiss()
        } else if presentationMode.wrappedValue.isPresented {
            print("[PitchRangeView] Dismiss presentationMode")
            presentationMode.wrappedValue.dismiss()
        } else {
            print("[PitchRangeView] Không có cách dismiss, có thể đang trong onboarding flow")
        }
    }
}

#if DEBUG
struct PitchRangeView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            PitchRangeView(viewModel: selectingVoiceTypeViewModel())
                .previewDisplayName("Chọn giọng")

            PitchRangeView(viewModel: measuringViewModel())
                .previewDisplayName("Đang đo")

            PitchRangeView(viewModel: completedViewModel())
                .previewDisplayName("Hoàn tất")
        }
        .background(Color.black)
        .environment(\.colorScheme, .dark)
    }

    private static func selectingVoiceTypeViewModel() -> PitchRangeViewModel {
        let viewModel = PitchRangeViewModel()
        viewModel.phase = .selectingVoiceType
        return viewModel
    }

    private static func measuringViewModel() -> PitchRangeViewModel {
        let viewModel = PitchRangeViewModel()
        viewModel.selectedVoiceType = .male
        viewModel.phase = .measuring
        viewModel.currentNote = PitchNote(midi: 60, frequency: 261.6)
        viewModel.lowestNote = PitchNote(midi: 45, frequency: 110.0)
        viewModel.highestNote = PitchNote(midi: 100, frequency: 329.6)
        return viewModel
    }

    private static func completedViewModel() -> PitchRangeViewModel {
        let viewModel = PitchRangeViewModel()
        viewModel.selectedVoiceType = .female
        viewModel.phase = .completed
        viewModel.lowestNote = PitchNote(midi: 57, frequency: 220.0)
        viewModel.highestNote = PitchNote(midi: 72, frequency: 523.3)
        viewModel.result = PitchRangeResult(
            lowest: PitchMeasurement(
                timestamp: 0,
                pitchNote: PitchNote(midi: 57, frequency: 220.0),
                confidence: 0.8,
                rms: 0.4
            ),
            highest: PitchMeasurement(
                timestamp: 10.5,
                pitchNote: PitchNote(midi: 72, frequency: 523.3),
                confidence: 0.85,
                rms: 0.45
            ),
            semitoneSpan: 15,
            duration: 10.5,
            history: []
        )
        return viewModel
    }
}
#endif
