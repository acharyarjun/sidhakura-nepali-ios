import Foundation

enum ContentRepository {
    // MARK: - Hangul Basics (40 Characters)
    static let hangulItems: [HangulItem] = [
        // 14 Basic Consonants
        HangulItem(id: "c1", character: "ㄱ", nameKorean: "기역", romanization: "g / k", nepaliSound: "ग / क", category: .basicConsonants, exampleKorean: "가방", exampleRomanization: "gabang", exampleNepali: "झोला", exampleEnglish: "Bag"),
        HangulItem(id: "c2", character: "ㄴ", nameKorean: "니은", romanization: "n", nepaliSound: "न", category: .basicConsonants, exampleKorean: "나무", exampleRomanization: "namu", exampleNepali: "रूख", exampleEnglish: "Tree"),
        HangulItem(id: "c3", character: "ㄷ", nameKorean: "디귿", romanization: "d / t", nepaliSound: "द / त", category: .basicConsonants, exampleKorean: "다리", exampleRomanization: "dari", exampleNepali: "पुल / खुट्टा", exampleEnglish: "Bridge / Leg"),
        HangulItem(id: "c4", character: "ㄹ", nameKorean: "리을", romanization: "r / l", nepaliSound: "र / ल", category: .basicConsonants, exampleKorean: "라면", exampleRomanization: "ramyeon", exampleNepali: "चाउचाउ", exampleEnglish: "Noodles"),
        HangulItem(id: "c5", character: "ㅁ", nameKorean: "미음", romanization: "m", nepaliSound: "म", category: .basicConsonants, exampleKorean: "모자", exampleRomanization: "moja", exampleNepali: "टोपी", exampleEnglish: "Hat / Cap"),
        HangulItem(id: "c6", character: "ㅂ", nameKorean: "비읍", romanization: "b / p", nepaliSound: "ब / प", category: .basicConsonants, exampleKorean: "바지", exampleRomanization: "baji", exampleNepali: "पाइन्ट", exampleEnglish: "Pants"),
        HangulItem(id: "c7", character: "ㅅ", nameKorean: "시옷", romanization: "s / sh", nepaliSound: "स / श", category: .basicConsonants, exampleKorean: "사과", exampleRomanization: "sagwa", exampleNepali: "स्याउ", exampleEnglish: "Apple"),
        HangulItem(id: "c8", character: "ㅇ", nameKorean: "이응", romanization: "silent / ng", nepaliSound: "अ / ङ", category: .basicConsonants, exampleKorean: "아이", exampleRomanization: "ai", exampleNepali: "बच्चा", exampleEnglish: "Child"),
        HangulItem(id: "c9", character: "ㅈ", nameKorean: "지읒", romanization: "j / ch", nepaliSound: "ज / च", category: .basicConsonants, exampleKorean: "장갑", exampleRomanization: "janggap", exampleNepali: "पन्जा", exampleEnglish: "Gloves"),
        HangulItem(id: "c10", character: "ㅊ", nameKorean: "치읓", romanization: "ch", nepaliSound: "छ", category: .basicConsonants, exampleKorean: "차", exampleRomanization: "cha", exampleNepali: "गाडी / चिया", exampleEnglish: "Car / Tea"),
        HangulItem(id: "c11", character: "ㅋ", nameKorean: "키읔", romanization: "k", nepaliSound: "ख", category: .basicConsonants, exampleKorean: "코", exampleRomanization: "ko", exampleNepali: "नाक", exampleEnglish: "Nose"),
        HangulItem(id: "c12", character: "ㅌ", nameKorean: "티읕", romanization: "t", nepaliSound: "थ", category: .basicConsonants, exampleKorean: "토요일", exampleRomanization: "toyoil", exampleNepali: "शनिबार", exampleEnglish: "Saturday"),
        HangulItem(id: "c13", character: "ㅍ", nameKorean: "피읖", romanization: "p", nepaliSound: "फ", category: .basicConsonants, exampleKorean: "포도", exampleRomanization: "podo", exampleNepali: "अंगुर", exampleEnglish: "Grapes"),
        HangulItem(id: "c14", character: "ㅎ", nameKorean: "히읗", romanization: "h", nepaliSound: "ह", category: .basicConsonants, exampleKorean: "하늘", exampleRomanization: "haneul", exampleNepali: "आकाश", exampleEnglish: "Sky"),

        // 5 Double Consonants
        HangulItem(id: "dc1", character: "ㄲ", nameKorean: "쌍기역", romanization: "kk", nepaliSound: "क्क", category: .doubleConsonants, exampleKorean: "꽃", exampleRomanization: "kkot", exampleNepali: "फूल", exampleEnglish: "Flower"),
        HangulItem(id: "dc2", character: "ㄸ", nameKorean: "쌍디귿", romanization: "tt", nepaliSound: "त्त", category: .doubleConsonants, exampleKorean: "딸기", exampleRomanization: "ttalgi", exampleNepali: "स्ट्रबेरी", exampleEnglish: "Strawberry"),
        HangulItem(id: "dc3", character: "ㅃ", nameKorean: "쌍비읍", romanization: "pp", nepaliSound: "प्प", category: .doubleConsonants, exampleKorean: "빵", exampleRomanization: "ppang", exampleNepali: "पाउरोटी", exampleEnglish: "Bread"),
        HangulItem(id: "dc4", character: "ㅆ", nameKorean: "쌍시옷", romanization: "ss", nepaliSound: "स्स", category: .doubleConsonants, exampleKorean: "쓰레기", exampleRomanization: "sseuregi", exampleNepali: "फोहोर", exampleEnglish: "Trash"),
        HangulItem(id: "dc5", character: "ㅉ", nameKorean: "쌍지읒", romanization: "jj", nepaliSound: "च्च", category: .doubleConsonants, exampleKorean: "짜다", exampleRomanization: "jjada", exampleNepali: "नुनिलो हुनु", exampleEnglish: "Salty"),

        // 10 Basic Vowels
        HangulItem(id: "v1", character: "ㅏ", nameKorean: "아", romanization: "a", nepaliSound: "आ", category: .basicVowels, exampleKorean: "아버지", exampleRomanization: "abeoji", exampleNepali: "बुबा", exampleEnglish: "Father"),
        HangulItem(id: "v2", character: "ㅑ", nameKorean: "야", romanization: "ya", nepaliSound: "या", category: .basicVowels, exampleKorean: "야근", exampleRomanization: "yageun", exampleNepali: "रातिको काम", exampleEnglish: "Night shift"),
        HangulItem(id: "v3", character: "ㅓ", nameKorean: "어", romanization: "eo", nepaliSound: "अ", category: .basicVowels, exampleKorean: "어머니", exampleRomanization: "eomeoni", exampleNepali: "आमा", exampleEnglish: "Mother"),
        HangulItem(id: "v4", character: "ㅕ", nameKorean: "여", romanization: "yeo", nepaliSound: "य", category: .basicVowels, exampleKorean: "여권", exampleRomanization: "yeogwon", exampleNepali: "राहदानी", exampleEnglish: "Passport"),
        HangulItem(id: "v5", character: "ㅗ", nameKorean: "오", romanization: "o", nepaliSound: "ओ", category: .basicVowels, exampleKorean: "오전", exampleRomanization: "ojeon", exampleNepali: "बिहान", exampleEnglish: "Morning / AM"),
        HangulItem(id: "v6", character: "ㅛ", nameKorean: "요", romanization: "yo", nepaliSound: "यो", category: .basicVowels, exampleKorean: "요리", exampleRomanization: "yori", exampleNepali: "खाना पकाउने", exampleEnglish: "Cooking"),
        HangulItem(id: "v7", character: "ㅜ", nameKorean: "우", romanization: "u", nepaliSound: "उ", category: .basicVowels, exampleKorean: "우산", exampleRomanization: "usan", exampleNepali: "छाता", exampleEnglish: "Umbrella"),
        HangulItem(id: "v8", character: "ㅠ", nameKorean: "유", romanization: "yu", nepaliSound: "यु", category: .basicVowels, exampleKorean: "유리", exampleRomanization: "yuri", exampleNepali: "सिसा", exampleEnglish: "Glass"),
        HangulItem(id: "v9", character: "ㅡ", nameKorean: "으", romanization: "eu", nepaliSound: "उ (ओठ नघुमाई)", category: .basicVowels, exampleKorean: "음식", exampleRomanization: "eumsik", exampleNepali: "खाना", exampleEnglish: "Food"),
        HangulItem(id: "v10", character: "ㅣ", nameKorean: "이", romanization: "i", nepaliSound: "इ", category: .basicVowels, exampleKorean: "이름", exampleRomanization: "ireum", exampleNepali: "नाम", exampleEnglish: "Name"),

        // 11 Compound Vowels
        HangulItem(id: "cv1", character: "ㅐ", nameKorean: "애", romanization: "ae", nepaliSound: "ए", category: .compoundVowels, exampleKorean: "배", exampleRomanization: "bae", exampleNepali: "जहाज / पेट", exampleEnglish: "Ship / Stomach"),
        HangulItem(id: "cv2", character: "ㅒ", nameKorean: "얘", romanization: "yae", nepaliSound: "ये", category: .compoundVowels, exampleKorean: "얘기", exampleRomanization: "yaegi", exampleNepali: "कुराकानी", exampleEnglish: "Story / Talk"),
        HangulItem(id: "cv3", character: "ㅔ", nameKorean: "에", romanization: "e", nepaliSound: "ए", category: .compoundVowels, exampleKorean: "세수", exampleRomanization: "sesu", exampleNepali: "मुख धुने", exampleEnglish: "Washing face"),
        HangulItem(id: "cv4", character: "ㅖ", nameKorean: "예", romanization: "ye", nepaliSound: "ये", category: .compoundVowels, exampleKorean: "예약", exampleRomanization: "yeyak", exampleNepali: "बुकिङ", exampleEnglish: "Reservation"),
        HangulItem(id: "cv5", character: "ㅘ", nameKorean: "와", romanization: "wa", nepaliSound: "वा", category: .compoundVowels, exampleKorean: "과일", exampleRomanization: "gwail", exampleNepali: "फलफूल", exampleEnglish: "Fruit"),
        HangulItem(id: "cv6", character: "ㅙ", nameKorean: "왜", romanization: "wae", nepaliSound: "वे", category: .compoundVowels, exampleKorean: "왜", exampleRomanization: "wae", exampleNepali: "किन", exampleEnglish: "Why"),
        HangulItem(id: "cv7", character: "ㅚ", nameKorean: "외", romanization: "oe", nepaliSound: "वे", category: .compoundVowels, exampleKorean: "외국인", exampleRomanization: "oegugin", exampleNepali: "विदेशी", exampleEnglish: "Foreigner"),
        HangulItem(id: "cv8", character: "ㅝ", nameKorean: "워", romanization: "wo", nepaliSound: "व", category: .compoundVowels, exampleKorean: "월급", exampleRomanization: "wolgeup", exampleNepali: "मासिक तलब", exampleEnglish: "Monthly salary"),
        HangulItem(id: "cv9", character: "ㅞ", nameKorean: "웨", romanization: "we", nepaliSound: "वे", category: .compoundVowels, exampleKorean: "웨딩", exampleRomanization: "weding", exampleNepali: "विवाह", exampleEnglish: "Wedding"),
        HangulItem(id: "cv10", character: "ㅟ", nameKorean: "위", romanization: "wi", nepaliSound: "वि", category: .compoundVowels, exampleKorean: "위험", exampleRomanization: "wiheom", exampleNepali: "खतरा", exampleEnglish: "Danger"),
        HangulItem(id: "cv11", character: "ㅢ", nameKorean: "의", romanization: "ui", nepaliSound: "उइ", category: .compoundVowels, exampleKorean: "의사", exampleRomanization: "uisa", exampleNepali: "डाक्टर", exampleEnglish: "Doctor"),
    ]

