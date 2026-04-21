import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                Spacer()

                VStack(alignment: .leading, spacing: 14) {
                    Text("SyncSpend")
                        .font(.system(size: 38, weight: .bold, design: .rounded))

                    Text("A fast, minimal way to track expenses from your iPhone.")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 14) {
                    OnboardingFeatureRow(
                        title: "Fast logging",
                        subtitle: "Record an expense in seconds with category and payment method presets.",
                        systemImage: "bolt.fill",
                        tint: Color(hex: "#0F766E")
                    )
                    OnboardingFeatureRow(
                        title: "Notion sync",
                        subtitle: "Optionally connect your own Notion database and push expenses with one tap.",
                        systemImage: "square.stack.3d.up.fill",
                        tint: Color(hex: "#1D4ED8")
                    )
                    OnboardingFeatureRow(
                        title: "Built for focus",
                        subtitle: "No accounts, no ads, and no cluttered financial dashboards.",
                        systemImage: "sparkles.rectangle.stack.fill",
                        tint: Color(hex: "#C2410C")
                    )
                }

                Spacer()

                Button {
                    settingsStore.hasCompletedOnboarding = true
                } label: {
                    Text("Start Tracking")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .font(.headline)
                        .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .foregroundStyle(.white)
                }

                Text("You can change currency, categories, payment methods, and Notion settings later.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(24)
            .background(Color(.systemGroupedBackground))
        }
    }
}

private struct OnboardingFeatureRow: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: systemImage)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .foregroundStyle(tint)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
