import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @Query(sort: \CategoryDefinition.createdAt) private var categories: [CategoryDefinition]
    @Query(sort: \PaymentMethodDefinition.createdAt) private var paymentMethods: [PaymentMethodDefinition]

    var body: some View {
        NavigationStack {
            List {
                Section("Preferences") {
                    Picker("Currency", selection: $settingsStore.selectedCurrencyCode) {
                        ForEach(["USD", "EUR", "GBP", "INR", "SGD", "MYR", "AUD"], id: \.self) { code in
                            Text(code).tag(code)
                        }
                    }
                }

                Section("Library") {
                    NavigationLink(
                        "Categories",
                        destination: { CategoryManagerView() }
                    )

                    NavigationLink(
                        "Payment Methods",
                        destination: { PaymentMethodManagerView() }
                    )
                }

                Section("Sync") {
                    NavigationLink(
                        "Notion",
                        destination: { NotionSettingsView() }
                    )
                }

                Section {
                    Text("Minimal expense tracking with local-first storage.")
                    Button("Replay Onboarding") {
                        settingsStore.hasCompletedOnboarding = false
                    }
                    .foregroundStyle(Color.accentColor)

                    Button("Reset Sample Library") {
                        categories.forEach(modelContext.delete)
                        paymentMethods.forEach(modelContext.delete)
                        try? DefaultDataSeeder.seedIfNeeded(context: modelContext)
                    }
                    .foregroundStyle(Color.red)
                } header: {
                    Text("About")
                }
            }
            .navigationTitle("Settings")
        }
    }
}

private struct CategoryManagerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CategoryDefinition.createdAt) private var categories: [CategoryDefinition]

    @State private var name = ""
    @State private var icon = "square.grid.2x2.fill"
    @State private var colorHex = "#6B7280"

    var body: some View {
        Form {
            Section("Add Category") {
                TextField("Name", text: $name)
                TextField("SF Symbol", text: $icon)
                TextField("Color Hex", text: $colorHex)
                Button("Add") {
                    modelContext.insert(CategoryDefinition(name: name, icon: icon, colorHex: colorHex))
                    try? modelContext.save()
                    name = ""
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            Section("Current") {
                ForEach(categories) { category in
                    HStack {
                        Image(systemName: category.icon)
                        Text(category.name)
                        Spacer()
                        Text(category.colorHex)
                            .foregroundStyle(.secondary)
                    }
                }
                .onDelete { offsets in
                    offsets.map { categories[$0] }.forEach(modelContext.delete)
                    try? modelContext.save()
                }
            }
        }
        .navigationTitle("Categories")
    }
}

private struct PaymentMethodManagerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PaymentMethodDefinition.createdAt) private var paymentMethods: [PaymentMethodDefinition]

    @State private var name = ""
    @State private var icon = "creditcard.fill"

    var body: some View {
        Form {
            Section("Add Method") {
                TextField("Name", text: $name)
                TextField("SF Symbol", text: $icon)
                Button("Add") {
                    modelContext.insert(PaymentMethodDefinition(name: name, icon: icon))
                    try? modelContext.save()
                    name = ""
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            Section("Current") {
                ForEach(paymentMethods) { method in
                    HStack {
                        Image(systemName: method.icon)
                        Text(method.name)
                    }
                }
                .onDelete { offsets in
                    offsets.map { paymentMethods[$0] }.forEach(modelContext.delete)
                    try? modelContext.save()
                }
            }
        }
        .navigationTitle("Payment Methods")
    }
}

private struct NotionSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @Query(sort: \Expense.createdAt, order: .reverse) private var expenses: [Expense]

    @State private var isSyncing = false
    @State private var statusMessage = ""
    private let syncService = NotionSyncService()

    var body: some View {
        Form {
            Section {
                Toggle("Enable Notion Sync", isOn: $settingsStore.notionConfiguration.isEnabled)
            }

            Section("Credentials") {
                TextField("Integration Token", text: $settingsStore.notionConfiguration.integrationToken)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                TextField("Database ID", text: $settingsStore.notionConfiguration.databaseID)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            Section("Property Names") {
                TextField("Title", text: $settingsStore.notionConfiguration.titleProperty)
                TextField("Amount", text: $settingsStore.notionConfiguration.amountProperty)
                TextField("Date", text: $settingsStore.notionConfiguration.dateProperty)
                TextField("Category", text: $settingsStore.notionConfiguration.categoryProperty)
                TextField("Payment Method", text: $settingsStore.notionConfiguration.paymentMethodProperty)
                TextField("Notes", text: $settingsStore.notionConfiguration.notesProperty)
            }

            Section("Actions") {
                Button("Validate Connection") {
                    Task { await validate() }
                }
                .disabled(isSyncing)

                Button("Sync Pending Expenses") {
                    Task { await syncPendingExpenses() }
                }
                .disabled(isSyncing || pendingExpenses.isEmpty || !settingsStore.notionConfiguration.isEnabled)
            }

            if !statusMessage.isEmpty {
                Section("Status") {
                    Text(statusMessage)
                        .font(.subheadline)
                }
            }
        }
        .navigationTitle("Notion Sync")
    }

    private var pendingExpenses: [Expense] {
        expenses.filter { $0.syncState == .pending || $0.syncState == .failed }
    }

    private func validate() async {
        isSyncing = true
        defer { isSyncing = false }

        do {
            try await syncService.validate(configuration: settingsStore.notionConfiguration)
            statusMessage = "Notion connection looks valid."
        } catch {
            statusMessage = error.localizedDescription
        }
    }

    private func syncPendingExpenses() async {
        isSyncing = true
        defer { isSyncing = false }

        let expensesToSync = pendingExpenses.map {
            NotionExpensePayload(
                id: $0.id,
                amount: $0.amount,
                merchant: $0.merchant,
                note: $0.note,
                categoryName: $0.categoryName,
                paymentMethodName: $0.paymentMethodName,
                createdAt: $0.createdAt
            )
        }
        let syncedExpenseIDs = Set(expensesToSync.map(\.id))

        do {
            let syncedCount = try await syncService.sync(
                expenses: expensesToSync,
                configuration: settingsStore.notionConfiguration
            )

            for expense in expenses where syncedExpenseIDs.contains(expense.id) {
                expense.syncState = .synced
                expense.lastSyncedAt = .now
                expense.updatedAt = .now
            }
            try? modelContext.save()
            statusMessage = "Synced \(syncedCount) expense(s) to Notion."
        } catch {
            for expense in expenses where syncedExpenseIDs.contains(expense.id) {
                expense.syncState = .failed
            }
            try? modelContext.save()
            statusMessage = error.localizedDescription
        }
    }
}
