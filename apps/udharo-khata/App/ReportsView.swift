import SwiftUI

struct ReportsView: View {
    @EnvironmentObject var store: KhataStore

    var body: some View {
        let today = store.todayTotals()
        let month = store.monthTotals()
        let topDue = store.customerSummaries.filter { $0.balancePaisa > 0 }.sorted { $0.balancePaisa > $1.balancePaisa }
        let overLimit = topDue.filter { $0.isOverCreditLimit }

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                periodCard(
                    title: store.strings.todayCashbook,
                    credit: today.credit,
                    received: today.received
                )
                periodCard(
                    title: store.strings.thisMonthSummary,
                    credit: month.credit,
                    received: month.received
                )

                if !overLimit.isEmpty {
                    Text(store.strings.creditLimitAlerts)
                        .font(.headline)
                        .foregroundColor(Theme.amber)
                    ForEach(overLimit) { item in
                        NavigationLink(destination: CustomerDetailView(customerId: item.customer.id)) {
                            CustomerRowView(item: item, language: store.language, strings: store.strings)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text(store.strings.topDueCustomers)
                    .font(.headline)
                if topDue.isEmpty {
                    Text(store.strings.noDueCustomers)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.cardBg)
                        .cornerRadius(14)
                } else {
                    ForEach(topDue.prefix(10)) { item in
                        NavigationLink(destination: CustomerDetailView(customerId: item.customer.id)) {
                            CustomerRowView(item: item, language: store.language, strings: store.strings)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(16)
        }
        .background(Theme.pageBg)
        .navigationTitle(store.strings.reportsTitle)
    }

    private func periodCard(title: String, credit: Int64, received: Int64) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(store.strings.creditGiven)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(Theme.crimson)
                    Text(NepaliFormatter.formatCurrency(credit, language: store.language))
                        .font(.title3.weight(.heavy))
                        .foregroundColor(Theme.crimson)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Theme.crimson.opacity(0.12))
                .cornerRadius(12)

                VStack(alignment: .leading, spacing: 4) {
                    Text(store.strings.paymentReceived)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(Theme.emerald)
                    Text(NepaliFormatter.formatCurrency(received, language: store.language))
                        .font(.title3.weight(.heavy))
                        .foregroundColor(Theme.emerald)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Theme.emerald.opacity(0.12))
                .cornerRadius(12)
            }
        }
        .padding(14)
        .background(Theme.cardBg)
        .cornerRadius(16)
    }
}
