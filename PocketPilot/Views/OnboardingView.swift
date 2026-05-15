import SwiftUI

struct OnboardingView: View {
    let onComplete: () -> Void

    @State private var page = 0

    private let pages: [(String, String, String)] = [
        ("PocketPilot", "Personal budgeting with a friendly visual command center.", "sparkles"),
        ("Plan by Category", "Set monthly limits and track spending before it gets out of hand.", "chart.pie"),
        ("Stay Ahead", "Track goals, schedule bill reminders, and export your records anytime.", "bell.badge")
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [.indigo, .purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { idx, item in
                        VStack(spacing: 18) {
                            Image(systemName: item.2)
                                .font(.system(size: 70))
                                .foregroundStyle(.white)
                            Text(item.0)
                                .font(.largeTitle.bold())
                                .foregroundStyle(.white)
                            Text(item.1)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white.opacity(0.9))
                                .padding(.horizontal)
                        }
                        .tag(idx)
                    }
                }
                .tabViewStyle(.page)

                Button(page == pages.count - 1 ? "Get Started" : "Continue") {
                    if page == pages.count - 1 {
                        onComplete()
                    } else {
                        withAnimation { page += 1 }
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.white)
                .foregroundStyle(.purple)
                .padding(.bottom, 32)
            }
            .padding()
        }
    }
}
