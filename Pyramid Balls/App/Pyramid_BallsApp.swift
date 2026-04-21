import SwiftUI
import SwiftData

struct Pyramid_BallsApp: View {
    var body: some View {
        TabBarView()
            .preferredColorScheme(.light)
            .modelContainer(for: [
                PyramidModel.self,
                QuestionModel.self,
                UserModel.self,
            ])
    }
}