    // MARK: - EPS-TOPIK Vocabulary (60 High-Frequency Words)
    static let vocabWords: [VocabWord] = [
        // Workplace
        VocabWord(id: "w1", korean: "회사", romanization: "hoesa", nepali: "कम्पनी", english: "Company", category: .workplace, exampleKorean: "저는 한국 회사에서 일합니다.", exampleNepali: "म कोरियाको कम्पनीमा काम गर्छु।"),
        VocabWord(id: "w2", korean: "출근", romanization: "chulgeun", nepali: "काममा जाने समय", english: "Going to work", category: .workplace, exampleKorean: "아침 8시에 출근합니다.", exampleNepali: "बिहान ८ बजे काममा जान्छु।"),
        VocabWord(id: "w3", korean: "퇴근", romanization: "toegeun", nepali: "कामबाट छुट्टी हुने", english: "Leaving work", category: .workplace, exampleKorean: "오후 6시에 퇴근합니다.", exampleNepali: "बेलुका ६ बजे कामबाट निस्कन्छु।"),
        VocabWord(id: "w4", korean: "월급", romanization: "wolgeup", nepali: "मासिक तलब", english: "Monthly salary", category: .workplace, exampleKorean: "매달 25일에 월급을 받습니다.", exampleNepali: "हरेक महिनाको २५ तारिख तलब पाउँछु।"),
        VocabWord(id: "w5", korean: "잔업", romanization: "janeop", nepali: "ओभरटाइम काम", english: "Overtime work", category: .workplace, exampleKorean: "오늘은 잔업이 있습니다.", exampleNepali: "आज ओभरटाइम काम छ।"),
        VocabWord(id: "w6", korean: "야근", romanization: "yageun", nepali: "रातिको ड्युटी", english: "Night shift", category: .workplace, exampleKorean: "이번 주는 야근입니다.", exampleNepali: "यो हप्ता रातिको ड्युटी छ।"),
        VocabWord(id: "w7", korean: "휴가", romanization: "hyuga", nepali: "बिदा", english: "Vacation / Leave", category: .workplace, exampleKorean: "여름 휴가를 신청했습니다.", exampleNepali: "गर्मीको बिदाको लागि निवेदन दिएँ।"),
        VocabWord(id: "w8", korean: "반장님", romanization: "banjangnim", nepali: "सुपरभाइजर / टिम लिडर", english: "Team leader / Supervisor", category: .workplace, exampleKorean: "반장님, 작업이 끝났습니다.", exampleNepali: "सुपरभाइजरज्यू, काम सकियो।"),
        VocabWord(id: "w9", korean: "사장님", romanization: "sajangnim", nepali: "कम्पनी मालिक / बोस", english: "Company president / Boss", category: .workplace, exampleKorean: "사장님께 인사했습니다.", exampleNepali: "साहुजीलाई नमस्कार गरेँ।"),
        VocabWord(id: "w10", korean: "근로계약서", romanization: "geullogyeyakseo", nepali: "श्रम सम्झौता पत्र", english: "Employment contract", category: .workplace, exampleKorean: "근로계약서를 꼭 확인하세요.", exampleNepali: "श्रम सम्झौता पत्र अवश्य जाँच गर्नुहोस्।"),

        // Safety
        VocabWord(id: "s1", korean: "안전모", romanization: "anjeonmo", nepali: "सुरक्षा हेलमेट", english: "Safety helmet", category: .safety, exampleKorean: "작업할 때 안전모를 쓰세요.", exampleNepali: "काम गर्दा सुरक्षा हेलमेट लगाउनुहोस्।"),
        VocabWord(id: "s2", korean: "안전화", romanization: "anjeonhwa", nepali: "सुरक्षा जुत्ता", english: "Safety boots", category: .safety, exampleKorean: "반드시 안전화를 신어야 합니다.", exampleNepali: "अनिवार्य रूपमा सुरक्षा जुत्ता लगाउनुपर्छ।"),
        VocabWord(id: "s3", korean: "안전장갑", romanization: "anjeonjanggap", nepali: "सुरक्षा पन्जा", english: "Safety gloves", category: .safety, exampleKorean: "기계를 만질 때 안전장갑을 끼세요.", exampleNepali: "मेसिन छुँदा सुरक्षा पन्जा लगाउनुहोस्।"),
        VocabWord(id: "s4", korean: "보안경", romanization: "boangyeong", nepali: "सुरक्षा चस्मा", english: "Safety goggles", category: .safety, exampleKorean: "용접할 때 보안경을 쓰세요.", exampleNepali: "वेल्डिङ गर्दा सुरक्षा चस्मा लगाउनुहोस्।"),
        VocabWord(id: "s5", korean: "귀마개", romanization: "gwimagae", nepali: "कानमा लगाउने इयरप्लग", english: "Earplugs", category: .safety, exampleKorean: "소음이 크니 귀마개를 하세요.", exampleNepali: "आवाज ठूलो छ, इयरप्लग लगाउनुहोस्।"),
        VocabWord(id: "s6", korean: "위험", romanization: "wiheom", nepali: "खतरा", english: "Danger", category: .safety, exampleKorean: "여기는 위험하니 들어가지 마세요.", exampleNepali: "यहाँ खतरा छ, भित्र नजानुहोस्।"),
        VocabWord(id: "s7", korean: "금연", romanization: "geumyeon", nepali: "धूम्रपान निषेध", english: "No smoking", category: .safety, exampleKorean: "공장 안은 금연 구역입니다.", exampleNepali: "कारखाना भित्र धूम्रपान निषेध क्षेत्र हो।"),
        VocabWord(id: "s8", korean: "출입금지", romanization: "churipgeumji", nepali: "प्रवेश निषेध", english: "No entry", category: .safety, exampleKorean: "관계자 외 출입금지입니다.", exampleNepali: "सम्बन्धित व्यक्ति बाहेक प्रवेश निषेध छ।"),
        VocabWord(id: "s9", korean: "소화기", romanization: "sohwagi", nepali: "आगो निभाउने यन्त्र", english: "Fire extinguisher", category: .safety, exampleKorean: "소화기 위치를 미리 확인하세요.", exampleNepali: "आगो निभाउने यन्त्रको स्थान पहिले नै जाँच गर्नुहोस्।"),
        VocabWord(id: "s10", korean: "비상구", romanization: "bisanggu", nepali: "आपतकालीन निकास", english: "Emergency exit", category: .safety, exampleKorean: "불이 나면 비상구로 나가세요.", exampleNepali: "आगलागी भएमा आपतकालीन निकासबाट बाहिर जानुहोस्।"),

        // Factory & Tools
        VocabWord(id: "f1", korean: "공장", romanization: "gongjang", nepali: "कारखाना", english: "Factory", category: .factory, exampleKorean: "공장이 아주 깨끗합니다.", exampleNepali: "कारखाना धेरै सफा छ।"),
        VocabWord(id: "f2", korean: "기계", romanization: "gigye", nepali: "मेसिन", english: "Machine", category: .factory, exampleKorean: "기계 전원을 꺼 주세요.", exampleNepali: "कृपया मेसिनको पावर बन्द गरिदिनुहोस्।"),
        VocabWord(id: "f3", korean: "망치", romanization: "mangchi", nepali: "हथौडा", english: "Hammer", category: .factory, exampleKorean: "망치로 못을 박습니다.", exampleNepali: "हथौडाले किला ठोक्छु।"),
        VocabWord(id: "f4", korean: "드라이버", romanization: "deuraibeo", nepali: "पेचकस (स्क्रुड्राइभर)", english: "Screwdriver", category: .factory, exampleKorean: "십자 드라이버를 주세요.", exampleNepali: "कृपया क्रस स्क्रुड्राइभर दिनुहोस्।"),
        VocabWord(id: "f5", korean: "스패너", romanization: "seupaeneo", nepali: "रेन्च (स्प्यानर)", english: "Wrench / Spanner", category: .factory, exampleKorean: "스패너로 볼트를 조입니다.", exampleNepali: "स्प्यानरले बोल्ट कस्छु।"),
        VocabWord(id: "f6", korean: "지게차", romanization: "jigecha", nepali: "फोर्कलिफ्ट", english: "Forklift", category: .factory, exampleKorean: "지게차가 지나가니 조심하세요.", exampleNepali: "फोर्कलिफ्ट जाँदैछ, होसियार हुनुहोस्।"),
        VocabWord(id: "f7", korean: "포장", romanization: "pojang", nepali: "प्याकिङ", english: "Packing", category: .factory, exampleKorean: "상자에 물건을 포장합니다.", exampleNepali: "बाकसमा सामान प्याक गर्छु।"),
        VocabWord(id: "f8", korean: "창고", romanization: "changgo", nepali: "गोदाम", english: "Warehouse", category: .factory, exampleKorean: "물건을 창고에 정리하세요.", exampleNepali: "सामान गोदाममा मिलाएर राख्नुहोस्।"),
        VocabWord(id: "f9", korean: "불량품", romanization: "bullyangpum", nepali: "खराब सामान", english: "Defective product", category: .factory, exampleKorean: "불량품은 따로 모아 두세요.", exampleNepali: "खराब सामान छुट्टै जम्मा गरेर राख्नुहोस्।"),
        VocabWord(id: "f10", korean: "수리", romanization: "suri", nepali: "मर्मत", english: "Repair", category: .factory, exampleKorean: "고장 난 기계를 수리합니다.", exampleNepali: "बिग्रिएको मेसिन मर्मत गर्छु।"),

        // Daily Life
        VocabWord(id: "d1", korean: "기숙사", romanization: "gisuksa", nepali: "होस्टेल / आवास", english: "Dormitory", category: .daily, exampleKorean: "회사 기숙사에서 삽니다.", exampleNepali: "म कम्पनीको होस्टेलमा बस्छु।"),
        VocabWord(id: "d2", korean: "식당", romanization: "sikdang", nepali: "चमेनागृह / होटल", english: "Cafeteria / Restaurant", category: .daily, exampleKorean: "12시에 구내식당에서 밥을 먹습니다.", exampleNepali: "१२ बजे क्यान्टिनमा खाना खान्छु।"),
        VocabWord(id: "d3", korean: "병원", romanization: "byeongwon", nepali: "अस्पताल", english: "Hospital", category: .daily, exampleKorean: "배가 아파서 병원에 갑니다.", exampleNepali: "पेट दुखेर अस्पताल जान्छु।"),
        VocabWord(id: "d4", korean: "약국", romanization: "yakguk", nepali: "औषधि पसल", english: "Pharmacy", category: .daily, exampleKorean: "약국에서 감기약을 샀습니다.", exampleNepali: "औषधि पसलबाट रुघाखोकीको औषधि किनेँ।"),
        VocabWord(id: "d5", korean: "은행", romanization: "eunhaeng", nepali: "बैंक", english: "Bank", category: .daily, exampleKorean: "은행에서 네팔로 송금합니다.", exampleNepali: "बैंकबाट नेपाल पैसा पठाउँछु।"),
        VocabWord(id: "d6", korean: "송금", romanization: "songgeum", nepali: "रेमिट्यान्स / पैसा पठाउने", english: "Money transfer / Remittance", category: .daily, exampleKorean: "고향에 송금하려고 합니다.", exampleNepali: "घरमा पैसा पठाउन लागेको छु।"),
        VocabWord(id: "d7", korean: "지하철", romanization: "jihacheol", nepali: "भूमिगत रेल (सबवे)", english: "Subway", category: .daily, exampleKorean: "지하철을 타고 서울에 갑니다.", exampleNepali: "सबवे चढेर सियोल जान्छु।"),
        VocabWord(id: "d8", korean: "외국인등록증", romanization: "oegugindeungnokjeung", nepali: "विदेशी परिचयपत्र (ARC)", english: "Alien Registration Card", category: .daily, exampleKorean: "외국인등록증을 항상 가지고 다니세요.", exampleNepali: "विदेशी परिचयपत्र सधैँ साथमा बोक्नुहोस्।"),
        VocabWord(id: "d9", korean: "쓰레기", romanization: "sseuregi", nepali: "फोहोर", english: "Garbage / Trash", category: .daily, exampleKorean: "쓰레기를 분리수거해야 합니다.", exampleNepali: "फोहोर छुट्याएर फाल्नुपर्छ।"),
        VocabWord(id: "d10", korean: "날씨", romanization: "nalssi", nepali: "मौसम", english: "Weather", category: .daily, exampleKorean: "오늘 날씨가 아주 춥습니다.", exampleNepali: "आज मौसम धेरै चिसो छ।"),

        // Numbers & Time
        VocabWord(id: "n1", korean: "하나 / 일", romanization: "hana / il", nepali: "एक (१)", english: "One (1)", category: .numbers, exampleKorean: "사과 하나 주세요.", exampleNepali: "कृपया एउटा स्याउ दिनुहोस्।"),
        VocabWord(id: "n2", korean: "둘 / 이", romanization: "dul / i", nepali: "दुई (२)", english: "Two (2)", category: .numbers, exampleKorean: "박스 두 개를 옮기세요.", exampleNepali: "दुईवटा बाकस सार्नुहोस्।"),
        VocabWord(id: "n3", korean: "셋 / 삼", romanization: "set / sam", nepali: "तीन (३)", english: "Three (3)", category: .numbers, exampleKorean: "3시에 휴식 시간입니다.", exampleNepali: "३ बजे आराम गर्ने समय हो।"),
        VocabWord(id: "n4", korean: "오늘", romanization: "oneul", nepali: "आज", english: "Today", category: .numbers, exampleKorean: "오늘 할 일이 많습니다.", exampleNepali: "आज गर्नुपर्ने काम धेरै छ।"),
        VocabWord(id: "n5", korean: "내일", romanization: "naeil", nepali: "भोलि", english: "Tomorrow", category: .numbers, exampleKorean: "내일은 쉬는 날입니다.", exampleNepali: "भोलि बिदाको दिन हो।"),
        VocabWord(id: "n6", korean: "어제", romanization: "eoje", nepali: "हिजो", english: "Yesterday", category: .numbers, exampleKorean: "어제 비가 많이 왔습니다.", exampleNepali: "हिजो धेरै पानी पर्यो।"),
        VocabWord(id: "n7", korean: "오전", romanization: "ojeon", nepali: "बिहान (AM)", english: "Morning / AM", category: .numbers, exampleKorean: "오전 9시에 회의가 있습니다.", exampleNepali: "बिहान ९ बजे बैठक छ।"),
        VocabWord(id: "n8", korean: "오후", romanization: "ohu", nepali: "दिउँसो (PM)", english: "Afternoon / PM", category: .numbers, exampleKorean: "오후에 물건이 도착합니다.", exampleNepali: "दिउँसो सामान आइपुग्छ।"),
        VocabWord(id: "n9", korean: "주말", romanization: "jumal", nepali: "सप्ताहन्त (शनि-आइत)", english: "Weekend", category: .numbers, exampleKorean: "주말에 친구를 만납니다.", exampleNepali: "सप्ताहन्तमा साथीलाई भेट्छु।"),
        VocabWord(id: "n10", korean: "시간", romanization: "sigan", nepali: "समय / घण्टा", english: "Time / Hour", category: .numbers, exampleKorean: "점심시간은 한 시간입니다.", exampleNepali: "दिउँसोको खाजा समय एक घण्टा हो।"),

        // Greetings
        VocabWord(id: "g1", korean: "안녕하세요", romanization: "annyeonghaseyo", nepali: "नमस्ते", english: "Hello", category: .greetings, exampleKorean: "안녕하세요, 저는 네팔에서 왔습니다.", exampleNepali: "नमस्ते, म नेपालबाट आएको हुँ।"),
        VocabWord(id: "g2", korean: "감사합니다", romanization: "gamsahamnida", nepali: "धन्यवाद", english: "Thank you", category: .greetings, exampleKorean: "도와주셔서 감사합니다.", exampleNepali: "सहयोग गर्नुभएकोमा धन्यवाद।"),
        VocabWord(id: "g3", korean: "죄송합니다", romanization: "joesonghamnida", nepali: "माफ गर्नुहोस्", english: "I am sorry", category: .greetings, exampleKorean: "늦어서 죄송합니다.", exampleNepali: "ढिलो भएकोमा माफ गर्नुहोस्।"),
        VocabWord(id: "g4", korean: "수고하셨습니다", romanization: "sugohasyeotseumnida", nepali: "मेहनत गर्नुभयो (काम सकिँदा)", english: "Good job / Thank you for your hard work", category: .greetings, exampleKorean: "오늘도 수고하셨습니다.", exampleNepali: "आज पनि धेरै मेहनत गर्नुभयो।"),
        VocabWord(id: "g5", korean: "알겠습니다", romanization: "algetseumnida", nepali: "बुझेँ / हस", english: "I understand", category: .greetings, exampleKorean: "네, 반장님. 알겠습니다.", exampleNepali: "हस सुपरभाइजरज्यू, बुझेँ।"),
        VocabWord(id: "g6", korean: "잠시만요", romanization: "jamsimanyo", nepali: "एकछिन पर्खनुहोस्", english: "Just a moment", category: .greetings, exampleKorean: "잠시만요, 곧 가겠습니다.", exampleNepali: "एकछिन पर्खनुहोस्, म तुरुन्तै आउँछु।"),
        VocabWord(id: "g7", korean: "도와주세요", romanization: "dowajuseyo", nepali: "कृपया सहयोग गर्नुहोस्", english: "Please help me", category: .greetings, exampleKorean: "이 상자가 무거우니 도와주세요.", exampleNepali: "यो बाकस गह्रौँ छ, कृपया सहयोग गर्नुहोस्।"),
        VocabWord(id: "g8", korean: "괜찮습니다", romanization: "gwaenchanseumnida", nepali: "ठीक छ / पर्दैन", english: "It is okay / No problem", category: .greetings, exampleKorean: "저는 괜찮습니다.", exampleNepali: "मलाई ठीक छ।"),
        VocabWord(id: "g9", korean: "천천히 말해 주세요", romanization: "cheoncheonhi malhae juseyo", nepali: "कृपया बिस्तारै भनिदिनुहोस्", english: "Please speak slowly", category: .greetings, exampleKorean: "잘 못 들었습니다. 천천히 말해 주세요.", exampleNepali: "राम्रोसँग सुनिनँ, कृपया बिस्तारै भनिदिनुहोस्।"),
        VocabWord(id: "g10", korean: "안녕히 계세요", romanization: "annyeonghi gyeseyo", nepali: "राम्ररी बस्नुहोला (बिदा हुँदा)", english: "Goodbye (to person staying)", category: .greetings, exampleKorean: "먼저 퇴근하겠습니다. 안녕히 계세요.", exampleNepali: "म पहिले जान्छु, राम्ररी बस्नुहोला।"),
    ]

