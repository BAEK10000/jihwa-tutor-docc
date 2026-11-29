import SwiftUI

struct TutorView: View {
    @State private var model = TutorModel()

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 20) {
            Text("ㄱ 채점 연습").font(.title)
            VerdictCard()
            Text("중지에 더할 오차 \(Int(model.errorDegrees))°")
            Slider(value: $model.errorDegrees, in: 0...45, step: 1)
                .accessibilityLabel("중지에 더할 오차")
        }
        .padding(32)
        .environment(model)
        .task(id: model.target) { await model.practice(model.target) }
    }
}
