import Foundation
import Observation

@MainActor
@Observable
final class TutorModel {
    var target: Jamo = .giyeok
    var errorDegrees = 20.0
    private(set) var currentMatch: PoseMatch?
    private(set) var bestGuess: PoseMatch?
    private(set) var confirmed: Jamo?
    private(set) var advice: String?
    private(set) var fingerNote: String?
    private(set) var holdProgress = 0.0

    private let matcher = PoseMatcher()
    private let coach = Coach()
    var toleranceDegrees: Double { Double(matcher.bendTolerance) * 180 / .pi }

    func practice(_ jamo: Jamo) async {
        let feed = MockHandFeed()
        let stabilizer = Stabilizer()
        let library = ReferenceLibrary.shared
        currentMatch = nil
        bestGuess = nil
        confirmed = nil
        advice = nil
        fingerNote = nil
        holdProgress = 0

        feed.target = jamo
        feed.injectedError = Float(errorDegrees * .pi / 180)
        await feed.start()
        defer { feed.stop() }
        for await sample in feed.samples {
            guard !Task.isCancelled, let reference = library.reference(for: jamo) else { break }
            feed.injectedError = Float(errorDegrees * .pi / 180)
            let match = matcher.match(sample.feature, to: reference, jamo: jamo)
            stabilizer.feed(match, at: sample.timestamp)
            currentMatch = match
            bestGuess = matcher.rank(sample.feature, in: library).first
            confirmed = stabilizer.confirmed
            advice = coach.advice(for: match)
            fingerNote = coach.note(for: match)
            holdProgress = stabilizer.progress
        }
    }
}
