import Foundation
import SwiftUI

enum LetterGroup: String, CaseIterable, Identifiable {
    case vowels = "स्वर (Vowels)"
    case consonants = "व्यञ्जन (Consonants)"

    var id: String { rawValue }
}

struct NepaliLetter: Identifiable, Hashable {
    let id: String
    let symbol: String
    let romanized: String
    let exampleWord: String
    let exampleRomanized: String
    let exampleEnglish: String
    let emoji: String
    let group: LetterGroup
}

enum WordCategory: String, CaseIterable, Identifiable {
    case family = "Family"
    case animals = "Animals"
    case colors = "Colors"
    case food = "Food"
    case greetings = "Greetings"

    var id: String { rawValue }

    var nepaliTitle: String {
        switch self {
        case .family: return "परिवार"
        case .animals: return "जनावर"
        case .colors: return "रङ"
        case .food: return "खाना"
        case .greetings: return "अभिवादन"
        }
    }

    var emoji: String {
        switch self {
        case .family: return "👨‍👩‍👧‍👦"
        case .animals: return "🐘"
        case .colors: return "🎨"
        case .food: return "🥟"
        case .greetings: return "🙏"
        }
    }

    var accentColor: Color {
        switch self {
        case .family: return AppTheme.crimson
        case .animals: return AppTheme.emerald
        case .colors: return AppTheme.berry
        case .food: return AppTheme.saffron
        case .greetings: return AppTheme.skyBlue
        }
    }
}

struct NepaliWord: Identifiable, Hashable {
    let id: String
    let nepali: String
    let romanized: String
    let english: String
    let emoji: String
    let category: WordCategory
}

struct NepaliNumber: Identifiable, Hashable {
    let id: Int
    let value: Int
    let devanagari: String
    let nepaliWord: String
    let romanized: String
    let english: String
    let emoji: String
}

enum NepaliData {
    static let vowels: [NepaliLetter] = [
        NepaliLetter(id: "v_a", symbol: "अ", romanized: "a", exampleWord: "अनार", exampleRomanized: "Anaar", exampleEnglish: "Pomegranate", emoji: "🍎", group: .vowels),
        NepaliLetter(id: "v_aa", symbol: "आ", romanized: "aa", exampleWord: "आमा", exampleRomanized: "Aama", exampleEnglish: "Mother", emoji: "👩‍👧", group: .vowels),
        NepaliLetter(id: "v_i", symbol: "इ", romanized: "i", exampleWord: "इन्द्रेणी", exampleRomanized: "Indreni", exampleEnglish: "Rainbow", emoji: "🌈", group: .vowels),
        NepaliLetter(id: "v_ee", symbol: "ई", romanized: "ee", exampleWord: "ईश्वर", exampleRomanized: "Ishwar", exampleEnglish: "Spirit / Peace", emoji: "✨", group: .vowels),
        NepaliLetter(id: "v_u", symbol: "उ", romanized: "u", exampleWord: "उल्लू", exampleRomanized: "Ullu", exampleEnglish: "Owl", emoji: "🦉", group: .vowels),
        NepaliLetter(id: "v_oo", symbol: "ऊ", romanized: "oo", exampleWord: "ऊन", exampleRomanized: "Oon", exampleEnglish: "Wool", emoji: "🧶", group: .vowels),
        NepaliLetter(id: "v_ri", symbol: "ऋ", romanized: "ri", exampleWord: "ऋषि", exampleRomanized: "Rishi", exampleEnglish: "Sage", emoji: "🧘", group: .vowels),
        NepaliLetter(id: "v_e", symbol: "ए", romanized: "e", exampleWord: "एक", exampleRomanized: "Ek", exampleEnglish: "One", emoji: "1️⃣", group: .vowels),
        NepaliLetter(id: "v_ai", symbol: "ऐ", romanized: "ai", exampleWord: "ऐना", exampleRomanized: "Aina", exampleEnglish: "Mirror", emoji: "🪞", group: .vowels),
        NepaliLetter(id: "v_o", symbol: "ओ", romanized: "o", exampleWord: "ओखर", exampleRomanized: "Okhar", exampleEnglish: "Walnut", emoji: "🌰", group: .vowels),
        NepaliLetter(id: "v_au", symbol: "औ", romanized: "au", exampleWord: "औँला", exampleRomanized: "Aula", exampleEnglish: "Finger", emoji: "☝️", group: .vowels),
        NepaliLetter(id: "v_am", symbol: "अं", romanized: "am", exampleWord: "अंगुर", exampleRomanized: "Angur", exampleEnglish: "Grapes", emoji: "🍇", group: .vowels),
        NepaliLetter(id: "v_aha", symbol: "अः", romanized: "aha", exampleWord: "प्रातः", exampleRomanized: "Pratah", exampleEnglish: "Early Morning", emoji: "🌅", group: .vowels)
    ]

