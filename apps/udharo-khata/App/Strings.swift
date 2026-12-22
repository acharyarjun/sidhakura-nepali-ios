import Foundation

struct AppStrings {
    let appTitle: String
    let tabKhata: String
    let tabReports: String
    let tabSettings: String
    let toReceive: String
    let toGive: String
    let netBalance: String
    let settled: String
    let searchCustomers: String
    let filterAll: String
    let filterToReceive: String
    let filterToGive: String
    let filterSettled: String
    let addCustomer: String
    let editCustomer: String
    let deleteCustomer: String
    let customerName: String
    let phoneOptional: String
    let addressOptional: String
    let noteOptional: String
    let creditLimitOptional: String
    let save: String
    let cancel: String
    let delete: String
    let gaveCredit: String
    let receivedPayment: String
    let amountRupees: String
    let itemDescription: String
    let itemHint: String
    let quickItems: [String]
    let runningBalance: String
    let sendReminder: String
    let shareStatement: String
    let creditLimitExceeded: String
    let noCustomersTitle: String
    let noCustomersSubtitle: String
    let loadSampleData: String
    let clearAllData: String
    let noTransactionsYet: String
    let reportsTitle: String
    let todayCashbook: String
    let thisMonthSummary: String
    let creditGiven: String
    let paymentReceived: String
    let topDueCustomers: String
    let creditLimitAlerts: String
    let noDueCustomers: String
    let settingsTitle: String
    let shopProfile: String
    let shopName: String
    let shopPhone: String
    let shopAddress: String
    let language: String
    let backupAndRestore: String
    let exportJsonBackup: String
    let importJsonBackup: String
    let pasteJsonPlaceholder: String
    let offlineBadge: String
    let aboutPublisher: String
    let limitLabel: String

