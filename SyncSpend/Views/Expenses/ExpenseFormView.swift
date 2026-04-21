import SwiftData
import SwiftUI

struct ExpenseFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @Query(sort: \CategoryDefinition.createdAt) private var categories: [CategoryDefinition]
    @Query(sort: \PaymentMethodDefinition.createdAt) private var paymentMethods: [PaymentMethodDefinition]

    private let expense: Expense?

    @State private var draft: ExpenseDraft

    init(expense: Expense? = nil) {
        self.expense = expense
        _draft = State(initialValue: expense.map(ExpenseDraft.init) ?? ExpenseDraft())
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Amount") {
                    TextField("0.00", value: $draft.amount, format: .number.precision(.fractionLength(2)))
                        .keyboardType(.decimalPad)

                    DatePicker("Date", selection: $draft.createdAt, displayedComponents: [.date, .hourAndMinute])
                }

                Section("Details") {
                    TextField("Merchant", text: $draft.merchant)
                    TextField("Notes", text: $draft.note, axis: .vertical)
                }

                Section("Category") {
                    Picker("Category", selection: $draft.categoryName) {
                        ForEach(categories, id: \.id) { category in
                            Text(category.name).tag(category.name)
                        }
                    }
                    .onChange(of: draft.categoryName) { _, newValue in
                        if let category = categories.first(where: { $0.name == newValue }) {
                            draft.categoryIcon = category.icon
                            draft.categoryColorHex = category.colorHex
                        }
                    }
                }

                Section("Payment") {
                    Picker("Method", selection: $draft.paymentMethodName) {
                        ForEach(paymentMethods, id: \.id) { method in
                            Text(method.name).tag(method.name)
                        }
                    }
                    .onChange(of: draft.paymentMethodName) { _, newValue in
                        if let method = paymentMethods.first(where: { $0.name == newValue }) {
                            draft.paymentMethodIcon = method.icon
                        }
                    }
                }
            }
            .navigationTitle(expense == nil ? "Add Expense" : "Edit Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveExpense()
                    }
                    .disabled(!isValid)
                }
            }
            .task {
                if draft.categoryName.isEmpty, let firstCategory = categories.first {
                    draft.categoryName = firstCategory.name
                    draft.categoryIcon = firstCategory.icon
                    draft.categoryColorHex = firstCategory.colorHex
                }

                if draft.paymentMethodName.isEmpty, let firstMethod = paymentMethods.first {
                    draft.paymentMethodName = firstMethod.name
                    draft.paymentMethodIcon = firstMethod.icon
                }
            }
        }
    }

    private var isValid: Bool {
        draft.amount > 0 &&
        !draft.categoryName.isEmpty &&
        !draft.paymentMethodName.isEmpty
    }

    private func saveExpense() {
        let syncState: ExpenseSyncState = settingsStore.notionConfiguration.isEnabled ? .pending : .localOnly

        if let expense {
            expense.amount = draft.amount
            expense.currencyCode = settingsStore.selectedCurrencyCode
            expense.merchant = draft.merchant.trimmingCharacters(in: .whitespacesAndNewlines)
            expense.note = draft.note.trimmingCharacters(in: .whitespacesAndNewlines)
            expense.categoryName = draft.categoryName
            expense.categoryIcon = draft.categoryIcon
            expense.categoryColorHex = draft.categoryColorHex
            expense.paymentMethodName = draft.paymentMethodName
            expense.paymentMethodIcon = draft.paymentMethodIcon
            expense.createdAt = draft.createdAt
            expense.updatedAt = .now
            expense.syncState = syncState
        } else {
            let expense = Expense(
                amount: draft.amount,
                currencyCode: settingsStore.selectedCurrencyCode,
                merchant: draft.merchant.trimmingCharacters(in: .whitespacesAndNewlines),
                note: draft.note.trimmingCharacters(in: .whitespacesAndNewlines),
                categoryName: draft.categoryName,
                categoryIcon: draft.categoryIcon,
                categoryColorHex: draft.categoryColorHex,
                paymentMethodName: draft.paymentMethodName,
                paymentMethodIcon: draft.paymentMethodIcon,
                createdAt: draft.createdAt,
                updatedAt: .now,
                syncState: syncState
            )
            modelContext.insert(expense)
        }

        try? modelContext.save()
        dismiss()
    }
}