    static let consonants: [NepaliLetter] = [
        NepaliLetter(id: "c_ka", symbol: "क", romanized: "ka", exampleWord: "कमल", exampleRomanized: "Kamal", exampleEnglish: "Lotus", emoji: "🪷", group: .consonants),
        NepaliLetter(id: "c_kha", symbol: "ख", romanized: "kha", exampleWord: "खरायो", exampleRomanized: "Kharayo", exampleEnglish: "Rabbit", emoji: "🐰", group: .consonants),
        NepaliLetter(id: "c_ga", symbol: "ग", romanized: "ga", exampleWord: "गाई", exampleRomanized: "Gai", exampleEnglish: "Cow", emoji: "🐄", group: .consonants),
        NepaliLetter(id: "c_gha", symbol: "घ", romanized: "gha", exampleWord: "घर", exampleRomanized: "Ghar", exampleEnglish: "House", emoji: "🏠", group: .consonants),
        NepaliLetter(id: "c_nga", symbol: "ङ", romanized: "nga", exampleWord: "नङ", exampleRomanized: "Nang", exampleEnglish: "Fingernail", emoji: "💅", group: .consonants),
        NepaliLetter(id: "c_cha", symbol: "च", romanized: "cha", exampleWord: "चरा", exampleRomanized: "Chara", exampleEnglish: "Bird", emoji: "🐦", group: .consonants),
        NepaliLetter(id: "c_chha", symbol: "छ", romanized: "chha", exampleWord: "छाता", exampleRomanized: "Chhata", exampleEnglish: "Umbrella", emoji: "☂️", group: .consonants),
        NepaliLetter(id: "c_ja", symbol: "ज", romanized: "ja", exampleWord: "जहाज", exampleRomanized: "Jahaj", exampleEnglish: "Airplane", emoji: "✈️", group: .consonants),
        NepaliLetter(id: "c_jha", symbol: "झ", romanized: "jha", exampleWord: "झण्डा", exampleRomanized: "Jhanda", exampleEnglish: "Flag", emoji: "🇳🇵", group: .consonants),
        NepaliLetter(id: "c_yan", symbol: "ञ", romanized: "nya", exampleWord: "चञ्चल", exampleRomanized: "Chanchal", exampleEnglish: "Playful", emoji: "🤸", group: .consonants),
        NepaliLetter(id: "c_ta_ret", symbol: "ट", romanized: "ta", exampleWord: "टमाटर", exampleRomanized: "Tamatar", exampleEnglish: "Tomato", emoji: "🍅", group: .consonants),
        NepaliLetter(id: "c_tha_ret", symbol: "ठ", romanized: "tha", exampleWord: "ठेला", exampleRomanized: "Thela", exampleEnglish: "Cart", emoji: "🛒", group: .consonants),
        NepaliLetter(id: "c_da_ret", symbol: "ड", romanized: "da", exampleWord: "डमरु", exampleRomanized: "Damaru", exampleEnglish: "Drum", emoji: "🥁", group: .consonants),
        NepaliLetter(id: "c_dha_ret", symbol: "ढ", romanized: "dha", exampleWord: "ढोका", exampleRomanized: "Dhoka", exampleEnglish: "Door", emoji: "🚪", group: .consonants),
        NepaliLetter(id: "c_na_ret", symbol: "ण", romanized: "na", exampleWord: "बाण", exampleRomanized: "Baan", exampleEnglish: "Arrow", emoji: "🏹", group: .consonants),
        NepaliLetter(id: "c_ta", symbol: "त", romanized: "ta", exampleWord: "तारा", exampleRomanized: "Tara", exampleEnglish: "Star", emoji: "⭐", group: .consonants),
        NepaliLetter(id: "c_tha", symbol: "थ", romanized: "tha", exampleWord: "थाली", exampleRomanized: "Thali", exampleEnglish: "Plate", emoji: "🍽️", group: .consonants),
        NepaliLetter(id: "c_da", symbol: "द", romanized: "da", exampleWord: "दूध", exampleRomanized: "Dudh", exampleEnglish: "Milk", emoji: "🥛", group: .consonants),
        NepaliLetter(id: "c_dha", symbol: "ध", romanized: "dha", exampleWord: "धनुष", exampleRomanized: "Dhanush", exampleEnglish: "Bow", emoji: "🎯", group: .consonants),
        NepaliLetter(id: "c_na", symbol: "न", romanized: "na", exampleWord: "नदी", exampleRomanized: "Nadi", exampleEnglish: "River", emoji: "🏞️", group: .consonants),
        NepaliLetter(id: "c_pa", symbol: "प", romanized: "pa", exampleWord: "परेवा", exampleRomanized: "Parewa", exampleEnglish: "Dove", emoji: "🕊️", group: .consonants),
        NepaliLetter(id: "c_pha", symbol: "फ", romanized: "pha", exampleWord: "फूल", exampleRomanized: "Phool", exampleEnglish: "Flower", emoji: "🌸", group: .consonants),
        NepaliLetter(id: "c_ba", symbol: "ब", romanized: "ba", exampleWord: "बाँदर", exampleRomanized: "Bandar", exampleEnglish: "Monkey", emoji: "🐒", group: .consonants),
        NepaliLetter(id: "c_bha", symbol: "भ", romanized: "bha", exampleWord: "भालु", exampleRomanized: "Bhalu", exampleEnglish: "Bear", emoji: "🐻", group: .consonants),
        NepaliLetter(id: "c_ma", symbol: "म", romanized: "ma", exampleWord: "माछा", exampleRomanized: "Macha", exampleEnglish: "Fish", emoji: "🐟", group: .consonants),
        NepaliLetter(id: "c_ya", symbol: "य", romanized: "ya", exampleWord: "याक", exampleRomanized: "Yak", exampleEnglish: "Yak", emoji: "🐃", group: .consonants),
        NepaliLetter(id: "c_ra", symbol: "र", romanized: "ra", exampleWord: "रथ", exampleRomanized: "Rath", exampleEnglish: "Chariot", emoji: "🛞", group: .consonants),
        NepaliLetter(id: "c_la", symbol: "ल", romanized: "la", exampleWord: "लसुन", exampleRomanized: "Lasun", exampleEnglish: "Garlic", emoji: "🧄", group: .consonants),
        NepaliLetter(id: "c_wa", symbol: "व", romanized: "wa", exampleWord: "वन", exampleRomanized: "Ban / Wan", exampleEnglish: "Forest", emoji: "🌲", group: .consonants),
        NepaliLetter(id: "c_sha", symbol: "श", romanized: "sha", exampleWord: "शङ्ख", exampleRomanized: "Shankha", exampleEnglish: "Conch Shell", emoji: "🐚", group: .consonants),
        NepaliLetter(id: "c_ssha", symbol: "ष", romanized: "sha", exampleWord: "षट्कोण", exampleRomanized: "Shatkon", exampleEnglish: "Hexagon", emoji: "⬡", group: .consonants),
        NepaliLetter(id: "c_sa", symbol: "स", romanized: "sa", exampleWord: "सूर्य", exampleRomanized: "Surya", exampleEnglish: "Sun", emoji: "☀️", group: .consonants),
        NepaliLetter(id: "c_ha", symbol: "ह", romanized: "ha", exampleWord: "हात्ती", exampleRomanized: "Hatti", exampleEnglish: "Elephant", emoji: "🐘", group: .consonants),
        NepaliLetter(id: "c_ksha", symbol: "क्ष", romanized: "ksha", exampleWord: "क्षेत्र", exampleRomanized: "Kshetra", exampleEnglish: "Playground / Area", emoji: "🏞️", group: .consonants),
        NepaliLetter(id: "c_tra", symbol: "त्र", romanized: "tra", exampleWord: "त्रिकोण", exampleRomanized: "Trikon", exampleEnglish: "Triangle", emoji: "🔺", group: .consonants),
        NepaliLetter(id: "c_gya", symbol: "ज्ञ", romanized: "gya", exampleWord: "ज्ञान", exampleRomanized: "Gyan", exampleEnglish: "Knowledge", emoji: "📚", group: .consonants)
    ]

