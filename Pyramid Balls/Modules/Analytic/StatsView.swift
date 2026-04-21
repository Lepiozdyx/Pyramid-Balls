import SwiftUI
import SwiftData

struct StatsView: View {
    
    @Query private var questions: [QuestionModel]
    @Query private var pyramids: [PyramidModel]
    
    var body: some View {
        VStack {
            VStack(spacing: 18) {
                header
                ScrollView(showsIndicators: false) {
                    metricsGrid
                    
                    radarSection
                    
                    donutSection
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 30)
        }
        .bg()
    }
}

// MARK: - HEADER
private extension StatsView {
    var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Circle()
                    .fill(LinearGradient(colors: [.pink, .purple], startPoint: .top, endPoint: .bottom))
                    .frame(width: 20, height: 20)
                
                Text("ANALYTICS")
                    .font(.title)
                    .fontWeight(.black)
                    .italic()
                    .foregroundColor(.yellow)
                Spacer()
            }
            
            Text("Your reflection metrics")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.7))
        }
    }
}

// MARK: - METRICS
private extension StatsView {
    
    var metricsGrid: some View {
        LazyVGrid(columns: [.init(), .init()], spacing: 14) {
            // Исправил: тут pyramids.count
            metricCard("Reflections", "\(pyramids.count)", icon: "square.stack.3d.up.fill", color: .blue)
            
            metricCard("Q&A Asks", "\(questions.count)", icon: "chart.bar.fill", color: .mint)
            
            metricCard("Strongest", strongestLevel().displayTitle, icon: "arrow.up.right", color: .green)
            
            metricCard("Weakest", weakestLevel().displayTitle, icon: "arrow.down.right", color: .red)
        }
    }
    
    func metricCard(_ title: String, _ value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 18, weight: .semibold))
            
            Text(title)
                .foregroundColor(.white.opacity(0.7))
                .font(.system(size: 14))
            
            Text(value)
                .foregroundColor(color)
                .font(.system(size: 16, weight: .bold))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 110)
        .background(card)
    }
}

// MARK: - RADAR
private extension StatsView {
    
