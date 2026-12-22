import Foundation

enum ServiceData {
    static let allServices: [GovService] = [
        GovService(
            id: "citizenship-descent",
            category: .identity,
            iconKey: "badge",
            popular: true,
            title: BiText(en: "Citizenship by Descent", ne: "वंशजको नागरिकता"),
            subtitle: BiText(en: "New Nepali Citizenship (16+ years)", ne: "नयाँ नेपाली नागरिकता (१६ वर्ष पूरा)"),
            summary: BiText(en: "Complete guide to obtaining a new Nepali Citizenship Certificate by descent (Bansaj) from your Ward Office and District Administration Office (DAO).", ne: "१६ वर्ष उमेर पूरा भएका नेपाली नागरिकले वडा कार्यालयको सिफारिसमा जिल्ला प्रशासन कार्यालय (DAO) बाट वंशजको नागरिकता लिने पूर्ण प्रक्रिया।"),
            office: BiText(en: "Local Ward Office (Recommendation) → District Administration Office (DAO) / Area Administration Office (ADO)", ne: "स्थानीय वडा कार्यालय (सिफारिस) → जिल्ला प्रशासन कार्यालय (जि.प्र.का.) वा इलाका प्रशासन कार्यालय"),
            fee: BiText(en: "NPR 10 revenue stamp (ticket) at DAO + Ward recommendation fee (NPR 0–200 depending on municipality)", ne: "रु. १० को हुलाक टिकट (जि.प्र.का.) + वडा सिफारिस दस्तुर (स्थानीय तह अनुसार नि:शुल्क देखि रु. २०० सम्म)"),
            timeline: BiText(en: "1 to 3 working days", ne: "१ देखि ३ कार्यदिन"),
            documents: [
                ChecklistDocument(id: "cd1", title: BiText(en: "Birth Registration Certificate", ne: "जन्म दर्ता प्रमाणपत्र"), note: BiText(en: "Original + 1 photocopy", ne: "सक्कल र १ प्रति फोटोकपी")),
                ChecklistDocument(id: "cd2", title: BiText(en: "Father's & Mother's Citizenship", ne: "बुबा र आमाको नागरिकता"), note: BiText(en: "Original + photocopy of both parents", ne: "सक्कल र फोटोकपी (दुवैको)")),
                ChecklistDocument(id: "cd3", title: BiText(en: "Parents' Marriage Registration", ne: "आमाबुबाको विवाह दर्ता प्रमाणपत्र"), note: BiText(en: "Original + photocopy", ne: "सक्कल र फोटोकपी")),
                ChecklistDocument(id: "cd4", title: BiText(en: "SEE / Academic Certificate (if available)", ne: "एसईई (SEE) वा शैक्षिक प्रमाणपत्र"), note: BiText(en: "Verifies exact date of birth & English spelling", ne: "जन्ममिति र अंग्रेजी नामको हिज्जे मिलाउन")),
                ChecklistDocument(id: "cd5", title: BiText(en: "Auto-size Photos (3 copies)", ne: "अटो साइज फोटो (३ प्रति)"), note: BiText(en: "Plain white background, both ears visible", ne: "सादा सेतो पृष्ठभूमि, दुवै कान देखिने")),
                ChecklistDocument(id: "cd6", title: BiText(en: "Filled Schedule-1 Application Form", ne: "अनुसूची-१ को भरिएको निवेदन फारम"), note: BiText(en: "Signed & stamped by Ward Chairperson", ne: "वडा अध्यक्षको हस्ताक्षर र छाप सहित")),
                ChecklistDocument(id: "cd7", title: BiText(en: "Migration Certificate (if migrated)", ne: "बसाइँसराइ दर्ता (बसाइँ सरेको भए)"), note: BiText(en: "Required if applying from a new district/ward", ne: "नयाँ जिल्ला वा वडाबाट बनाउने भए अनिवार्य"))
            ],
            steps: [
                BiText(en: "Collect Schedule-1 (Anusuchi-1) form from your local Ward Office or stationery near the ward.", ne: "आफ्नो स्थानीय वडा कार्यालय वा नजिकको स्टेशनरीबाट अनुसूची-१ को फारम लिनुहोस्।"),
                BiText(en: "Fill details accurately in Nepali and English, paste your auto-size photo, and get Ward Chairperson's signature and official stamp across the photo.", ne: "नेपाली र अंग्रेजी दुवैमा विवरण सही भर्नुहोस्, फोटो टाँस्नुहोस् र वडा अध्यक्षको हस्ताक्षर तथा फोटोमा आधा पर्ने गरी छाप लगाउनुहोस्।"),
                BiText(en: "Visit the District Administration Office (DAO) / ADO with your father, mother, or close blood relative (Sanakhat witness) carrying their original citizenship.", ne: "सनाखतका लागि बुबा, आमा वा नजिकको नातेदारलाई सक्कल नागरिकता सहित लिएर जिल्ला वा इलाका प्रशासन कार्यालय जानुहोस्।"),
                BiText(en: "Submit the file at the Citizenship Verification Desk, attach a NPR 10 revenue stamp, and complete Sanakhat (identity verification) before the officer.", ne: "नागरिकता फाँटमा फाइल पेश गर्नुहोस्, रु. १० को टिकट टाँस्नुहोस् र अधिकृत समक्ष सनाखत गराउनुहोस्।"),
                BiText(en: "Wait for computer entry (CIMS), verify every letter of your name & DOB on the preview screen, then collect your laminated citizenship card.", ne: "कम्प्युटर इन्ट्री (CIMS) पछि स्क्रिनमा नाम र जन्ममिति रुजु गर्नुहोस् र छापिएको नागरिकता प्रमाणपत्र बुझ्नुहोस्।")
            ],
            mistakes: [
                BiText(en: "Mismatch between Birth Certificate DOB, SEE marksheet DOB, and English spelling—this later blocks e-Passport and NOC.", ne: "जन्मदर्ता, SEE प्रमाणपत्र र फारममा जन्ममिति वा अंग्रेजी हिज्जे फरक पर्दा पछि राहदानी र NOC मा समस्या आउँछ।"),
                BiText(en: "Forgetting to bring a blood relative (father/mother/brother) with their original citizenship for Sanakhat.", ne: "सनाखतका लागि बुबा, आमा वा दाजुभाइलाई सक्कल नागरिकता सहित नलैजाँदा फाइल रोकिन्छ।"),
                BiText(en: "Ward stamp missing on the photo or unclear/dark photo background.", ne: "फोटोमा वडा कार्यालयको छाप नपर्नु वा फोटोको पृष्ठभूमि धमिलो हुनु।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "Ministry of Home Affairs (MoHA)", ne: "गृह मन्त्रालय (MoHA)"), url: "https://moha.gov.np"),
                OfficialPortal(label: BiText(en: "DAO Kathmandu Official", ne: "जिल्ला प्रशासन कार्यालय काठमाडौं"), url: "https://daokathmandu.moha.gov.np")
            ]
        ),
        GovService(
            id: "citizenship-copy",
            category: .identity,
            iconKey: "copy",
            popular: false,
            title: BiText(en: "Citizenship Copy / Replacement", ne: "नागरिकता प्रतिलिपि र संशोधन"),
            subtitle: BiText(en: "Lost, damaged, or details update", ne: "हराएको, च्यातिएको वा विवरण सच्याउने"),
            summary: BiText(en: "How to get a duplicate (Pratilipi) Nepali citizenship if lost, torn, or unreadable, or to update surname/address after marriage or migration.", ne: "नागरिकता हराएमा, च्यातिएमा, अक्षर नबुझिने भएमा वा विवाह/बसाइँसराइ पछि विवरण अद्यावधिक गर्न प्रतिलिपि लिने प्रक्रिया।"),
            office: BiText(en: "Ward Office (Recommendation) → Original Issuing DAO (or current district DAO after migration)", ne: "वडा कार्यालय (सिफारिस) → नागरिकता जारी भएको जि.प्र.का. (वा बसाइँसराइ गरेको नयाँ जिल्लाको जि.प्र.का.)"),
            fee: BiText(en: "NPR 10 revenue stamp at DAO + Ward fee (NPR 0–200)", ne: "रु. १० को हुलाक टिकट + वडा सिफारिस शुल्क (रु. ०–२००)"),
            timeline: BiText(en: "Same day to 2 working days (up to 7 days if inter-district record verification needed)", ne: "सोही दिन देखि २ कार्यदिन (अन्य जिल्लाबाट अभिलेख मगाउनु परेमा ७ दिन सम्म)"),
            documents: [
                ChecklistDocument(id: "cc1", title: BiText(en: "Ward Recommendation for Pratilipi", ne: "प्रतिलिपिको लागि वडा सिफारिस"), note: BiText(en: "Signed by Ward Chairperson", ne: "वडा अध्यक्षको सिफारिस र छाप")),
                ChecklistDocument(id: "cc2", title: BiText(en: "Old Citizenship / Photocopy / Number", ne: "पुरानो नागरिकता वा फोटोकपी / नम्बर"), note: BiText(en: "Original if damaged; copy or number if lost", ne: "च्यातिएको भए सक्कल, हराएको भए फोटोकपी वा नम्बर")),
                ChecklistDocument(id: "cc3", title: BiText(en: "Auto-size Photos (2–3 copies)", ne: "अटो साइज फोटो (२–३ प्रति)"), note: BiText(en: "Plain white background", ne: "सादा सेतो पृष्ठभूमि")),
                ChecklistDocument(id: "cc4", title: BiText(en: "NPR 10 Revenue Stamp", ne: "रु. १० को हुलाक टिकट"), note: BiText(en: "Available at DAO premises", ne: "जि.प्र.का. परिसरमै पाइन्छ")),
                ChecklistDocument(id: "cc5", title: BiText(en: "Marriage / Migration Certificate (if updating)", ne: "विवाह वा बसाइँसराइ दर्ता (विवरण सच्याउने भए)"), note: BiText(en: "Original + photocopy", ne: "सक्कल र फोटोकपी")),
                ChecklistDocument(id: "cc6", title: BiText(en: "Police Lost Report (if required by DAO)", ne: "प्रहरी हराएको रिपोर्ट (आवश्यक परेमा)"), note: BiText(en: "Some DAOs ask for lost report if no copy exists", ne: "कुनै जि.प्र.का. मा फोटोकपी नहुँदा मागिन्छ"))
            ],
            steps: [
                BiText(en: "Obtain Pratilipi recommendation from your Ward Office with photo stamped.", ne: "वडा कार्यालयबाट फोटोमा छाप सहित नागरिकता प्रतिलिपिको सिफारिस लिनुहोस्।"),
                BiText(en: "Visit the issuing DAO's Pratilipi / Record Verification counter with NPR 10 stamp.", ne: "जारी गर्ने जि.प्र.का. को प्रतिलिपि तथा अभिलेख (ढड्डा) फाँटमा रु. १० को टिकट सहित जानुहोस्।"),
                BiText(en: "Record clerk verifies your original ledger (Dhadda) and CIMS digital record.", ne: "अभिलेख फाँटका कर्मचारीले पुरानो ढड्डा र CIMS डिजिटल रेकर्ड भिडाउनुहुन्छ।"),
                BiText(en: "Check English & Nepali spelling carefully before final printing and sign the register.", ne: "अन्तिम छपाइ अगाडि नेपाली र अंग्रेजी हिज्जे राम्ररी जाँच गरी रजिस्टरमा हस्ताक्षर गर्नुहोस्।"),
                BiText(en: "Collect your updated Pratilipi Citizenship card.", ne: "नयाँ प्रतिलिपि नागरिकता प्रमाणपत्र प्राप्त गर्नुहोस्।")
            ],
            mistakes: [
                BiText(en: "Not knowing your exact Citizenship Number or issue date when the card is lost—keep a photo of your citizenship safe.", ne: "नागरिकता हराउँदा नम्बर र जारी मिति थाहा नहुँदा ढड्डा खोज्न धेरै समय लाग्छ।"),
                BiText(en: "Applying at a new district without bringing the official Migration (Basaisarai) certificate.", ne: "बसाइँसराइ दर्ता प्रमाणपत्र बिना अर्को जिल्लाबाट प्रतिलिपि लिन खोज्दा अस्वीकृत हुन्छ।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "Ministry of Home Affairs (MoHA)", ne: "गृह मन्त्रालय (MoHA)"), url: "https://moha.gov.np")
            ]
        ),
        GovService(
            id: "citizenship-marital",
            category: .identity,
            iconKey: "family",
            popular: false,
            title: BiText(en: "Marital Naturalized Citizenship", ne: "वैवाहिक अङ्गीकृत नागरिकता"),
            subtitle: BiText(en: "For foreign spouse married to a Nepali citizen", ne: "नेपाली नागरिकसँग विवाह गर्ने विदेशी महिलाका लागि"),
            summary: BiText(en: "Procedure for a foreign woman married to a Nepali citizen to obtain Marital Naturalized Citizenship (Baihahik Angikrit Nagarikta) at the DAO.", ne: "नेपाली नागरिकसँग कानुनी विवाह गरेकी विदेशी महिलाले वैवाहिक अङ्गीकृत नेपाली नागरिकता प्राप्त गर्ने प्रक्रिया।"),
            office: BiText(en: "Local Ward Office → District Administration Office (DAO)", ne: "स्थानीय वडा कार्यालय → जिल्ला प्रशासन कार्यालय (जि.प्र.का.)"),
            fee: BiText(en: "NPR 10 revenue stamp at DAO + Ward fee", ne: "रु. १० को हुलाक टिकट + वडा सिफारिस शुल्क"),
            timeline: BiText(en: "3 to 7 working days", ne: "३ देखि ७ कार्यदिन"),
            documents: [
                ChecklistDocument(id: "cm1", title: BiText(en: "Marriage Registration Certificate", ne: "विवाह दर्ता प्रमाणपत्र"), note: BiText(en: "Issued by local Ward Office (Original + copy)", ne: "वडा कार्यालयबाट जारी (सक्कल र फोटोकपी)")),
                ChecklistDocument(id: "cm2", title: BiText(en: "Husband's Nepali Citizenship", ne: "पतिको नेपाली नागरिकता"), note: BiText(en: "Original + photocopy (Husband must attend for Sanakhat)", ne: "सक्कल र फोटोकपी (पति सनाखतका लागि उपस्थित हुनुपर्ने)")),
                ChecklistDocument(id: "cm3", title: BiText(en: "Proof of Renunciation Process of Foreign Citizenship", ne: "विदेशी नागरिकता परित्याग कारबाही चलाएको निस्सा"), note: BiText(en: "Application/receipt submitted to foreign embassy/authority", ne: "विदेशी दूतावास वा निकायमा नागरिकता त्याग्न निवेदन दिएको निस्सा")),
                ChecklistDocument(id: "cm4", title: BiText(en: "Schedule-7 Application Form", ne: "अनुसूची-७ को भरिएको फारम"), note: BiText(en: "Recommended and stamped by Ward Office", ne: "वडा कार्यालयको सिफारिस र छाप सहित")),
                ChecklistDocument(id: "cm5", title: BiText(en: "Foreign Passport / ID Copy", ne: "विदेशी राहदानी वा परिचयपत्रको प्रतिलिपि"), note: BiText(en: "For identity & name cross-check", ne: "पहिचान र नाम रुजु गर्न")),
                ChecklistDocument(id: "cm6", title: BiText(en: "Auto-size Photos (3 copies)", ne: "अटो साइज फोटो (३ प्रति)"), note: BiText(en: "Plain white background", ne: "सादा सेतो पृष्ठभूमि"))
            ],
            steps: [
                BiText(en: "Register your marriage at the husband's local Ward Office first.", ne: "पहिले पतिको स्थानीय वडा कार्यालयमा विवाह दर्ता गराउनुहोस्।"),
                BiText(en: "Initiate renunciation of foreign citizenship at the concerned embassy/authority and obtain the official proof/receipt.", ne: "सम्बन्धित देशको दूतावास वा निकायमा विदेशी नागरिकता परित्यागको प्रक्रिया सुरु गरी आधिकारिक निस्सा लिनुहोस्।"),
                BiText(en: "Fill Schedule-7 form and get Ward Office recommendation.", ne: "अनुसूची-७ फारम भरी वडा कार्यालयको सिफारिस लिनुहोस्।"),
                BiText(en: "Visit DAO with husband (carrying original citizenship) for Sanakhat and officer interview.", ne: "पतिलाई सक्कल नागरिकता सहित लिएर जि.प्र.का. मा सनाखत र अधिकृत समक्ष पेश हुनुहोस्।"),
                BiText(en: "After approval by Chief District Officer (CDO), collect your citizenship certificate.", ne: "प्रमुख जिल्ला अधिकारी (CDO) को स्वीकृति पछि नागरिकता प्रमाणपत्र बुझ्नुहोस्।")
            ],
            mistakes: [
                BiText(en: "Missing official proof that foreign citizenship renunciation process has been initiated.", ne: "विदेशी नागरिकता परित्यागको कारबाही चलाएको आधिकारिक निस्सा नहुँदा निवेदन दर्ता हुँदैन।"),
                BiText(en: "Husband not present in person for Sanakhat at DAO.", ne: "पति स्वयं सनाखतका लागि उपस्थित नहुँदा प्रक्रिया अघि बढ्दैन।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "Ministry of Home Affairs (MoHA)", ne: "गृह मन्त्रालय (MoHA)"), url: "https://moha.gov.np")
            ]
        ),
        GovService(
            id: "national-id",
            category: .identity,
            iconKey: "fingerprint",
            popular: true,
            title: BiText(en: "National ID Card (NID)", ne: "राष्ट्रिय परिचयपत्र (NID)"),
            subtitle: BiText(en: "Pre-enrollment, biometrics & NIN number", ne: "अनलाइन फारम, बायोमेट्रिक्स र परिचयपत्र नम्बर"),
            summary: BiText(en: "Mandatory for e-Passport, bank KYC, and government services. Learn how to pre-enroll online, book biometrics, and receive your NIN instantly.", ne: "विद्युतीय राहदानी, बैंक KYC र सरकारी सेवाका लागि अनिवार्य राष्ट्रिय परिचयपत्रको अनलाइन फारम र बायोमेट्रिक्स प्रक्रिया।"),
            office: BiText(en: "Online Pre-enrollment → DAO / National ID Station / Narayanhiti / Selected Ward Offices", ne: "अनलाइन प्रि-इनरोलमेन्ट → जि.प्र.का. / राष्ट्रिय परिचयपत्र स्टेशन / नारायणहिटी / तोकिएका वडा कार्यालय"),
            fee: BiText(en: "Free (NPR 0) for first issuance; NPR 500 for lost/reprint", ne: "पहिलो पटक नि:शुल्क (रु. ०); हराएर पुनः छाप्दा रु. ५००"),
            timeline: BiText(en: "NIN slip issued immediately after biometrics; smart card takes 1–6 months", ne: "बायोमेट्रिक्स पछि तुरुन्तै NIN नम्बर (रसिद) पाइन्छ; स्मार्ट कार्ड आउन १–६ महिना लाग्छ"),
            documents: [
                ChecklistDocument(id: "nid1", title: BiText(en: "Original Nepali Citizenship", ne: "सक्कल नेपाली नागरिकता"), note: BiText(en: "Must be clearly readable (Pratilipi first if blurred)", ne: "अक्षर स्पष्ट बुझिने सक्कल (नबुझिए पहिले प्रतिलिपि लिनुहोस्)")),
                ChecklistDocument(id: "nid2", title: BiText(en: "Online Pre-Enrollment Barcode Printout", ne: "अनलाइन फारमको बारकोड प्रिन्ट"), note: BiText(en: "Printed from enrollment.donidcr.gov.np", ne: "enrollment.donidcr.gov.np बाट प्रिन्ट गरिएको")),
                ChecklistDocument(id: "nid3", title: BiText(en: "Marriage Certificate (if married)", ne: "विवाह दर्ता (विवाहित भएमा)"), note: BiText(en: "Required if spouse name isn't on citizenship", ne: "नागरिकतामा पति/पत्नीको नाम नभए अनिवार्य")),
                ChecklistDocument(id: "nid4", title: BiText(en: "Migration Certificate (if applicable)", ne: "बसाइँसराइ दर्ता (बसाइँ सरेको भए)"), note: BiText(en: "Original for address verification", ne: "ठेगाना रुजुका लागि सक्कल")),
                ChecklistDocument(id: "nid5", title: BiText(en: "Active Nepali Mobile Number", ne: "चालु नेपाली मोबाइल नम्बर"), note: BiText(en: "For OTP & SMS status alerts", ne: "OTP र कार्ड तयार भएको SMS पाउन"))
            ],
            steps: [
                BiText(en: "Visit enrollment.donidcr.gov.np and choose 'Login for Individual' using your Nepali mobile number + OTP.", ne: "enrollment.donidcr.gov.np मा गई आफ्नो मोबाइल नम्बर र OTP बाट 'Login for Individual' खोल्नुहोस्।"),
                BiText(en: "Enter Citizenship details, parents' names, and permanent/temporary address accurately in both English & Nepali.", ne: "नागरिकता विवरण, आमाबुबाको नाम र ठेगाना नेपाली र अंग्रेजी दुवैमा शुद्ध भर्नुहोस्।"),
                BiText(en: "Select your nearest appointment station (DAO/Station), pick an available date, and download/print the PDF with barcode.", ne: "नजिकको स्टेशन (जि.प्र.का. वा केन्द्र) र मिति छानी बारकोड सहितको PDF प्रिन्ट गर्नुहोस्।"),
                BiText(en: "Visit the station on your appointment date with original citizenship for live photo, 10 fingerprints, and iris scan.", ne: "तोकिएको मितिमा सक्कल नागरिकता र प्रिन्ट फारम लिई फोटो, १० औंलाको छाप र आँखाको बायोमेट्रिक्स दिनुहोस्।"),
                BiText(en: "Collect your printed NIN slip (10-digit National Identity Number) — you can use this NIN immediately for e-Passport.", ne: "१० अंकको राष्ट्रिय परिचयपत्र नम्बर (NIN) भएको रसिद बुझ्नुहोस् — यो नम्बर तुरुन्तै राहदानीमा प्रयोग गर्न मिल्छ।")
            ],
            mistakes: [
                BiText(en: "Entering wrong citizenship issue district or date (BS vs AD) in the online form.", ne: "अनलाइन फारममा नागरिकता जारी जिल्ला वा मिति (वि.सं. र ई.सं.) फरक भर्नु।"),
                BiText(en: "Going for biometrics with a torn or unreadable citizenship without taking Pratilipi first.", ne: "अक्षर नबुझिने वा च्यातिएको नागरिकता लिएर जाँदा बायोमेट्रिक्स अस्वीकृत हुन्छ।"),
                BiText(en: "Wearing heavy glasses or contact lenses during iris scan.", ne: "आँखाको स्क्यान गर्दा चस्मा वा कन्ट्याक्ट लेन्स नहटाउनु।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "NID Pre-Enrollment Portal", ne: "राष्ट्रिय परिचयपत्र अनलाइन पोर्टल"), url: "https://enrollment.donidcr.gov.np"),
                OfficialPortal(label: BiText(en: "Dept. of National ID (DoNIDCR)", ne: "राष्ट्रिय परिचयपत्र तथा पञ्जीकरण विभाग"), url: "https://donidcr.gov.np")
            ]
        ),
        GovService(
            id: "epassport",
            category: .travel,
            iconKey: "passport",
            popular: true,
            title: BiText(en: "e-Passport (Normal & Urgent)", ne: "विद्युतीय राहदानी (साधारण र द्रुत)"),
            subtitle: BiText(en: "34/66 pages via DAO or Tripureshwor", ne: "जि.प्र.का. वा राहदानी विभाग त्रिपुरेश्वरबाट"),
            summary: BiText(en: "Complete step-by-step guide for Nepal's biometric e-Passport: online slot booking, NID verification, Normal (DAO) vs Urgent (Department of Passports, Tripureshwor) fees.", ne: "नेपालको विद्युतीय राहदानी (e-Passport) को अनलाइन मिति बुकिङ, राष्ट्रिय परिचयपत्र रुजु, र साधारण (जि.प्र.का.) तथा द्रुत सेवा (त्रिपुरेश्वर) को सम्पूर्ण जानकारी।"),
            office: BiText(en: "Normal: District Administration Office (DAO) | Urgent: Department of Passports, Tripureshwor, Kathmandu", ne: "साधारण: जिल्ला प्रशासन कार्यालय (जि.प्र.का.) | द्रुत सेवा: राहदानी विभाग, त्रिपुरेश्वर, काठमाडौं"),
            fee: BiText(en: "Normal (DAO): NPR 5,000 (34 pages) / NPR 10,000 (66 pages) | Urgent (Tripureshwor): NPR 12,000 (34p) / NPR 20,000 (66p) | Lost/Damaged: Double fee", ne: "साधारण (जि.प्र.का.): रु. ५,००० (३४ पाना) / रु. १०,००० (६६ पाना) | द्रुत (त्रिपुरेश्वर): रु. १२,००० (३४ पाना) / रु. २०,००० (६६ पाना) | हराएमा: दोब्बर दस्तुर"),
            timeline: BiText(en: "Urgent (Tripureshwor): 2–3 working days | Normal (DAO): 7–15 working days", ne: "द्रुत सेवा (त्रिपुरेश्वर): २–३ कार्यदिन | साधारण (जि.प्र.का.): ७–१५ कार्यदिन"),
            documents: [
                ChecklistDocument(id: "ep1", title: BiText(en: "Original Nepali Citizenship", ne: "सक्कल नेपाली नागरिकता"), note: BiText(en: "Must be clearly readable + 1 photocopy", ne: "स्पष्ट बुझिने सक्कल र १ प्रति फोटोकपी")),
                ChecklistDocument(id: "ep2", title: BiText(en: "National ID Number (NIN) Slip", ne: "राष्ट्रिय परिचयपत्र नम्बर (NIN)"), note: BiText(en: "Mandatory for applicants aged 16+", ne: "१६ वर्ष माथिका लागि अनिवार्य")),
                ChecklistDocument(id: "ep3", title: BiText(en: "Online Pre-Enrollment Barcode Form", ne: "अनलाइन फारमको बारकोड प्रिन्ट"), note: BiText(en: "Booked via emrtds.nepalpassport.gov.np", ne: "emrtds.nepalpassport.gov.np बाट बुकिङ गरिएको")),
                ChecklistDocument(id: "ep4", title: BiText(en: "Old MRP / e-Passport (for renewal)", ne: "पुरानो राहदानी (नवीकरणको लागि)"), note: BiText(en: "Original old passport must be presented", ne: "नवीकरण गर्दा पुरानो सक्कल राहदानी अनिवार्य")),
                ChecklistDocument(id: "ep5", title: BiText(en: "Payment Voucher / ConnectIPS Receipt", ne: "राजस्व तिरेको भौचर वा ConnectIPS रसिद"), note: BiText(en: "Paid via Rastriya Banijya Bank / Global IME / Nagarik App", ne: "बैंक भौचर वा अनलाइन भुक्तानी रसिद")),
                ChecklistDocument(id: "ep6", title: BiText(en: "Minor's Nabalak Parichayapatra (under 16)", ne: "नाबालक परिचयपत्र (१६ वर्ष मुनिका लागि)"), note: BiText(en: "Plus parents' citizenship & presence", ne: "र आमाबुबाको नागरिकता सहित उपस्थिति"))
            ],
            steps: [
                BiText(en: "First obtain your National ID Number (NIN) — e-Passport online form verifies NIN automatically.", ne: "पहिले राष्ट्रिय परिचयपत्र नम्बर (NIN) लिनुहोस् — अनलाइन फारमले NIN स्वत: रुजु गर्छ।"),
                BiText(en: "Visit emrtds.nepalpassport.gov.np and select First Issuance or Renewal, then choose DAO (Normal) or Department of Passports Tripureshwor (Urgent).", ne: "emrtds.nepalpassport.gov.np मा गई नयाँ वा नवीकरण छान्नुहोस् र जि.प्र.का. (साधारण) वा त्रिपुरेश्वर (द्रुत) छान्नुहोस्।"),
                BiText(en: "Book an appointment date & time slot (new slots typically open in the morning/afternoon on working days), upload required scans, and download the PDF form.", ne: "उपलब्ध मिति र समय छानी कागजात अपलोड गर्नुहोस् र बारकोड सहितको PDF प्रिन्ट गर्नुहोस्।"),
                BiText(en: "Pay the government revenue fee via ConnectIPS, eSewa/Khalti (where enabled), or bank counter voucher.", ne: "तोकिएको राजस्व शुल्क ConnectIPS वा बैंक काउन्टर मार्फत बुझाउनुहोस्।"),
                BiText(en: "Appear at the chosen office on your exact appointment slot with originals for live photo & biometrics (no paper photo needed).", ne: "तोकिएको मितिमा सक्कल कागजात सहित उपस्थित भई लाइभ फोटो र बायोमेट्रिक्स दिनुहोस् (कागजी फोटो चाहिँदैन)।"),
                BiText(en: "Wait for SMS notification ('Ready for Collection') and pick up your e-Passport with your receipt & original citizenship.", ne: "तयार भएको SMS आएपछि रसिद र सक्कल नागरिकता लिएर राहदानी बुझ्नुहोस्।")
            ],
            mistakes: [
                BiText(en: "Spelling difference between Citizenship English name, NIN record, and old passport—causes verification hold.", ne: "नागरिकता, NIN र पुरानो राहदानीमा अंग्रेजी हिज्जे फरक पर्दा राहदानी रोकिन्छ।"),
                BiText(en: "Wearing white/light clothes or jewelry for the live biometric photo—wear dark/collared clothing.", ne: "लाइभ फोटो खिच्दा सेतो कपडा लगाउँदा फोटो अस्वीकृत हुन सक्छ — गाढा रङको कपडा लगाउनुहोस्।"),
                BiText(en: "Missing the exact appointment date—slots expire and must be rebooked.", ne: "तोकिएको मिति छुटाएमा पुनः नयाँ मिति बुकिङ गर्नुपर्छ।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "e-Passport Online Pre-Enrollment", ne: "विद्युतीय राहदानी अनलाइन फारम"), url: "https://emrtds.nepalpassport.gov.np"),
                OfficialPortal(label: BiText(en: "Department of Passports", ne: "राहदानी विभाग, त्रिपुरेश्वर"), url: "https://nepalpassport.gov.np")
            ]
        ),
        GovService(
            id: "pan-card",
            category: .taxBiz,
            iconKey: "tax",
            popular: true,
            title: BiText(en: "PAN Card (Personal & Business)", ne: "स्थायी लेखा नम्बर (PAN कार्ड)"),
            subtitle: BiText(en: "Instant Personal PAN via Nagarik App & IRD", ne: "नागरिक एप र आन्तरिक राजस्व विभाग (IRD)"),
            summary: BiText(en: "Get a free Personal PAN (P-PAN) in minutes via Nagarik App or IRD portal, or register a Business PAN (B-PAN) for your company/firm.", ne: "नागरिक एप वा आन्तरिक राजस्व विभाग (IRD) को पोर्टलबाट नि:शुल्क व्यक्तिगत प्यान (P-PAN) र व्यवसायिक प्यान (B-PAN) लिने प्रक्रिया।"),
            office: BiText(en: "Personal PAN: Nagarik App (100% Online) or Inland Revenue Office (IRO) | Business PAN: IRD Portal + Concerned IRO", ne: "व्यक्तिगत प्यान: नागरिक एप (अनलाइन) वा आन्तरिक राजस्व कार्यालय | व्यवसायिक प्यान: IRD पोर्टल + आन्तरिक राजस्व कार्यालय"),
            fee: BiText(en: "Completely Free (NPR 0)", ne: "पूर्ण रूपमा नि:शुल्क (रु. ०)"),
            timeline: BiText(en: "Personal PAN via Nagarik App: Instant (5 mins) | Office/Business PAN: Same day", ne: "नागरिक एपबाट व्यक्तिगत प्यान: तुरुन्तै (५ मिनेट) | कार्यालय/व्यवसायिक प्यान: सोही दिन"),
            documents: [
                ChecklistDocument(id: "pan1", title: BiText(en: "Original Nepali Citizenship", ne: "सक्कल नेपाली नागरिकता"), note: BiText(en: "Required for both P-PAN and B-PAN", ne: "व्यक्तिगत र व्यवसायिक दुवैका लागि अनिवार्य")),
                ChecklistDocument(id: "pan2", title: BiText(en: "SIM Registered in Your Own Name", ne: "आफ्नै नाममा दर्ता भएको सिम कार्ड"), note: BiText(en: "Needed for instant Nagarik App PAN", ne: "नागरिक एपबाट प्यान लिन अनिवार्य")),
                ChecklistDocument(id: "pan3", title: BiText(en: "Passport-size Photo (2 copies)", ne: "पासपोर्ट साइज फोटो (२ प्रति)"), note: BiText(en: "Only if visiting IRO in person", ne: "कार्यालयमा जाँदा मात्र चाहिन्छ")),
                ChecklistDocument(id: "pan4", title: BiText(en: "Company/Firm Registration Certificate (B-PAN)", ne: "कम्पनी वा फर्म दर्ता प्रमाणपत्र (B-PAN)"), note: BiText(en: "OCR / Gharelu / Ward business certificate", ne: "OCR, घरेलु वा वडा व्यवसाय दर्ता प्रमाणपत्र")),
                ChecklistDocument(id: "pan5", title: BiText(en: "Office Rent Agreement & Location Map (B-PAN)", ne: "घरबहाल सम्झौता र नक्सा (B-PAN)"), note: BiText(en: "Showing business address & landlord citizenship copy", ne: "व्यवसायको ठेगाना र घरधनीको नागरिकता प्रतिलिपि सहित")),
                ChecklistDocument(id: "pan6", title: BiText(en: "IRD Submission Number Printout", ne: "IRD सबमिसन नम्बर प्रिन्ट"), note: BiText(en: "Generated from taxpayerportal.ird.gov.np", ne: "taxpayerportal.ird.gov.np बाट प्राप्त"))
            ],
            steps: [
                BiText(en: "Fastest for Personal PAN: Open Nagarik App, verify your Citizenship, tap 'PAN', select your nearest IRO, and generate your digital PAN instantly.", ne: "व्यक्तिगत प्यानको छिटो तरिका: नागरिक एप खोली नागरिकता प्रमाणित गर्नुहोस्, 'PAN' मा थिची नजिकको राजस्व कार्यालय छान्नुहोस् — तुरुन्तै प्यान नम्बर बन्छ।"),
                BiText(en: "Via IRD Web Portal: Visit taxpayerportal.ird.gov.np → Registration → Application for Registration (PAN).", ne: "वेब पोर्टलबाट: taxpayerportal.ird.gov.np मा गई 'Registration' → 'Application for Registration' खोल्नुहोस्।"),
                BiText(en: "Save your 12-digit Submission Number, fill personal/business details, upload photo & documents, and submit.", ne: "१२ अंकको सबमिसन नम्बर सुरक्षित राख्नुहोस्, विवरण र कागजात अपलोड गरी सबमिट गर्नुहोस्।"),
                BiText(en: "For Business PAN (or printed card), visit your selected Inland Revenue Office (IRO) with submission number & originals.", ne: "व्यवसायिक प्यान वा प्रिन्ट कार्डका लागि सबमिसन नम्बर र सक्कल कागजात सहित तोकिएको आन्तरिक राजस्व कार्यालय जानुहोस्।"),
                BiText(en: "Collect your printed PAN certificate (note: once issued, file annual/periodic tax returns on time for B-PAN).", ne: "प्यान प्रमाणपत्र बुझ्नुहोस् (व्यवसायिक प्यान लिएपछि समयमै कर विवरण बुझाउनुहोला)।")
            ],
            mistakes: [
                BiText(en: "Trying to open Nagarik App with a SIM card registered under someone else's citizenship.", ne: "अर्काको नाममा रहेको सिम कार्डबाट नागरिक एपमा प्यान लिन खोज्दा अस्वीकृत हुन्छ।"),
                BiText(en: "Forgetting to note down the 12-digit IRD Submission Number before closing the browser.", ne: "ब्राउजर बन्द गर्नुअघि १२ अंकको सबमिसन नम्बर टिप्न बिर्सनु।"),
                BiText(en: "Confusing Personal PAN with Business PAN—never register a Business PAN unless you actually run a business, as it requires tax filings.", ne: "व्यवसाय नगरी व्यवसायिक प्यान लिँदा वार्षिक कर विवरण बुझाउनु पर्ने झन्झट हुन्छ।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "IRD Taxpayer Portal", ne: "आन्तरिक राजस्व विभाग पोर्टल"), url: "https://taxpayerportal.ird.gov.np"),
                OfficialPortal(label: BiText(en: "Nagarik App Official", ne: "नागरिक एप"), url: "https://nagarikapp.gov.np")
            ]
        ),
        GovService(
            id: "driving-licence",
            category: .taxBiz,
            iconKey: "car",
            popular: true,
            title: BiText(en: "Driving Licence (New, Renewal & Add)", ne: "सवारी चालक अनुमतिपत्र (लाइसेन्स)"),
            subtitle: BiText(en: "Online form, biometrics, Likhit & Trial", ne: "अनलाइन फारम, बायोमेट्रिक्स, लिखित र ट्रायल"),
            summary: BiText(en: "End-to-end guide for Nepal Driving Licence (Categories A, K, B, etc.): online application on DoTM, medical & biometrics, 70% pass-mark Likhit & Trial, renewal, and category addition.", ne: "नेपालमा नयाँ सवारी चालक अनुमतिपत्र (वर्ग A, K, B आदि), नवीकरण र वर्ग थपको अनलाइन फारम, मेडिकल, बायोमेट्रिक्स, लिखित र ट्रायलको पूर्ण प्रक्रिया।"),
            office: BiText(en: "Online (applydlnew.dotm.gov.np) → Transport Management Office (Yatayat Karyalaya: Ekantakuna, Chabahil, Radhe Radhe, Gurjudhara, or Provincial Offices)", ne: "अनलाइन (applydlnew.dotm.gov.np) → यातायात व्यवस्था कार्यालय (एकान्तकुना, चाबहिल, राधेराधे, गुर्जुधारा वा प्रादेशिक कार्यालय)"),
            fee: BiText(en: "Application & Trial Fee: NPR 500 | Smart Card Licence Fee (after passing): NPR 1,500 (Bike/Scooter A/K) or NPR 2,000 (Car B) | Renewal: NPR 1,500–2,000", ne: "फारम र ट्रायल शुल्क: रु. ५०० | पास भएपछि राजस्व: रु. १,५०० (मोटरसाइकल/स्कुटर A/K) वा रु. २,००० (कार B) | नवीकरण: रु. १,५००–२,०००"),
            timeline: BiText(en: "Biometrics → Likhit → Trial takes 3–10 days; temporary QR/Nagarik App licence issued immediately after paying revenue; Smart Card print takes months", ne: "बायोमेट्रिक्स → लिखित → ट्रायल ३–१० दिन; राजस्व तिरेपछि रसिद र नागरिक एपमा तुरुन्तै डिजिटल लाइसेन्स देखिन्छ"),
            documents: [
                ChecklistDocument(id: "dl1", title: BiText(en: "Original Nepali Citizenship + Copy", ne: "सक्कल नेपाली नागरिकता र फोटोकपी"), note: BiText(en: "Must be 16+ for A/K, 18+ for B", ne: "A/K का लागि १६+ वर्ष, B का लागि १८+ वर्ष")),
                ChecklistDocument(id: "dl2", title: BiText(en: "Online Application Printout", ne: "अनलाइन फारमको प्रिन्ट प्रति"), note: BiText(en: "With visit date & reference number", ne: "भिजिट मिति र रिफरेन्स नम्बर सहित")),
                ChecklistDocument(id: "dl3", title: BiText(en: "Blood Group Report", ne: "रक्त समूह (Blood Group) रिपोर्ट"), note: BiText(en: "From any certified lab/clinic", ne: "कुनै पनि मान्यताप्राप्त ल्याबको रिपोर्ट")),
                ChecklistDocument(id: "dl4", title: BiText(en: "Medical & Color-Vision Test Slip", ne: "स्वास्थ्य तथा आँखा जाँच (मेडिकल)"), note: BiText(en: "Done at Transport Office medical desk", ne: "यातायात कार्यालयकै मेडिकल डेस्कमा हुन्छ")),
                ChecklistDocument(id: "dl5", title: BiText(en: "Existing Licence (for Renewal / Add Category)", ne: "पुरानो लाइसेन्स (नवीकरण / वर्ग थपका लागि)"), note: BiText(en: "Original smart card or digital record", ne: "सक्कल कार्ड वा डिजिटल विवरण"))
            ],
            steps: [
                BiText(en: "Register on applydlnew.dotm.gov.np using your Citizenship & mobile number, select New / Renewal / Add Category, choose your Transport Office and visit date.", ne: "applydlnew.dotm.gov.np मा नागरिकता र मोबाइल नम्बरबाट दर्ता गरी नयाँ/नवीकरण/वर्ग थप र यातायात कार्यालय तथा मिति छान्नुहोस्।"),
                BiText(en: "Visit the Transport Office on your scheduled date for document verification, medical/eye test, biometric photo & fingerprints, and pay NPR 500.", ne: "तोकिएको मितिमा यातायात कार्यालय गई कागजात रुजु, मेडिकल/आँखा जाँच, बायोमेट्रिक्स र रु. ५०० शुल्क बुझाउनुहोस्।"),
                BiText(en: "Appear for the Written Exam (Likhit) — 25 objective questions (pass mark varies by province, typically 70–80% / 16–20 correct).", ne: "लिखित परीक्षा (Likhit) दिनुहोस् — २५ वस्तुगत प्रश्नमध्ये तोकिएको उत्तीर्णाङ्क ल्याउनुपर्छ।"),
                BiText(en: "After passing Likhit, appear at the designated Trial Center for the Practical Trial (70-point grading system in most provinces; 3 attempts allowed within 90 days).", ne: "लिखित पास गरेपछि ट्रायल सेन्टरमा प्रयोगात्मक परीक्षा (७० अंक प्रणाली, ९० दिनभित्र ३ पटक मौका) दिनुहोस्।"),
                BiText(en: "After passing Trial, wait 7–10 days for result entry, pay the NPR 1,500–2,000 licence revenue, collect your official receipt, and link your digital licence in Nagarik App.", ne: "ट्रायल पास भएको ७–१० दिनपछि राजस्व तिरी रसिद लिनुहोस् र नागरिक एपमा डिजिटल लाइसेन्स जोड्नुहोस्।")
            ],
            mistakes: [
                BiText(en: "Not checking the trial center vehicle condition or forgetting your original citizenship + pink/white receipt on trial day.", ne: "ट्रायलको दिन सक्कल नागरिकता र रसिद बिर्सँदा परीक्षामा बस्न पाइँदैन।"),
                BiText(en: "Applying for Renewal after 5 years of expiry—if expired over 5 years, the licence is automatically cancelled.", ne: "म्याद नाघेको ५ वर्षपछि नवीकरण हुँदैन — लाइसेन्स स्वतः खारेज हुन्छ।"),
                BiText(en: "Using a different phone number than your Nagarik App SIM, making digital licence linking harder.", ne: "नागरिक एपमा रहेको भन्दा फरक मोबाइल नम्बर प्रयोग गर्दा डिजिटल लाइसेन्स जोड्न समस्या हुन्छ।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "Online Driving Licence Portal (DoTM)", ne: "अनलाइन सवारी चालक अनुमतिपत्र पोर्टल"), url: "https://applydlnew.dotm.gov.np"),
                OfficialPortal(label: BiText(en: "Department of Transport Management", ne: "यातायात व्यवस्था विभाग (DoTM)"), url: "https://dotm.gov.np")
            ]
        ),
        GovService(
            id: "vital-registration",
            category: .wardLand,
            iconKey: "vital",
            popular: true,
            title: BiText(en: "Vital Registration (Birth, Marriage, Migration, Death)", ne: "व्यक्तिगत घटना दर्ता (जन्म, विवाह, बसाइँसराइ, मृत्यु)"),
            subtitle: BiText(en: "Free within 35 days at local Ward Office", ne: "३५ दिनभित्र वडा कार्यालयमा नि:शुल्क दर्ता"),
            summary: BiText(en: "Register Birth (Janma), Marriage (Biwaha), Migration (Basaisarai), Divorce, or Death (Mrityu) at your local Ward Office (with online pre-entry via DoNIDCR).", ne: "स्थानीय वडा कार्यालयबाट जन्म, विवाह, बसाइँसराइ, सम्बन्ध विच्छेद तथा मृत्यु दर्ता प्रमाणपत्र बनाउने पूर्ण प्रक्रिया।"),
            office: BiText(en: "Local Ward Office (Local Registrar / वडा सचिव) — Online pre-application at public.donidcr.gov.np", ne: "स्थानीय वडा कार्यालय (स्थानीय पञ्जिकाधिकारी) — अनलाइन निवेदन: public.donidcr.gov.np"),
            fee: BiText(en: "Within 35 days of event: Free (NPR 0) | After 35 days: Late fee NPR 50–500 (varies by municipality)", ne: "घटना घटेको ३५ दिनभित्र: नि:शुल्क (रु. ०) | ३५ दिनपछि: विलम्ब शुल्क रु. ५०–५०० (स्थानीय तह अनुसार)"),
            timeline: BiText(en: "Same day (typically 30 mins – 2 hours)", ne: "सोही दिन (सामान्यतया ३० मिनेट देखि २ घण्टा)"),
            documents: [
                ChecklistDocument(id: "vr1", title: BiText(en: "Birth: Hospital Birth Slip + Parents' Citizenship & Marriage Cert.", ne: "जन्म दर्ता: अस्पतालको जन्म प्रमाण + आमाबुबाको नागरिकता र विवाह दर्ता"), note: BiText(en: "For home births, Ward witness verification", ne: "घरमै जन्मिएको भए वडाको सर्जमिन/सिफारिस")),
                ChecklistDocument(id: "vr2", title: BiText(en: "Marriage: Husband & Wife Citizenship + Joint Presence + Photos", ne: "विवाह दर्ता: पति-पत्नी दुवैको नागरिकता, उपस्थिति र फोटो"), note: BiText(en: "Both spouses must sign in person", ne: "पति र पत्नी दुवै स्वयं उपस्थित भई हस्ताक्षर गर्नुपर्ने")),
                ChecklistDocument(id: "vr3", title: BiText(en: "Migration: All Family Citizenships + Birth Certs + Land/House Proof", ne: "बसाइँसराइ: सबै सदस्यको नागरिकता/जन्मदर्ता + जग्गाधनी पुर्जा वा घरबहाल"), note: BiText(en: "Take Out-Migration from old ward first, then In-Migration at new ward", ne: "पहिले पुरानो वडाबाट बसाइँसराइ लिएर नयाँ वडामा दर्ता गर्ने")),
                ChecklistDocument(id: "vr4", title: BiText(en: "Death: Deceased's Citizenship + Hospital Death Cert. + Informant Citizenship", ne: "मृत्यु दर्ता: मृतकको नागरिकता + अस्पतालको प्रमाण + सूचकको नागरिकता"), note: BiText(en: "Informant must be family head or close relative", ne: "सूचक परिवारको मुख्य सदस्य वा नजिकको नातेदार हुनुपर्ने")),
                ChecklistDocument(id: "vr5", title: BiText(en: "Online Token Number (optional, saves time)", ne: "अनलाइन टोकन नम्बर (ऐच्छिक, समय बचत हुन्छ)"), note: BiText(en: "Fill at public.donidcr.gov.np before visiting", ne: "public.donidcr.gov.np मा भरेर जाँदा छिटो हुन्छ"))
            ],
            steps: [
                BiText(en: "Optionally pre-fill the event details online at public.donidcr.gov.np and save the 12-digit Token Number.", ne: "चाहेमा public.donidcr.gov.np मा अनलाइन फारम भरी टोकन नम्बर सुरक्षित राख्नुहोस्।"),
                BiText(en: "Visit your Ward Office with the required original documents and photocopies.", ne: "आवश्यक सक्कल कागजात र फोटोकपी सहित स्थानीय वडा कार्यालय जानुहोस्।"),
                BiText(en: "Submit the form/token to the Local Registrar (Ward Secretary / पञ्जिकाधिकारी).", ne: "स्थानीय पञ्जिकाधिकारी (वडा सचिव) समक्ष निवेदन र कागजात पेश गर्नुहोस्।"),
                BiText(en: "Verify Nepali & English spellings, dates (BS & AD), and parents'/spouse names on the computer preview.", ne: "कम्प्युटरमा प्रिन्ट गर्नुअघि नेपाली र अंग्रेजी हिज्जे, जन्ममिति (वि.सं./ई.सं.) र नाम रुजु गर्नुहोस्।"),
                BiText(en: "Collect your official stamped Vital Registration Certificate (always ask for both Nepali & English printout if needed for abroad).", ne: "छाप र हस्ताक्षर सहितको प्रमाणपत्र बुझ्नुहोस् (विदेश जाने कामका लागि अंग्रेजीमा पनि प्रिन्ट माग्नुहोस्)।")
            ],
            mistakes: [
                BiText(en: "Delaying registration past 35 days—incurs fines and extra verification later.", ne: "३५ दिनभित्र दर्ता नगर्दा जरिवाना र थप प्रमाण जुटाउनु पर्छ।"),
                BiText(en: "Not checking English spelling on Birth/Marriage certificates—mismatches cause visa & passport rejections.", ne: "जन्म वा विवाह दर्तामा अंग्रेजी हिज्जे जाँच नगरी लिँदा राहदानी र भिसामा समस्या आउँछ।"),
                BiText(en: "Going for Marriage Registration without both husband and wife present.", ne: "विवाह दर्तामा पति र पत्नी दुवै उपस्थित नहुँदा दर्ता हुँदैन।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "Online Vital Registration (DoNIDCR)", ne: "अनलाइन व्यक्तिगत घटना दर्ता पोर्टल"), url: "https://public.donidcr.gov.np"),
                OfficialPortal(label: BiText(en: "DoNIDCR Official Website", ne: "राष्ट्रिय परिचयपत्र तथा पञ्जीकरण विभाग"), url: "https://donidcr.gov.np")
            ]
        ),
        GovService(
            id: "land-malpot",
            category: .wardLand,
            iconKey: "land",
            popular: true,
            title: BiText(en: "Land Transfer (Malpot), Lalpurja & Napi Map", ne: "मालपोत, जग्गा नामसारी र नापी नक्सा"),
            subtitle: BiText(en: "Rajinama pass, Lalpurja copy & blueprint", ne: "राजीनामा पास, लालपुर्जा प्रतिलिपि र नक्सा"),
            summary: BiText(en: "Complete checklist for buying/selling land (Rajinama/Pass), getting a duplicate Lalpurja, and obtaining a cadastral Napi Map (Blueprint) at Malpot & Napi offices.", ne: "जग्गा खरिद-बिक्री (राजीनामा/पास), हराएको लालपुर्जा प्रतिलिपि र नापी कार्यालयबाट नक्सा (ब्लुप्रिन्ट) निकाल्ने पूर्ण मार्गदर्शन।"),
            office: BiText(en: "Ward Office (Char Killa & Tax Clearance) → Land Revenue Office (Malpot Karyalaya) & Survey Office (Napi Karyalaya)", ne: "वडा कार्यालय (चारकिल्ला र तिरो रसिद) → मालपोत कार्यालय र नापी कार्यालय"),
            fee: BiText(en: "Registration Fee: 2%–5% of valuation (25%–50% discount for female/senior/martyr family buyers!) | Capital Gains Tax: 5% (>5 yrs) or 7.5% (<5 yrs) | Blueprint: NPR 100–300", ne: "रजिस्ट्रेसन दस्तुर: मूल्याङ्कनको २%–५% (महिलाको नाममा २५%–५०% छुट!) | पुँजीगत लाभकर: ५% (५ वर्ष माथि) वा ७.५% (५ वर्ष मुनि) | नक्सा: रु. १००–३००"),
            timeline: BiText(en: "1 to 3 working days (once Ward Char Killa & tax receipt are ready)", ne: "१ देखि ३ कार्यदिन (वडाको चारकिल्ला र तिरो रसिद तयार भएपछि)"),
            documents: [
                ChecklistDocument(id: "lm1", title: BiText(en: "Original Lalpurja (Land Ownership Certificate)", ne: "सक्कल जग्गाधनी प्रमाणपुर्जा (लालपुर्जा)"), note: BiText(en: "Must be mortgage-free (Rokka check at Malpot)", ne: "रोक्का नभएको यकिन गर्नुहोस्")),
                ChecklistDocument(id: "lm2", title: BiText(en: "Ward Char Killa & House/Road Verification", ne: "वडाको चारकिल्ला र घरबाटो प्रमाणित"), note: BiText(en: "Shows boundaries, road width & house status", ne: "जग्गाको सिमाना, बाटो र घर भए/नभएको विवरण")),
                ChecklistDocument(id: "lm3", title: BiText(en: "Latest Malpot Tax Clearance Receipt (Tiro)", ne: "चालु आर्थिक वर्षको मालपोत/सम्पत्ति कर रसिद"), note: BiText(en: "Paid up to current fiscal year at Ward", ne: "वडा कार्यालयमा चालु आ.व. सम्मको कर तिरेको रसिद")),
                ChecklistDocument(id: "lm4", title: BiText(en: "Buyer & Seller Original Citizenships + Photos", ne: "खरिदकर्ता र बिक्रीकर्ताको सक्कल नागरिकता र फोटो"), note: BiText(en: "Plus PAN card if transaction exceeds NPR 10 lakh", ne: "रु. १० लाख माथिको कारोबारमा PAN अनिवार्य")),
                ChecklistDocument(id: "lm5", title: BiText(en: "Bank Payment Proof (Cheque / IPS / Good-for-Payment)", ne: "बैंक भुक्तानी प्रमाण (चेक वा बैंक ट्रान्सफर)"), note: BiText(en: "Mandatory for transactions above NPR 10 lakh", ne: "रु. १० लाख माथिको कारोबारमा बैंकिङ प्रमाण अनिवार्य")),
                ChecklistDocument(id: "lm6", title: BiText(en: "Napi Blueprint / Trace Map (for split/Kittakat)", ne: "नापी नक्सा / ट्रेस (कित्ताकाट गर्नुपरेमा)"), note: BiText(en: "Issued by Survey Office (Napi Karyalaya)", ne: "नापी कार्यालयबाट जारी"))
            ],
            steps: [
                BiText(en: "Verify the land is NOT mortgaged/frozen (Rokka) at Malpot Office and inspect physical boundaries with Napi blueprint.", ne: "पहिले मालपोतमा जग्गा रोक्का छ/छैन जाँच गर्नुहोस् र नापी नक्सा अनुसार फिल्डमा सिमाना यकिन गर्नुहोस्।"),
                BiText(en: "Obtain current fiscal year Property Tax receipt (Tiro) and Ghar-Bato / Char Killa recommendation from the local Ward Office.", ne: "स्थानीय वडा कार्यालयबाट चालु आ.व. को सम्पत्ति कर रसिद र घरबाटो/चारकिल्ला सिफारिस लिनुहोस्।"),
                BiText(en: "Prepare the official Rajinama (Sale Deed) via Lekhandas or Public Access Module (PAM) at Malpot.", ne: "मालपोतको PAM प्रणाली वा लेखापढी मार्फत राजीनामा लिखत तयार पार्नुहोस्।"),
                BiText(en: "Verify minimum government valuation, pay Registration Fee & Capital Gains Tax at the bank counter inside Malpot.", ne: "सरकारी न्यूनतम मूल्याङ्कन भिडाई बैंक काउन्टरमा रजिस्ट्रेसन दस्तुर र पुँजीगत लाभकर बुझाउनुहोस्।"),
                BiText(en: "Both buyer & seller appear before the Malpot Officer for thumbprint, live photo & signature, then collect the new Lalpurja in the buyer's name.", ne: "खरिदकर्ता र बिक्रीकर्ता दुवै मालपोत अधिकृत समक्ष सनाखत र औंठाछाप गरी नयाँ लालपुर्जा प्राप्त गर्नुहोस्।")
            ],
            mistakes: [
                BiText(en: "Paying full cash before checking Rokka (bank loan freeze) or Mohi/Guthi status at Malpot.", ne: "मालपोतमा रोक्का, मोही वा गुठीको स्थिति नजाँची पूरै पैसा बुझाउँदा ठगीमा पर्न सकिन्छ।"),
                BiText(en: "Forgetting buyer/seller PAN & bank statement for transactions over NPR 10 lakh.", ne: "रु. १० लाख माथिको कारोबारमा PAN र बैंक भुक्तानी प्रमाण नलैजाँदा पास रोकिन्छ।"),
                BiText(en: "Missing the 25%–50% registration fee discount when registering land in a woman's name.", ne: "महिलाको नाममा जग्गा पास गर्दा पाइने २५%–५०% राजस्व छुटको लाभ नलिनु।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "Dept. of Land Management (DoLMA)", ne: "भूमि व्यवस्थापन तथा अभिलेख विभाग"), url: "https://dolma.gov.np"),
                OfficialPortal(label: BiText(en: "Survey Department (Napi)", ne: "नापी विभाग"), url: "https://dos.gov.np")
            ]
        ),
        GovService(
            id: "ward-recommendation",
            category: .wardLand,
            iconKey: "ward",
            popular: false,
            title: BiText(en: "Ward Recommendation & Relationship Verification", ne: "वडा सिफारिस र नाता प्रमाणित"),
            subtitle: BiText(en: "Nata Pramanit, Address, Income & Unmarried", ne: "नाता प्रमाणित, ठेगाना, वार्षिक आय र अविवाहित"),
            summary: BiText(en: "How to get essential Ward Office certificates—Relationship Verification (Nata Pramanit), Annual Income, Address Verification, and Unmarried Certificate—for visas, banks, and studies.", ne: "भिसा, बैंक, विदेश अध्ययन वा सरकारी कामका लागि वडा कार्यालयबाट नाता प्रमाणित, वार्षिक आय, ठेगाना प्रमाणित र अविवाहित सिफारिस लिने प्रक्रिया।"),
            office: BiText(en: "Local Ward Office (Municipality / Rural Municipality)", ne: "स्थानीय वडा कार्यालय (नगरपालिका / गाउँपालिका)"),
            fee: BiText(en: "NPR 200 to NPR 2,000 depending on certificate type & local municipal tax rate (English certificates may cost slightly more)", ne: "प्रमाणपत्रको प्रकार र स्थानीय तह अनुसार रु. २०० देखि रु. २,००० सम्म (अंग्रेजी सिफारिसमा केही थप शुल्क लाग्न सक्छ)"),
            timeline: BiText(en: "Same day to 2 working days", ne: "सोही दिन देखि २ कार्यदिन"),
            documents: [
                ChecklistDocument(id: "wr1", title: BiText(en: "Applicant's Original Citizenship + Copy", ne: "निवेदकको सक्कल नागरिकता र फोटोकपी"), note: BiText(en: "Mandatory for all ward recommendations", ne: "सबै सिफारिसका लागि अनिवार्य")),
                ChecklistDocument(id: "wr2", title: BiText(en: "Related Family Members' Citizenships (Nata Pramanit)", ne: "नाता जोडिने सबैको नागरिकता (नाता प्रमाणितका लागि)"), note: BiText(en: "Plus 2 passport photos of each person", ne: "र प्रत्येक व्यक्तिको २ प्रति पासपोर्ट फोटो")),
                ChecklistDocument(id: "wr3", title: BiText(en: "Latest Property / Land Tax Receipt (Tiro)", ne: "चालु आ.व. को मालपोत/सम्पत्ति कर रसिद"), note: BiText(en: "Almost every Ward checks current year tax clearance", ne: "प्रायः सबै वडाले चालु वर्षको कर तिरेको रसिद खोज्छन्")),
                ChecklistDocument(id: "wr4", title: BiText(en: "Income Proof (for Income Verification)", ne: "आयको प्रमाण (वार्षिक आय प्रमाणितका लागि)"), note: BiText(en: "Salary letter, bank statement, business audit, or rent agreement", ne: "तलब पत्र, बैंक स्टेटमेन्ट, अडिट रिपोर्ट वा घरबहाल सम्झौता")),
                ChecklistDocument(id: "wr5", title: BiText(en: "Passport Copy (if needed in English for Visa)", ne: "राहदानी प्रतिलिपि (अंग्रेजी सिफारिसका लागि)"), note: BiText(en: "Ensures exact passport spelling & number match", ne: "राहदानीको हिज्जे र नम्बर ठ्याक्कै मिलाउन"))
            ],
            steps: [
                BiText(en: "Write a formal application (Nivedan) addressed to the Ward Chairperson stating the exact certificate required and purpose.", ne: "वडा अध्यक्षलाई सम्बोधन गरी आवश्यक सिफारिस र प्रयोजन खुलाएको निवेदन तयार पार्नुहोस्।"),
                BiText(en: "Attach supporting proofs (citizenships, tax receipt, photos, income proofs) and submit at the Ward Registration desk.", ne: "नागरिकता, कर रसिद, फोटो र प्रमाणहरू संलग्न गरी वडाको दर्ता फाँटमा पेश गर्नुहोस्।"),
                BiText(en: "Pay the local municipal revenue fee at the Ward counter and collect the official receipt.", ne: "वडाको राजस्व काउन्टरमा तोकिएको दस्तुर तिरी रसिद लिनुहोस्।"),
                BiText(en: "Review the draft certificate (especially English spelling, passport number, and exchange rate for Income Verification).", ne: "छाप्नुअघि मस्यौदामा नामको हिज्जे, राहदानी नम्बर र आय रकम राम्ररी जाँच गर्नुहोस्।"),
                BiText(en: "Get the Ward Chairperson's signature and official circular stamp (and photo stamp on Nata Pramanit).", ne: "वडा अध्यक्षको हस्ताक्षर र आधिकारिक छाप (नाता प्रमाणितमा फोटोमा पनि छाप) लगाई प्रमाणपत्र लिनुहोस्।")
            ],
            mistakes: [
                BiText(en: "Forgetting to pay the current fiscal year's Property/Malpot Tax before requesting any Ward letter.", ne: "चालु आर्थिक वर्षको सम्पत्ति कर नतिरी जाँदा वडा सिफारिस रोकिन्छ।"),
                BiText(en: "Not bringing passport copy for English Visa certificates—causes spelling mismatch with embassy forms.", ne: "अंग्रेजी सिफारिस बनाउँदा राहदानीको प्रतिलिपि नलैजाँदा नामको हिज्जे फरक पर्न सक्छ।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "Ministry of Federal Affairs (MoFAGA)", ne: "सङ्घीय मामिला तथा सामान्य प्रशासन मन्त्रालय"), url: "https://mofaga.gov.np")
            ]
        ),
        GovService(
            id: "police-clearance",
            category: .travel,
            iconKey: "shield",
            popular: true,
            title: BiText(en: "Police Clearance Report (OPCR)", ne: "प्रहरी चारित्रिक प्रमाणपत्र (Police Report)"),
            subtitle: BiText(en: "100% Online for foreign jobs & visas", ne: "वैदेशिक रोजगार र भिसाका लागि अनलाइन आवेदन"),
            summary: BiText(en: "Apply 100% online for a Nepal Police Clearance Certificate (Police Report) required for foreign employment, student visas, PR, and embassy submissions.", ne: "वैदेशिक रोजगार, अध्ययन भिसा र दूतावासका लागि आवश्यक प्रहरी चारित्रिक प्रमाणपत्र (OPCR) घरैबाट अनलाइन बनाउने प्रक्रिया।"),
            office: BiText(en: "100% Online via Nepal Police OPCR Portal (opcr.nepalpolice.gov.np) — Consular attestation at Tripureshwor if required by embassy", ne: "पूर्ण रूपमा अनलाइन: नेपाल प्रहरी OPCR पोर्टल (opcr.nepalpolice.gov.np) — दूतावासले मागेमा कन्सुलर प्रमाणीकरण त्रिपुरेश्वर"),
            fee: BiText(en: "Free (NPR 0) for Nepal Police Clearance Report | Consular Attestation (if needed): NPR 500", ne: "प्रहरी रिपोर्ट: पूर्ण रूपमा नि:शुल्क (रु. ०) | कन्सुलर प्रमाणीकरण (चाहिएमा): रु. ५००"),
            timeline: BiText(en: "3 to 7 working days online", ne: "३ देखि ७ कार्यदिन (अनलाइनमै प्राप्त)"),
            documents: [
                ChecklistDocument(id: "pc1", title: BiText(en: "Valid Nepali Passport Scan", ne: "मान्य नेपाली राहदानीको स्क्यान"), note: BiText(en: "Bio-data page + page 31 (clear JPG/PDF)", ne: "मुख्य पाना र पाना ३१ (स्पष्ट फोटो)")),
                ChecklistDocument(id: "pc2", title: BiText(en: "Nepali Citizenship (Front & Back Scan)", ne: "नेपाली नागरिकता (अगाडि र पछाडि स्क्यान)"), note: BiText(en: "Both sides clearly readable", ne: "दुवै भाग स्पष्ट देखिने")),
                ChecklistDocument(id: "pc3", title: BiText(en: "Recent Passport-size Digital Photo", ne: "हालसालै खिचेको पासपोर्ट साइज डिजिटल फोटो"), note: BiText(en: "Plain white background, under 2MB", ne: "सादा सेतो पृष्ठभूमि, २ MB भन्दा कम")),
                ChecklistDocument(id: "pc4", title: BiText(en: "Marriage Certificate (if surname changed)", ne: "विवाह दर्ता (थर परिवर्तन भएको भए)"), note: BiText(en: "Optional, needed if passport surname differs from citizenship", ne: "नागरिकता र राहदानीमा थर फरक भए मात्र")),
                ChecklistDocument(id: "pc5", title: BiText(en: "Active Email Address", ne: "चालु इमेल ठेगाना"), note: BiText(en: "For login, status updates & PDF download", ne: "लगइन र प्रमाणपत्र डाउनलोडका लागि"))
            ],
            steps: [
                BiText(en: "Visit opcr.nepalpolice.gov.np and register an account with your active email address.", ne: "opcr.nepalpolice.gov.np मा गई आफ्नो इमेलबाट नयाँ खाता खोल्नुहोस्।"),
                BiText(en: "Log in, select 'Nepali Citizen', and fill personal, passport, and permanent/temporary address details accurately.", ne: "लगइन गरी 'Nepali Citizen' छान्नुहोस् र व्यक्तिगत, राहदानी तथा ठेगाना विवरण सही भर्नुहोस्।"),
                BiText(en: "Upload clear scans of Citizenship (front & back), Passport bio-page, and white-background photo.", ne: "नागरिकता (दुवै भाग), राहदानी र सेतो पृष्ठभूमिको फोटो स्पष्ट रूपमा अपलोड गर्नुहोस्।"),
                BiText(en: "Submit the application and track status in your dashboard ('In Progress' → 'Verified' → 'Completed').", ne: "आवेदन सबमिट गर्नुहोस् र ड्यासबोर्डबाट स्थिति हेरिरहनुहोस्।"),
                BiText(en: "Download the QR-verified Police Clearance PDF directly from the portal (apply for Department of Consular Services attestation online if your destination country requires it).", ne: "स्वीकृत भएपछि QR कोड सहितको PDF डाउनलोड गर्नुहोस् (दूतावासले मागेमा कन्सुलर सेवा विभागबाट अनलाइन प्रमाणीकरण गराउनुहोस्)।")
            ],
            mistakes: [
                BiText(en: "Uploading blurry/cropped citizenship corners or tinted photo backgrounds—causes 'Returned for Re-submission'.", ne: "नागरिकताको कुना काटिएको वा धमिलो फोटो अपलोड गर्दा आवेदन फिर्ता (Returned) हुन्छ।"),
                BiText(en: "Applying too early—Police Clearance Reports are usually valid for only 3 to 6 months depending on the embassy.", ne: "धेरै अगाडि बनाउँदा म्याद सकिन सक्छ — प्रहरी रिपोर्ट प्रायः ३ देखि ६ महिना मात्र मान्य हुन्छ।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "Nepal Police OPCR Portal", ne: "नेपाल प्रहरी अनलाइन चारित्रिक प्रमाणपत्र"), url: "https://opcr.nepalpolice.gov.np"),
                OfficialPortal(label: BiText(en: "Dept. of Consular Services", ne: "कन्सुलर सेवा विभाग (प्रमाणीकरण)"), url: "https://nepalconsular.gov.np")
            ]
        ),
        GovService(
            id: "labour-approval",
            category: .travel,
            iconKey: "work",
            popular: true,
            title: BiText(en: "Foreign Employment Labour Approval (FEIMS)", ne: "श्रम स्वीकृति र पुनः श्रम स्वीकृति (FEIMS)"),
            subtitle: BiText(en: "New & Re-entry Shram Swikriti online", ne: "नयाँ तथा पुनः श्रम स्वीकृति अनलाइन प्रक्रिया"),
            summary: BiText(en: "Complete guide to Nepal's Foreign Employment Labour Approval (Shram Swikriti) & Re-entry (Puna Shram Swikriti) through DoFE's FEIMS online system—including Welfare Fund & Insurance.", ne: "वैदेशिक रोजगार विभागको FEIMS प्रणालीबाट नयाँ तथा पुनः श्रम स्वीकृति (Shram Swikriti), कल्याणकारी कोष र म्यादी जीवन बीमा गर्ने पूर्ण प्रक्रिया।"),
            office: BiText(en: "100% Online via FEIMS (feims.dofe.gov.np) — Foreign Employment Office (Tahachal, Kathmandu & Provincial Labour Offices)", ne: "अनलाइन: FEIMS पोर्टल (feims.dofe.gov.np) — वैदेशिक रोजगार कार्यालय (ताहाचल र प्रादेशिक श्रम कार्यालय)"),
            fee: BiText(en: "Welfare Fund: NPR 1,500 (up to 3 yrs) / NPR 2,500 (>3 yrs) | Foreign Employment Insurance: NPR 3,500–6,500 (by age) | SSF Contribution: NPR 2,000+ (minimum initial deposit)", ne: "कल्याणकारी कोष: रु. १,५०० (३ वर्षसम्म) वा रु. २,५०० (३ वर्षमाथि) | म्यादी बीमा: रु. ३,५००–६,५०० (उमेर अनुसार) | सामाजिक सुरक्षा कोष (SSF): न्यूनतम रु. २,०००+"),
            timeline: BiText(en: "1 to 3 working days online (after payments & verification)", ne: "१ देखि ३ कार्यदिन (शुल्क भुक्तानी र रुजु पछि अनलाइनमै)"),
            documents: [
                ChecklistDocument(id: "la1", title: BiText(en: "Valid Passport (min. 6 months validity)", ne: "मान्य राहदानी (कम्तीमा ६ महिना म्याद भएको)"), note: BiText(en: "Clear scan of bio page", ne: "मुख्य पानाको स्पष्ट स्क्यान")),
                ChecklistDocument(id: "la2", title: BiText(en: "Valid Work Visa & Employment Contract", ne: "मान्य श्रम भिसा र रोजगार सम्झौतापत्र"), note: BiText(en: "Salary & company details clearly visible", ne: "तलब र कम्पनीको विवरण स्पष्ट देखिने")),
                ChecklistDocument(id: "la3", title: BiText(en: "Foreign Employment Term Life Insurance", ne: "वैदेशिक रोजगार म्यादी जीवन बीमा"), note: BiText(en: "Paid online directly inside FEIMS / ConnectIPS", ne: "FEIMS भित्रैबाट अनलाइन तिर्न मिल्छ")),
                ChecklistDocument(id: "la4", title: BiText(en: "Welfare Fund & SSF Payment Receipt", ne: "कल्याणकारी कोष र सामाजिक सुरक्षा कोष (SSF) रसिद"), note: BiText(en: "Mandatory for all new & re-entry permits", ne: "नयाँ र पुनः दुवैका लागि अनिवार्य")),
                ChecklistDocument(id: "la5", title: BiText(en: "Pre-Departure Orientation & Medical Report (New)", ne: "अभिमुखीकरण तालिम र स्वास्थ्य परीक्षण (नयाँको लागि)"), note: BiText(en: "Required for first-time workers", ne: "पहिलोपटक जानेका लागि अनिवार्य")),
                ChecklistDocument(id: "la6", title: BiText(en: "Departure/Arrival Stamp & Old Shram (Re-entry)", ne: "प्रस्थान/आगमन छाप र पुरानो श्रम (पुनः श्रमको लागि)"), note: BiText(en: "For Puna Shram Swikriti", ne: "पुनः श्रम स्वीकृतिका लागि"))
            ],
            steps: [
                BiText(en: "Create or log into your worker account at feims.dofe.gov.np using your Passport & Citizenship details.", ne: "feims.dofe.gov.np मा राहदानी र नागरिकता विवरणबाट आफ्नो खाता खोल्नुहोस् वा लगइन गर्नुहोस्।"),
                BiText(en: "For Re-entry (Puna Shram): select 'Re-Entry', update visa/residence card details, and upload passport + visa scans.", ne: "पुनः श्रमका लागि 'Re-Entry' छानी भिसा/रेसिडेन्स कार्ड र राहदानीको स्क्यान अपलोड गर्नुहोस्।"),
                BiText(en: "For New Individual/Institutional Shram: complete approved Medical check & Orientation training first so records sync to FEIMS.", ne: "नयाँ श्रमका लागि पहिले मान्यताप्राप्त स्वास्थ्य परीक्षण र अभिमुखीकरण तालिम लिनुहोस् (विवरण FEIMS मा स्वतः जोडिन्छ)।"),
                BiText(en: "Pay Welfare Fund, Foreign Employment Insurance, and Social Security Fund (SSF) online via ConnectIPS, eSewa, or Khalti.", ne: "कल्याणकारी कोष, म्यादी जीवन बीमा र सामाजिक सुरक्षा कोष (SSF) को रकम अनलाइनबाटै तिर्नुहोस्।"),
                BiText(en: "Once approved by the Labour Officer, download and print your QR-coded Labour Approval sticker/PDF to carry at Tribhuvan International Airport.", ne: "श्रम अधिकृतबाट स्वीकृत भएपछि QR कोड सहितको श्रम स्वीकृति PDF प्रिन्ट गरी विमानस्थलमा साथमै लैजानुहोस्।")
            ],
            mistakes: [
                BiText(en: "Paying middlemen huge extra fees for Re-entry Shram when it can be done 100% online from phone/laptop.", ne: "पुनः श्रम स्वीकृति आफैं अनलाइनबाट गर्न मिल्दा पनि बिचौलियालाई अनावश्यक अतिरिक्त रकम तिर्नु।"),
                BiText(en: "Leaving less than 5 days before your flight—re-submission requests can cause missed flights.", ne: "उडानको मिति ५ दिनभन्दा कम बाँकी छँदा आवेदन दिँदा त्रुटि सच्याउन समय नपुग्न सक्छ।"),
                BiText(en: "Forgetting to pay Social Security Fund (SSF) contribution—mandatory for approval.", ne: "सामाजिक सुरक्षा कोष (SSF) मा रकम जम्मा नगर्दा श्रम स्वीकृति अस्वीकृत हुन्छ।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "FEIMS Online Labour Permit", ne: "FEIMS अनलाइन श्रम स्वीकृति पोर्टल"), url: "https://feims.dofe.gov.np"),
                OfficialPortal(label: BiText(en: "Department of Foreign Employment", ne: "वैदेशिक रोजगार विभाग (DoFE)"), url: "https://dofe.gov.np")
            ]
        ),
        GovService(
            id: "noc-study-abroad",
            category: .travel,
            iconKey: "school",
            popular: false,
            title: BiText(en: "No Objection Certificate (NOC - Study Abroad)", ne: "विदेश अध्ययन अनुमतिपत्र (NOC)"),
            subtitle: BiText(en: "MoEST online NOC for foreign universities", ne: "विदेशमा उच्च शिक्षा अध्ययनका लागि अनलाइन NOC"),
            summary: BiText(en: "How Nepali students apply online for a No Objection Certificate (NOC) from the Ministry of Education (MoEST) to pay foreign tuition fees & apply for student visas.", ne: "विदेशमा उच्च शिक्षा अध्ययन गर्न, बैंकबाट कलेज शुल्क पठाउन र भिसा प्रक्रियाका लागि शिक्षा मन्त्रालय (MoEST) बाट अनलाइन NOC लिने प्रक्रिया।"),
            office: BiText(en: "Online via noc.moest.gov.np → Verification & Collection at NOC Office, Sanothimi, Bhaktapur (or Digital Download)", ne: "अनलाइन: noc.moest.gov.np → रुजु तथा प्रमाणपत्र संकलन: NOC कार्यालय, सानोठिमी, भक्तपुर (वा डिजिटल)"),
            fee: BiText(en: "NPR 2,000 per university/course (paid online via ConnectIPS / RBB voucher)", ne: "प्रति विश्वविद्यालय/विषय रु. २,००० (अनलाइन ConnectIPS वा रा.वा. बैंक भौचर मार्फत)"),
            timeline: BiText(en: "2 to 5 working days", ne: "२ देखि ५ कार्यदिन"),
            documents: [
                ChecklistDocument(id: "noc1", title: BiText(en: "Nepali Citizenship & Valid Passport", ne: "नेपाली नागरिकता र मान्य राहदानी"), note: BiText(en: "Clear scans; name & DOB must match transcripts", ne: "नाम र जन्ममिति शैक्षिक प्रमाणपत्रसँग मिल्नुपर्छ")),
                ChecklistDocument(id: "noc2", title: BiText(en: "University Offer Letter / I-20 / CoE", ne: "विश्वविद्यालयको अफर लेटर (Offer Letter / CoE / I-20)"), note: BiText(en: "Showing course name, level & university", ne: "कोर्स, तह र विश्वविद्यालय स्पष्ट देखिने")),
                ChecklistDocument(id: "noc3", title: BiText(en: "Academic Transcripts & Character Certificates", ne: "शैक्षिक ट्रान्सक्रिप्ट र चारित्रिक प्रमाणपत्र"), note: BiText(en: "SEE, +2 (NEB), Bachelor's (if applying for Master's)", ne: "SEE, +२ र स्नातक (स्नातकोत्तरका लागि)")),
                ChecklistDocument(id: "noc4", title: BiText(en: "Equivalence Certificate (if foreign board e.g. CBSE/A-Level)", ne: "समकक्षता प्रमाणपत्र (विदेशी बोर्ड भएमा)"), note: BiText(en: "From CDC / Tribhuvan University", ne: "पाठ्यक्रम विकास केन्द्र वा त्रि.वि. बाट")),
                ChecklistDocument(id: "noc5", title: BiText(en: "Professional Council Eligibility (Medical/Engineering/Nursing)", ne: "सम्बन्धित काउन्सिलको अनुमति (मेडिकल/इन्जिनियरिङ/नर्सिङ)"), note: BiText(en: "MEC / NEC / NNC eligibility letter if applicable", ne: "MEC/NEC/NNC को योग्यता पत्र (लागू भएमा)"))
            ],
            steps: [
                BiText(en: "Create an account on noc.moest.gov.np with your Citizenship, Passport, and email/mobile.", ne: "noc.moest.gov.np मा नागरिकता, राहदानी र मोबाइल नम्बरबाट खाता खोल्नुहोस्।"),
                BiText(en: "Select destination country, university, faculty/course, and upload all academic transcripts and Offer Letter.", ne: "गन्तव्य देश, विश्वविद्यालय, विषय छानी सबै शैक्षिक प्रमाणपत्र र अफर लेटर अपलोड गर्नुहोस्।"),
                BiText(en: "Wait for online officer verification ('Verified' status via SMS/dashboard).", ne: "अधिकृतबाट अनलाइन रुजु ('Verified') हुने प्रतीक्षा गर्नुहोस्।"),
                BiText(en: "Once verified, pay NPR 2,000 online via ConnectIPS / bank voucher as prompted in the portal.", ne: "रुजु भएपछि पोर्टलमा देखिएको निर्देशन अनुसार रु. २,००० अनलाइन वा बैंकबाट बुझाउनुहोस्।"),
                BiText(en: "Download your digital NOC or visit NOC Office Sanothimi with original transcripts on your collection date.", ne: "डिजिटल NOC डाउनलोड गर्नुहोस् वा तोकिएको मितिमा सक्कल प्रमाणपत्र सहित सानोठिमीबाट NOC बुझ्नुहोस्।")
            ],
            mistakes: [
                BiText(en: "Uploading provisional marksheet instead of official NEB/University Transcript—causes immediate rejection.", ne: "आधिकारिक ट्रान्सक्रिप्टको सट्टा प्रोभिजनल वा इन्टरनेट कपी अपलोड गर्दा अस्वीकृत हुन्छ।"),
                BiText(en: "Forgetting Equivalence Certificate for A-Level, IB, or Indian board (+2/Bachelor's) degrees.", ne: "A-Level वा विदेशी बोर्डको समकक्षता प्रमाणपत्र बिना आवेदन दिँदा अस्वीकृत हुन्छ।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "MoEST Online NOC Portal", ne: "शिक्षा मन्त्रालय अनलाइन NOC पोर्टल"), url: "https://noc.moest.gov.np"),
                OfficialPortal(label: BiText(en: "Ministry of Education (MoEST)", ne: "शिक्षा, विज्ञान तथा प्रविधि मन्त्रालय"), url: "https://moest.gov.np")
            ]
        ),
        GovService(
            id: "company-registration",
            category: .taxBiz,
            iconKey: "business",
            popular: false,
            title: BiText(en: "Company Registration (OCR - Pvt. Ltd.)", ne: "कम्पनी दर्ता (प्राइभेट लिमिटेड - OCR)"),
            subtitle: BiText(en: "Online name reservation & OCR incorporation", ne: "अनलाइन नाम स्वीकृति र कम्पनी रजिष्ट्रार कार्यालय"),
            summary: BiText(en: "Step-by-step guide to registering a Private Limited (Pvt. Ltd.) company in Nepal online via the Office of the Company Registrar (OCR), Tripureshwor.", ne: "नेपालमा प्राइभेट लिमिटेड (Pvt. Ltd.) कम्पनी दर्ता गर्न कम्पनी रजिष्ट्रारको कार्यालय (OCR) को अनलाइन पोर्टलबाट नाम स्वीकृति र दर्ता गर्ने प्रक्रिया।"),
            office: BiText(en: "Online via application.ocr.gov.np → Office of the Company Registrar (OCR), Tripureshwor, Kathmandu", ne: "अनलाइन: application.ocr.gov.np → कम्पनी रजिष्ट्रारको कार्यालय, त्रिपुरेश्वर, काठमाडौं"),
            fee: BiText(en: "Authorized Capital up to NPR 1 Lakh: NPR 1,000 | NPR 1–5 Lakh: NPR 4,500 | NPR 5–25 Lakh: NPR 9,500 | NPR 25 Lakh–1 Crore: NPR 16,000 (currently waived/reduced under annual finance act incentives—verify on portal)", ne: "अधिकृत पुँजी रु. १ लाखसम्म: रु. १,००० | रु. १–५ लाख: रु. ४,५०० | रु. ५–२५ लाख: रु. ९,५०० | रु. २५ लाख–१ करोड: रु. १६,००० (बजेट छुट अनुसार पोर्टलमा यकिन गर्नुहोस्)"),
            timeline: BiText(en: "5 to 10 working days", ne: "५ देखि १० कार्यदिन"),
            documents: [
                ChecklistDocument(id: "cr1", title: BiText(en: "Approved Unique Company Name (OCR)", ne: "स्वीकृत कम्पनीको नाम (OCR बाट)"), note: BiText(en: "Reserved online before document upload", ne: "पहिले अनलाइनबाट नाम स्वीकृत गराउनुपर्छ")),
                ChecklistDocument(id: "cr2", title: BiText(en: "Memorandum of Association (Prabandhapatra)", ne: "प्रबन्धपत्र (MOA - २ प्रति)"), note: BiText(en: "Signed by all founder shareholders + witnesses", ne: "सबै संस्थापक सेयरधनी र साक्षीको हस्ताक्षर सहित")),
                ChecklistDocument(id: "cr3", title: BiText(en: "Articles of Association (Niyamawali)", ne: "नियमावली (AOA - २ प्रति)"), note: BiText(en: "Signed by all founder shareholders", ne: "सबै संस्थापक सेयरधनीको हस्ताक्षर सहित")),
                ChecklistDocument(id: "cr4", title: BiText(en: "Citizenship Copies of All Shareholders", ne: "सबै सेयरधनीको नागरिकता प्रतिलिपि"), note: BiText(en: "Notarized / self-attested", ne: "नोटरी वा स्वप्रमाणित")),
                ChecklistDocument(id: "cr5", title: BiText(en: "Application Form (Anusuchi-1) with NPR 10 Stamp", ne: "निवेदन फारम (रु. १० को टिकट सहित)"), note: BiText(en: "Generated from OCR portal", ne: "OCR पोर्टलबाट डाउनलोड"))
            ],
            steps: [
                BiText(en: "Create a user account at application.ocr.gov.np and check if your desired company name is available.", ne: "application.ocr.gov.np मा खाता खोली आफूले चाहेको कम्पनीको नाम उपलब्ध छ/छैन खोज्नुहोस्।"),
                BiText(en: "Submit Company Name Reservation request (English & Nepali) and wait 1–3 days for OCR approval.", ne: "कम्पनीको नाम (नेपाली र अंग्रेजीमा) स्वीकृतिका लागि पठाउनुहोस् र १–३ दिन प्रतीक्षा गर्नुहोस्।"),
                BiText(en: "After name approval, prepare MOA (Prabandhapatra) & AOA (Niyamawali) in Nepali, get signatures from all shareholders & witnesses, and upload PDFs online.", ne: "नाम स्वीकृत भएपछि प्रबन्धपत्र र नियमावली तयार पारी सेयरधनी र साक्षीको हस्ताक्षर सहित अनलाइन अपलोड गर्नुहोस्।"),
                BiText(en: "Pay the capital-based registration fee via bank voucher / ConnectIPS once OCR verifies your documents.", ne: "कागजात रुजु भएपछि पुँजी अनुसारको दर्ता दस्तुर बैंक वा अनलाइन मार्फत बुझाउनुहोस्।"),
                BiText(en: "Collect your Company Registration Certificate, then register Business PAN at IRO and local business at your Ward Office.", ne: "कम्पनी दर्ता प्रमाणपत्र बुझ्नुहोस् र त्यसपछि आन्तरिक राजस्व कार्यालयमा B-PAN तथा वडामा व्यवसाय दर्ता गराउनुहोस्।")
            ],
            mistakes: [
                BiText(en: "Choosing a name too similar to an existing Nepali company or famous trademark—gets rejected immediately.", ne: "पहिले नै दर्ता भइसकेको कम्पनी वा चर्चित ब्रान्डसँग मिल्दोजुल्दो नाम राख्दा अस्वीकृत हुन्छ।"),
                BiText(en: "Forgetting to file 3-month compliance (office address, share lagat) at OCR after registration—causes heavy late fines.", ne: "दर्ता भएको ३ महिनाभित्र कम्पनीको ठेगाना र सेयर लगत OCR मा अद्यावधिक नगर्दा ठूलो जरिवाना लाग्छ।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "OCR Online Company Portal", ne: "कम्पनी रजिष्ट्रार अनलाइन पोर्टल"), url: "https://application.ocr.gov.np"),
                OfficialPortal(label: BiText(en: "Office of Company Registrar", ne: "कम्पनी रजिष्ट्रारको कार्यालय"), url: "https://ocr.gov.np")
            ]
        ),
        GovService(
            id: "voter-id",
            category: .identity,
            iconKey: "vote",
            popular: false,
            title: BiText(en: "Voter ID Registration (Matadata Namawali)", ne: "मतदाता नामावली दर्ता (Voter ID)"),
            subtitle: BiText(en: "Biometric voter enrollment & online pre-form", ne: "अनलाइन प्रि-रजिस्ट्रेसन र फोटो सहितको नामावली"),
            summary: BiText(en: "Register on Nepal's official Electoral Roll (Voter List) for citizens aged 16+ (eligible to vote at 18+), update voting booth, or transfer district.", ne: "१६ वर्ष पूरा भएका नेपाली नागरिकले फोटो सहितको मतदाता नामावलीमा नाम दर्ता गर्ने (१८ वर्षपछि मतदान गर्न पाइने) र मतदान केन्द्र सार्ने प्रक्रिया।"),
            office: BiText(en: "Online Pre-registration (applyvr.election.gov.np) → District Election Office / DAO / Area Administration Office", ne: "अनलाइन प्रि-रजिस्ट्रेसन → जिल्ला निर्वाचन कार्यालय / जि.प्र.का. / इलाका प्रशासन कार्यालय"),
            fee: BiText(en: "Completely Free (NPR 0)", ne: "पूर्ण रूपमा नि:शुल्क (रु. ०)"),
            timeline: BiText(en: "Biometrics completed in 15 mins; Voter Card distributed before elections", ne: "बायोमेट्रिक्स १५ मिनेटमै सकिन्छ; परिचयपत्र निर्वाचन अघि वितरण हुन्छ"),
            documents: [
                ChecklistDocument(id: "vi1", title: BiText(en: "Original Nepali Citizenship", ne: "सक्कल नेपाली नागरिकता"), note: BiText(en: "Mandatory for identity verification", ne: "पहिचान रुजुका लागि अनिवार्य")),
                ChecklistDocument(id: "vi2", title: BiText(en: "Online Pre-Registration Appointment Slip", ne: "अनलाइन फारमको प्रिन्ट प्रति"), note: BiText(en: "From applyvr.election.gov.np", ne: "applyvr.election.gov.np बाट")),
                ChecklistDocument(id: "vi3", title: BiText(en: "Migration / Marriage Certificate (if registering in new ward)", ne: "बसाइँसराइ वा विवाह दर्ता (नयाँ वडामा दर्ता भए)"), note: BiText(en: "Required if voting address differs from citizenship", ne: "नागरिकताको भन्दा फरक वडामा दर्ता गर्नुपरेमा"))
            ],
            steps: [
                BiText(en: "Visit applyvr.election.gov.np, enter mobile number + OTP, and select your Province, District, Municipality, and Ward/Voting Center.", ne: "applyvr.election.gov.np मा गई मोबाइल OTP बाट प्रदेश, जिल्ला, पालिका र मतदान केन्द्र छान्नुहोस्।"),
                BiText(en: "Fill citizenship details accurately, choose an appointment date at District Election Office / DAO, and print the form.", ne: "नागरिकता विवरण सही भरी जिल्ला निर्वाचन कार्यालय वा जि.प्र.का. को मिति छानेर फारम प्रिन्ट गर्नुहोस्।"),
                BiText(en: "Visit the office with your original citizenship to capture live photo & thumbprints.", ne: "सक्कल नागरिकता र प्रिन्ट फारम लिई कार्यालयमा फोटो र औंठाछाप दिनुहोस्।"),
                BiText(en: "Verify your name in the published Voter List on election.gov.np ahead of elections.", ne: "निर्वाचन अगाडि election.gov.np मा आफ्नो नाम र मतदान केन्द्र रुजु गर्नुहोस्।")
            ],
            mistakes: [
                BiText(en: "Waiting until election dates are announced—Election Commission freezes voter registration once election dates are declared.", ne: "निर्वाचनको मिति घोषणा भएपछि मतदाता नामावली दर्ता बन्द हुन्छ — त्यसअघि नै दर्ता गर्नुहोस्।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "Online Voter Pre-Registration", ne: "अनलाइन मतदाता नामावली दर्ता"), url: "https://applyvr.election.gov.np"),
                OfficialPortal(label: BiText(en: "Election Commission Nepal", ne: "निर्वाचन आयोग नेपाल"), url: "https://election.gov.np")
            ]
        ),
        GovService(
            id: "social-security",
            category: .wardLand,
            iconKey: "heart",
            popular: false,
            title: BiText(en: "Social Security Allowance (Samajik Suraksha)", ne: "सामाजिक सुरक्षा भत्ता (वृद्ध, एकल महिला, अपाङ्गता)"),
            subtitle: BiText(en: "Senior citizen, single woman & disability allowance", ne: "ज्येष्ठ नागरिक, एकल महिला, अपाङ्गता र बाल पोषण भत्ता"),
            summary: BiText(en: "Complete guide to registering and renewing Nepal's quarterly Social Security Allowance (Senior Citizens 68+, Dalit/Karnali 60+, Single Women, Disability, Endangered Ethnicities, Child Grant) via your Ward Office and bank account.", ne: "ज्येष्ठ नागरिक (६८+ वर्ष, दलित/कर्णाली ६०+ वर्ष), एकल महिला, पूर्ण/अति अशक्त अपाङ्गता र बाल पोषण भत्ता दर्ता तथा वार्षिक नवीकरण प्रक्रिया।"),
            office: BiText(en: "Local Ward Office (Social Security Desk) + Designated Commercial Bank", ne: "स्थानीय वडा कार्यालय (सामाजिक सुरक्षा फाँट) + तोकिएको बैंक"),
            fee: BiText(en: "Completely Free (NPR 0) — Paid directly into beneficiary's bank account quarterly", ne: "पूर्ण रूपमा नि:शुल्क (रु. ०) — त्रैमासिक रूपमा सिधै लाभग्राहीको बैंक खातामा जम्मा हुन्छ"),
            timeline: BiText(en: "Registration: 1–3 days; Annual Renewal mandatory every Shrawan–Bhadra (July–Sept)", ne: "दर्ता: १–३ दिन; हरेक वर्ष श्रावण–भदौ महिनाभित्र नवीकरण अनिवार्य"),
            documents: [
                ChecklistDocument(id: "ss1", title: BiText(en: "Original Nepali Citizenship (Beneficiary)", ne: "लाभग्राहीको सक्कल नेपाली नागरिकता"), note: BiText(en: "Verifies age (68+ senior / 60+ Dalit-Karnali)", ne: "उमेर प्रमाणित गर्न (६८+ ज्येष्ठ / ६०+ दलित-कर्णाली)")),
                ChecklistDocument(id: "ss2", title: BiText(en: "National ID Card / NIN (where mandated)", ne: "राष्ट्रिय परिचयपत्र / NIN (लागू भएका जिल्लामा)"), note: BiText(en: "Required in designated districts for new/renewal", ne: "तोकिएका जिल्लामा दर्ता र नवीकरणका लागि")),
                ChecklistDocument(id: "ss3", title: BiText(en: "Passport-size Photos (2 copies)", ne: "पासपोर्ट साइज फोटो (२ प्रति)"), note: BiText(en: "Recent clear photo", ne: "हालसालै खिचेको फोटो")),
                ChecklistDocument(id: "ss4", title: BiText(en: "Supporting Proof (Husband's Death / Disability Card / Child Birth)", ne: "थप प्रमाण (पतिको मृत्यु दर्ता / अपाङ्गता कार्ड / बाल जन्मदर्ता)"), note: BiText(en: "Red/Blue disability card, death cert. for widow, birth cert. for child grant", ne: "रातो/निलो अपाङ्गता कार्ड, एकल महिलाका लागि पतिको मृत्युदर्ता")),
                ChecklistDocument(id: "ss5", title: BiText(en: "Bank Account Details (Zero-balance SSA account)", ne: "बैंक खाता विवरण (सामाजिक सुरक्षा खाता)"), note: BiText(en: "Opened with Ward's recommendation letter", ne: "वडाको सिफारिसमा खोलिएको बैंक खाता"))
            ],
            steps: [
                BiText(en: "Visit your local Ward Office with original citizenship and category proof (disability card / husband's death certificate / child birth certificate).", ne: "सक्कल नागरिकता र सम्बन्धित प्रमाणपत्र सहित स्थानीय वडा कार्यालयमा जानुहोस्।"),
                BiText(en: "Fill the Social Security Beneficiary Registration form at the Ward Office and receive your Beneficiary ID Card.", ne: "वडा कार्यालयमा सामाजिक सुरक्षा लाभग्राही दर्ता फारम भरी परिचयपत्र लिनुहोस्।"),
                BiText(en: "Take the Ward's bank recommendation letter to the designated bank to open a zero-balance Social Security Allowance account.", ne: "वडाको सिफारिस लिएर तोकिएको बैंकमा शून्य मौज्दातको सामाजिक सुरक्षा भत्ता खाता खोल्नुहोस्।"),
                BiText(en: "Submit the bank account number back to the Ward Office so quarterly allowances deposit automatically.", ne: "बैंक खाता नम्बर वडा कार्यालयमा बुझाउनुहोस् — त्यसपछि त्रैमासिक भत्ता सिधै खातामा आउँछ।"),
                BiText(en: "Renew your beneficiary card EVERY year during Shrawan–Bhadra (mid-July to mid-September) at your Ward Office so payments never stop.", ne: "भत्ता नरोकिनका लागि हरेक वर्ष श्रावण र भदौ महिनाभित्र वडा कार्यालयमा गई अनिवार्य नवीकरण गराउनुहोस्।")
            ],
            mistakes: [
                BiText(en: "Forgetting the mandatory annual renewal in Shrawan–Bhadra—missed renewal stops the entire year's allowance.", ne: "हरेक वर्ष श्रावण–भदौमा नवीकरण गर्न बिर्सँदा वर्षभरिको भत्ता रोकिन्छ।"),
                BiText(en: "Not opening the bank account at the municipality's partnered bank branch.", ne: "पालिकाले तोकेको बैंकमा खाता नखोल्दा भत्ता जम्मा हुन ढिलाइ हुन्छ।")
            ],
            portals: [
                OfficialPortal(label: BiText(en: "DoNIDCR Social Security Portal", ne: "सामाजिक सुरक्षा तथा पञ्जीकरण विभाग"), url: "https://donidcr.gov.np")
            ]
        )
    ]
}
