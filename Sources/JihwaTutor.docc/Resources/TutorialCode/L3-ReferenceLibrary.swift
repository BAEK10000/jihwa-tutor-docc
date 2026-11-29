import Foundation
import simd

@MainActor
final class ReferenceLibrary {
    static let shared = ReferenceLibrary()

    // ㄱ 자리표시자. 숙련자의 손에서 측정한 값은 아니다.
    private var table: [Jamo: PoseFeature] = [
        .giyeok: PoseFeature(
            bend: [0.27, 0.33, 0.30, 0.135, 0.165, 0.15,
                   1.215, 1.485, 1.35, 1.215, 1.485, 1.35, 1.215, 1.485, 1.35],
            spread: [0.135, 0.09, 0.09, 0.09],
            palmNormal: SIMD3(0, 0, 1)
        )
    ]

    func reference(for jamo: Jamo) -> PoseFeature? { table[jamo] }

    func all() -> [(key: Jamo, value: PoseFeature)] {
        table.map { (key: $0.key, value: $0.value) }
    }

    func register(_ jamo: Jamo, samples: [PoseFeature]) -> [Float]? {
        guard !samples.isEmpty, samples.allSatisfy({ $0.isWellFormed }) else { return nil }
        let count = Float(samples.count)
        let bend = (0..<PoseFeature.bendCount).map { i in
            samples.reduce(Float.zero) { $0 + $1.bend[i] } / count
        }
        let spread = (0..<PoseFeature.spreadCount).map { i in
            samples.reduce(Float.zero) { $0 + $1.spread[i] } / count
        }
        let palm = samples.reduce(SIMD3<Float>.zero) { $0 + $1.palmNormal }
        guard length(palm) > 0.00001 else { return nil }

        table[jamo] = PoseFeature(bend: bend, spread: spread, palmNormal: normalize(palm))
        return bend.indices.map { i in
            let variance = samples.reduce(Float.zero) { sum, sample in
                let delta = sample.bend[i] - bend[i]
                return sum + delta * delta
            } / count
            return sqrt(variance)
        }
    }
}
