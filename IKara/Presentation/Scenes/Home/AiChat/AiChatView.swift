import SwiftUI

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

struct AiChatView: View {
    @State private var messageText = ""
    @State private var messages: [ChatMessage] = []
    @State private var isTyping = false
    @State private var scrollProxy: ScrollViewProxy?
    
    private let aiService = AIResponseService.shared
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.15),
                    Color(red: 0.1, green: 0.1, blue: 0.2)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 0) {
                if messages.isEmpty {
                    welcomeView
                } else {
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 16.h) {
                                ForEach(messages) { message in
                                    ChatBubbleView(message: message)
                                        .id(message.id)
                                }
                                
                                if isTyping {
                                    TypingIndicatorView()
                                }
                            }
                            .padding(.horizontal, 16.w)
                            .padding(.vertical, 12.h)
                        }
                        .onAppear {
                            scrollProxy = proxy
                        }
                        .onChange(of: messages.count) { _ in
                            if let lastMessage = messages.last {
                                withAnimation {
                                    proxy.scrollTo(lastMessage.id, anchor: .bottom)
                                }
                            }
                        }
                    }
                }
                
                chatInputView
                    .background(Color(red: 0.1, green: 0.1, blue: 0.2))
            }
        }
    }
    
    private var welcomeView: some View {
        VStack(spacing: 24.h) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(ColorDefine.blue19A4FA.color.opacity(0.2))
                    .frame(width: 120.w, height: 120.w)
                    .blur(radius: 20)
                
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                ColorDefine.blue19A4FA.color,
                                ColorDefine.blue19A4FA.color.opacity(0.7)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80.w, height: 80.w)
                
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 40.w, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 8.h) {
                Text("AI Vocal Coach")
                    .font(.roboto(.bold, size: 28.h))
                    .foregroundColor(.white)
                
                Text("Trợ lý AI chuyên nghiệp")
                    .font(.roboto(.medium, size: 16.h))
                    .foregroundColor(ColorDefine.blue19A4FA.color)
            }
            
            VStack(spacing: 12.h) {
                SuggestedQuestionView(text: "Làm thế nào để hát cao hơn?")
                    .onTapGesture {
                        sendPredefinedMessage("Làm thế nào để hát cao hơn?")
                    }
                
                SuggestedQuestionView(text: "Cách luyện thanh đúng cách?")
                    .onTapGesture {
                        sendPredefinedMessage("Cách luyện thanh đúng cách?")
                    }
                
                SuggestedQuestionView(text: "Cải thiện kỹ thuật hơi thế nào?")
                    .onTapGesture {
                        sendPredefinedMessage("Cải thiện kỹ thuật hơi thế nào?")
                    }
            }
            .padding(.horizontal, 32.w)
            
            Spacer()
            Spacer()
        }
    }
    
    private var chatInputView: some View {
        HStack(spacing: 12.w) {
            TextField("Hỏi tôi về thanh nhạc...", text: $messageText)
                .font(.roboto(.regular, size: 16.h))
                .foregroundColor(.white)
                .padding(.horizontal, 16.w)
                .padding(.vertical, 12.h)
                .background(
                    RoundedRectangle(cornerRadius: 24.w)
                        .fill(Color.white.opacity(0.15))
                )
            
            Button(action: {
                sendMessage(messageText)
            }) {
                Image(systemName: messageText.isEmpty ? "mic.fill" : "paperplane.fill")
                    .font(.system(size: 20.w, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 48.w, height: 48.w)
                    .background(
                        Circle()
                            .fill(
                                messageText.isEmpty
                                ? LinearGradient(
                                    colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                : LinearGradient(
                                    colors: [ColorDefine.blue19A4FA.color, ColorDefine.blue19A4FA.color.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
            }
            .disabled(messageText.isEmpty)
        }
        .padding(.horizontal, 16.w)
        .padding(.vertical, 12.h)
    }
    
    private func sendPredefinedMessage(_ text: String) {
        messageText = text
        sendMessage(text)
    }
    
    private func sendMessage(_ text: String) {
        guard !text.isEmpty else { return }
        
        let userMessage = ChatMessage(content: text, isUser: true)
        messages.append(userMessage)
        messageText = ""
        
        isTyping = true
        
        let delay = Double.random(in: 0.8...1.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            isTyping = false
            let response = aiService.getResponse(for: text)
            let aiMessage = ChatMessage(content: response, isUser: false)
            messages.append(aiMessage)
        }
    }
}

struct SuggestedQuestionView: View {
    let text: String
    
    var body: some View {
        HStack {
            Image(systemName: "sparkles")
                .font(.system(size: 14.w))
                .foregroundColor(ColorDefine.blue19A4FA.color)
            
            Text(text)
                .font(.roboto(.regular, size: 15.h))
                .foregroundColor(.white)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 12.w))
                .foregroundColor(.gray)
        }
        .padding(.horizontal, 16.w)
        .padding(.vertical, 12.h)
        .background(
            RoundedRectangle(cornerRadius: 16.w)
                .fill(Color.white.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16.w)
                        .stroke(ColorDefine.blue19A4FA.color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct TypingIndicatorView: View {
    @State private var animationAmount = 0.0
    
    var body: some View {
        HStack(alignment: .center, spacing: 4.w) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 16.w))
                .foregroundColor(ColorDefine.blue19A4FA.color)
            
            HStack(spacing: 4.w) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(ColorDefine.blue19A4FA.color)
                        .frame(width: 8.w, height: 8.w)
                        .opacity(animationAmount == Double(index) ? 1 : 0.3)
                }
            }
        }
        .padding(.horizontal, 16.w)
        .padding(.vertical, 10.h)
        .background(
            RoundedRectangle(cornerRadius: 16.w)
                .fill(Color.white.opacity(0.1))
        )
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            withAnimation(Animation.easeInOut(duration: 0.6).repeatForever()) {
                animationAmount = 2
            }
        }
    }
}

struct ChatMessage: Identifiable {
    let id = UUID()
    let content: String
    let isUser: Bool
    let timestamp = Date()
}

struct ChatBubbleView: View {
    let message: ChatMessage
    
    var body: some View {
        HStack(alignment: .top, spacing: 8.w) {
            if !message.isUser {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [ColorDefine.blue19A4FA.color, ColorDefine.blue19A4FA.color.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 32.w, height: 32.w)
                    .overlay(
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 16.w, weight: .semibold))
                            .foregroundColor(.white)
                    )
            }
            
            if message.isUser { Spacer(minLength: 40.w) }
            
            Text(message.content)
                .font(.roboto(.regular, size: 15.h))
                .foregroundColor(message.isUser ? .white : Color(red: 0.9, green: 0.9, blue: 0.95))
                .padding(.horizontal, 14.w)
                .padding(.vertical, 10.h)
                .background(
                    RoundedRectangle(cornerRadius: 18.w)
                        .fill(
                            message.isUser
                            ? LinearGradient(
                                colors: [ColorDefine.blue19A4FA.color, ColorDefine.blue19A4FA.color.opacity(0.85)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            : LinearGradient(
                                colors: [Color.white.opacity(0.15), Color.white.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
            
            if !message.isUser { Spacer(minLength: 40.w) }
            
            if message.isUser {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 32.w, height: 32.w)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.system(size: 16.w))
                            .foregroundColor(.white)
                    )
            }
        }
    }
}

#Preview {
    NavigationView {
        AiChatView()
            .navigationBarTitleDisplayMode(.inline)
    }
}
