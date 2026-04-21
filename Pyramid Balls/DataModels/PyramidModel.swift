import SwiftData
import Foundation

@Model
class PyramidModel {
    var id = UUID()
    var date = Date()
    
    var question1: Answers
    var question2: Answers
    var question3: Answers
    var question4: Answers
    var question5: Answers
    
    var reflection: String?
    
    init(id: UUID = UUID(), date: Date = Date(), question1: Answers, question2: Answers, question3: Answers, question4: Answers, question5: Answers, reflection: String? = nil) {
        self.id = id
        self.date = date
        self.question1 = question1
        self.question2 = question2
        self.question3 = question3
        self.question4 = question4
        self.question5 = question5
        self.reflection = reflection
    }
}

enum Answers: String, CaseIterable, Codable {
    case good, neutral, bad
}
