import simd

struct PoseFeature: Equatable, Codable, Sendable {
    var bend: [Float]
    var spread: [Float]
    var palmNormal: SIMD3<Float>
}
