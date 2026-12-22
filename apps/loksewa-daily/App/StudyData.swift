import Foundation

enum StudyData {
    static var dailyFeaturedQuestion: QuizQuestion {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let pool = quizSets.flatMap(\.questions)
        return pool[day % pool.count]
    }

    static let currentAffairs: [CurrentAffairItem] = [
        CurrentAffairItem(
            id: "ca-nepal-1",
            category: .nepal,
            date: BilingualText(ne: "पुस २०८३", en: "Dec 2026"),
            title: BilingualText(
                ne: "नेपालको १६औँ पञ्चवर्षीय योजना (आ.व. २०८१/८२–२०८५/८६) कार्यान्वयन समीक्षा",
                en: "Nepal's 16th Five-Year Plan (FY 2081/82–2085/86) Implementation Review"
            ),
            summary: BilingualText(
                ne: "राष्ट्रिय योजना आयोगले 'सुशासन, सामाजिक न्याय र समृद्धि' लक्ष्यसहितको १६औँ योजनाको मध्यावधि सूचक समीक्षा गरिरहेको छ। दिगो विकास लक्ष्य (SDG) र अतिकम विकसित राष्ट्र (LDC) बाट स्तरोन्नति मुख्य प्राथमिकतामा छन्।",
                en: "The National Planning Commission is reviewing mid-term indicators of the 16th Plan themed 'Good Governance, Social Justice, and Prosperity', prioritizing SDGs and smooth LDC graduation."
            ),
            examTip: BilingualText(
                ne: "सोच: सुशासन, सामाजिक न्याय र समृद्धि। योजना अवधि: २०८१/८२–२०८५/८६।",
                en: "Vision: Good Governance, Social Justice & Prosperity. Period: FY 2081/82–2085/86."
            )
        ),
        CurrentAffairItem(
            id: "ca-nepal-2",
            category: .nepal,
            date: BilingualText(ne: "मङ्सिर २०८३", en: "Nov 2026"),
            title: BilingualText(
                ne: "नेपाल अतिकम विकसित राष्ट्र (LDC) बाट विकासशील राष्ट्रमा स्तरोन्नति",
                en: "Nepal's Graduation from Least Developed Country (LDC) Category"
            ),
            summary: BilingualText(
                ne: "संयुक्त राष्ट्रसङ्घीय महासभाको निर्णयअनुसार नेपाल २४ नोभेम्बर २०२६ मा अतिकम विकसित राष्ट्र (LDC) बाट विकासशील राष्ट्रमा स्तरोन्नति हुने कार्यतालिकामा छ। व्यापार सहुलियत र निर्यात प्रतिस्पर्धात्मकता मुख्य विषय हुन्।",
                en: "Per the UN General Assembly resolution, Nepal is scheduled to graduate from the LDC category on 24 November 2026, bringing focus to trade preferences and export competitiveness."
            ),
            examTip: BilingualText(
                ne: "स्तरोन्नति मिति: २४ नोभेम्बर २०२६। मानक: HAI र EVI पूरा।",
                en: "Graduation date: 24 Nov 2026. Criteria met: Human Assets Index (HAI) & EVI."
            )
        ),
        CurrentAffairItem(
            id: "ca-nepal-3",
            category: .nepal,
            date: BilingualText(ne: "कार्तिक २०८३", en: "Oct 2026"),
            title: BilingualText(
                ne: "नेपाल–बङ्गलादेश त्रिपक्षीय विद्युत् व्यापार सञ्चालन",
                en: "Nepal–Bangladesh Trilateral Electricity Trade via India"
            ),
            summary: BilingualText(
                ne: "भारतको प्रसारण लाइन प्रयोग गरी नेपालले बङ्गलादेशमा जलविद्युत् निर्यात सुरु गरेको छ। यसले नेपालको क्षेत्रीय ऊर्जा बजार विस्तारमा ऐतिहासिक चरण थपेको छ।",
                en: "Nepal began exporting hydropower to Bangladesh using India's transmission grid, marking a historic milestone in Nepal's regional clean-energy trade."
            ),
            examTip: BilingualText(
                ne: "प्रारम्भिक सम्झौता: ४० मेगावाट, ५ वर्षे अवधि (NEA, NTPC NVVN, BPDB)।",
                en: "Initial agreement: 40 MW for 5 years among NEA, NTPC NVVN, and BPDB."
            )
        ),
        CurrentAffairItem(
            id: "ca-econ-1",
            category: .economy,
            date: BilingualText(ne: "पुस २०८३", en: "Dec 2026"),
            title: BilingualText(
                ne: "नेपाल राष्ट्र बैङ्कको मौद्रिक नीति र विदेशी विनिमय सञ्चिति",
                en: "Nepal Rastra Bank Monetary Policy & Foreign Exchange Reserves"
            ),
            summary: BilingualText(
                ne: "विप्रेषण आप्रवाह र पर्यटन आयमा सुधारसँगै नेपालको विदेशी विनिमय सञ्चिति एक वर्षभन्दा बढीको वस्तु तथा सेवा आयात धान्न पर्याप्त स्तरमा रहेको छ। डिजिटल भुक्तानी र QR कारोबारमा उल्लेखनीय वृद्धि भएको छ।",
                en: "Strong remittance inflows and tourism recovery have kept Nepal's forex reserves above 12 months of merchandise and service imports, alongside rapid QR and digital payment growth."
            ),
            examTip: BilingualText(
                ne: "नेपाल राष्ट्र बैङ्क स्थापना: २०१३ वैशाख १४। केन्द्रीय बैङ्क ऐन: २०५८।",
                en: "NRB established: 14 Baisakh 2013 BS (26 Apr 1956). NRB Act: 2058 BS."
            )
        ),
        CurrentAffairItem(
            id: "ca-econ-2",
            category: .economy,
            date: BilingualText(ne: "मङ्सिर २०८३", en: "Nov 2026"),
            title: BilingualText(
                ne: "सूचना प्रविधि दशक (२०८१–२०९१) र सफ्टवेयर निर्यात प्रोत्साहन",
                en: "IT Decade (2081–2091 BS) & Software Export Incentives"
            ),
            summary: BilingualText(
                ne: "सरकारले वि.सं. २०८१–२०९१ लाई सूचना प्रविधि दशक घोषणा गरी रु. ३० खर्ब बराबरको IT सेवा निर्यात र ५ लाख प्रत्यक्ष तथा १० लाख अप्रत्यक्ष रोजगारी सिर्जना गर्ने लक्ष्य राखेको छ।",
                en: "Nepal declared 2081–2091 BS as the Information Technology Decade, targeting NPR 3 trillion in IT service exports and 1.5 million total jobs."
            ),
            examTip: BilingualText(
                ne: "IT दशक: २०८१–२०९१। निर्यात लक्ष्य: रु. ३० खर्ब।",
                en: "IT Decade: 2081–2091 BS. Export target: NPR 3 trillion."
            )
        ),
        CurrentAffairItem(
            id: "ca-econ-3",
            category: .economy,
            date: BilingualText(ne: "असोज २०८३", en: "Sep 2026"),
            title: BilingualText(
                ne: "राष्ट्रिय जनगणना २०७८ को अन्तिम जनसाङ्ख्यिक सूचक",
                en: "Key Demographic Indicators from National Census 2078 BS"
            ),
            summary: BilingualText(
                ne: "नेपालको कुल जनसङ्ख्या २,९१,६४,५७८ रहेको छ, जसमा महिला ५१.०२% र पुरुष ४८.९८% छन्। वार्षिक जनसङ्ख्या वृद्धिदर ०.९२% र साक्षरता दर ७६.२% पुगेको छ।",
                en: "Nepal's total population stands at 29,164,578 (51.02% female, 48.98% male), with an annual growth rate of 0.92% and national literacy rate of 76.2%."
            ),
            examTip: BilingualText(
                ne: "जनघनत्व: १९८ प्रति वर्ग कि.मी.। सबैभन्दा बढी जनसङ्ख्या भएको प्रदेश: बागमती।",
                en: "Density: 198/sq km. Most populous province: Bagmati; least: Karnali."
            )
        ),
        CurrentAffairItem(
            id: "ca-const-1",
            category: .constitution,
            date: BilingualText(ne: "पुस २०८३", en: "Dec 2026"),
            title: BilingualText(
                ne: "नेपालको संविधान २०७२: मौलिक हक र संवैधानिक आयोगहरू",
                en: "Constitution of Nepal 2072: Fundamental Rights & Constitutional Bodies"
            ),
            summary: BilingualText(
                ne: "नेपालको संविधानमा ३५ भाग, ३०८ धारा र ९ अनुसूची रहेका छन्। भाग ३ (धारा १६–४६) मा ३१ वटा मौलिक हक र भाग २१–२७ मा १३ वटा संवैधानिक आयोगको व्यवस्था छ।",
                en: "The Constitution of Nepal contains 35 Parts, 308 Articles, and 9 Schedules, guaranteeing 31 Fundamental Rights (Part 3, Arts. 16–46) and establishing 13 Constitutional Commissions."
            ),
            examTip: BilingualText(
                ne: "संविधान जारी मिति: २०७२ असोज ३। लोक सेवा आयोग: भाग २३ (धारा २४२–२४४)।",
                en: "Promulgated: 3 Ashwin 2072 BS. Public Service Commission: Part 23 (Arts. 242–244)."
            )
        ),
        CurrentAffairItem(
            id: "ca-const-2",
            category: .constitution,
            date: BilingualText(ne: "मङ्सिर २०८३", en: "Nov 2026"),
            title: BilingualText(
                ne: "सङ्घीयतामा तीन तहको अधिकार सूची (अनुसूची ५–९)",
                en: "Distribution of State Powers Across Three Tiers (Schedules 5–9)"
            ),
            summary: BilingualText(
                ne: "सङ्घको एकल अधिकार अनुसूची ५ (३५ विषय), प्रदेशको अनुसूची ६ (२१ विषय), सङ्घ–प्रदेश साझा अनुसूची ७ (२५ विषय), स्थानीय तहको अनुसूची ८ (२२ विषय) र तीनै तहको साझा अनुसूची ९ (१५ विषय) मा छ।",
                en: "Exclusive powers: Federal Schedule 5 (35 items), Province Schedule 6 (21), Local Schedule 8 (22); Concurrent: Federal-Province Schedule 7 (25), All Three Tiers Schedule 9 (15)."
            ),
            examTip: BilingualText(
                ne: "याद गर्ने सूत्र: ३५–२१–२५–२२–१५ (अनुसूची ५ देखि ९ सम्म)।",
                en: "Quick mnemonic: 35–21–25–22–15 for Schedules 5 through 9."
            )
        ),
        CurrentAffairItem(
            id: "ca-const-3",
            category: .constitution,
            date: BilingualText(ne: "कार्तिक २०८३", en: "Oct 2026"),
            title: BilingualText(
                ne: "सुशासन (व्यवस्थापन तथा सञ्चालन) ऐन २०६४ र नागरिक बडापत्र",
                en: "Good Governance Act 2064 BS & Citizen Charter Standards"
            ),
            summary: BilingualText(
                ne: "सार्वजनिक सेवा प्रवाहलाई पारदर्शी, उत्तरदायी र नागरिकमैत्री बनाउन प्रत्येक सरकारी कार्यालयमा नागरिक बडापत्र, सूचना अधिकारी र गुनासो सुन्ने अधिकारीको अनिवार्य व्यवस्था छ।",
                en: "To ensure transparent, accountable public service delivery, every government office must maintain a Citizen Charter, Information Officer, and Grievance Handling Officer."
            ),
            examTip: BilingualText(
                ne: "सूचनाको हक सम्बन्धी ऐन: २०६४। सामान्य सूचना १५ दिनभित्र उपलब्ध गराउनुपर्छ।",
                en: "Right to Information Act: 2064 BS. Standard information must be provided within 15 days."
            )
        ),
        CurrentAffairItem(
            id: "ca-intl-1",
            category: .international,
            date: BilingualText(ne: "पुस २०८३", en: "Dec 2026"),
            title: BilingualText(
                ne: "संयुक्त राष्ट्रसङ्घ शान्ति सेनामा नेपालको अग्रणी योगदान",
                en: "Nepal's Leading Contribution to UN Peacekeeping Operations"
            ),
            summary: BilingualText(
                ne: "नेपाल संयुक्त राष्ट्रसङ्घीय शान्ति स्थापना कार्यमा सुरक्षाकर्मी पठाउने विश्वकै अग्रणी राष्ट्रहरूमध्ये पर्छ। नेपाली सेना, नेपाल प्रहरी र सशस्त्र प्रहरी बल विभिन्न मिसनमा तैनाथ छन्।",
                en: "Nepal consistently ranks among the top troop- and police-contributing nations to UN Peacekeeping missions worldwide, deploying personnel from the Nepali Army, Nepal Police, and APF."
            ),
            examTip: BilingualText(
                ne: "नेपाल UN सदस्य: १४ डिसेम्बर १९५५। पहिलो शान्ति मिसन: UNOGIL (लेबनान, १९५८)।",
                en: "Nepal joined UN: 14 Dec 1955. First peacekeeping mission: UNOGIL (Lebanon, 1958)."
            )
        ),
        CurrentAffairItem(
            id: "ca-intl-2",
            category: .international,
            date: BilingualText(ne: "मङ्सिर २०८३", en: "Nov 2026"),
            title: BilingualText(
                ne: "सार्क (SAARC) र बिम्स्टेक (BIMSTEC) क्षेत्रीय सहकार्य",
                en: "SAARC & BIMSTEC Regional Cooperation Frameworks"
            ),
            summary: BilingualText(
                ne: "सार्कको सचिवालय काठमाडौँमा अवस्थित छ (स्थापना ८ डिसेम्बर १९८५, ८ सदस्य)। बिम्स्टेकको सचिवालय ढाकामा छ (स्थापना ६ जुन १९९७, ७ सदस्य) जसमा नेपाल २००४ मा सदस्य बनेको हो।",
                en: "SAARC Secretariat is in Kathmandu (est. 8 Dec 1985, 8 members). BIMSTEC Secretariat is in Dhaka (est. 6 Jun 1997, 7 members), which Nepal joined in February 2004."
            ),
            examTip: BilingualText(
                ne: "सार्कको कान्छो सदस्य: अफगानिस्तान (२००७)। बिम्स्टेक बडापत्र लागू: २० मे २०२४।",
                en: "Newest SAARC member: Afghanistan (2007). BIMSTEC Charter entered into force: 20 May 2024."
            )
        ),
        CurrentAffairItem(
            id: "ca-intl-3",
            category: .international,
            date: BilingualText(ne: "कार्तिक २०८३", en: "Oct 2026"),
            title: BilingualText(
                ne: "जलवायु परिवर्तन र हिमाली राष्ट्रहरूको 'लस एण्ड ड्यामेज' कोष मुद्दा",
                en: "Climate Change & Mountain Nations' Loss and Damage Fund Advocacy"
            ),
            summary: BilingualText(
                ne: "हिमताल विस्फोट र हिमनदी पग्लने जोखिम बढिरहेकाले नेपालले अन्तर्राष्ट्रिय जलवायु सम्मेलन (COP) मा हिमाली पारिस्थितिक प्रणाली संरक्षण र जलवायु वित्तमा पहुँचको आवाज उठाइरहेको छ।",
                en: "Facing accelerating glacial melt and GLOF risks, Nepal actively advocates at UN Climate Conferences (COP) for mountain ecosystem protection and direct access to the Loss and Damage Fund."
            ),
            examTip: BilingualText(
                ne: "पेरिस सम्झौता: २०१५ (लक्ष्य: तापक्रम वृद्धि १.५°C भित्र सीमित गर्ने)।",
                en: "Paris Agreement: 2015 (target: limit global warming to 1.5°C above pre-industrial levels)."
            )
        )
    ]

