import SwiftUI
import SwiftData

struct ArchiveView: View {
    @Environment(\.modelContext) private var context
    
    @Query(sort: \PyramidModel.date, order: .reverse) private var reflections: [PyramidModel]
    @Query(sort: \QuestionModel.date, order: .reverse) private var questions: [QuestionModel]
    
    @State private var selectedTab: Tab = .reflections
    @State private var expandedReflectionId: UUID? = nil
    
    enum Tab {
        case reflections, qa
    }
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
                .padding(.horizontal, 20)
                .padding(.top, 20)
            
            customPicker
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
            
            List {
                if selectedTab == .reflections {
                    if reflections.isEmpty {
                        emptyStateRow(text: "No reflections yet")
                    } else {
                        ForEach(reflections) { reflection in
                            reflectionCard(for: reflection)
                                .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        }
                        .onDelete(perform: deleteReflection)
                    }
                } else {
                    if questions.isEmpty {
                        emptyStateRow(text: "No questions asked yet")
                    } else {
                        ForEach(questions) { question in
                            questionCard(for: question)
                                .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        }
                        .onDelete(perform: deleteQuestion)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden) // Важно, чтобы видеть кастомный фон .bg()
        }
        .bg() // Твой кастомный модификатор фона
    }
    
    // MARK: - Subviews
    
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Circle()
                    .fill(
                        RadialGradient(gradient: Gradient(colors: [.pink, .purple]), center: .topLeading, startRadius: 5, endRadius: 20)
                    )
                    .frame(width: 24, height: 24)
                
                Text("ARCHIVE")
                    .font(.title)
                    .fontWeight(.black)
                    .italic()
                    .foregroundColor(.yellow)
                
                Spacer()
            }
            
            Text("Your history")
                .font(.body)
                .foregroundColor(.white.opacity(0.7))
        }
    }
    
    private var customPicker: some View {
        HStack(spacing: 0) {
            pickerButton(title: "Reflections", tab: .reflections)
            pickerButton(title: "Q&A", tab: .qa)
        }
        .background(Color.black.opacity(0.4))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private func pickerButton(title: String, tab: Tab) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = tab
            }
        } label: {
            Text(title)
                .font(.subheadline)
                .fontWeight(selectedTab == tab ? .semibold : .regular)
                .foregroundColor(selectedTab == tab ? .white : .white.opacity(0.5))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(selectedTab == tab ? Color.pink : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
    
    private func emptyStateRow(text: String) -> some View {
        HStack {
            Spacer()
            Text(text)
                .foregroundColor(.white.opacity(0.5))
                .padding(.top, 50)
            Spacer()
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    
    // MARK: - Reflection Card
    
    private func reflectionCard(for model: PyramidModel) -> some View {
        let isExpanded = expandedReflectionId == model.id
        
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    expandedReflectionId = isExpanded ? nil : model.id
                }
            } label: {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(formatDateDetailed(model.date))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.yellow)
                        
                        Text(model.reflection ?? "No notes provided...")
                            .font(.body)
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .multilineTextAlignment(.leading)
                    }
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.white)
                        .padding(.top, 4)
                }
                .padding(20)
                .background(Color.white.opacity(0.03))
            }
            
            if isExpanded {
                VStack(spacing: 16) {
                    reflectionLevelBox(level: 1, title: "Physiology", question: "How are your basic needs met?", answer: model.question1, color: .pink)
                    reflectionLevelBox(level: 2, title: "Safety", question: "Do you feel safe and stable?", answer: model.question2, color: .purple)
                    reflectionLevelBox(level: 3, title: "Belonging", question: "Do you feel supported?", answer: model.question3, color: .purple.opacity(0.8))
                    reflectionLevelBox(level: 4, title: "Esteem", question: "Are you satisfied with achievements?", answer: model.question4, color: .purple.opacity(0.6))
                    reflectionLevelBox(level: 5, title: "Self-actualization", question: "Are you fulfilling potential?", answer: model.question5, color: .purple.opacity(0.4))
                    
                    if let reflectionText = model.reflection, !reflectionText.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("What's next?")
                                .font(.headline)
                                .foregroundColor(Color(red: 0.5, green: 0.6, blue: 1.0))
                            Text(reflectionText)
                                .font(.subheadline)
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(Color.black.opacity(0.2))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                .background(Color.white.opacity(0.03))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
    
    private func reflectionLevelBox(level: Int, title: String, question: String, answer: Answers, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Level \(level) • \(title)")
                .font(.headline)
                .foregroundColor(color)
            Text(question).font(.caption).foregroundColor(.white)
            HStack(spacing: 6) {
                Text(answer.icon)
                Text(answer.displayTitle).font(.caption).foregroundColor(answer.color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.black.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Q&A Card
    
    private func questionCard(for model: QuestionModel) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 6) {
                Text(model.questionLevel.icon)
                Text(model.questionLevel.displayTitle)
                    .font(.subheadline).fontWeight(.bold).foregroundColor(.yellow)
                Spacer()
            }
            
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("\"\(model.question)\"")
                        .font(.body).foregroundColor(.white)
                    Text(formatDateShort(model.date))
                        .font(.caption).foregroundColor(.white.opacity(0.4))
                }
                Spacer()
                Text(model.answer.displayTitle)
                    .font(.caption).fontWeight(.semibold).foregroundColor(.white)
                    .padding(.horizontal, 16).padding(.vertical, 8)
                    .background(model.answer.color).clipShape(Capsule())
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }
    
    // MARK: - Logic
    
    private func deleteReflection(at offsets: IndexSet) {
        for index in offsets {
            context.delete(reflections[index])
        }
    }
    
    private func deleteQuestion(at offsets: IndexSet) {
        for index in offsets {
            context.delete(questions[index])
        }
    }
    
    private func formatDateDetailed(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy • h:mm a"
        return formatter.string(from: date)
    }
    
    private func formatDateShort(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
}

// MARK: - Enum Extensions for UI Mapping

extension Answers {
    var displayTitle: String {
        switch self {
        case .good: return "Good / Protected"
        case .neutral: return "Neutral / Stable"
        case .bad: return "Bad / Anxious"
        }
    }
    
    var icon: String {
        switch self {
        case .good: return "😀"
        case .neutral: return "😐"
        case .bad: return "😫"
        }
    }
    
    var color: Color {
        switch self {
        case .good: return .green
        case .neutral: return .yellow
        case .bad: return .red
        }
    }
}

extension QuestionLevel {
    var displayTitle: String {
        switch self {
        case .selfActualization: return "Self-actualization"
        case .esteem: return "Esteem"
        case .belonging: return "Belonging"
        case .safety: return "Safety"
        case .physiology: return "Physiology"
        }
    }
    
    var icon: String {
        switch self {
        case .selfActualization: return "🎯"
        case .esteem: return "🏆"
        case .belonging: return "🤝"
        case .safety: return "🛡️"
        case .physiology: return "🍎"
        }
    }
}

extension QuestionAnswers {
    var displayTitle: String {
        switch self {
        case .yes: return "Yes"
        case .no: return "No"
        case .maybe: return "Maybe"
        case .somewhatYes: return "Mostly Yes"
        case .somewhatNo: return "Mostly No"
        }
    }
    
    var color: Color {
        switch self {
        case .yes: return .green
        case .no: return .red
        case .maybe: return .yellow
        case .somewhatYes: return .green.opacity(0.7)
        case .somewhatNo: return .orange
        }
    }
}