    static var allLetters: [NepaliLetter] {
        vowels + consonants
    }

    static let words: [NepaliWord] = [
        // Family
        NepaliWord(id: "w_aama", nepali: "आमा", romanized: "Aama", english: "Mother", emoji: "👩‍👧", category: .family),
        NepaliWord(id: "w_buba", nepali: "बुबा", romanized: "Buba", english: "Father", emoji: "👨‍👦", category: .family),
        NepaliWord(id: "w_hajurbuba", nepali: "हजुरबुबा", romanized: "Hajurbuba", english: "Grandfather", emoji: "👴", category: .family),
        NepaliWord(id: "w_hajuraama", nepali: "हजुरआमा", romanized: "Hajuraama", english: "Grandmother", emoji: "👵", category: .family),
        NepaliWord(id: "w_dai", nepali: "दाइ", romanized: "Dai", english: "Older Brother", emoji: "🧑", category: .family),
        NepaliWord(id: "w_didi", nepali: "दिदी", romanized: "Didi", english: "Older Sister", emoji: "👧", category: .family),
        NepaliWord(id: "w_bhai", nepali: "भाइ", romanized: "Bhai", english: "Younger Brother", emoji: "👦", category: .family),
        NepaliWord(id: "w_bahini", nepali: "बहिनी", romanized: "Bahini", english: "Younger Sister", emoji: "🧒", category: .family),

        // Animals
        NepaliWord(id: "w_kukur", nepali: "कुकुर", romanized: "Kukur", english: "Dog", emoji: "🐶", category: .animals),
        NepaliWord(id: "w_biralo", nepali: "बिरालो", romanized: "Biralo", english: "Cat", emoji: "🐱", category: .animals),
        NepaliWord(id: "w_gai", nepali: "गाई", romanized: "Gai", english: "Cow", emoji: "🐄", category: .animals),
        NepaliWord(id: "w_hatti", nepali: "हात्ती", romanized: "Hatti", english: "Elephant", emoji: "🐘", category: .animals),
        NepaliWord(id: "w_bagh", nepali: "बाघ", romanized: "Bagh", english: "Tiger", emoji: "🐯", category: .animals),
        NepaliWord(id: "w_chara", nepali: "चरा", romanized: "Chara", english: "Bird", emoji: "🐦", category: .animals),
        NepaliWord(id: "w_macha", nepali: "माछा", romanized: "Macha", english: "Fish", emoji: "🐟", category: .animals),
        NepaliWord(id: "w_bandar", nepali: "बाँदर", romanized: "Bandar", english: "Monkey", emoji: "🐒", category: .animals),

        // Colors
        NepaliWord(id: "w_rato", nepali: "रातो", romanized: "Rato", english: "Red", emoji: "🔴", category: .colors),
        NepaliWord(id: "w_nilo", nepali: "नीलो", romanized: "Nilo", english: "Blue", emoji: "🔵", category: .colors),
        NepaliWord(id: "w_pahelo", nepali: "पहेँलो", romanized: "Pahelo", english: "Yellow", emoji: "🟡", category: .colors),
        NepaliWord(id: "w_hariyo", nepali: "हरियो", romanized: "Hariyo", english: "Green", emoji: "🟢", category: .colors),
        NepaliWord(id: "w_suntala", nepali: "सुन्तला", romanized: "Suntala", english: "Orange", emoji: "🟠", category: .colors),
        NepaliWord(id: "w_seto", nepali: "सेतो", romanized: "Seto", english: "White", emoji: "⚪", category: .colors),
        NepaliWord(id: "w_kalo", nepali: "कालो", romanized: "Kalo", english: "Black", emoji: "⚫", category: .colors),
        NepaliWord(id: "w_gulabi", nepali: "गुलाबी", romanized: "Gulabi", english: "Pink", emoji: "🩷", category: .colors),

        // Food
        NepaliWord(id: "w_bhat", nepali: "भात", romanized: "Bhat", english: "Rice", emoji: "🍚", category: .food),
        NepaliWord(id: "w_dal", nepali: "दाल", romanized: "Dal", english: "Lentils", emoji: "🍲", category: .food),
        NepaliWord(id: "w_momo", nepali: "मोमो", romanized: "Momo", english: "Dumplings", emoji: "🥟", category: .food),
        NepaliWord(id: "w_dudh", nepali: "दूध", romanized: "Dudh", english: "Milk", emoji: "🥛", category: .food),
        NepaliWord(id: "w_pani", nepali: "पानी", romanized: "Pani", english: "Water", emoji: "💧", category: .food),
        NepaliWord(id: "w_syau", nepali: "स्याउ", romanized: "Syau", english: "Apple", emoji: "🍎", category: .food),
        NepaliWord(id: "w_kera", nepali: "केरा", romanized: "Kera", english: "Banana", emoji: "🍌", category: .food),
        NepaliWord(id: "w_roti", nepali: "रोटी", romanized: "Roti", english: "Flatbread", emoji: "🫓", category: .food),

        // Greetings
        NepaliWord(id: "w_namaste", nepali: "नमस्ते", romanized: "Namaste", english: "Hello", emoji: "🙏", category: .greetings),
        NepaliWord(id: "w_dhanyabad", nepali: "धन्यवाद", romanized: "Dhanyabad", english: "Thank you", emoji: "💛", category: .greetings),
        NepaliWord(id: "w_sanchai", nepali: "सन्चै छ?", romanized: "Sanchai chha?", english: "How are you?", emoji: "😊", category: .greetings),
        NepaliWord(id: "w_prabhat", nepali: "शुभ प्रभात", romanized: "Shubha Prabhat", english: "Good Morning", emoji: "🌅", category: .greetings),
        NepaliWord(id: "w_ratri", nepali: "शुभ रात्री", romanized: "Shubha Ratri", english: "Good Night", emoji: "🌙", category: .greetings),
        NepaliWord(id: "w_kripaya", nepali: "कृपया", romanized: "Kripaya", english: "Please", emoji: "🌸", category: .greetings),
        NepaliWord(id: "w_maaf", nepali: "माफ गर्नुहोस्", romanized: "Maaf garnuhos", english: "Sorry / Excuse me", emoji: "🫶", category: .greetings),
        NepaliWord(id: "w_bhetaula", nepali: "फेरि भेटौँला", romanized: "Pheri bhetaula", english: "See you again", emoji: "👋", category: .greetings)
    ]