    static let quizSets: [QuizSet] = [
        QuizSet(
            id: "set-kharidar-gk",
            level: .kharidar,
            isPastSet: true,
            title: BilingualText(ne: "खरिदार प्रथम पत्र — विगतका प्रश्न सेट १", en: "Kharidar Paper I — Past Questions Set 1"),
            subtitle: BilingualText(ne: "नेपालको भूगोल, इतिहास र सामान्य ज्ञान", en: "Nepal Geography, History & General Knowledge"),
            yearLabel: BilingualText(ne: "PSC नमुना २०८१", en: "PSC Past 2081"),
            questions: [
                QuizQuestion(
                    id: "kh-1",
                    prompt: BilingualText(
                        ne: "नेपालको सबैभन्दा गहिरो ताल कुन हो?",
                        en: "Which is the deepest lake in Nepal?"
                    ),
                    options: [
                        BilingualText(ne: "रारा ताल", en: "Rara Lake"),
                        BilingualText(ne: "शे–फोक्सुण्डो ताल", en: "Shey Phoksundo Lake"),
                        BilingualText(ne: "तिलिचो ताल", en: "Tilicho Lake"),
                        BilingualText(ne: "फेवा ताल", en: "Phewa Lake")
                    ],
                    correctIndex: 1,
                    explanation: BilingualText(
                        ne: "डोल्पा जिल्लामा अवस्थित शे–फोक्सुण्डो ताल (गहिराइ करिब १४५ मिटर) नेपालको सबैभन्दा गहिरो ताल हो। रारा सबैभन्दा ठूलो ताल हो।",
                        en: "Located in Dolpa district, Shey Phoksundo Lake (~145 m deep) is Nepal's deepest lake, while Rara is the largest."
                    ),
                    tag: BilingualText(ne: "भूगोल", en: "Geography")
                ),
                QuizQuestion(
                    id: "kh-2",
                    prompt: BilingualText(
                        ne: "नेपालको संविधान २०७२ कहिले जारी भएको हो?",
                        en: "When was the Constitution of Nepal 2072 promulgated?"
                    ),
                    options: [
                        BilingualText(ne: "२०७२ असोज १", en: "1 Ashwin 2072 BS"),
                        BilingualText(ne: "२०७२ असोज ३", en: "3 Ashwin 2072 BS"),
                        BilingualText(ne: "२०७२ भदौ ३०", en: "30 Bhadra 2072 BS"),
                        BilingualText(ne: "२०७२ कात्तिक ३", en: "3 Kartik 2072 BS")
                    ],
                    correctIndex: 1,
                    explanation: BilingualText(
                        ne: "नेपालको संविधान २०७२ असोज ३ गते (२० सेप्टेम्बर २०१५) राष्ट्रपति डा. रामवरण यादवद्वारा जारी गरिएको हो।",
                        en: "The Constitution of Nepal was promulgated on 3 Ashwin 2072 BS (20 September 2015) by President Dr. Ram Baran Yadav."
                    ),
                    tag: BilingualText(ne: "संविधान", en: "Constitution")
                ),
                QuizQuestion(
                    id: "kh-3",
                    prompt: BilingualText(
                        ne: "नेपालमा कतिवटा स्थानीय तह रहेका छन्?",
                        en: "How many local levels (local governments) are there in Nepal?"
                    ),
                    options: [
                        BilingualText(ne: "७४४", en: "744"),
                        BilingualText(ne: "७५३", en: "753"),
                        BilingualText(ne: "७६१", en: "761"),
                        BilingualText(ne: "७७५", en: "775")
                    ],
                    correctIndex: 1,
                    explanation: BilingualText(
                        ne: "नेपालमा कुल ७५३ स्थानीय तह छन्: ६ महानगरपालिका, ११ उपमहानगरपालिका, २७६ नगरपालिका र ४६० गाउँपालिका।",
                        en: "Nepal has 753 local levels: 6 Metropolitan Cities, 11 Sub-Metropolitan Cities, 276 Municipalities, and 460 Rural Municipalities."
                    ),
                    tag: BilingualText(ne: "प्रशासन", en: "Administration")
                ),
                QuizQuestion(
                    id: "kh-4",
                    prompt: BilingualText(
                        ne: "नेपालको पहिलो राष्ट्रिय निकुञ्ज कुन हो?",
                        en: "Which is the first National Park of Nepal?"
                    ),
                    options: [
                        BilingualText(ne: "सगरमाथा राष्ट्रिय निकुञ्ज", en: "Sagarmatha National Park"),
                        BilingualText(ne: "बर्दिया राष्ट्रिय निकुञ्ज", en: "Bardiya National Park"),
                        BilingualText(ne: "चितवन राष्ट्रिय निकुञ्ज", en: "Chitwan National Park"),
                        BilingualText(ne: "लाङटाङ राष्ट्रिय निकुञ्ज", en: "Langtang National Park")
                    ],
                    correctIndex: 2,
                    explanation: BilingualText(
                        ne: "चितवन राष्ट्रिय निकुञ्ज वि.सं. २०३० (सन् १९७३) मा स्थापना भएको नेपालको पहिलो राष्ट्रिय निकुञ्ज हो, जुन सन् १९८४ मा युनेस्को विश्व सम्पदा सूचीमा सूचीकृत भयो।",
                        en: "Chitwan National Park, established in 2030 BS (1973), is Nepal's first national park and was listed as a UNESCO World Heritage Site in 1984."
                    ),
                    tag: BilingualText(ne: "वातावरण", en: "Environment")
                )
            ]
        ),
        QuizSet(
            id: "set-nasu-const",
            level: .nayabSubba,
            isPastSet: true,
            title: BilingualText(ne: "नायब सुब्बा — संविधान र शासन व्यवस्था", en: "Nayab Subba — Constitution & Governance"),
            subtitle: BilingualText(ne: "धारा, अनुसूची र संवैधानिक निकायहरू", en: "Articles, Schedules & Constitutional Bodies"),
            yearLabel: BilingualText(ne: "PSC विगत २०८०/८१", en: "PSC Past 2080/81"),
            questions: [
                QuizQuestion(
                    id: "ns-1",
                    prompt: BilingualText(
                        ne: "लोक सेवा आयोगको व्यवस्था नेपालको संविधानको कुन भागमा छ?",
                        en: "In which Part of the Constitution of Nepal is the Public Service Commission provisioned?"
                    ),
                    options: [
                        BilingualText(ne: "भाग २१", en: "Part 21"),
                        BilingualText(ne: "भाग २२", en: "Part 22"),
                        BilingualText(ne: "भाग २३", en: "Part 23"),
                        BilingualText(ne: "भाग २४", en: "Part 24")
                    ],
                    correctIndex: 2,
                    explanation: BilingualText(
                        ne: "भाग २३ (धारा २४२ देखि २४४ सम्म) मा लोक सेवा आयोगको गठन, काम, कर्तव्य र अधिकारको व्यवस्था छ।",
                        en: "Part 23 (Articles 242–244) covers the formation, functions, duties, and powers of the Public Service Commission."
                    ),
                    tag: BilingualText(ne: "संविधान", en: "Constitution")
                ),
                QuizQuestion(
                    id: "ns-2",
                    prompt: BilingualText(
                        ne: "सङ्घ, प्रदेश र स्थानीय तहको साझा अधिकार सूची कुन अनुसूचीमा छ?",
                        en: "Which Schedule lists the concurrent powers of Federation, Province, and Local Level?"
                    ),
                    options: [
                        BilingualText(ne: "अनुसूची ६", en: "Schedule 6"),
                        BilingualText(ne: "अनुसूची ७", en: "Schedule 7"),
                        BilingualText(ne: "अनुसूची ८", en: "Schedule 8"),
                        BilingualText(ne: "अनुसूची ९", en: "Schedule 9")
                    ],
                    correctIndex: 3,
                    explanation: BilingualText(
                        ne: "अनुसूची ९ मा सङ्घ, प्रदेश र स्थानीय तहको साझा अधिकारका १५ वटा विषयहरू उल्लेख छन्।",
                        en: "Schedule 9 enumerates 15 concurrent powers shared among the Federation, Provinces, and Local Levels."
                    ),
                    tag: BilingualText(ne: "सङ्घीयता", en: "Federalism")
                ),
                QuizQuestion(
                    id: "ns-3",
                    prompt: BilingualText(
                        ne: "अख्तियार दुरुपयोग अनुसन्धान आयोगको गठन कुन धाराअनुसार हुन्छ?",
                        en: "Under which Article is the Commission for the Investigation of Abuse of Authority (CIAA) formed?"
                    ),
                    options: [
                        BilingualText(ne: "धारा २३८", en: "Article 238"),
                        BilingualText(ne: "धारा २४०", en: "Article 240"),
                        BilingualText(ne: "धारा २४५", en: "Article 245"),
                        BilingualText(ne: "धारा २४८", en: "Article 248")
                    ],
                    correctIndex: 0,
                    explanation: BilingualText(
                        ne: "धारा २३८ मा अख्तियार दुरुपयोग अनुसन्धान आयोगको गठन (प्रमुख आयुक्त र अन्य ४ आयुक्त) को व्यवस्था छ।",
                        en: "Article 238 provides for the CIAA consisting of a Chief Commissioner and four other Commissioners."
                    ),
                    tag: BilingualText(ne: "संवैधानिक निकाय", en: "Constitutional Body")
                ),
                QuizQuestion(
                    id: "ns-4",
                    prompt: BilingualText(
                        ne: "नेपालमा बजेट (राजस्व र व्ययको अनुमान) सङ्घीय संसद्मा कहिले पेस गरिन्छ?",
                        en: "On which date must the federal budget be presented to Nepal's Federal Parliament?"
                    ),
                    options: [
                        BilingualText(ne: "जेठ १ गते", en: "1 Jestha"),
                        BilingualText(ne: "जेठ १५ गते", en: "15 Jestha"),
                        BilingualText(ne: "असार १ गते", en: "1 Ashadh"),
                        BilingualText(ne: "साउन १ गते", en: "1 Shrawan")
                    ],
                    correctIndex: 1,
                    explanation: BilingualText(
                        ne: "संविधानको धारा ११९(३) अनुसार नेपाल सरकारको अर्थमन्त्रीले प्रत्येक वर्ष जेठ महिनाको १५ गते सङ्घीय संसद्मा बजेट पेस गर्नुपर्छ।",
                        en: "Under Article 119(3) of the Constitution, the Finance Minister must table the annual budget on 15 Jestha each year."
                    ),
                    tag: BilingualText(ne: "अर्थ/संविधान", en: "Finance")
                )
            ]
        ),
        QuizSet(
            id: "set-officer-intl",
            level: .sectionOfficer,
            isPastSet: true,
            title: BilingualText(ne: "शाखा अधिकृत — अन्तर्राष्ट्रिय सम्बन्ध र अर्थतन्त्र", en: "Section Officer — International Affairs & Economy"),
            subtitle: BilingualText(ne: "UN, SAARC, BIMSTEC र आर्थिक योजना", en: "UN, SAARC, BIMSTEC & Economic Planning"),
            yearLabel: BilingualText(ne: "PSC विगत २०८१", en: "PSC Past 2081"),
            questions: [
                QuizQuestion(
                    id: "so-1",
                    prompt: BilingualText(
                        ne: "नेपालले संयुक्त राष्ट्रसङ्घ (UN) को सदस्यता कहिले प्राप्त गरेको हो?",
                        en: "When did Nepal become a member of the United Nations?"
                    ),
                    options: [
                        BilingualText(ne: "सन् १९५० डिसेम्बर १४", en: "14 December 1950"),
                        BilingualText(ne: "सन् १९५५ डिसेम्बर १४", en: "14 December 1955"),
                        BilingualText(ne: "सन् १९५६ डिसेम्बर १०", en: "10 December 1956"),
                        BilingualText(ne: "सन् १९५८ अक्टोबर २४", en: "24 October 1958")
                    ],
                    correctIndex: 1,
                    explanation: BilingualText(
                        ne: "नेपाल सन् १९५५ डिसेम्बर १४ मा संयुक्त राष्ट्रसङ्घको सदस्य (७२औँ सदस्य राष्ट्र) बनेको हो।",
                        en: "Nepal was admitted to the United Nations on 14 December 1955 as part of the package deal of 16 nations."
                    ),
                    tag: BilingualText(ne: "अन्तर्राष्ट्रिय", en: "International")
                ),
                QuizQuestion(
                    id: "so-2",
                    prompt: BilingualText(
                        ne: "दिगो विकास लक्ष्य (SDGs 2016–2030) मा कतिवटा लक्ष्य र परिमाणात्मक लक्ष्य छन्?",
                        en: "How many Goals and Targets are in the UN Sustainable Development Goals (SDGs)?"
                    ),
                    options: [
                        BilingualText(ne: "१५ लक्ष्य र १५० परिमाणात्मक लक्ष्य", en: "15 Goals & 150 Targets"),
                        BilingualText(ne: "१७ लक्ष्य र १६९ परिमाणात्मक लक्ष्य", en: "17 Goals & 169 Targets"),
                        BilingualText(ne: "१८ लक्ष्य र १७० परिमाणात्मक लक्ष्य", en: "18 Goals & 170 Targets"),
                        BilingualText(ne: "२० लक्ष्य र २०० परिमाणात्मक लक्ष्य", en: "20 Goals & 200 Targets")
                    ],
                    correctIndex: 1,
                    explanation: BilingualText(
                        ne: "संयुक्त राष्ट्रसङ्घको एजेन्डा २०३० अन्तर्गत १७ वटा दिगो विकास लक्ष्य (SDGs) र १६९ वटा परिमाणात्मक लक्ष्यहरू छन्।",
                        en: "The UN 2030 Agenda comprises 17 Sustainable Development Goals and 169 associated targets."
                    ),
                    tag: BilingualText(ne: "विकास", en: "Development")
                ),
                QuizQuestion(
                    id: "so-3",
                    prompt: BilingualText(
                        ne: "नेपालमा योजनाबद्ध विकासको सुरुवात कुन वर्षबाट भएको हो?",
                        en: "In which year did planned economic development begin in Nepal?"
                    ),
                    options: [
                        BilingualText(ne: "वि.सं. २००७", en: "2007 BS"),
                        BilingualText(ne: "वि.सं. २०१३", en: "2013 BS"),
                        BilingualText(ne: "वि.सं. २०१५", en: "2015 BS"),
                        BilingualText(ne: "वि.सं. २०१७", en: "2017 BS")
                    ],
                    correctIndex: 1,
                    explanation: BilingualText(
                        ne: "वि.सं. २०१३ सालमा प्रथम पञ्चवर्षीय योजना (२०१३–२०१८) लागू भएपछि नेपालमा योजनाबद्ध विकासको सुरुवात भएको हो।",
                        en: "Planned development in Nepal started in 2013 BS (1956) with the First Five-Year Plan (2013–2018 BS)."
                    ),
                    tag: BilingualText(ne: "अर्थतन्त्र", en: "Economy")
                ),
                QuizQuestion(
                    id: "so-4",
                    prompt: BilingualText(
                        ne: "नेपाल विश्व व्यापार सङ्गठन (WTO) को कतिऔँ सदस्य राष्ट्र हो?",
                        en: "Which numbered member of the World Trade Organization (WTO) is Nepal?"
                    ),
                    options: [
                        BilingualText(ne: "१४५औँ", en: "145th"),
                        BilingualText(ne: "१४७औँ", en: "147th"),
                        BilingualText(ne: "१५०औँ", en: "150th"),
                        BilingualText(ne: "१५३औँ", en: "153rd")
                    ],
                    correctIndex: 1,
                    explanation: BilingualText(
                        ne: "नेपाल २३ अप्रिल २००४ मा विश्व व्यापार सङ्गठन (WTO) को १४७औँ सदस्य राष्ट्र बनेको हो।",
                        en: "Nepal joined the WTO on 23 April 2004 as its 147th member — the first LDC to accede through the full working-party process."
                    ),
                    tag: BilingualText(ne: "व्यापार", en: "Trade")
                )
            ]
        ),
        QuizSet(
            id: "set-kharidar-history",
            level: .kharidar,
            isPastSet: false,
            title: BilingualText(ne: "नेपालको इतिहास र संस्कृति द्रुत अभ्यास", en: "Nepal History & Culture Rapid Drill"),
            subtitle: BilingualText(ne: "लिच्छवि, मल्ल र आधुनिक नेपाल", en: "Licchavi, Malla & Modern Nepal"),
            yearLabel: BilingualText(ne: "दैनिक अभ्यास", en: "Daily Drill"),
            questions: [
                QuizQuestion(
                    id: "hi-1",
                    prompt: BilingualText(
                        ne: "लिच्छविकालमा 'मानगृह' को निर्माण कसले गराएका थिए?",
                        en: "Who built the 'Managriha' palace during the Licchavi period?"
                    ),
                    options: [
                        BilingualText(ne: "अंशुवर्मा", en: "Amshuverma"),
                        BilingualText(ne: "मानदेव", en: "Mandev"),
                        BilingualText(ne: "नरेन्द्रदेव", en: "Narendradev"),
                        BilingualText(ne: "जयदेव द्वितीय", en: "Jayadev II")
                    ],
                    correctIndex: 1,
                    explanation: BilingualText(
                        ne: "राजा मानदेवले मानगृहको निर्माण गराएका थिए, जबकि अंशुवर्माले कैलाशकूट भवन बनाएका थिए।",
                        en: "King Mandev built Managriha, whereas King Amshuverma later built the famous Kailashkut Bhawan."
                    ),
                    tag: BilingualText(ne: "इतिहास", en: "History")
                ),
                QuizQuestion(
                    id: "hi-2",
                    prompt: BilingualText(
                        ne: "गोरखापत्रको प्रकाशन कहिलेदेखि सुरु भएको हो?",
                        en: "When did publication of Gorkhapatra begin?"
                    ),
                    options: [
                        BilingualText(ne: "वि.सं. १९५५ साउन", en: "Shrawan 1955 BS"),
                        BilingualText(ne: "वि.सं. १९५८ वैशाख २४", en: "24 Baisakh 1958 BS"),
                        BilingualText(ne: "वि.सं. १९६० जेठ १", en: "1 Jestha 1960 BS"),
                        BilingualText(ne: "वि.सं. १९७५ वैशाख १", en: "1 Baisakh 1975 BS")
                    ],
                    correctIndex: 1,
                    explanation: BilingualText(
                        ne: "देवशमशेरको पालामा वि.सं. १९५८ वैशाख २४ गते साप्ताहिक रूपमा गोरखापत्रको प्रकाशन सुरु भएको हो।",
                        en: "Gorkhapatra began publishing as a weekly on 24 Baisakh 1958 BS (1901) during Prime Minister Dev Shumsher's tenure."
                    ),
                    tag: BilingualText(ne: "इतिहास", en: "History")
                ),
                QuizQuestion(
                    id: "hi-3",
                    prompt: BilingualText(
                        ne: "नेपालको पहिलो आधुनिक कलेज 'त्रिचन्द्र कलेज' को स्थापना कहिले भयो?",
                        en: "When was Tri-Chandra College, Nepal's first modern college, established?"
                    ),
                    options: [
                        BilingualText(ne: "वि.सं. १९७५", en: "1975 BS"),
                        BilingualText(ne: "वि.सं. १९८०", en: "1980 BS"),
                        BilingualText(ne: "वि.सं. १९९०", en: "1990 BS"),
                        BilingualText(ne: "वि.सं. २०१६", en: "2016 BS")
                    ],
                    correctIndex: 0,
                    explanation: BilingualText(
                        ne: "चन्द्रशमशेरको पालामा वि.सं. १९७५ भदौ १२ गते त्रिचन्द्र कलेज स्थापना भएको हो।",
                        en: "Tri-Chandra College was established in 1975 BS (1918) during the reign of Prime Minister Chandra Shumsher."
                    ),
                    tag: BilingualText(ne: "शिक्षा", en: "Education")
                ),
                QuizQuestion(
                    id: "hi-4",
                    prompt: BilingualText(
                        ne: "सुगौली सन्धिमा नेपालको तर्फबाट कसले हस्ताक्षर गरेका थिए?",
                        en: "Who signed the Treaty of Sugauli on behalf of Nepal?"
                    ),
                    options: [
                        BilingualText(ne: "भीमसेन थापा", en: "Bhimsen Thapa"),
                        BilingualText(ne: "गजराज मिश्र र चन्द्रशेखर उपाध्याय", en: "Gajaraj Mishra & Chandra Shekhar Upadhyaya"),
                        BilingualText(ne: "अमरसिंह थापा", en: "Amar Singh Thapa"),
                        BilingualText(ne: "बलभद्र कुँवर", en: "Balbhadra Kunwar")
                    ],
                    correctIndex: 1,
                    explanation: BilingualText(
                        ne: "सन् १८१५ डिसेम्बर २ मा हस्ताक्षरित र १८१६ मार्च ४ मा अनुमोदित सुगौली सन्धिमा नेपालतर्फबाट गजराज मिश्र र चन्द्रशेखर उपाध्यायले हस्ताक्षर गरेका थिए।",
                        en: "Signed on 2 Dec 1815 and ratified on 4 Mar 1816, the Treaty of Sugauli was signed for Nepal by Raj Guru Gajaraj Mishra and Chandra Shekhar Upadhyaya."
                    ),
                    tag: BilingualText(ne: "इतिहास", en: "History")
                )
            ]
        ),
        QuizSet(
            id: "set-nasu-science",
            level: .nayabSubba,
            isPastSet: false,
            title: BilingualText(ne: "विज्ञान, प्रविधि र IQ अभ्यास", en: "Science, Tech & IQ Practice"),
            subtitle: BilingualText(ne: "दैनिक विज्ञान, आईटी र तार्किक प्रश्नहरू", en: "Everyday Science, IT & Reasoning"),
            yearLabel: BilingualText(ne: "अभ्यास सेट", en: "Practice Set"),
            questions: [
                QuizQuestion(
                    id: "sc-1",
                    prompt: BilingualText(
                        ne: "वायुमण्डलमा सबैभन्दा बढी पाइने ग्यास कुन हो?",
                        en: "Which gas is most abundant in Earth's atmosphere?"
                    ),
                    options: [
                        BilingualText(ne: "अक्सिजन (२१%)", en: "Oxygen (21%)"),
                        BilingualText(ne: "नाइट्रोजन (७८%)", en: "Nitrogen (78%)"),
                        BilingualText(ne: "आर्गन (०.९३%)", en: "Argon (0.93%)"),
                        BilingualText(ne: "कार्बन डाइअक्साइड (०.०४%)", en: "Carbon Dioxide (0.04%)")
                    ],
                    correctIndex: 1,
                    explanation: BilingualText(
                        ne: "पृथ्वीको वायुमण्डलमा नाइट्रोजन करिब ७८.०८% र अक्सिजन करिब २०.९५% पाइन्छ।",
                        en: "Earth's atmosphere consists of about 78.08% nitrogen and 20.95% oxygen."
                    ),
                    tag: BilingualText(ne: "विज्ञान", en: "Science")
                ),
                QuizQuestion(
                    id: "sc-2",
                    prompt: BilingualText(
                        ne: "यदि २, ६, १२, २०, ३०, ? छ भने अर्को सङ्ख्या कुन हुन्छ?",
                        en: "In the sequence 2, 6, 12, 20, 30, ?, what is the next number?"
                    ),
                    options: [
                        BilingualText(ne: "३८", en: "38"),
                        BilingualText(ne: "४०", en: "40"),
                        BilingualText(ne: "४२", en: "42"),
                        BilingualText(ne: "४४", en: "44")
                    ],
                    correctIndex: 2,
                    explanation: BilingualText(
                        ne: "अन्तर क्रमशः +४, +६, +८, +१०, +१२ बढ्दै गएको छ। त्यसैले ३० + १२ = ४२ (अर्थात् ६ × ७ = ४२)।",
                        en: "Differences increase by 2 each step (+4, +6, +8, +10, +12). Thus 30 + 12 = 42 (or n(n+1) for n=6)."
                    ),
                    tag: BilingualText(ne: "IQ", en: "IQ")
                ),
                QuizQuestion(
                    id: "sc-3",
                    prompt: BilingualText(
                        ne: "नेपालको पहिलो नानो स्याटेलाइट 'नेपाली स्याट–१' कहिले प्रक्षेपण गरियो?",
                        en: "When was Nepal's first nanosatellite 'NepaliSat-1' launched?"
                    ),
                    options: [
                        BilingualText(ne: "२०७५ वैशाख ५", en: "5 Baisakh 2075 BS"),
                        BilingualText(ne: "२०७६ वैशाख ५", en: "5 Baisakh 2076 BS"),
                        BilingualText(ne: "२०७७ जेठ ५", en: "5 Jestha 2077 BS"),
                        BilingualText(ne: "२०७८ असार ५", en: "5 Ashadh 2078 BS")
                    ],
                    correctIndex: 1,
                    explanation: BilingualText(
                        ne: "नेपाली स्याट–१ वि.सं. २०७६ वैशाख ५ (१८ अप्रिल २०१९) मा अमेरिकाको भर्जिनियाबाट प्रक्षेपण गरिएको थियो।",
                        en: "NepaliSat-1 was launched on 5 Baisakh 2076 BS (18 April 2019) from Virginia, USA."
                    ),
                    tag: BilingualText(ne: "प्रविधि", en: "Tech")
                ),
                QuizQuestion(
                    id: "sc-4",
                    prompt: BilingualText(
                        ne: "रगत जम्न मद्दत गर्ने भिटामिन कुन हो?",
                        en: "Which vitamin is essential for blood clotting?"
                    ),
                    options: [
                        BilingualText(ne: "भिटामिन A", en: "Vitamin A"),
                        BilingualText(ne: "भिटामिन C", en: "Vitamin C"),
                        BilingualText(ne: "भिटामिन D", en: "Vitamin D"),
                        BilingualText(ne: "भिटामिन K", en: "Vitamin K")
                    ],
                    correctIndex: 3,
                    explanation: BilingualText(
                        ne: "भिटामिन K ले रगत जम्ने प्रक्रियामा आवश्यक प्रोटिन उत्पादन गर्न मद्दत गर्छ।",
                        en: "Vitamin K is required for synthesizing proteins essential for blood coagulation."
                    ),
                    tag: BilingualText(ne: "स्वास्थ्य", en: "Health")
                )
            ]
        )
    ]
}