    // MARK: - Workplace Phrases (18 Essential Phrases)
    static let workplacePhrases: [WorkplacePhrase] = [
        WorkplacePhrase(id: "p1", situation: "अभिवादन • Greeting", korean: "안녕하세요, 저는 네팔에서 왔습니다.", romanization: "Annyeonghaseyo, jeoneun Nepaleseowatseumnida.", nepali: "नमस्ते, म नेपालबाट आएको हुँ।", english: "Hello, I came from Nepal."),
        WorkplacePhrase(id: "p2", situation: "कार्यस्थल • Work", korean: "이 작업은 어떻게 합니까?", romanization: "I jageobeun eotteoke hamnikka?", nepali: "यो काम कसरी गर्ने हो?", english: "How do I do this task?"),
        WorkplacePhrase(id: "p3", situation: "कार्यस्थल • Work", korean: "작업이 모두 끝났습니다.", romanization: "Jageobi modu kkeutnatseumnida.", nepali: "काम सबै सकियो।", english: "All the work is finished."),
        WorkplacePhrase(id: "p4", situation: "कार्यस्थल • Work", korean: "다시 한 번 설명해 주세요.", romanization: "Dasi han beon seolmyeonghae juseyo.", nepali: "कृपया फेरि एकपटक बुझाइदिनुहोस्।", english: "Please explain it one more time."),
        WorkplacePhrase(id: "p5", situation: "सुरक्षा • Safety", korean: "기계가 고장 났습니다.", romanization: "Gigyega gojang natseumnida.", nepali: "मेसिन बिग्रिएको छ।", english: "The machine is broken."),
        WorkplacePhrase(id: "p6", situation: "सुरक्षा • Safety", korean: "위험합니다! 조심하세요!", romanization: "Wiheomhamnida! Josimhaseyo!", nepali: "खतरा छ! होसियार हुनुहोस्!", english: "It is dangerous! Be careful!"),
        WorkplacePhrase(id: "p7", situation: "सुरक्षा • Safety", korean: "손을 다쳤습니다. 구급차가 필요합니다.", romanization: "Soneul dachyeotseumnida. Gugeupchaga piryohamnida.", nepali: "हातमा चोट लाग्यो। एम्बुलेन्स चाहिन्छ।", english: "I hurt my hand. I need an ambulance."),
        WorkplacePhrase(id: "p8", situation: "सुरक्षा • Safety", korean: "안전모를 꼭 착용해야 합니다.", romanization: "Anjeonmoreul kkok chagyonghaeya hamnida.", nepali: "सुरक्षा हेलमेट अनिवार्य लगाउनुपर्छ।", english: "You must wear a safety helmet."),
        WorkplacePhrase(id: "p9", situation: "बिदा र तलब • Leave & Pay", korean: "이번 주 토요일에 잔업이 있습니까?", romanization: "Ibeon ju toyoire janeobi itseumnikka?", nepali: "यो हप्ता शनिबार ओभरटाइम छ?", english: "Is there overtime this Saturday?"),
        WorkplacePhrase(id: "p10", situation: "बिदा र तलब • Leave & Pay", korean: "월급 명세서를 확인할 수 있습니까?", romanization: "Wolgeup myeongseoseoreul hwaginhal su itseumnikka?", nepali: "के म तलबको विवरण (पे-स्लिप) हेर्न सक्छु?", english: "Can I check my pay slip?"),
        WorkplacePhrase(id: "p11", situation: "बिदा र तलब • Leave & Pay", korean: "몸이 아파서 조퇴하고 싶습니다.", romanization: "Momi apaseo jotoehago sipseumnida.", nepali: "शरीर सन्चो नभएर छिटो छुट्टी लिन चाहन्छु।", english: "I feel sick, so I want to leave early."),
        WorkplacePhrase(id: "p12", situation: "दैनिक • Daily", korean: "화장실이 어디에 있습니까?", romanization: "Hwajangsiri eodie itseumnikka?", nepali: "शौचालय कहाँ छ?", english: "Where is the restroom?"),
        WorkplacePhrase(id: "p13", situation: "दैनिक • Daily", korean: "점심시간은 몇 시부터입니까?", romanization: "Jeomsimsigan-eun myeot sibuteoimnikka?", nepali: "दिउँसोको खाना खाने समय कति बजेबाट हो?", english: "What time does lunch break start?"),
        WorkplacePhrase(id: "p14", situation: "दैनिक • Daily", korean: "오늘도 수고 많으셨습니다.", romanization: "Oneuldo sugo maneusyeotseumnida.", nepali: "आज पनि धेरै मेहनत गर्नुभयो।", english: "Thank you for your hard work today."),
        WorkplacePhrase(id: "p15", situation: "बैंक • Bank", korean: "네팔로 송금하고 싶습니다.", romanization: "Nepallo songgeumhago sipseumnida.", nepali: "म नेपालमा पैसा पठाउन चाहन्छु।", english: "I would like to remit money to Nepal."),
        WorkplacePhrase(id: "p16", situation: "अस्पताल • Hospital", korean: "열이 나고 머리가 아픕니다.", romanization: "Yeori nago meoriga apeumnida.", nepali: "ज्वरो आएको छ र टाउको दुखेको छ।", english: "I have a fever and a headache."),
        WorkplacePhrase(id: "p17", situation: "सहयोग • Help", korean: "이것을 같이 들어 주시겠습니까?", romanization: "Igeoseul gachi deureo jusigetseumnikka?", nepali: "के यो सँगै उचाल्न सहयोग गरिदिनुहुन्छ?", english: "Could you help me lift this together?"),
        WorkplacePhrase(id: "p18", situation: "बिदाइ • Departure", korean: "내일 뵙겠습니다. 안녕히 가세요.", romanization: "Naeil boepgetseumnida. Annyeonghi gaseyo.", nepali: "भोलि भेटौँला। राम्ररी जानुहोला।", english: "See you tomorrow. Go safely."),
    ]

