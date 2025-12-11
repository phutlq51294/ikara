
import Foundation

extension PracticeDetailViewModel {
    
    private static var vocalCoachInstance: RuleBasedVocalCoach?
    private static var aiAnalysisResult: VocalAnalysis?
    private static var showAIResult: Bool = false
    
    var vocalCoach: RuleBasedVocalCoach {
        if Self.vocalCoachInstance == nil {
            Self.vocalCoachInstance = RuleBasedVocalCoach()
        }
        return Self.vocalCoachInstance!
    }
    
    var aiAnalysis: VocalAnalysis? {
        get { Self.aiAnalysisResult }
        set { Self.aiAnalysisResult = newValue }
    }
    
    var shouldShowAIResult: Bool {
        get { Self.showAIResult }
        set { Self.showAIResult = newValue }
    }
    
    
    func analyzePerformanceWithAI() {
        guard let recorder = recorder,
              !midiNotes.isEmpty else {
            print("⚠️ Cannot analyze: recorder or MIDI notes not available")
            return
        }
        
        let userPitches = recorder.recordedPitches ?? []
        
        let targetPitches = extractTargetPitches()
        
        guard !userPitches.isEmpty && !targetPitches.isEmpty else {
            print("⚠️ Cannot analyze: no pitch data available")
            return
        }
        
        print("🎤 Analyzing performance...")
        print("   → User pitches: \(userPitches.count)")
        print("   → Target pitches: \(targetPitches.count)")
        
        let analysis = vocalCoach.fullAnalyze(
            userPitches: userPitches,
            targetPitches: targetPitches
        )
        
        print("📊 Analysis completed!")
        print("   → Overall score: \(Int(analysis.overallScore))")
        print("   → Pitch accuracy: \(Int(analysis.pitchAnalysis.accuracy))%")
        print("   → Suggestions: \(analysis.suggestions.count)")
        
        aiAnalysis = analysis
        shouldShowAIResult = true
        
        updateScoreFromAI(analysis: analysis)
    }
    
    private func extractTargetPitches() -> [Float] {
        var targetPitches: [Float] = []
        
        for note in midiNotes {
            let frequency = 440.0 * pow(2.0, (Float(note.midi) - 69.0) / 12.0)
            
            let sampleCount = Int(note.duration * 10)
            for _ in 0..<sampleCount {
                targetPitches.append(frequency)
            }
        }
        
        return targetPitches
    }
    
    private func updateScoreFromAI(analysis: VocalAnalysis) {
        let aiScore = Int(analysis.overallScore)
        
        self.score = aiScore
        
        print("✅ Score updated from AI: \(aiScore)")
    }
    
    func getRealTimeFeedback(currentPitch: Float) -> RealTimeFeedback? {
        guard let currentNote = getCurrentTargetNote() else {
            return nil
        }
        
        let targetFrequency = 440.0 * pow(2.0, (Float(currentNote.midi) - 69.0) / 12.0)
        
        return vocalCoach.provideRealTimeFeedback(
            currentPitch: currentPitch,
            targetPitch: targetFrequency
        )
    }
    
    private func getCurrentTargetNote() -> PracticeNoteData? {
        let currentTime = recorder?.getMp3PracticePosition() ?? 0
        
        return midiNotes.first { note in
            currentTime >= note.startTime && currentTime <= (note.startTime + note.duration)
        }
    }
    
    
    func showAIAnalysisResult() {
        shouldShowAIResult = true
    }
    
    func hideAIAnalysisResult() {
        shouldShowAIResult = false
    }
    
    func resetAIAnalysis() {
        aiAnalysis = nil
        shouldShowAIResult = false
    }
    
    
    func onRetryWithAI() {
        onRetry()
        resetAIAnalysis()
    }
    
    func stopPracticeAndAnalyze() {
        stopPratice()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.analyzePerformanceWithAI()
        }
    }
}

extension AudioKitRecorder {
    
    private static var recordedPitchesStorage: [Float] = []
    
    var recordedPitches: [Float]? {
        get {
            return Self.recordedPitchesStorage.isEmpty ? nil : Self.recordedPitchesStorage
        }
        set {
            if let pitches = newValue {
                Self.recordedPitchesStorage = pitches
            } else {
                Self.recordedPitchesStorage = []
            }
        }
    }
    
    func addRecordedPitch(_ pitch: Float) {
        Self.recordedPitchesStorage.append(pitch)
    }
    
    func clearRecordedPitches() {
        Self.recordedPitchesStorage.removeAll()
    }
    
    func prepareForAIAnalysis() {
        clearRecordedPitches()
    }
}