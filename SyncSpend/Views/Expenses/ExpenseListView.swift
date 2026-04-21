import SwiftData
import SwiftUI

struct ExpenseListView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @Query(sort: \Expense.createdAt, order: .reverse) private var expenses: [Expense]
    @State private var selectedExpense: Expense?
    @State private var isPresentingAddExpense = false

    private var sections: [(date: Date, expenses: [Expense])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: expenses) { calendar.startOfDay(for: $0.createdAt) }
        return grouped
            .map { ($0.key, $0.value.sorted { $0.createdAt > $1.createdAt }) }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(sections, id: \.date) { section in
                    Section(section.date.formatted(date: .abbreviated, time: .omitted)) {
                        ForEach(section.expenses) { expense in
                            Button {
                                selectedExpense = expense
                            } label: {
                                ExpenseRow(expense: expense, currencyCode: settingsStore.selectedCurrencyCode)
                            }
                            .buttonStyle(.plain)
                            .swipeActions {
                                Button(role: .destructive) {
                                    modelContext.delete(expense)
                                    try? modelContext.save()
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Expenses")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingAddExpense = true
                    } label: {
                        Label("Add", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingAddExpense) {
                ExpenseFormView()
            }
            .sheet(item: $selectedExpense) { expense in
                ExpenseFormView(expense: expense)
            }
        }
    }
}

struct ExpenseRow: View {
    let expense: Expense
    let currencyCode: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: expense.categoryIcon)
                .frame(width: 36, height: 36)
                .background(Color(hex: expense.categoryColorHex).opacity(0.16), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .foregroundStyle(Color(hex: expense.categoryColorHex))

            VStack(alignment: .leading, spacing: 4) {
                Text(expense.merchant.isEmpty ? expense.categoryName : expense.merchant)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text("\(expense.categoryName) • \(expense.paymentMethodName)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(CurrencyFormatter.string(for: expense.amount, currencyCode: currencyCode))
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text(expense.createdAt.formatted(date: .omitted, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
