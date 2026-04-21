import Charts
import SwiftData
import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @Query(sort: \Expense.createdAt, order: .reverse) private var expenses: [Expense]
    @State private var selectedPeriod: DashboardPeriod = .month
    @State private var isPresentingAddExpense = false

    private var filteredExpenses: [Expense] {
        let interval = selectedPeriod.dateRange()
        return expenses.filter { interval.contains($0.createdAt) }
    }

    private var totalAmount: Double {
        filteredExpenses.reduce(0) { $0 + $1.amount }
    }

    private var groupedByDay: [(day: Date, amount: Double)] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredExpenses) { calendar.startOfDay(for: $0.createdAt) }
        return grouped
            .map { ($0.key, $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.0 < $1.0 }
    }

    private var groupedByCategory: [(name: String, total: Double, color: String)] {
        let grouped = Dictionary(grouping: filteredExpenses, by: \.categoryName)
        return grouped
            .map { key, expenses in
                (
                    name: key,
                    total: expenses.reduce(0) { $0 + $1.amount },
                    color: expenses.first?.categoryColorHex ?? "#6B7280"
                )
            }
            .sorted { $0.total > $1.total }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    summaryCard

                    if !groupedByDay.isEmpty {
                        spendingTrendCard
                    }

                    if !groupedByCategory.isEmpty {
                        categoryBreakdownCard
                    }

                    recentExpensesCard
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("SyncSpend")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingAddExpense = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $isPresentingAddExpense) {
                ExpenseFormView()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("Period", selection: $selectedPeriod) {
                ForEach(DashboardPeriod.allCases) { period in
                    Text(period.rawValue).tag(period)
                }
            }
            .pickerStyle(.segmented)

            Text("Keep it quick. Log, glance, move on.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Spent \(selectedPeriod.rawValue)")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text(CurrencyFormatter.string(for: totalAmount, currencyCode: settingsStore.selectedCurrencyCode))
                .font(.system(size: 42, weight: .bold, design: .rounded))

            HStack(spacing: 12) {
                MetricPill(title: "Entries", value: "\(filteredExpenses.count)")
                MetricPill(
                    title: "Average",
                    value: CurrencyFormatter.string(
                        for: filteredExpenses.isEmpty ? 0 : totalAmount / Double(filteredExpenses.count),
                        currencyCode: settingsStore.selectedCurrencyCode
                    )
                )
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color(hex: "#0F172A"), Color(hex: "#1E293B"), Color(hex: "#0F766E")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
        .foregroundStyle(.white)
    }

    private var spendingTrendCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Trend")
                .font(.headline)

            Chart(groupedByDay, id: \.day) { entry in
                BarMark(
                    x: .value("Day", entry.day, unit: .day),
                    y: .value("Amount", entry.amount)
                )
                .foregroundStyle(Color.accentColor.gradient)
                .cornerRadius(5)
            }
            .frame(height: 180)
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var categoryBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Categories")
                .font(.headline)

            ForEach(groupedByCategory.prefix(5), id: \.name) { entry in
                HStack {
                    Circle()
                        .fill(Color(hex: entry.color))
                        .frame(width: 10, height: 10)

                    Text(entry.name)
                    Spacer()
                    Text(CurrencyFormatter.string(for: entry.total, currencyCode: settingsStore.selectedCurrencyCode))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var recentExpensesCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent")
                    .font(.headline)
                Spacer()
                Text("\(min(expenses.count, 6)) shown")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if expenses.isEmpty {
                Text("No expenses yet. Add your first entry to start tracking.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(expenses.prefix(6)) { expense in
                    ExpenseRow(expense: expense, currencyCode: settingsStore.selectedCurrencyCode)
                }
            }
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

private struct MetricPill: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
            Text(value)
                .font(.headline)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.12), in: Capsule())
    }
}