    static let numbers: [NepaliNumber] = [
        NepaliNumber(id: 1, value: 1, devanagari: "१", nepaliWord: "एक", romanized: "Ek", english: "One", emoji: "☀️"),
        NepaliNumber(id: 2, value: 2, devanagari: "२", nepaliWord: "दुई", romanized: "Dui", english: "Two", emoji: "👀"),
        NepaliNumber(id: 3, value: 3, devanagari: "३", nepaliWord: "तीन", romanized: "Tin", english: "Three", emoji: "☘️"),
        NepaliNumber(id: 4, value: 4, devanagari: "४", nepaliWord: "चार", romanized: "Char", english: "Four", emoji: "🍀"),
        NepaliNumber(id: 5, value: 5, devanagari: "५", nepaliWord: "पाँच", romanized: "Panch", english: "Five", emoji: "🖐️"),
        NepaliNumber(id: 6, value: 6, devanagari: "६", nepaliWord: "छ", romanized: "Chha", english: "Six", emoji: "🎲"),
        NepaliNumber(id: 7, value: 7, devanagari: "७", nepaliWord: "सात", romanized: "Sat", english: "Seven", emoji: "🌈"),
        NepaliNumber(id: 8, value: 8, devanagari: "८", nepaliWord: "आठ", romanized: "Aath", english: "Eight", emoji: "🐙"),
        NepaliNumber(id: 9, value: 9, devanagari: "९", nepaliWord: "नौ", romanized: "Nau", english: "Nine", emoji: "🎈"),
        NepaliNumber(id: 10, value: 10, devanagari: "१०", nepaliWord: "दश", romanized: "Dash", english: "Ten", emoji: "🙌"),
        NepaliNumber(id: 11, value: 11, devanagari: "११", nepaliWord: "एघार", romanized: "Eghara", english: "Eleven", emoji: "⚽"),
        NepaliNumber(id: 12, value: 12, devanagari: "१२", nepaliWord: "बाह्र", romanized: "Bahra", english: "Twelve", emoji: "🕛"),
        NepaliNumber(id: 13, value: 13, devanagari: "१३", nepaliWord: "तेह्र", romanized: "Tehra", english: "Thirteen", emoji: "🍓"),
        NepaliNumber(id: 14, value: 14, devanagari: "१४", nepaliWord: "चौध", romanized: "Chaudha", english: "Fourteen", emoji: "🌼"),
        NepaliNumber(id: 15, value: 15, devanagari: "१५", nepaliWord: "पन्ध्र", romanized: "Pandhra", english: "Fifteen", emoji: "🥟"),
        NepaliNumber(id: 16, value: 16, devanagari: "१६", nepaliWord: "सोह्र", romanized: "Sohra", english: "Sixteen", emoji: "🧁"),
        NepaliNumber(id: 17, value: 17, devanagari: "१७", nepaliWord: "सत्र", romanized: "Satra", english: "Seventeen", emoji: "🦋"),
        NepaliNumber(id: 18, value: 18, devanagari: "१८", nepaliWord: "अठार", romanized: "Athara", english: "Eighteen", emoji: "🌟"),
        NepaliNumber(id: 19, value: 19, devanagari: "१९", nepaliWord: "उन्नाइस", romanized: "Unnais", english: "Nineteen", emoji: "🎵"),
        NepaliNumber(id: 20, value: 20, devanagari: "२०", nepaliWord: "बीस", romanized: "Bis", english: "Twenty", emoji: "🎉")
    ]

    static func words(for category: WordCategory) -> [NepaliWord] {
        words.filter { $0.category == category }
    }

    static var wordOfTheDay: NepaliWord {
        let dayIndex = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return words[dayIndex % words.count]
    }
}
