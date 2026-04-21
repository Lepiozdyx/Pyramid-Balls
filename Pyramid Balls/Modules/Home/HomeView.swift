import SwiftUI
import SwiftData

// MARK: - Level Data

private struct PyramidLevel {
    let index: Int
    let name: String
    let question: String
    let dotCount: Int
}

private let levels: [PyramidLevel] = [
    .init(index: 0, name: "Physiological",       question: "How are your basic needs met? (Food, sleep, shelter)",       dotCount: 7),
    .init(index: 1, name: "Safety",              question: "Do you feel safe and stable right now?",                     dotCount: 6),
    .init(index: 2, name: "Belonging",           question: "Do you feel supported and connected to others?",             dotCount: 5),
    .init(index: 3, name: "Esteem",              question: "Are you satisfied with your achievements and self-esteem?",  dotCount: 4),
    .init(index: 4, name: "Self-\nActualization", question: "Are you fulfilling your true potential?",                    dotCount: 3),
]

private func colorFor(_ answer: Answers) -> Color {
    switch answer {
    case .good:    return Color(red: 0.05, green: 0.82, blue: 0.52)
    case .neutral: return Color(red: 0.95, green: 0.72, blue: 0.1)
    case .bad:     return Color(red: 0.95, green: 0.22, blue: 0.42)
    }
}

// MARK: - Home View

struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \PyramidModel.date, order: .reverse) private var allPyramids: [PyramidModel]

    @State private var phase: Phase = .idle
    @State private var currentLevel = 0
    @State private var answers: [Answers?] = Array(repeating: nil, count: 5)
    @State private var reflectionText = ""
    @State private var didCheckToday = false

    private enum Phase { case idle, answering, complete, viewingToday }

    private var todayEntry: PyramidModel? {
        allPyramids.first { Calendar.current.isDateInToday($0.date) }
    }

    var body: some View {
        GeometryReader { geo in
            VStack {
                VStack(spacing: 0) {
                    headerView
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    Spacer(minLength: 30)

                    ScrollView(showsIndicators: false) {
                        // Ball indicator
                        ballIndicator
                            .padding(.leading, 80.fitW)
                            .frame(height: 50)
                            .padding(.bottom, 6)
                        
                        // Pyramid
                        pyramidView
                        
                        Spacer(minLength: 28)
                        
                        // Bottom
                        bottomSection
                            .padding(.horizontal, 20)
                            .padding(.bottom, 40)
                        
                        Spacer(minLength: 70.fitH)
                    }
                }
                .frame(minHeight: geo.size.height)
            }
        }
        .bg()
        .hideKeyboardOnTap()
        .onAppear {
//            guard !didCheckToday else { return }
//            didCheckToday = true
            if let entry = todayEntry {
                answers = [entry.question1, entry.question2, entry.question3, entry.question4, entry.question5]
                reflectionText = entry.reflection ?? ""
                phase = .viewingToday
            }
        }
    }

    // MARK: - Header

    private var headerView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.pink, .purple.opacity(0.8)],
                            center: .center,
                            startRadius: 2,
                            endRadius: 14
                        )
                    )
                    .frame(width: 28, height: 28)
                    .shadow(color: .pink.opacity(0.6), radius: 6)

                Text("DAILY REFLECTION")
                    .font(.title)
                    .fontWeight(.black)
                    .italic()
                    .foregroundColor(.yellow)
            }

            Text("How do you rate your needs today?")
                .font(.system(size: 17))
                .foregroundColor(.white.opacity(0.75))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Ball Indicator

    @ViewBuilder
    private var ballIndicator: some View {
        if phase == .answering {
            Circle()
                .fill(Color.white.opacity(0.1))
                .frame(width: 46, height: 46)
                .overlay(
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 34, height: 34)
                )
                .transition(.opacity.combined(with: .scale(scale: 0.5)))
        } else {
            Color.clear
        }
    }

    // MARK: - Pyramid

    private var pyramidView: some View {
        VStack(spacing: 16) {
            ForEach(levels.reversed(), id: \.index) { level in
                pyramidRow(level: level)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: currentLevel)
        .animation(.easeInOut(duration: 0.35), value: answers.map { $0?.rawValue ?? "" })
    }

    private func pyramidRow(level: PyramidLevel) -> some View {
        HStack(spacing: 0) {
            Text(level.name)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(rowLabelColor(level.index))
                .frame(width: 70, alignment: .trailing)
                .lineLimit(2)
                .multilineTextAlignment(.trailing)

            DashedLine()
                .stroke(style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                .foregroundColor(.white.opacity(0.2))
                .frame(width: 14, height: 1)
                .padding(.horizontal, 5)

            HStack(spacing: 10) {
                ForEach(0..<level.dotCount, id: \.self) { i in
                    dotView(levelIdx: level.index, dotIdx: i, total: level.dotCount)
                }
            }
            .frame(width: 280)
        }
    }

    private func dotView(levelIdx: Int, dotIdx: Int, total: Int) -> some View {
        let size = dotSize(total)
        let isCurrent = phase == .answering && levelIdx == currentLevel
        let showPink = isCurrent && dotIdx == total / 2

        return ZStack {
            Circle()
                .fill(dotFill(levelIdx))
                .frame(width: size, height: size)

            if showPink {
                Circle()
                    .fill(Color.pink)
                    .frame(width: 8, height: 8)
                    .shadow(color: .pink.opacity(0.8), radius: 4)
            }
        }
    }

    private func dotFill(_ levelIdx: Int) -> Color {
        if let a = answers[levelIdx] { return colorFor(a) }
        return .white
    }

    private func dotSize(_ count: Int) -> CGFloat {
        switch count {
        case 3: return 42
        case 4: return 38
        case 5: return 36
        case 6: return 32
        default: return 28
        }
    }

    private func rowLabelColor(_ idx: Int) -> Color {
        if let a = answers[idx] { return colorFor(a) }
        if phase == .answering && idx == currentLevel { return .yellow }
        return .white.opacity(0.5)
    }

    // MARK: - Bottom Section

    @ViewBuilder
    private var bottomSection: some View {
        switch phase {
        case .idle:          startButton
        case .answering:     answerCard
        case .complete:      reflectionView
        case .viewingToday:  todayResultView
        }
    }

    // MARK: Start Button

    private var startButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.35)) {
                phase = .answering
                currentLevel = 0
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.system(size: 20, weight: .semibold))
                Text("Start Reflection")
                    .font(.system(size: 20, weight: .bold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 1, green: 0, blue: 0.6),
                        Color(red: 1, green: 0.2, blue: 0.8)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: .pink.opacity(0.5), radius: 12, y: 4)
        }
    }

    // MARK: Answer Card

    private var answerCard: some View {
        let level = levels[currentLevel]
        let cleanName = level.name.replacingOccurrences(of: "\n", with: "")

        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                Text("Level \(currentLevel + 1) • \(cleanName)")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(.yellow)
                Spacer()
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.pink, .purple.opacity(0.8)],
                            center: .center,
                            startRadius: 2,
                            endRadius: 16
                        )
                    )
                    .frame(width: 34, height: 34)
                    .shadow(color: .pink.opacity(0.5), radius: 6)
            }

            Text(level.question)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 10) {
                answerRow(.good,    label: "Good / Protected", emoji: "😊")
                answerRow(.neutral, label: "Neutral / Stable", emoji: "😐")
                answerRow(.bad,     label: "Bad / Anxious",    emoji: "😟")
            }
            .padding(.top, 2)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
        .transition(.asymmetric(
            insertion: .move(edge: .bottom).combined(with: .opacity),
            removal: .opacity
        ))
    }

    private func answerRow(_ answer: Answers, label: String, emoji: String) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.35)) {
                answers[currentLevel] = answer
                if currentLevel < 4 {
                    currentLevel += 1
                } else {
                    phase = .complete
                }
            }
        } label: {
            HStack(spacing: 10) {
                Text(emoji)
                    .font(.system(size: 18))
                Text(label)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white.opacity(0.3))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
        }
    }

    // MARK: Reflection Complete

    private var reflectionView: some View {
        VStack(spacing: 20) {
            Text("Reflection Complete")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)

            VStack(alignment: .leading, spacing: 10) {
                Text("What's next?")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.pink)

                TextEditor(text: $reflectionText)
                    .scrollContentBackground(.hidden)
                    .foregroundColor(.white.opacity(0.9))
                    .font(.system(size: 15))
                    .frame(minHeight: 100, maxHeight: 140)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )

            Button {
                saveReflection()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 17, weight: .bold))
                    Text("Save Reflection")
                        .font(.system(size: 20, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    LinearGradient(
                        colors: [
                            Color(red: 1, green: 0, blue: 0.6),
                            Color(red: 1, green: 0.2, blue: 0.8)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .shadow(color: .pink.opacity(0.5), radius: 12, y: 4)
            }
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    // MARK: Today's Result (read-only)

    private var todayResultView: some View {
        VStack(spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.green)
                Text("Today's reflection is complete")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white.opacity(0.8))
            }

            if let entry = todayEntry, let reflection = entry.reflection, !reflection.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Your reflection:")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))
                    Text(reflection)
                        .font(.system(size: 15))
                        .foregroundColor(.white.opacity(0.8))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.white.opacity(0.08), lineWidth: 1)
                        )
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial.opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }

    // MARK: - Save

    private func saveReflection() {
        guard let q1 = answers[0],
              let q2 = answers[1],
              let q3 = answers[2],
              let q4 = answers[3],
              let q5 = answers[4] else { return }

        let model = PyramidModel(
            question1: q1,
            question2: q2,
            question3: q3,
            question4: q4,
            question5: q5,
            reflection: reflectionText.isEmpty ? nil : reflectionText
        )
        context.insert(model)

        withAnimation(.easeInOut(duration: 0.35)) {
            phase = .viewingToday
        }
    }
}

// MARK: - Dashed Line

private struct DashedLine: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: 0, y: rect.midY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: PyramidModel.self, inMemory: true)
}