    static func forLanguage(_ lang: AppLanguage) -> AppStrings {
        switch lang {
        case .nepali:
            return AppStrings(
                appTitle: "उधारो खाता",
                tabKhata: "खाता",
                tabReports: "रिपोर्ट",
                tabSettings: "सेटिङ",
                toReceive: "लिनु पर्ने",
                toGive: "दिनु पर्ने",
                netBalance: "खुद मौज्दात",
                settled: "हिसाब बराबर",
                searchCustomers: "ग्राहकको नाम वा फोन खोज्नुहोस्...",
                filterAll: "सबै",
                filterToReceive: "लिनु पर्ने",
                filterToGive: "दिनु पर्ने",
                filterSettled: "बराबर",
                addCustomer: "नयाँ ग्राहक",
                editCustomer: "ग्राहक सच्याउनुहोस्",
                deleteCustomer: "ग्राहक हटाउनुहोस्",
                customerName: "ग्राहकको नाम *",
                phoneOptional: "फोन नम्बर (ऐच्छिक)",
                addressOptional: "ठेगाना / टोल (ऐच्छिक)",
                noteOptional: "टिप्पणी (ऐच्छिक)",
                creditLimitOptional: "उधारो सीमा रु. (ऐच्छिक)",
                save: "सेभ गर्नुहोस्",
                cancel: "रद्द",
                delete: "मेटाउनुहोस्",
                gaveCredit: "उधारो दियो",
                receivedPayment: "भुक्तानी पायो",
                amountRupees: "रकम (रु.)",
                itemDescription: "सामान / विवरण",
                itemHint: "जस्तै: चामल १ बोरा, तेल २ लि.",
                quickItems: ["चामल १ बोरा", "तेल २ लि.", "दाल-चिनी", "चिया-बिस्कुट", "नगद भुक्तानी", "ई-सेवा / QR"],
                runningBalance: "बाँकी",
                sendReminder: "रिमाइन्डर पठाउनुहोस्",
                shareStatement: "स्टेटमेन्ट सेयर",
                creditLimitExceeded: "उधारो सीमा नाघ्यो!",
                noCustomersTitle: "अझै कुनै ग्राहक छैनन्",
                noCustomersSubtitle: "नयाँ ग्राहक थप्नुहोस् वा नमूना किराना डाटा लोड गरेर सुरु गर्नुहोस्।",
                loadSampleData: "नमूना किराना डाटा लोड गर्नुहोस्",
                clearAllData: "सबै डाटा हटाउनुहोस्",
                noTransactionsYet: "अझै कुनै कारोबार छैन। तलको बटन थिचेर उधारो वा भुक्तानी थप्नुहोस्।",
                reportsTitle: "दैनिक नगदबही र रिपोर्ट",
                todayCashbook: "आजको कारोबार",
                thisMonthSummary: "यस महिनाको सारांश",
                creditGiven: "उधारो दिइएको",
                paymentReceived: "भुक्तानी आएको",
                topDueCustomers: "सबैभन्दा धेरै बाँकी भएका ग्राहक",
                creditLimitAlerts: "उधारो सीमा नाघेका ग्राहक",
                noDueCustomers: "हाल कुनै ग्राहकको बाँकी छैन।",
                settingsTitle: "सेटिङ र ब्याकअप",
                shopProfile: "पसलको विवरण",
                shopName: "पसलको नाम",
                shopPhone: "पसलको फोन",
                shopAddress: "पसलको ठेगाना",
                language: "भाषा (Language)",
                backupAndRestore: "डाटा ब्याकअप (१००% अफलाइन)",
                exportJsonBackup: "JSON ब्याकअप सेयर / सेभ गर्नुहोस्",
                importJsonBackup: "JSON ब्याकअप रिस्टोर गर्नुहोस्",
                pasteJsonPlaceholder: "ब्याकअप JSON यहाँ पेस्ट गर्नुहोस्",
                offlineBadge: "१००% अफलाइन • सुरक्षित",
                aboutPublisher: "Sidhakura Media Network Pvt. Ltd.",
                limitLabel: "सीमा"
            )
        case .english:
            return AppStrings(
                appTitle: "Udharo Khata",
                tabKhata: "Khata",
                tabReports: "Reports",
                tabSettings: "Settings",
                toReceive: "To Receive",
                toGive: "To Give",
                netBalance: "Net Balance",
                settled: "Settled",
                searchCustomers: "Search customer name or phone...",
                filterAll: "All",
                filterToReceive: "To Receive",
                filterToGive: "To Give",
                filterSettled: "Settled",
                addCustomer: "Add Customer",
                editCustomer: "Edit Customer",
                deleteCustomer: "Delete Customer",
                customerName: "Customer Name *",
                phoneOptional: "Phone Number (Optional)",
                addressOptional: "Address / Tole (Optional)",
                noteOptional: "Note (Optional)",
                creditLimitOptional: "Credit Limit Rs. (Optional)",
                save: "Save",
                cancel: "Cancel",
                delete: "Delete",
                gaveCredit: "Gave Credit",
                receivedPayment: "Received",
                amountRupees: "Amount (Rs.)",
                itemDescription: "Item / Description",
                itemHint: "e.g. Chamal 1 bora, Oil 2L",
                quickItems: ["Chamal 1 bora", "Oil 2L", "Dal & Sugar", "Tea & Biscuits", "Cash Payment", "eSewa / QR"],
                runningBalance: "Bal",
                sendReminder: "Send Reminder",
                shareStatement: "Share Statement",
                creditLimitExceeded: "Credit Limit Exceeded!",
                noCustomersTitle: "No Customers Yet",
                noCustomersSubtitle: "Add your first kirana customer or load sample data to explore.",
                loadSampleData: "Load Sample Kirana Data",
                clearAllData: "Clear All Data",
                noTransactionsYet: "No transactions yet. Tap Gave Credit or Received below.",
                reportsTitle: "Daily Cashbook & Reports",
                todayCashbook: "Today's Cashbook",
                thisMonthSummary: "This Month Summary",
                creditGiven: "Credit Given",
                paymentReceived: "Payments Received",
                topDueCustomers: "Top Due Customers",
                creditLimitAlerts: "Credit Limit Alerts",
                noDueCustomers: "No pending dues right now.",
                settingsTitle: "Settings & Backup",
                shopProfile: "Shop Profile",
                shopName: "Shop Name",
                shopPhone: "Shop Phone",
                shopAddress: "Shop Address",
                language: "Language (भाषा)",
                backupAndRestore: "Local Backup (100% Offline)",
                exportJsonBackup: "Export / Share JSON Backup",
                importJsonBackup: "Restore JSON Backup",
                pasteJsonPlaceholder: "Paste backup JSON here",
                offlineBadge: "100% Offline • Private",
                aboutPublisher: "Sidhakura Media Network Pvt. Ltd.",
                limitLabel: "Limit"
            )
        }
    }
}