    // MARK: - Listening Practice Questions (14 Drills)
    static let listeningQuestions: [ListeningQuestion] = [
        ListeningQuestion(
            id: "lq1",
            koreanAudio: "작업할 때 안전모를 꼭 쓰세요.",
            romanization: "Jageophal ttae anjeonmoreul kkok sseuseyo.",
            promptNepali: "सुनेको वाक्यको सही अर्थ छान्नुहोस्:",
            promptEnglish: "Choose the correct meaning of what you heard:",
            options: [
                "काम गर्दा सुरक्षा हेलमेट लगाउनुहोस् (Wear a safety helmet while working)",
                "काम सकिएपछि घर जानुहोस् (Go home after finishing work)",
                "दिउँसो १२ बजे खाना खानुहोस् (Eat lunch at 12 PM)",
                "मेसिनको पावर बन्द गर्नुहोस् (Turn off the machine power)"
            ],
            correctIndex: 0,
            explanation: "안전모 (anjeonmo) = सुरक्षा हेलमेट (safety helmet), 쓰세요 = लगाउनुहोस् (please wear)."
        ),
        ListeningQuestion(
            id: "lq2",
            koreanAudio: "오늘은 잔업이 있습니다.",
            romanization: "Oneureun janeobi itseumnida.",
            promptNepali: "सुनेको वाक्यको सही अर्थ छान्नुहोस्:",
            promptEnglish: "Choose the correct meaning of what you heard:",
            options: [
                "आज बिदा छ (Today is a holiday)",
                "आज ओभरटाइम काम छ (There is overtime work today)",
                "आज तलब आउने दिन हो (Today is payday)",
                "आज अस्पताल जानुपर्छ (Need to go to the hospital today)"
            ],
            correctIndex: 1,
            explanation: "오늘 = आज (today), 잔업 = ओभरटाइम (overtime), 있습니다 = छ (there is)."
        ),
        ListeningQuestion(
            id: "lq3",
            koreanAudio: "여기는 출입금지 구역입니다.",
            romanization: "Yeogineun churipgeumji guyeogimnida.",
            promptNepali: "यो सूचनाको अर्थ के हो?",
            promptEnglish: "What does this announcement mean?",
            options: [
                "यहाँ धूम्रपान निषेध छ (No smoking here)",
                "यहाँ पार्किङ गर्न मिल्छ (Parking allowed here)",
                "यहाँ प्रवेश निषेध क्षेत्र हो (This is a no-entry zone)",
                "यहाँ चमेनागृह छ (The cafeteria is here)"
            ],
            correctIndex: 2,
            explanation: "출입금지 (churipgeumji) = प्रवेश निषेध (no entry)."
        ),
        ListeningQuestion(
            id: "lq4",
            koreanAudio: "매달 이십오 일에 월급을 받습니다.",
            romanization: "Maedal isibo ire wolgeubeul batseumnida.",
            promptNepali: "तलब कहिले पाइन्छ?",
            promptEnglish: "When is the salary paid?",
            options: [
                "हरेक महिनाको ५ तारिख (5th of every month)",
                "हरेक महिनाको १५ तारिख (15th of every month)",
                "हरेक महिनाको २० तारिख (20th of every month)",
                "हरेक महिनाको २५ तारिख (25th of every month)"
            ],
            correctIndex: 3,
            explanation: "이십오 일 (isibo il) = २५ तारिख (25th), 월급 = मासिक तलब (monthly salary)."
        ),
        ListeningQuestion(
            id: "lq5",
            koreanAudio: "기계가 고장 났습니다.",
            romanization: "Gigyega gojang natseumnida.",
            promptNepali: "के समस्या भएको छ?",
            promptEnglish: "What is the problem?",
            options: [
                "मेसिन बिग्रिएको छ (The machine is broken)",
                "सामान सकिएको छ (Materials ran out)",
                "बिजुली गएको छ (The electricity went out)",
                "बाकस धेरै गह्रौँ छ (The box is very heavy)"
            ],
            correctIndex: 0,
            explanation: "기계 (gigye) = मेसिन (machine), 고장 났습니다 = बिग्रियो (is broken)."
        ),
        ListeningQuestion(
            id: "lq6",
            koreanAudio: "은행에서 네팔로 송금합니다.",
            romanization: "Eunhaeng-eseo Nepallo songgeumhamnida.",
            promptNepali: "वक्ताले के गर्दैछन्?",
            promptEnglish: "What is the speaker doing?",
            options: [
                "अस्पतालमा औषधि किन्दैछन् (Buying medicine at hospital)",
                "बैंकबाट नेपाल पैसा पठाउँदैछन् (Sending money to Nepal from bank)",
                "गोदाममा सामान मिलाउँदैछन् (Organizing goods in warehouse)",
                "होस्टेलमा खाना पकाउँदैछन् (Cooking in dormitory)"
            ],
            correctIndex: 1,
            explanation: "은행 = बैंक (bank), 송금합니다 = पैसा पठाउँछु (remitting money)."
        ),
        ListeningQuestion(
            id: "lq7",
            koreanAudio: "아침 여덟 시에 출근합니다.",
            romanization: "Achim yeodeol sie chulgeunhamnida.",
            promptNepali: "काममा कति बजे जाने गरिन्छ?",
            promptEnglish: "What time do they go to work?",
            options: [
                "बिहान ६ बजे (6:00 AM)",
                "बिहान ७ बजे (7:00 AM)",
                "बिहान ८ बजे (8:00 AM)",
                "बिहान ९ बजे (9:00 AM)"
            ],
            correctIndex: 2,
            explanation: "여덟 시 (yeodeol si) = ८ बजे (8 o'clock), 출근 = काममा जानु (go to work)."
        ),
        ListeningQuestion(
            id: "lq8",
            koreanAudio: "불량품은 따로 모아 두세요.",
            romanization: "Bullyangpumeun ttaro moa duseyo.",
            promptNepali: "सुपरभाइजरले के निर्देशन दिए?",
            promptEnglish: "What instruction did the supervisor give?",
            options: [
                "सबै सामान गोदाममा लैजानुहोस् (Take all goods to warehouse)",
                "सामान छिटो प्याक गर्नुहोस् (Pack the goods quickly)",
                "फोर्कलिफ्ट बाहिर राख्नुहोस् (Park the forklift outside)",
                "खराब सामान छुट्टै जम्मा राख्नुहोस् (Keep defective items separate)"
            ],
            correctIndex: 3,
            explanation: "불량품 (bullyangpum) = खराब सामान (defective product), 따로 모아 두세요 = छुट्टै जम्मा राख्नुहोस्।"
        ),
        ListeningQuestion(
            id: "lq9",
            koreanAudio: "지게차가 지나가니 조심하세요.",
            romanization: "Jigechaga jinagani josimhaseyo.",
            promptNepali: "किन होसियार हुनुपर्छ?",
            promptEnglish: "Why should you be careful?",
            options: [
                "फोर्कलिफ्ट जाँदैछ (A forklift is passing by)",
                "भुइँ चिप्लो छ (The floor is slippery)",
                "आगो लागेको छ (There is a fire)",
                "चिसो हावा चलेको छ (Cold wind is blowing)"
            ],
            correctIndex: 0,
            explanation: "지게차 (jigecha) = फोर्कलिफ्ट (forklift), 조심하세요 = होसियार हुनुहोस् (be careful)."
        ),
        ListeningQuestion(
            id: "lq10",
            koreanAudio: "배가 아파서 병원에 갑니다.",
            romanization: "Baega apaseo byeongwone gamnida.",
            promptNepali: "वक्ता किन अस्पताल जाँदैछन्?",
            promptEnglish: "Why is the speaker going to the hospital?",
            options: [
                "टाउको दुखेर (Because of a headache)",
                "पेट दुखेर (Because of a stomachache)",
                "हातमा चोट लागेर (Because of a hand injury)",
                "दाँत दुखेर (Because of a toothache)"
            ],
            correctIndex: 1,
            explanation: "배가 아파서 = पेट दुखेर (because stomach hurts), 병원 = अस्पताल (hospital)."
        ),
        ListeningQuestion(
            id: "lq11",
            koreanAudio: "천천히 말해 주세요.",
            romanization: "Cheoncheonhi malhae juseyo.",
            promptNepali: "यो वाक्यको अर्थ के हो?",
            promptEnglish: "What does this phrase mean?",
            options: [
                "कृपया ठूलो स्वरले बोल्नुहोस् (Please speak loudly)",
                "कृपया नाम लेखिदिनुहोस् (Please write your name)",
                "कृपया बिस्तारै भनिदिनुहोस् (Please speak slowly)",
                "कृपया एकछिन बस्नुहोस् (Please sit for a moment)"
            ],
            correctIndex: 2,
            explanation: "천천히 (cheoncheonhi) = बिस्तारै (slowly), 말해 주세요 = भनिदिनुहोस् (please speak)."
        ),
        ListeningQuestion(
            id: "lq12",
            koreanAudio: "공장 안은 금연 구역입니다.",
            romanization: "Gongjang aneun geumyeon guyeogimnida.",
            promptNepali: "कारखाना भित्र के गर्न पाइँदैन?",
            promptEnglish: "What is prohibited inside the factory?",
            options: [
                "खाना खान (Eating food)",
                "फोटो खिच्न (Taking photos)",
                "फोन चलाउन (Using a phone)",
                "धूम्रपान गर्न (Smoking)"
            ],
            correctIndex: 3,
            explanation: "금연 (geumyeon) = धूम्रपान निषेध (no smoking)."
        ),
    ]

