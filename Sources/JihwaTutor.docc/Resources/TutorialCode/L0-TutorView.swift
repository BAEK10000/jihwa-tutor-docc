import SwiftUI

struct TutorView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("지화 튜터")
                .font(.largeTitle)
            Text("빈 창이 뜨면 0단계 성공입니다.")
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}