    var radarSection: some View {
        VStack(spacing: 14) {
            Text("Level Balance")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .padding(.bottom, 5)
            
            if pyramids.isEmpty {
                noDataPlaceholder
            } else {
                RadarChart(values: normalizedLevels())
                    .frame(height: 220)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(card)
    }
    
    func normalizedLevels() -> [Double] {
        guard !pyramids.isEmpty else { return [0,0,0,0,0] }
        
        let scores = pyramids.map { model in
            [
                score(model.question1),
                score(model.question2),
                score(model.question3),
                score(model.question4),
                score(model.question5)
            ]
        }
        
        let count = Double(pyramids.count)
        let sums = scores.reduce([0,0,0,0,0]) { partial, arr in
            zip(partial, arr).map(+)
        }
        
        return sums.map { $0 / count }
    }
    
    func score(_ answer: Answers) -> Double {
        switch answer {
        case .good: return 1.0
        case .neutral: return 0.5
        case .bad: return 0.0
        }
    }
}

// MARK: - DONUT
private extension StatsView {
    
    var donutSection: some View {
        VStack(spacing: 16) {
            Text("Q&A Distribution")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            if questions.isEmpty {
                noDataPlaceholder
            } else {
                let data = answerDistribution()
                
                DonutChart(data: data)
                    .frame(width: 180, height: 180)
                
                VStack(spacing: 10) {
                    ForEach(data, id: \.type) { item in
                        HStack {
                            Circle()
                                .fill(item.color)
                                .frame(width: 8, height: 8)
                            
                            Text(item.type)
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.85))
                            
                            Spacer()
                            
                            Text("\(item.count)")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(card)
    }
}

// MARK: - DATA HELPERS
private extension StatsView {
    
    var noDataPlaceholder: some View {
        VStack(spacing: 10) {
            Image(systemName: "chart.pie")
                .font(.system(size: 40))
                .foregroundColor(.white.opacity(0.2))
            Text("No data yet")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.4))
        }
        .frame(height: 180)
        .frame(maxWidth: .infinity)
    }
    
    func answerDistribution() -> [DonutData] {
        [
            make(.yes, color: .green),
            make(.somewhatYes, color: Color.green.opacity(0.7)),
            make(.maybe, color: .yellow),
            make(.somewhatNo, color: .orange),
            make(.no, color: .red)
        ]
    }
    
    func make(_ type: QuestionAnswers, color: Color) -> DonutData {
        DonutData(
            type: type.displayTitle,
            count: questions.filter { $0.answer == type }.count,
            color: color
        )
    }
    
    func strongestLevel() -> QuestionLevel {
        QuestionLevel.allCases.max { count($0) < count($1) } ?? .physiology
    }
    
    func weakestLevel() -> QuestionLevel {
        QuestionLevel.allCases.min { count($0) < count($1) } ?? .physiology
    }
    
    func count(_ level: QuestionLevel) -> Int {
        questions.filter { $0.questionLevel == level }.count
    }
}

// MARK: - CARD COMPONENT
private extension StatsView {
    var card: some View {
        RoundedRectangle(cornerRadius: 22)
            .fill(Color.white.opacity(0.06))
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
    }
}

// MARK: - DONUT

struct DonutData {
    let type: String
    let count: Int
    let color: Color
}

struct DonutChart: View {
    
    let data: [DonutData]
    
    var body: some View {
        GeometryReader { geo in
            let total = max(data.map { $0.count }.reduce(0, +), 1)
            
            ZStack {
                ForEach(0..<data.count, id: \.self) { i in
                    Circle()
                        .trim(from: start(i, total), to: end(i, total))
                        .stroke(data[i].color, lineWidth: 28) // 👈 тоньше
                }
            }
            .rotationEffect(.degrees(-90))
        }
    }
    
    private func start(_ i: Int, _ total: Int) -> CGFloat {
        CGFloat(data.prefix(i).map { $0.count }.reduce(0, +)) / CGFloat(total)
    }
    
    private func end(_ i: Int, _ total: Int) -> CGFloat {
        CGFloat(data.prefix(i + 1).map { $0.count }.reduce(0, +)) / CGFloat(total)
    }
}

// MARK: - RADAR CHART

struct RadarChart: View {
    
    let values: [Double] // 0...1
    
    var body: some View {
        GeometryReader { geo in
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = geo.size.width * 0.35
            
            ZStack {
                
                // сетка
                ForEach(1...4, id: \.self) { i in
                    polygon(center: center, radius: radius * CGFloat(i) / 4)
                        .stroke(Color.blue.opacity(0.4), lineWidth: 1)
                }
                
                // оси
                ForEach(0..<5) { i in
                    let angle = angleAt(i)
                    Path {
                        $0.move(to: center)
                        $0.addLine(to: point(center, radius, angle))
                    }
                    .stroke(Color.blue.opacity(0.4), lineWidth: 1)
                }
                
                // данные
                Path { path in
                    let pts = values.enumerated().map {
                        point(center, radius * CGFloat($0.element), angleAt($0.offset))
                    }
                    
                    path.move(to: pts[0])
                    pts.dropFirst().forEach { path.addLine(to: $0) }
                    path.closeSubpath()
                }
                .fill(Color.clear)
                .stroke(Color.yellow, lineWidth: 1)
                
                
                // подписи
                labels(center: center, radius: radius + 14)
            }
        }
    }
    
    private func angleAt(_ i: Int) -> CGFloat {
        CGFloat(i) * (.pi * 2 / 5) - .pi / 2
    }
    
    private func point(_ c: CGPoint, _ r: CGFloat, _ angle: CGFloat) -> CGPoint {
        CGPoint(x: c.x + cos(angle) * r,
                y: c.y + sin(angle) * r)
    }
    
    private func polygon(center: CGPoint, radius: CGFloat) -> Path {
        var path = Path()
        let pts = (0..<5).map { point(center, radius, angleAt($0)) }
        
        path.move(to: pts[0])
        pts.dropFirst().forEach { path.addLine(to: $0) }
        path.closeSubpath()
        
        return path
    }
    
    @ViewBuilder
    private func labels(center: CGPoint, radius: CGFloat) -> some View {
        let titles = ["Physiology", "Safety", "Belonging", "Esteem", "Self-Act."]
        
        ForEach(0..<5) { i in
            let p = point(center, radius, angleAt(i))
            
            Text(titles[i])
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.8))
                .position(p)
        }
    }
}