    // MARK: - Timed Mock Exams (3 Full Exams)
    static let mockExams: [MockExam] = [
        MockExam(
            id: "mock-reading-1",
            titleNepali: "पढाइ नमुना परीक्षा १",
            titleEnglish: "Reading Mock Exam 1",
            subtitle: "शब्दार्थ, सुरक्षा चिह्न र व्याकरण • 10 प्रश्न",
            type: .reading,
            durationMinutes: 10,
            questions: [
                MockQuestion(
                    id: "mr1", isListening: false, audioText: nil,
                    koreanPrompt: "다음 표지판의 뜻은 무엇입니까?  [ 출입금지 ]",
                    nepaliPrompt: "तलको चिह्न [ 출입금지 ] को अर्थ के हो?",
                    options: ["प्रवेश निषेध (No Entry)", "धूम्रपान निषेध (No Smoking)", "आपतकालीन निकास (Emergency Exit)", "आगो खतरा (Fire Hazard)"],
                    correctIndex: 0,
                    explanation: "출입금지 (Churipgeumji) means No Entry / प्रवेश निषेध।"
                ),
                MockQuestion(
                    id: "mr2", isListening: false, audioText: nil,
                    koreanPrompt: "작업장에서는 머리를 보호하기 위해 (   )을/를 써야 합니다.",
                    nepaliPrompt: "खाली ठाउँमा मिल्ने शब्द छान्नुहोस् (टाउको जोगाउन के लगाउनुपर्छ?):",
                    options: ["안전화 (सुरक्षा जुत्ता)", "안전모 (सुरक्षा हेलमेट)", "귀마개 (इयरप्लग)", "장갑 (पन्जा)"],
                    correctIndex: 1,
                    explanation: "머리 (टाउको) जोगाउन 안전모 (सुरक्षा हेलमेट) लगाइन्छ।"
                ),
                MockQuestion(
                    id: "mr3", isListening: false, audioText: nil,
                    koreanPrompt: "저는 매일 아침 8시에 (   )하고 저녁 6시에 퇴근합니다.",
                    nepaliPrompt: "खाली ठाउँ भर्नुहोस् (बिहान ८ बजे ____ र बेलुका ६ बजे छुट्टी):",
                    options: ["휴가 (बिदा)", "식사 (खाना)", "출근 (काममा जानु)", "송금 (पैसा पठाउनु)"],
                    correctIndex: 2,
                    explanation: "퇴근 (कामबाट निस्कनु) को विपरीत 출근 (काममा जानु) हुन्छ।"
                ),
                MockQuestion(
                    id: "mr4", isListening: false, audioText: nil,
                    koreanPrompt: "다음 중 '월급'과 가장 관련이 있는 것은 무엇입니까?",
                    nepaliPrompt: "'월급' (मासिक तलब) सँग सबैभन्दा नजिकको शब्द कुन हो?",
                    options: ["병원 (अस्पताल)", "지하철 (सबवे)", "소화기 (आगो निभाउने यन्त्र)", "은행 (बैंक)"],
                    correctIndex: 3,
                    explanation: "월급 (मासिक तलब) 은행 (बैंक) खातामा आउँछ।"
                ),
                MockQuestion(
                    id: "mr5", isListening: false, audioText: nil,
                    koreanPrompt: "볼트를 조이거나 풀 때 사용하는 공구는 무엇입니까?",
                    nepaliPrompt: "बोल्ट कस्न वा खोल्न प्रयोग हुने औजार कुन हो?",
                    options: ["스패너 (स्प्यानर / रेन्च)", "망치 (हथौडा)", "빗자루 (कुचो)", "가위 (कैँची)"],
                    correctIndex: 0,
                    explanation: "볼트 (बोल्ट) कस्न 스패너 (स्प्यानर) प्रयोग गरिन्छ।"
                ),
                MockQuestion(
                    id: "mr6", isListening: false, audioText: nil,
                    koreanPrompt: "한국에서 일할 때 회사와 작성하는 중요한 서류는 무엇입니까?",
                    nepaliPrompt: "कोरियामा काम गर्दा कम्पनीसँग गरिने महत्त्वपूर्ण कागजात कुन हो?",
                    options: ["영수증 (बिल)", "근로계약서 (श्रम सम्झौता पत्र)", "지도 (नक्सा)", "명함 (भिजिटिङ कार्ड)"],
                    correctIndex: 1,
                    explanation: "근로계약서 (Geullogyeyakseo) = श्रम सम्झौता पत्र (Employment Contract)."
                ),
                MockQuestion(
                    id: "mr7", isListening: false, audioText: nil,
                    koreanPrompt: "공장에서 불이 났을 때 가장 먼저 사용해야 하는 것은?",
                    nepaliPrompt: "कारखानामा आगलागी हुँदा सबैभन्दा पहिले प्रयोग गर्नुपर्ने वस्तु कुन हो?",
                    options: ["지게차 (फोर्कलिफ्ट)", "기숙사 (होस्टेल)", "소화기 (आगो निभाउने यन्त्र)", "보안경 (सुरक्षा चस्मा)"],
                    correctIndex: 2,
                    explanation: "불이 났을 때 (आगो लाग्दा) 소화기 (Fire extinguisher) प्रयोग गरिन्छ।"
                ),
                MockQuestion(
                    id: "mr8", isListening: false, audioText: nil,
                    koreanPrompt: "이 물건은 깨지기 쉬우니 (   ) 다루세요.",
                    nepaliPrompt: "यो सामान सजिलै फुट्छ, त्यसैले ____ समाउनुहोस्:",
                    options: ["빨리 (छिटो)", "크게 (ठूलो)", "많이 (धेरै)", "조심스럽게 (होसियारीपूर्वक)"],
                    correctIndex: 3,
                    explanation: "깨지기 쉬우니 (फुट्न सक्ने भएकोले) 조심스럽게 (होसियारीपूर्वक) चलाउनुपर्छ।"
                ),
                MockQuestion(
                    id: "mr9", isListening: false, audioText: nil,
                    koreanPrompt: "기계 소음이 아주 큽니다. 귀를 보호하기 위해 무엇을 해야 합니까?",
                    nepaliPrompt: "मेसिनको आवाज धेरै ठूलो छ। कान जोगाउन के लगाउनुपर्छ?",
                    options: ["귀마개 (इयरप्लग)", "안전화 (सुरक्षा जुत्ता)", "앞치마 (एप्रोन)", "마스크 (मास्क)"],
                    correctIndex: 0,
                    explanation: "귀 (कान) जोगाउन 귀마개 (इयरप्लग) लगाइन्छ।"
                ),
                MockQuestion(
                    id: "mr10", isListening: false, audioText: nil,
                    koreanPrompt: "퇴근할 때 동료들에게 하는 알맞은 인사는 무엇입니까?",
                    nepaliPrompt: "काम सकेर निस्कँदा सहकर्मीहरूलाई के भनिन्छ?",
                    options: ["처음 뵙겠습니다 (पहिलो भेटमा)", "수고하셨습니다 (मेहनत गर्नुभयो)", "축하합니다 (बधाई छ)", "어서 오세요 (स्वागत छ)"],
                    correctIndex: 1,
                    explanation: "काम सकिँदा सहकर्मीलाई '수고하셨습니다' (तपाईंले मेहनत गर्नुभयो) भनिन्छ।"
                ),
            ]
        ),

        MockExam(
            id: "mock-listening-2",
            titleNepali: "सुनाइ नमुना परीक्षा २",
            titleEnglish: "Listening Mock Exam 2",
            subtitle: "कोरियन अडियो सुनेर सही उत्तर छान्नुहोस् • 8 प्रश्न",
            type: .listening,
            durationMinutes: 10,
            questions: [
                MockQuestion(
                    id: "ml1", isListening: true, audioText: "반장님, 작업이 모두 끝났습니다.",
                    koreanPrompt: "अडियो सुन्नुहोस् (Tap Play Audio)",
                    nepaliPrompt: "कामदारले सुपरभाइजरलाई के भने?",
                    options: ["सबै काम सकियो (All work is finished)", "मेसिन बिग्रियो (Machine broke)", "भोलि बिदा चाहिन्छ (Need leave tomorrow)", "खाना तयार छ (Food is ready)"],
                    correctIndex: 0,
                    explanation: "작업이 모두 끝났습니다 = काम सबै सकियो।"
                ),
                MockQuestion(
                    id: "ml2", isListening: true, audioText: "안전화를 꼭 신으세요.",
                    koreanPrompt: "अडियो सुन्नुहोस् (Tap Play Audio)",
                    nepaliPrompt: "के लगाउन भनिएको छ?",
                    options: ["सुरक्षा हेलमेट (Helmet)", "सुरक्षा जुत्ता (Safety boots)", "सुरक्षा चस्मा (Goggles)", "पन्जा (Gloves)"],
                    correctIndex: 1,
                    explanation: "안전화 (anjeonhwa) = सुरक्षा जुत्ता (safety boots)."
                ),
                MockQuestion(
                    id: "ml3", isListening: true, audioText: "내일은 쉬는 날입니다.",
                    koreanPrompt: "अडियो सुन्नुहोस् (Tap Play Audio)",
                    nepaliPrompt: "भोलि के दिन हो?",
                    options: ["ओभरटाइमको दिन (Overtime day)", "तलब आउने दिन (Payday)", "बिदाको दिन (Day off)", "रातिको ड्युटी (Night shift)"],
                    correctIndex: 2,
                    explanation: "내일 = भोलि, 쉬는 날 = बिदाको दिन।"
                ),
                MockQuestion(
                    id: "ml4", isListening: true, audioText: "점심시간은 열두 시부터 한 시까지입니다.",
                    koreanPrompt: "अडियो सुन्नुहोस् (Tap Play Audio)",
                    nepaliPrompt: "दिउँसोको खाना खाने समय कति बजेदेखि कति बजेसम्म हो?",
                    options: ["११:०० – १२:००", "१२:३० – १:३०", "१:०० – २:००", "१२:०० – १:००"],
                    correctIndex: 3,
                    explanation: "열두 시부터 한 시까지 = १२ बजेदेखि १ बजेसम्म।"
                ),
                MockQuestion(
                    id: "ml5", isListening: true, audioText: "창고에 상자를 정리해 주세요.",
                    koreanPrompt: "अडियो सुन्नुहोस् (Tap Play Audio)",
                    nepaliPrompt: "बाकसहरू कहाँ मिलाएर राख्नुपर्छ?",
                    options: ["गोदाममा (In the warehouse)", "क्यान्टिनमा (In the cafeteria)", "होस्टेलमा (In the dorm)", "अस्पतालमा (In the hospital)"],
                    correctIndex: 0,
                    explanation: "창고 (changgo) = गोदाम (warehouse)."
                ),
                MockQuestion(
                    id: "ml6", isListening: true, audioText: "화장실이 어디에 있습니까?",
                    koreanPrompt: "अडियो सुन्नुहोस् (Tap Play Audio)",
                    nepaliPrompt: "वक्ताले के खोजिरहेका छन्?",
                    options: ["बैंक (Bank)", "शौचालय (Restroom)", "सबवे स्टेसन (Subway)", "औषधि पसल (Pharmacy)"],
                    correctIndex: 1,
                    explanation: "화장실 (hwajangsil) = शौचालय (restroom)."
                ),
                MockQuestion(
                    id: "ml7", isListening: true, audioText: "열이 나고 머리가 아픕니다.",
                    koreanPrompt: "अडियो सुन्नुहोस् (Tap Play Audio)",
                    nepaliPrompt: "वक्तालाई के भएको छ?",
                    options: ["खुट्टा दुखेको छ (Leg hurts)", "पेट दुखेको छ (Stomach hurts)", "ज्वरो र टाउको दुखेको छ (Fever & headache)", "हात काटिएको छ (Cut hand)"],
                    correctIndex: 2,
                    explanation: "열이 나고 (ज्वरो आउनु) + 머리가 아픕니다 (टाउको दुख्नु)।"
                ),
                MockQuestion(
                    id: "ml8", isListening: true, audioText: "불이 나면 비상구로 나가세요.",
                    koreanPrompt: "अडियो सुन्नुहोस् (Tap Play Audio)",
                    nepaliPrompt: "आगलागी भएमा कताबाट बाहिर जानुपर्छ?",
                    options: ["लिफ्टबाट (Elevator)", "गोदामबाट (Warehouse)", "छतबाट (Roof)", "आपतकालीन निकासबाट (Emergency exit)"],
                    correctIndex: 3,
                    explanation: "비상구 (bisanggu) = आपतकालीन निकास (emergency exit)."
                ),
            ]
        ),

        MockExam(
            id: "mock-mixed-3",
            titleNepali: "पूर्ण EPS-TOPIK नमुना परीक्षा",
            titleEnglish: "Full Mixed EPS-TOPIK Mock",
            subtitle: "पढाइ + सुनाइ + कार्यस्थल सुरक्षा • 10 प्रश्न",
            type: .mixed,
            durationMinutes: 12,
            questions: [
                MockQuestion(
                    id: "mm1", isListening: false, audioText: nil,
                    koreanPrompt: "다음 중 '금연'의 뜻으로 알맞은 것은?",
                    nepaliPrompt: "'금연' को सही अर्थ कुन हो?",
                    options: ["धूम्रपान निषेध (No smoking)", "प्रवेश निषेध (No entry)", "खाना निषेध (No food)", "फोटो निषेध (No photos)"],
                    correctIndex: 0,
                    explanation: "금연 (geumyeon) = धूम्रपान निषेध (No smoking)."
                ),
                MockQuestion(
                    id: "mm2", isListening: true, audioText: "이 상자가 무거우니 같이 들어 주세요.",
                    koreanPrompt: "अडियो सुन्नुहोस् (Tap Play Audio)",
                    nepaliPrompt: "वक्ताले के सहयोग मागेका छन्?",
                    options: ["बाकस खोल्न (Open the box)", "गह्रौँ बाकस सँगै उचाल्न (Lift heavy box together)", "बाकस प्याक गर्न (Pack the box)", "बाकस गन्न (Count the boxes)"],
                    correctIndex: 1,
                    explanation: "무거우니 (गह्रौँ भएकोले) 같이 들어 주세요 (सँगै उचालिदिनुहोस्)।"
                ),
                MockQuestion(
                    id: "mm3", isListening: false, audioText: nil,
                    koreanPrompt: "외국인이 한국에 체류할 때 신분증으로 사용하는 카드는?",
                    nepaliPrompt: "विदेशीले कोरियामा बस्दा परिचयपत्रको रूपमा प्रयोग गर्ने कार्ड कुन हो?",
                    options: ["교통카드 (यातायात कार्ड)", "신용카드 (क्रेडिट कार्ड)", "외국인등록증 (ARC कार्ड)", "학생증 (विद्यार्थी कार्ड)"],
                    correctIndex: 2,
                    explanation: "외국인등록증 = Alien Registration Card (विदेशी परिचयपत्र)।"
                ),
                MockQuestion(
                    id: "mm4", isListening: true, audioText: "오후 세 시에 휴식 시간입니다.",
                    koreanPrompt: "अडियो सुन्नुहोस् (Tap Play Audio)",
                    nepaliPrompt: "आराम गर्ने समय कति बजे हो?",
                    options: ["बिहान ९ बजे (9 AM)", "दिउँसो १२ बजे (12 PM)", "दिउँसो २ बजे (2 PM)", "दिउँसो ३ बजे (3 PM)"],
                    correctIndex: 3,
                    explanation: "오후 세 시 = दिउँसो ३ बजे (3 PM), 휴식 시간 = आराम समय।"
                ),
                MockQuestion(
                    id: "mm5", isListening: false, audioText: nil,
                    koreanPrompt: "용접 작업을 할 때 눈을 보호하기 위해 (   )을/를 써야 합니다.",
                    nepaliPrompt: "वेल्डिङ गर्दा आँखा जोगाउन के लगाउनुपर्छ?",
                    options: ["보안경 (सुरक्षा चस्मा)", "안전화 (सुरक्षा जुत्ता)", "귀마개 (इयरप्लग)", "모자 (टोपी)"],
                    correctIndex: 0,
                    explanation: "눈 (आँखा) जोगाउन 보안경 (सुरक्षा चस्मा) लगाइन्छ।"
                ),
                MockQuestion(
                    id: "mm6", isListening: true, audioText: "약국에서 감기약을 샀습니다.",
                    koreanPrompt: "अडियो सुन्नुहोस् (Tap Play Audio)",
                    nepaliPrompt: "वक्ताले औषधि पसलबाट के किने?",
                    options: ["भिटामिन (Vitamins)", "रुघाखोकीको औषधि (Cold medicine)", "पट्टी (Bandage)", "मास्क (Mask)"],
                    correctIndex: 1,
                    explanation: "감기약 (gamgiyak) = रुघाखोकीको औषधि (cold medicine)."
                ),
                MockQuestion(
                    id: "mm7", isListening: false, audioText: nil,
                    koreanPrompt: "못을 박을 때 사용하는 공구는 무엇입니까?",
                    nepaliPrompt: "किला ठोक्न प्रयोग हुने औजार कुन हो?",
                    options: ["스패너 (स्प्यानर)", "드라이버 (स्क्रुड्राइभर)", "망치 (हथौडा)", "톱 (आरा)"],
                    correctIndex: 2,
                    explanation: "못 (किला) ठोक्न 망치 (हथौडा / hammer) प्रयोग गरिन्छ।"
                ),
                MockQuestion(
                    id: "mm8", isListening: true, audioText: "늦어서 죄송합니다.",
                    koreanPrompt: "अडियो सुन्नुहोस् (Tap Play Audio)",
                    nepaliPrompt: "यो वाक्य कहिले भनिन्छ?",
                    options: ["काम सकिँदा (When finishing work)", "खाना खाँदा (When eating)", "तलब पाउँदा (When getting paid)", "ढिलो पुग्दा (When arriving late)"],
                    correctIndex: 3,
                    explanation: "늦어서 (ढिलो भएकोमा) 죄송합니다 (माफ गर्नुहोस्)।"
                ),
                MockQuestion(
                    id: "mm9", isListening: false, audioText: nil,
                    koreanPrompt: "고향에 돈을 보내는 것을 무엇이라고 합니까?",
                    nepaliPrompt: "स्वदेशमा पैसा पठाउने कामलाई के भनिन्छ?",
                    options: ["송금 (रेमिट्यान्स / पैसा पठाउनु)", "포장 (प्याकिङ)", "수리 (मर्मत)", "야근 (रातिको काम)"],
                    correctIndex: 0,
                    explanation: "송금 (songgeum) = Remittance / पैसा पठाउनु।"
                ),
                MockQuestion(
                    id: "mm10", isListening: false, audioText: nil,
                    koreanPrompt: "한국에서 쓰레기를 버릴 때 지켜야 할 규칙은?",
                    nepaliPrompt: "कोरियामा फोहोर फाल्दा पालना गर्नुपर्ने नियम के हो?",
                    options: ["जताततै फाल्ने (Throw anywhere)", "छुट्याएर फाल्ने (분리수거 / Separate recycling)", "राति मात्र फाल्ने (Only at night)", "पानीमा फाल्ने (Throw in water)"],
                    correctIndex: 1,
                    explanation: "분리수거 (फोहोर छुट्याएर फाल्ने) कोरियामा अनिवार्य नियम हो।"
                ),
            ]
        ),
    ]
}
