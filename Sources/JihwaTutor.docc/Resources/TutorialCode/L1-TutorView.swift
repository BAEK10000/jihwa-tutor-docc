import SwiftUI

struct TutorView: View {
    @State private var sample: HandSample?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                Text("손목 기준 관절 굽힘각 15개 (라디안)")
                    .font(.headline)
                if let sample {
                    ForEach(sample.feature.bend.indices, id: \.self) { index in
                        LabeledContent("bend[\(index)]") {
                            Text(sample.feature.bend[index], format: .number.precision(.fractionLength(3)))
                        }
                    }
                    Text("손 크기 \(sample.handSpan, specifier: "%.3f")m · 손 \(sample.chirality == .right ? "오른쪽" : "왼쪽")")
                        .font(.caption)
                } else {
                    ProgressView()
                }
            }
            .monospacedDigit()
            .padding(32)
        }
        .task {
            let feed = MockHandFeed()
            await feed.start()
            defer { feed.stop() }
            for await frame in feed.samples {
                sample = frame
            }
        }
    }
}
