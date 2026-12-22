import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: KhataStore
    @State private var searchText = ""
    @State private var filter: CustomerFilter = .all
    @State private var showAddCustomer = false

    private var filteredSummaries: [CustomerSummary] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return store.customerSummaries.filter { item in
            let matchesSearch = q.isEmpty ||
                item.customer.name.lowercased().contains(q) ||
                item.customer.phone.lowercased().contains(q) ||
                item.customer.address.lowercased().contains(q)
            let matchesFilter: Bool
            switch filter {
            case .all: matchesFilter = true
            case .toReceive: matchesFilter = item.balancePaisa > 0
            case .toGive: matchesFilter = item.balancePaisa < 0
            case .settled: matchesFilter = item.balancePaisa == 0
            }
            return matchesSearch && matchesFilter
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                // KPI Cards
                HStack(spacing: 10) {
                    KPICard(
                        title: store.strings.toReceive,
                        amount: NepaliFormatter.formatCurrency(store.totalToReceivePaisa, language: store.language),
                        color: Theme.emerald
                    )
                    KPICard(
                        title: store.strings.toGive,
                        amount: NepaliFormatter.formatCurrency(store.totalToGivePaisa, language: store.language),
                        color: Theme.crimson
                    )
                }

                // Net Balance Banner
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(store.strings.netBalance)
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.secondary)
                        Text(store.strings.offlineBadge)
                            .font(.caption)
                            .foregroundColor(Theme.emerald)
                    }
                    Spacer()
                    Text(NepaliFormatter.formatCurrency(store.netBalancePaisa, language: store.language, showSign: true))
                        .font(.title3.weight(.heavy))
                        .foregroundColor(store.netBalancePaisa >= 0 ? Theme.emerald : Theme.crimson)
                }
                .padding(14)
                .background(Theme.cardBg)
                .cornerRadius(14)

                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField(store.strings.searchCustomers, text: $searchText)
                    if !searchText.isEmpty {
                        Button { searchText = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(12)
                .background(Theme.cardBg)
                .cornerRadius(12)

                // Filter Chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        filterChip(.all, label: store.strings.filterAll)
                        filterChip(.toReceive, label: store.strings.filterToReceive)
                        filterChip(.toGive, label: store.strings.filterToGive)
                        filterChip(.settled, label: store.strings.filterSettled)
                    }
                }

                // Empty State or Customer List
                if store.customers.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "storefront.fill")
                            .font(.system(size: 44))
                            .foregroundColor(Theme.emerald)
                        Text(store.strings.noCustomersTitle)
                            .font(.headline)
                        Text(store.strings.noCustomersSubtitle)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        Button {
                            showAddCustomer = true
                        } label: {
                            Text(store.strings.addCustomer)
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Theme.emerald)

                        Button {
                            store.loadSampleKiranaData()
                        } label: {
                            Text(store.strings.loadSampleData)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(24)
                    .background(Theme.cardBg)
                    .cornerRadius(18)
                } else {
                    LazyVStack(spacing: 10) {
                        ForEach(filteredSummaries) { item in
                            NavigationLink(destination: CustomerDetailView(customerId: item.customer.id)) {
                                CustomerRowView(item: item, language: store.language, strings: store.strings)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("customerRow_\(item.customer.name)")
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(Theme.pageBg)
        .navigationTitle(store.shopProfile.shopName.isEmpty ? store.strings.appTitle : store.shopProfile.shopName)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    store.toggleLanguage()
                } label: {
                    Text(store.language == .nepali ? "EN / ने" : "ने / EN")
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Theme.emerald.opacity(0.15))
                        .foregroundColor(Theme.emerald)
                        .cornerRadius(12)
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showAddCustomer = true
                } label: {
                    Image(systemName: "person.badge.plus")
                        .font(.title3)
                        .foregroundColor(Theme.emerald)
                }
                .accessibilityIdentifier("addCustomerButton")
            }
        }
        .sheet(isPresented: $showAddCustomer) {
            CustomerEditorSheet(existing: nil)
        }
    }

    private func filterChip(_ value: CustomerFilter, label: String) -> some View {
        Button {
            filter = value
        } label: {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(filter == value ? Theme.emerald : Theme.cardBg)
                .foregroundColor(filter == value ? .white : .primary)
                .cornerRadius(16)
        }
    }
}

struct KPICard: View {
    let title: String
    let amount: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(.white.opacity(0.9))
            Text(amount)
                .font(.title3.weight(.heavy))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(color)
        .cornerRadius(16)
    }
}

struct CustomerRowView: View {
    let item: CustomerSummary
    let language: AppLanguage
    let strings: AppStrings

    private var accent: Color {
        if item.balancePaisa > 0 { return Theme.crimson }
        if item.balancePaisa < 0 { return Theme.emerald }
        return .secondary
    }

    private var statusText: String {
        if item.balancePaisa > 0 { return strings.toReceive }
        if item.balancePaisa < 0 { return strings.toGive }
        return strings.settled
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.14))
                    .frame(width: 44, height: 44)
                Text(String(item.customer.name.prefix(1)).uppercased())
                    .font(.headline.weight(.heavy))
                    .foregroundColor(accent)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(item.customer.name)
                    .font(.body.weight(.bold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                let subtitle = [item.customer.phone, item.customer.address].filter { !$0.isEmpty }.joined(separator: " • ")
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                if item.isOverCreditLimit {
                    Label(strings.creditLimitExceeded, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(Theme.amber)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(NepaliFormatter.formatCurrency(abs(item.balancePaisa), language: language))
                    .font(.body.weight(.heavy))
                    .foregroundColor(accent)
                Text(statusText)
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(accent)
            }
        }
        .padding(14)
        .background(Theme.cardBg)
        .cornerRadius(14)
    }
}

struct CustomerEditorSheet: View {
    @EnvironmentObject var store: KhataStore
    @Environment(\.dismiss) private var dismiss

    let existing: Customer?
    @State private var name = ""
    @State private var phone = ""
    @State private var address = ""
    @State private var note = ""
    @State private var creditLimitText = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField(store.strings.customerName, text: $name)
                TextField(store.strings.phoneOptional, text: $phone)
                    .keyboardType(.phonePad)
                TextField(store.strings.addressOptional, text: $address)
                TextField(store.strings.creditLimitOptional, text: $creditLimitText)
                    .keyboardType(.decimalPad)
                TextField(store.strings.noteOptional, text: $note)
            }
            .navigationTitle(existing == nil ? store.strings.addCustomer : store.strings.editCustomer)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(store.strings.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(store.strings.save) {
                        let limitPaisa = NepaliFormatter.parseRupeesToPaisa(creditLimitText)
                        if var c = existing {
                            c.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
                            c.phone = phone.trimmingCharacters(in: .whitespacesAndNewlines)
                            c.address = address.trimmingCharacters(in: .whitespacesAndNewlines)
                            c.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
                            c.creditLimitPaisa = limitPaisa
                            store.updateCustomer(c)
                        } else {
                            store.addCustomer(
                                name: name,
                                phone: phone,
                                address: address,
                                note: note,
                                creditLimitPaisa: limitPaisa
                            )
                        }
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                if let c = existing {
                    name = c.name
                    phone = c.phone
                    address = c.address
                    note = c.note
                    if let lim = c.creditLimitPaisa {
                        creditLimitText = String(lim / 100)
                    }
                }
            }
        }
    }
}
