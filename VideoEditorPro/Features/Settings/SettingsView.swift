import SwiftUI

struct SettingsView: View {
    @Environment(\.appEnvironment) private var env
    @AppStorage("videosnip.darkMode") private var darkModeEnabled = false
    @AppStorage("videosnip.notifications") private var notificationsEnabled = true
    @State private var viewModel = SettingsViewModel()

    private var subscription: SubscriptionManager {
        env?.subscription ?? SubscriptionManager()
    }

    private var analytics: AnalyticsService {
        env?.analytics ?? AnalyticsService(storage: StorageService())
    }

    var body: some View {
        NavigationStack {
            List {
                if !subscription.isPro {
                    Section {
                        Button {
                            viewModel.showPaywall = true
                        } label: {
                            HStack {
                                Image(systemName: "star.fill")
                                    .foregroundStyle(ColorPalette.primary)
                                VStack(alignment: .leading) {
                                    Text("Upgrade to Pro")
                                        .font(AppTypography.headline)
                                    Text("Unlimited edits • AI features")
                                        .font(AppTypography.caption)
                                        .foregroundStyle(ColorPalette.textSecondary)
                                }
                            }
                        }
                    }
                }

                Section("Appearance") {
                    Toggle(isOn: $darkModeEnabled) {
                        Label("Dark Mode", systemImage: "moon.fill")
                    }
                }

                Section("Notifications") {
                    Toggle(isOn: $notificationsEnabled) {
                        Label("Export Alerts", systemImage: "bell.fill")
                    }
                }

                Section("Usage") {
                    LabeledContent("Edits today", value: "\(analytics.editsToday)/\(subscription.isPro ? "∞" : "\(AppConfig.freeMaxVideosPerDay)")")
                    LabeledContent("Plan", value: subscription.isPro ? "Pro" : "Free")
                }

                Section("Support") {
                    NavigationLink {
                        PrivacyView()
                    } label: {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                    }
                    NavigationLink {
                        FeedbackView()
                    } label: {
                        Label("Send Feedback", systemImage: "envelope.fill")
                    }
                }

                #if DEBUG
                Section("Developer") {
                    Button("Simulate Pro Purchase") {
                        Task {
                            _ = await subscription.purchasePro()
                        }
                    }
                    Button("Refresh Subscription") {
                        Task { await subscription.checkSubscriptionStatus() }
                    }
                    Button("Reset Daily Edit Count") {
                        env?.storage.resetEditsCount()
                        analytics.loadEditsToday()
                    }
                }
                #endif

                Section {
                    LabeledContent("Version", value: "1.0.0")
                }
            }
            .navigationTitle("Settings")
            .preferredColorScheme(darkModeEnabled ? .dark : .light)
            .sheet(isPresented: $viewModel.showPaywall) {
                PaywallView()
            }
        }
    }
}
