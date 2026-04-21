import SwiftData
import Foundation

@Model
class QuestionModel {
    var id = UUID()
    var date = Date()
    
    var questionLevel: QuestionLevel
    var question: String
    var answer: QuestionAnswers
    
    init(id: UUID = UUID(), date: Date = Date(), questionLevel: QuestionLevel, question: String, answer: QuestionAnswers) {
        self.id = id
        self.date = date
        self.questionLevel = questionLevel
        self.question = question
        self.answer = answer
    }
}

enum QuestionLevel: String, CaseIterable, Codable {
    case selfActualization, esteem, belonging, safety, physiology
}

enum QuestionAnswers: String, CaseIterable, Codable {
    case yes, no, maybe, somewhatYes, somewhatNo
}
