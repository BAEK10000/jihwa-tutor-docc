import ARKit
import Foundation
import QuartzCore

@MainActor
final class MockHandFeed: HandFeed {
    let samples: AsyncStream<HandSample>
    private let continuation: AsyncStream<HandSample>.Continuation
    private var task: Task<Void, Never>?

    var injectedError: Float = 0.35
    var interval: Duration = .milliseconds(11)

    init() {
        let stream = AsyncStream<HandSample>.makeStream(bufferingPolicy: .bufferingNewest(1))
        samples = stream.stream
        continuation = stream.continuation
    }

    func start() async {
        guard task == nil else { return }
        task = Task {
            var phase: Float = 0
            // 화면을 시험하기 위한 합성 데이터. 각 손가락의 관절은 뿌리부터 세 개씩이다.
            let base: [Float] = [
                0.27, 0.33, 0.30, 0.14, 0.17, 0.15, 1.22, 1.49, 1.35,
                1.22, 1.49, 1.35, 1.22, 1.49, 1.35
            ]
            while !Task.isCancelled {
                var bend = base.enumerated().map { index, angle in
                    angle + 0.02 * sin(phase + Float(index))
                }
                bend[7] += injectedError
                let feature = PoseFeature(bend: bend, spread: [0.14, 0.09, 0.09, 0.09],
                                          palmNormal: SIMD3(0, 0, 1))
                continuation.yield(HandSample(feature: feature, chirality: .right,
                                              wristTransform: nil, handSpan: 0.09,
                                              timestamp: CACurrentMediaTime()))
                phase += 0.05
                try? await Task.sleep(for: interval)
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
        continuation.finish()
    }
}
