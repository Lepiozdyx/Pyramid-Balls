import SwiftUI
import SwiftData

struct QnAView: View {
    @Environment(\.modelContext) private var context

    @State private var phase: Phase = .asking
    @State private var selectedLevel: QuestionLevel = .selfActualization
    @State private var questionText = ""
    @State private var selectedAnswer: QuestionAnswers? = nil

    private enum Phase { case asking, answering }

    private let maxChars = 120

    var body: some View {
        GeometryReader { geo in
            VStack {
                VStack(spacing: 0) {
                    switch phase {
                    case .asking: askingView
                    case .answering: answeringView
                    }
                }
                .frame(minHeight: geo.size.height)
            }
        }
        .bg()
        .hideKeyboardOnTap()
        .animation(.easeInOut(duration: 0.3), value: phase)
    }

    // MARK: - ASKING

    private var askingView: some View {
        VStack(alignment: .leading, spacing: 0) {

            headerView(
                title: "Q&A PYRAMID",
                subtitle: "Ask a question, let the pyramid decide"
            )
            .padding(.horizontal, 20)
            .padding(.top, 12)

            Spacer(minLength: 20)
            ScrollView(showsIndicators: false) {
                // LEVELS
                VStack(alignment: .leading, spacing: 14) {
                    Text("Select Level")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.pink)
                    
                    VStack(spacing: 10) {
                        ForEach(QuestionLevel.allCases.reversed(), id: \.self) {
                            levelRow($0)
                        }
                    }
                }
                .padding(16)
                .background(cardBackground)
                .padding(.horizontal, 20)
                
                Spacer(minLength: 16)
                
                // QUESTION
                VStack(alignment: .leading, spacing: 14) {
                    Text("Your Question")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.blue.opacity(0.9))
                    
                    ZStack(alignment: .bottomTrailing) {
                        TextEditor(text: $questionText)
                            .scrollContentBackground(.hidden)
                            .foregroundColor(.white.opacity(0.9))
                            .font(.system(size: 15))
                            .frame(height: 100)
                        
                        Text("\(questionText.count)/\(maxChars)")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.35))
                            .padding(8)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )
                    .onChange(of: questionText) { _, new in
                        if new.count > maxChars {
                            questionText = String(new.prefix(maxChars))
                        }
                    }
                }
                .padding(16)
                .background(cardBackground)
                .padding(.horizontal, 20)
                
                Spacer(minLength: 30)
                
                // BUTTON
                Button {
                    guard !questionText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                    withAnimation { phase = .answering }
                } label: {
                    Text("Get Answer")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(pinkGradient)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                }
                .opacity(questionText.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1)
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
    }

    private func levelRow(_ level: QuestionLevel) -> some View {
        let isSelected = selectedLevel == level

        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedLevel = level
            }
        } label: {
            HStack {
                Text(level.displayName)
                    .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .white : .white.opacity(0.7))

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.pink)
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected
                          ? Color.pink.opacity(0.25)
                          : Color.white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.pink.opacity(0.5) : Color.white.opacity(0.08), lineWidth: 1)
            )
        }
    }

    // MARK: - ANSWERING

    private var answeringView: some View {
        VStack(alignment: .leading, spacing: 0) {

            headerView(
                title: "Q&A PYRAMID",
                subtitle: "What does the pyramid say?"
            )
            .padding(.horizontal, 20)
            .padding(.top, 12)
            ScrollView(showsIndicators: false) {
                Spacer(minLength: 20)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text(selectedLevel.displayName)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.yellow.opacity(0.8))
                    
                    Text(questionText)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                }
                .padding(16)
                .background(cardBackground)
                .padding(.horizontal, 20)
                
                Spacer(minLength: 16)
                
                VStack(alignment: .leading, spacing: 14) {
                    Text("Choose the Answer")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.pink)
                    
                    VStack(spacing: 10) {
                        ForEach(QuestionAnswers.allCases, id: \.self) {
                            answerRow($0)
                        }
                    }
                }
                .padding(16)
                .background(cardBackground)
                .padding(.horizontal, 20)
                
                Spacer(minLength: 30)
                
                Button {
                    guard let ans = selectedAnswer else { return }
                    saveAndReset(answer: ans)
                } label: {
                    Text("Save Answer")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(pinkGradient)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                }
                .opacity(selectedAnswer == nil ? 0.5 : 1)
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
    }

    private func answerRow(_ answer: QuestionAnswers) -> some View {
        let isSelected = selectedAnswer == answer

        return Button {
            withAnimation { selectedAnswer = answer }
        } label: {
            HStack(spacing: 12) {
                Text(answer.emoji)

                VStack(alignment: .leading, spacing: 2) {
                    Text(answer.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)

                    Text(answer.subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.45))
                }

                Spacer()

                Circle()
                    .stroke(isSelected ? Color.pink : Color.white.opacity(0.2), lineWidth: 1.5)
                    .frame(width: 20, height: 20)
                    .overlay {
                        if isSelected {
                            Circle()
                                .fill(Color.pink)
                                .frame(width: 10, height: 10)
                        }
                    }
            }
            .padding(.horizontal, 14)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? Color.pink.opacity(0.2) : Color.white.opacity(0.05))
            )
        }
    }

    // MARK: - SAVE

    private func saveAndReset(answer: QuestionAnswers) {
        let model = QuestionModel(
            questionLevel: selectedLevel,
            question: questionText,
            answer: answer
        )
        context.insert(model)

        withAnimation {
            phase = .asking
            selectedLevel = .selfActualization
            questionText = ""
            selectedAnswer = nil
        }
    }

    // MARK: - UI

    private func headerView(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {

            HStack(spacing: 8) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.pink, .purple],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 18, height: 18)

                Text(title)
                    .font(.title)
                    .fontWeight(.black)
                    .italic()
                    .foregroundColor(.yellow)
            }

            Text(subtitle)
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.7))
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color.white.opacity(0.06))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
    }

    private var pinkGradient: LinearGradient {
        LinearGradient(
            colors: [Color.pink, Color.purple],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

// MARK: - Enums Extensions

extension QuestionLevel {
    var displayName: String {
        switch self {
        case .selfActualization: return "5. Self-actualization"
        case .esteem:            return "4. Esteem"
        case .belonging:         return "3. Belonging"
        case .safety:            return "2. Safety"
        case .physiology:        return "1. Physiology"
        }
    }

    var emoji: String {
        switch self {
        case .selfActualization: return "🌟"
        case .esteem:            return "🏆"
        case .belonging:         return "🤝"
        case .safety:            return "🛡️"
        case .physiology:        return "🌿"
        }
    }
}

extension QuestionAnswers {
    var title: String {
        switch self {
        case .yes:        return "Yes"
        case .no:         return "No"
        case .maybe:      return "Maybe"
        case .somewhatYes: return "Somewhat Yes"
        case .somewhatNo:  return "Somewhat No"
        }
    }

    var subtitle: String {
        switch self {
        case .yes:        return "Clearly aligned with your path"
        case .no:         return "Not the right direction now"
        case .maybe:      return "More reflection needed"
        case .somewhatYes: return "Leaning towards yes"
        case .somewhatNo:  return "Leaning towards no"
        }
    }

    var emoji: String {
        switch self {
        case .yes:        return "✅"
        case .no:         return "❌"
        case .maybe:      return "🤔"
        case .somewhatYes: return "🟡"
        case .somewhatNo:  return "🔶"
        }
    }
}

#Preview {
    QnAView()
        .modelContainer(for: QuestionModel.self, inMemory: true)
}
