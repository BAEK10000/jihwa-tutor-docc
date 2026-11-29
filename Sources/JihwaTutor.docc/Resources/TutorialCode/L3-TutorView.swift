import SwiftUI

struct TutorView: View {
    @State private var latest: PoseFeature?
    @State private var captures: [PoseFeature] = []
    @State private var deviations: [Float] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("ㄱ 기준 포즈 기록").font(.title)
            Text("시뮬레이터 연습용 데이터")
            Button("현재 포즈 기록 (\(captures.count)/5)") {
                if let latest { captures.append(latest) }
            }
            .disabled(latest == nil || captures.count >= 5)

            Button("평균 등록") {
                deviations = ReferenceLibrary.shared.register(.giyeok, samples: captures) ?? []
            }
            .disabled(captures.count != 5 || !deviations.isEmpty)

            if !deviations.isEmpty {
                Text("관절별 표준편차 · 도").font(.headline)
                ForEach(FingerName.allCases, id: \.rawValue) { finger in
                    let start = finger.rawValue * 3
                    let degrees = deviations[start..<(start + 3)].map {
                        ($0 * 180 / .pi).formatted(.number.precision(.fractionLength(2)))
                    }
                    Text("\(finger.korean)   \(degrees.joined(separator: " · "))")
                }
            }
            Button("다시 기록") {
                captures.removeAll()
                deviations.removeAll()
            }
        }
        .padding(32)
        .task {
            let feed = MockHandFeed()
            feed.injectedError = 0
            await feed.start()
            defer { feed.stop() }
            for await sample in feed.samples { latest = sample.feature }
        }
    }
}
