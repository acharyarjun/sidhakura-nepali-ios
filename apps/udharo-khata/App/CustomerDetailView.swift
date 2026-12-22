import SwiftUI

struct CustomerDetailView: View {
    @EnvironmentObject var store: KhataStore
    @Environment(\.dismiss) private var dismiss

    let customerId: UUID
    @State private var activeTxType: TxType? = nil
    @State private var showEditCustomer = false
    @State private var showDeleteConfirm = false

    private var summary: CustomerSummary? {
        store.customerSummaries.first(where: { $0.customer.id == customerId })
    }

    var body: some View {
        Group {
            if let summary {
                let entries = store.entriesWithRunningBalance(for: customerId)
                VStack(spacing: 0) {
                    ScrollView {
                        VStack(spacing: 12) {
                            // Hero Balance Card
                            let bgColor: Color = summary.balancePaisa > 0 ? Theme.crimson : (summary.balancePaisa < 0 ? Theme.emerald : .secondary)
                            let statusLabel = summary.balancePaisa > 0 ? store.strings.toReceive : (summary.balancePaisa < 0 ? store.strings.toGive : store.strings.settled)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(statusLabel)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.white.opacity(0.9))
                                Text(NepaliFormatter.formatCurrency(abs(summary.balancePaisa), language: store.language))
                                    .font(.largeTitle.weight(.heavy))
                                    .foregroundColor(.white)
                                if let lim = summary.customer.creditLimitPaisa {
                                    Text("\(store.strings.limitLabel): \(NepaliFormatter.formatCurrency(lim, language: store.language))")
                                        .font(.caption.weight(.semibold))
                                        .foregroundColor(.white.opacity(0.88))
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(18)
                            .background(bgColor)
                            .cornerRadius(18)

                            if summary.isOverCreditLimit {
                                HStack(spacing: 8) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(Theme.amber)
                                    Text(store.strings.creditLimitExceeded)
                                        .font(.subheadline.weight(.bold))
                                        .foregroundColor(Theme.amber)
                                    Spacer()
                                }
                                .padding(12)
                                .background(Theme.amber.opacity(0.14))
                                .cornerRadius(12)
                            }

                            // 1-Tap Reminder & Statement Share
                            HStack(spacing: 10) {
                                ShareLink(item: store.paymentReminderText(for: summary)) {
                                    Label(store.strings.sendReminder, systemImage: "paperplane.fill")
                                        .font(.subheadline.weight(.bold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(Theme.emerald)

                                ShareLink(item: store.statementText(for: summary)) {
                                    Label(store.strings.shareStatement, systemImage: "doc.text.fill")
                                        .font(.subheadline.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                }
                                .buttonStyle(.bordered)
                            }

                            // Transactions List
                            if entries.isEmpty {
                                Text(store.strings.noTransactionsYet)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .padding(24)
                                    .frame(maxWidth: .infinity)
                                    .background(Theme.cardBg)
                                    .cornerRadius(14)
                            } else {
                                LazyVStack(spacing: 10) {
                                    ForEach(entries) { entry in
                                        let tx = entry.transaction
                                        let isCredit = tx.type == .gaveCredit
                                        let accent = isCredit ? Theme.crimson : Theme.emerald
                                        HStack {
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(tx.itemDescription.isEmpty ? (isCredit ? store.strings.gaveCredit : store.strings.receivedPayment) : tx.itemDescription)
                                                    .font(.subheadline.weight(.bold))
                                                Text(NepaliFormatter.formatDateTime(tx.timestamp))
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                                Text("\(store.strings.runningBalance): \(NepaliFormatter.formatCurrency(entry.runningBalancePaisa, language: store.language))")
                                                    .font(.caption2.weight(.semibold))
                                                    .foregroundColor(.secondary)
                                            }
                                            Spacer()
                                            VStack(alignment: .trailing, spacing: 3) {
                                                Text((isCredit ? "+ " : "- ") + NepaliFormatter.formatCurrency(tx.amountPaisa, language: store.language))
                                                    .font(.body.weight(.heavy))
                                                    .foregroundColor(accent)
                                                Text(isCredit ? store.strings.gaveCredit : store.strings.receivedPayment)
                                                    .font(.caption2)
                                                    .foregroundColor(accent)
                                            }
                                        }
                                        .padding(14)
                                        .background(Theme.cardBg)
                                        .cornerRadius(14)
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                store.deleteTransaction(tx)
                                            } label: {
                                                Label(store.strings.delete, systemImage: "trash")
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(16)
                    }
                    .background(Theme.pageBg)

                    // Bottom 1-Tap Red & Green Action Buttons
                    HStack(spacing: 12) {
                        Button {
                            activeTxType = .gaveCredit
                        } label: {
                            Label(store.strings.gaveCredit, systemImage: "arrow.up.circle.fill")
                                .font(.headline.weight(.bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Theme.crimson)
                                .foregroundColor(.white)
                                .cornerRadius(14)
                        }
                        .accessibilityIdentifier("gaveCreditButton")

                        Button {
                            activeTxType = .receivedPayment
                        } label: {
                            Label(store.strings.receivedPayment, systemImage: "arrow.down.circle.fill")
                                .font(.headline.weight(.bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Theme.emerald)
                                .foregroundColor(.white)
                                .cornerRadius(14)
                        }
                        .accessibilityIdentifier("receivedPaymentButton")
                    }
                    .padding(14)
                    .background(Theme.cardBg)
                }
                .navigationTitle(summary.customer.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Menu {
                            Button {
                                showEditCustomer = true
                            } label: {
                                Label(store.strings.editCustomer, systemImage: "pencil")
                            }
                            Button(role: .destructive) {
                                showDeleteConfirm = true
                            } label: {
                                Label(store.strings.deleteCustomer, systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
                .sheet(item: $activeTxType) { txType in
                    AddTransactionSheet(customerId: customerId, txType: txType)
                }
                .sheet(isPresented: $showEditCustomer) {
                    CustomerEditorSheet(existing: summary.customer)
                }
                .alert(store.strings.deleteCustomer, isPresented: $showDeleteConfirm) {
                    Button(store.strings.delete, role: .destructive) {
                        store.deleteCustomer(summary.customer)
                        dismiss()
                    }
                    Button(store.strings.cancel, role: .cancel) {}
                }
            }
        }
    }
}

extension TxType: Identifiable {
    var id: String { rawValue }
}

struct AddTransactionSheet: View {
    @EnvironmentObject var store: KhataStore
    @Environment(\.dismiss) private var dismiss

    let customerId: UUID
    let txType: TxType

    @State private var amountText = ""
    @State private var itemDescription = ""

    private var accent: Color { txType == .gaveCredit ? Theme.crimson : Theme.emerald }
    private var parsedPaisa: Int64? { NepaliFormatter.parseRupeesToPaisa(amountText) }

    var body: some View {
        NavigationStack {
            Form {
                Section(store.strings.amountRupees) {
                    TextField("0", text: $amountText)
                        .keyboardType(.decimalPad)
                        .font(.title2.weight(.bold))
                        .accessibilityIdentifier("txAmountField")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(["100", "500", "1000", "2000", "5000"], id: \.self) { preset in
                                Button(preset) { amountText = preset }
                                    .buttonStyle(.bordered)
                                    .tint(accent)
                            }
                        }
                    }
                }

                Section(store.strings.itemDescription) {
                    TextField(store.strings.itemHint, text: $itemDescription)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(store.strings.quickItems, id: \.self) { preset in
                                Button(preset) { itemDescription = preset }
                                    .buttonStyle(.bordered)
                            }
                        }
                    }
                }
            }
            .navigationTitle(txType == .gaveCredit ? store.strings.gaveCredit : store.strings.receivedPayment)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(store.strings.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(store.strings.save) {
                        if let paisa = parsedPaisa {
                            store.addTransaction(
                                customerId: customerId,
                                type: txType,
                                amountPaisa: paisa,
                                itemDescription: itemDescription
                            )
                            dismiss()
                        }
                    }
                    .disabled(parsedPaisa == nil)
                    .foregroundColor(accent)
                }
            }
        }
    }
}
