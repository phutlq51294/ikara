
import Foundation

class AIResponseService {
    static let shared = AIResponseService()
    
    private var responseData: AIResponseData?
    
    init() {
        loadResponses()
    }
    
    private func loadResponses() {
        guard let url = Bundle.main.url(forResource: "AIResponses", withExtension: "json") else {
            print("❌ Could not find AIResponses.json")
            return
        }
        
        do {
            let data = try Data(contentsOf: url)
            responseData = try JSONDecoder().decode(AIResponseData.self, from: data)
            print("✅ Loaded AI responses successfully")
        } catch {
            print("❌ Error loading AI responses: \(error)")
        }
    }
    
    func getResponse(for question: String) -> String {
        guard let data = responseData else {
            return getDefaultResponse()
        }
        
        let lowerQuestion = question.lowercased()
        
        if let response = findResponse(in: data.greetings, for: lowerQuestion) {
            return response
        }
        
        if let response = findResponse(in: data.highNotes, for: lowerQuestion) {
            return response
        }
        
        if let response = findResponse(in: data.vocalTraining, for: lowerQuestion) {
            return response
        }
        
        if let response = findResponse(in: data.breathing, for: lowerQuestion) {
            return response
        }
        
        if let response = findResponse(in: data.vibrato, for: lowerQuestion) {
            return response
        }
        
        if let response = findResponse(in: data.voiceCare, for: lowerQuestion) {
            return response
        }
        
        if let response = findResponse(in: data.performance, for: lowerQuestion) {
            return response
        }
        
        if let response = findResponse(in: data.pitch, for: lowerQuestion) {
            return response
        }
        
        if let response = findResponse(in: data.motivation, for: lowerQuestion) {
            return response
        }
        
        return data.general.first?.responses.randomElement() ?? getDefaultResponse()
    }
    
    private func findResponse(in categories: [ResponseCategory], for question: String) -> String? {
        for category in categories {
            for keyword in category.keywords {
                if question.contains(keyword.lowercased()) {
                    return category.responses.randomElement()
                }
            }
        }
        return nil
    }
    
    private func getDefaultResponse() -> String {
        return "Xin lỗi, tôi chưa hiểu câu hỏi của bạn. 😅\n\nHãy thử hỏi tôi về:\n• Kỹ thuật hát cao\n• Luyện thanh\n• Hơi thở\n• Vibrato\n• Biểu diễn\n\nTôi sẽ cố gắng giúp bạn! 🎵"
    }
}

struct AIResponseData: Codable {
    let greetings: [ResponseCategory]
    let highNotes: [ResponseCategory]
    let vocalTraining: [ResponseCategory]
    let breathing: [ResponseCategory]
    let vibrato: [ResponseCategory]
    let voiceCare: [ResponseCategory]
    let performance: [ResponseCategory]
    let pitch: [ResponseCategory]
    let motivation: [ResponseCategory]
    let general: [ResponseCategory]
    
    enum CodingKeys: String, CodingKey {
        case greetings
        case highNotes = "high_notes"
        case vocalTraining = "vocal_training"
        case breathing
        case vibrato
        case voiceCare = "voice_care"
        case performance
        case pitch
        case motivation
        case general
    }
}

struct ResponseCategory: Codable {
    let keywords: [String]
    let responses: [String]
}