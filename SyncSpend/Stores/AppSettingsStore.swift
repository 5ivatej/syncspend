import Foundation

@MainActor
final class AppSettingsStore: ObservableObject {
    @Published var hasCompletedOnboarding: Bool {
        didSet { defaults.set(hasCompletedOnboarding, forKey: Keys.hasCompletedOnboarding) }
    }

    @Published var selectedCurrencyCode: String {
        didSet { defaults.set(selectedCurrencyCode, forKey: Keys.selectedCurrencyCode) }
    }

    @Published var notionConfiguration: NotionConfiguration {
        didSet { persistNotionConfiguration() }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.hasCompletedOnboarding = defaults.bool(forKey: Keys.hasCompletedOnboarding)
        self.selectedCurrencyCode = defaults.string(forKey: Keys.selectedCurrencyCode) ?? Locale.current.currency?.identifier ?? "USD"

        if let data = defaults.data(forKey: Keys.notionConfiguration),
           let configuration = try? JSONDecoder().decode(NotionConfiguration.self, from: data) {
            self.notionConfiguration = configuration
        } else {
            self.notionConfiguration = .init()
        }
    }

    private func persistNotionConfiguration() {
        if let data = try? JSONEncoder().encode(notionConfiguration) {
            defaults.set(data, forKey: Keys.notionConfiguration)
        }
    }
}

extension AppSettingsStore {
    enum Keys {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let selectedCurrencyCode = "selectedCurrencyCode"
        static let notionConfiguration = "notionConfiguration"
    }
}
