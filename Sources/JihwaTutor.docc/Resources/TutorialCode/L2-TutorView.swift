import SwiftUI

struct TutorView: View {
    @State private var sample: HandSample?
    @State private var bent = false

    private var testAngle: Float {
        let a = SIMD3<Float>(0, 0, 0)
        let b = SIMD3<Float>(0, 1, 0)
        let c: SIMD3<Float> = bent ? SIMD3(1, 1, 0) : SIMD3(0, 2, 0)
        return jointAngle(a, b, c) * 180 / .pi
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let feature = sample?.feature {
                    values("굽힘", feature.bend)
                    values("벌림", feature.spread)
                    values("손바닥 법선", [feature.palmNormal.x, feature.palmNormal.y, feature.palmNormal.z])
                    Text("합계 \(PoseFeature.dimension)차원")
                        .font(.headline)
                }
                Divider()
                Toggle("테스트 관절을 직각으로 굽히기", isOn: $bent)
                Text("테스트 관절의 굽힘각 \(testAngle, specifier: "%.0f")°")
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

    private func values(_ label: String, _ numbers: [Float]) -> some View {
        VStack(alignment: .leading) {
            Text("\(label) \(numbers.count)개").font(.headline)
            Text(numbers.map { String(format: "%.2f", $0) }.joined(separator: "  "))
        }
    }
}
