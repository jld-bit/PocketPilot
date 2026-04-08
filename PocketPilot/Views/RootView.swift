import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var settings: [AppSettings]

    var body: some View {
        Group {
            if currentSettings.hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView {
                    currentSettings.hasCompletedOnboarding = true
                    try? modelContext.save()
                }
            }
        }
        .task {
            if settings.isEmpty {
                modelContext.insert(AppSettings())
            }
        }
    }

    private var currentSettings: AppSettings {
        settings.first ?? AppSettings()
    }
}
