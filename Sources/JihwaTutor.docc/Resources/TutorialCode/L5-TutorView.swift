import SwiftUI

struct TutorView: View {
    @State private var model = TutorModel()

    var body: some View {
        @Bindable var model = model
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("지화 튜터").font(.largeTitle)
                Text("시뮬레이터 연습용 자리표시자")
                JamoPicker(selection: $model.target)
                VerdictCard()
                ErrorChart()
                Text("중지에 더할 오차 \(Int(model.errorDegrees))°")
                Slider(value: $model.errorDegrees, in: 0...45, step: 1)
                    .accessibilityLabel("중지에 더할 오차")
                Text("현재 기준 표의 혼동 쌍 \(ReferenceLibrary.shared.confusablePairs().count)개")
            }
            .padding(32)
        }
        .environment(model)
        .task(id: model.target) { await model.practice(model.target) }
    }
}
