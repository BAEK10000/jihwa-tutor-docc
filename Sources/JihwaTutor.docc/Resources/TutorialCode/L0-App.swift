import SwiftUI

@main
struct JihwaTutorApp: App {
    var body: some Scene {
        WindowGroup(id: "tutor") {
            TutorView()
        }
        .defaultSize(width: 720, height: 680)
    }
}
