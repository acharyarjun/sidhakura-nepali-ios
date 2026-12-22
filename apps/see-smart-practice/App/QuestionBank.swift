import Foundation

enum QuestionBank {
    static let subjects: [SubjectInfo] = [
        // 1. Compulsory Mathematics
        SubjectInfo(
            id: .math,
            titleEn: "Compulsory Mathematics",
            titleNp: "अनिवार्य गणित",
            shortTitle: "C. Math",
            iconName: "function",
            accentKey: "navy",
            chapters: [
                Chapter(
                    id: "math-sets",
                    subjectId: .math,
                    titleEn: "Sets & Venn Diagrams",
                    titleNp: "समूह र भेन चित्र",
                    formulaNotes: [
                        FormulaNote(id: "fn-m1", title: "Two-Set Cardinality", body: "n(A ∪ B) = n(A) + n(B) − n(A ∩ B);  n₀(A) = n(A) − n(A ∩ B)"),
                        FormulaNote(id: "fn-m2", title: "Complement Rule", body: "n(U) = n(A ∪ B) + n((A ∪ B)')")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "m-set-1",
                            subjectId: .math,
                            chapterId: "math-sets",
                            promptEn: "In a survey of 100 SEE students, 65 like Math, 50 like Science, and 25 like both. How many like neither?",
                            promptNp: "१०० जना विद्यार्थीमध्ये ६५ ले गणित, ५० ले विज्ञान र २५ ले दुवै मन पराउँछन् भने कति जनाले दुवै मन पराउँदैनन्?",
                            options: ["10", "15", "20", "25"],
                            correctIndex: 0,
                            explanation: "n(M ∪ S) = 65 + 50 − 25 = 90. Neither = 100 − 90 = 10."
                        ),
                        SEEQuestion(
                            id: "m-set-2",
                            subjectId: .math,
                            chapterId: "math-sets",
                            promptEn: "If n(A) = 40, n(B) = 32, and n(A ∩ B) = 12, what is n₀(A) (only A)?",
                            promptNp: "यदि n(A) = 40, n(B) = 32 र n(A ∩ B) = 12 भए n₀(A) कति हुन्छ?",
                            options: ["20", "28", "32", "52"],
                            correctIndex: 1,
                            explanation: "Only A: n₀(A) = n(A) − n(A ∩ B) = 40 − 12 = 28."
                        ),
                        SEEQuestion(
                            id: "m-set-3",
                            subjectId: .math,
                            chapterId: "math-sets",
                            promptEn: "Which expression represents elements in B only?",
                            promptNp: "केवल समूह B मा मात्र पर्ने सदस्यलाई कुन सूत्रले जनाउँछ?",
                            options: ["n(A ∪ B) − n(B)", "n(B) − n(A ∩ B)", "n(U) − n(A)", "n(A) + n(B)"],
                            correctIndex: 1,
                            explanation: "Elements belonging only to B equal n(B) minus the intersection n(A ∩ B)."
                        )
                    ]
                ),
                Chapter(
                    id: "math-finance",
                    subjectId: .math,
                    titleEn: "Compound Interest & Growth",
                    titleNp: "चक्रिय ब्याज र जनसंख्या वृद्धि",
                    formulaNotes: [
                        FormulaNote(id: "fn-m3", title: "Annual Compound Amount", body: "CA = P (1 + R/100)^T ;  CI = CA − P"),
                        FormulaNote(id: "fn-m4", title: "Semi-Annual Compounding", body: "CA = P (1 + R/200)^(2T) ;  Depreciation: P_T = P (1 − R/100)^T")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "m-fin-1",
                            subjectId: .math,
                            chapterId: "math-finance",
                            promptEn: "What is the compound amount of Rs. 10,000 at 10% p.a. compounded annually for 2 years?",
                            promptNp: "रु. १०,००० को वार्षिक १०% चक्रिय ब्याजदरले २ वर्षको मिश्रधन कति हुन्छ?",
                            options: ["Rs. 12,000", "Rs. 12,100", "Rs. 12,200", "Rs. 11,500"],
                            correctIndex: 1,
                            explanation: "CA = 10000 × (1 + 0.10)² = 10000 × 1.21 = Rs. 12,100."
                        ),
                        SEEQuestion(
                            id: "m-fin-2",
                            subjectId: .math,
                            chapterId: "math-finance",
                            promptEn: "A motorcycle bought for Rs. 2,00,000 depreciates at 10% per year. Its value after 1 year is:",
                            promptNp: "रु. २,००,००० मा किनिएको मोटरसाइकल वार्षिक १०% ले ह्रास हुँदा १ वर्षपछिको मूल्य कति हुन्छ?",
                            options: ["Rs. 1,90,000", "Rs. 1,80,000", "Rs. 1,75,000", "Rs. 1,62,000"],
                            correctIndex: 1,
                            explanation: "P₁ = 200000 × (1 − 10/100) = Rs. 1,80,000."
                        ),
                        SEEQuestion(
                            id: "m-fin-3",
                            subjectId: .math,
                            chapterId: "math-finance",
                            promptEn: "For semi-annual compounding, the formula for compound interest is:",
                            promptNp: "अर्धवार्षिक चक्रिय ब्याजको सूत्र कुन हो?",
                            options: [
                                "P[(1 + R/100)^T − 1]",
                                "P[(1 + R/200)^(2T) − 1]",
                                "P × T × R / 100",
                                "P[(1 − R/200)^(2T)]"
                            ],
                            correctIndex: 1,
                            explanation: "Semi-annual compounding halves the annual rate (R/200) and doubles the periods (2T)."
                        )
                    ]
                ),
                Chapter(
                    id: "math-mensuration",
                    subjectId: .math,
                    titleEn: "Mensuration (Cylinder, Cone, Sphere)",
                    titleNp: "क्षेत्रमिति (बेलना, सोली र गोला)",
                    formulaNotes: [
                        FormulaNote(id: "fn-m5", title: "Cone & Cylinder", body: "Cylinder V = πr²h, CSA = 2πrh;  Cone V = (1/3)πr²h, CSA = πrl where l = √(r² + h²)"),
                        FormulaNote(id: "fn-m6", title: "Sphere & Hemisphere", body: "Sphere SA = 4πr², V = (4/3)πr³;  Hemisphere TSA = 3πr²")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "m-men-1",
                            subjectId: .math,
                            chapterId: "math-mensuration",
                            promptEn: "A cone has radius 7 cm and slant height 10 cm. What is its curved surface area (π = 22/7)?",
                            promptNp: "अर्धव्यास ७ से.मी. र छड्के उचाइ १० से.मी. भएको सोलीको वक्र सतहको क्षेत्रफल कति हुन्छ?",
                            options: ["154 cm²", "220 cm²", "308 cm²", "440 cm²"],
                            correctIndex: 1,
                            explanation: "CSA = πrl = (22/7) × 7 × 10 = 220 cm²."
                        ),
                        SEEQuestion(
                            id: "m-men-2",
                            subjectId: .math,
                            chapterId: "math-mensuration",
                            promptEn: "What is the total surface area of a solid hemisphere of radius r?",
                            promptNp: "अर्धव्यास r भएको ठोस अर्धगोलाको पूरा सतहको क्षेत्रफल कति हुन्छ?",
                            options: ["2πr²", "3πr²", "4πr²", "(2/3)πr³"],
                            correctIndex: 1,
                            explanation: "Curved surface (2πr²) + circular base (πr²) = 3πr²."
                        )
                    ]
                )
            ]
        ),

        // 2. Science & Technology
        SubjectInfo(
            id: .science,
            titleEn: "Science & Technology",
            titleNp: "विज्ञान तथा प्रविधि",
            shortTitle: "Science",
            iconName: "atom",
            accentKey: "emerald",
            chapters: [
                Chapter(
                    id: "sci-force",
                    subjectId: .science,
                    titleEn: "Force & Gravitation",
                    titleNp: "बल र गुरुत्वाकर्षण",
                    formulaNotes: [
                        FormulaNote(id: "fn-s1", title: "Newton's Law of Gravitation", body: "F = G (m₁m₂) / d², where G = 6.67 × 10⁻¹¹ N·m²/kg²"),
                        FormulaNote(id: "fn-s2", title: "Acceleration Due to Gravity", body: "g = GM / R²;  Earth average g ≈ 9.8 m/s² (max at poles, min at equator)")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "s-frc-1",
                            subjectId: .science,
                            chapterId: "sci-force",
                            promptEn: "If the distance between two masses is doubled while masses remain constant, the gravitational force becomes:",
                            promptNp: "दुई पिण्डबीचको दूरी दोब्बर बनाउँदा गुरुत्वाकर्षण बल कति हुन्छ?",
                            options: ["Half", "One-fourth", "Double", "Four times"],
                            correctIndex: 1,
                            explanation: "F ∝ 1/d². Doubling d makes F equal to 1/2² = 1/4 of the original force."
                        ),
                        SEEQuestion(
                            id: "s-frc-2",
                            subjectId: .science,
                            chapterId: "sci-force",
                            promptEn: "Where on Earth's surface is the value of acceleration due to gravity (g) greatest?",
                            promptNp: "पृथ्वीको सतहमा गुरुत्वप्रवेग (g) को मान सबैभन्दा बढी कहाँ हुन्छ?",
                            options: ["At the Equator", "At the Poles", "On Mt. Everest", "At 45° latitude"],
                            correctIndex: 1,
                            explanation: "Earth is slightly flattened at the poles (smaller radius R), and since g ∝ 1/R², g is greatest at the poles."
                        ),
                        SEEQuestion(
                            id: "s-frc-3",
                            subjectId: .science,
                            chapterId: "sci-force",
                            promptEn: "What is the SI unit of the universal gravitational constant (G)?",
                            promptNp: "गुरुत्वाकर्षण अचर (G) को SI एकाइ कुन हो?",
                            options: ["N·m²/kg²", "m/s²", "N/kg", "kg·m/s"],
                            correctIndex: 0,
                            explanation: "From F = G m₁m₂ / d², G = F d² / (m₁m₂), giving N·m²/kg²."
                        )
                    ]
                ),
                Chapter(
                    id: "sci-electricity",
                    subjectId: .science,
                    titleEn: "Electricity & Magnetism",
                    titleNp: "विद्युत् र चुम्बकत्व",
                    formulaNotes: [
                        FormulaNote(id: "fn-s3", title: "Transformer Ratio", body: "V_s / V_p = N_s / N_p ;  Step-up: N_s > N_p, Step-down: N_s < N_p"),
                        FormulaNote(id: "fn-s4", title: "Electrical Energy", body: "1 kWh (1 Unit) = 1000 W × 1 hour = 3.6 × 10⁶ Joules")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "s-elc-1",
                            subjectId: .science,
                            chapterId: "sci-electricity",
                            promptEn: "A transformer has 200 primary turns and 1000 secondary turns. If primary voltage is 220 V, secondary voltage is:",
                            promptNp: "प्राथमिक क्वाइलमा २०० र द्वितीयकमा १००० फेरा भएको ट्रान्सफर्मरमा २२० V दिँदा द्वितीयक भोल्टेज कति हुन्छ?",
                            options: ["44 V", "220 V", "1100 V", "2200 V"],
                            correctIndex: 2,
                            explanation: "V_s = V_p × (N_s / N_p) = 220 × (1000 / 200) = 1100 V (Step-up transformer)."
                        ),
                        SEEQuestion(
                            id: "s-elc-2",
                            subjectId: .science,
                            chapterId: "sci-electricity",
                            promptEn: "Which principle does an AC generator (dynamo) work on?",
                            promptNp: "विद्युत् जेनेरेटर कुन सिद्धान्तमा काम गर्दछ?",
                            options: ["Archimedes' Principle", "Electromagnetic Induction", "Pascal's Law", "Ohm's Law"],
                            correctIndex: 1,
                            explanation: "Faraday's law of electromagnetic induction converts mechanical energy into electrical energy."
                        )
                    ]
                ),
                Chapter(
                    id: "sci-chemistry",
                    subjectId: .science,
                    titleEn: "Chemical Reactions & Gases",
                    titleNp: "रासायनिक प्रतिक्रिया र ग्यासहरू",
                    formulaNotes: [
                        FormulaNote(id: "fn-s5", title: "Lab Prep of CO₂ & NH₃", body: "CaCO₃ + 2HCl → CaCl₂ + H₂O + CO₂↑ ;  2NH₄Cl + Ca(OH)₂ → CaCl₂ + 2H₂O + 2NH₃↑"),
                        FormulaNote(id: "fn-s6", title: "Catalyst", body: "MnO₂ speeds up decomposition of KClO₃ and H₂O₂ without being consumed.")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "s-chm-1",
                            subjectId: .science,
                            chapterId: "sci-chemistry",
                            promptEn: "Which gas turns lime water milky?",
                            promptNp: "कुन ग्यासले चुनपानीलाई दूधिलो बनाउँछ?",
                            options: ["Ammonia (NH₃)", "Carbon dioxide (CO₂)", "Hydrogen (H₂)", "Nitrogen (N₂)"],
                            correctIndex: 1,
                            explanation: "CO₂ reacts with Ca(OH)₂ to form insoluble white calcium carbonate (CaCO₃)."
                        ),
                        SEEQuestion(
                            id: "s-chm-2",
                            subjectId: .science,
                            chapterId: "sci-chemistry",
                            promptEn: "Ammonia gas (NH₃) is collected in the laboratory by:",
                            promptNp: "प्रयोगशालामा एमोनिया ग्यास कसरी जम्मा गरिन्छ?",
                            options: [
                                "Downward displacement of air",
                                "Upward displacement of air",
                                "Downward displacement of water",
                                "Upward displacement of water"
                            ],
                            correctIndex: 0,
                            explanation: "NH₃ is lighter than air and highly soluble in water, so it is collected by downward displacement of air."
                        )
                    ]
                )
            ]
        ),

        // 3. English
        SubjectInfo(
            id: .english,
            titleEn: "Compulsory English",
            titleNp: "अनिवार्य अंग्रेजी",
            shortTitle: "English",
            iconName: "text.book.closed.fill",
            accentKey: "indigo",
            chapters: [
                Chapter(
                    id: "eng-grammar",
                    subjectId: .english,
                    titleEn: "SEE Grammar Essentials",
                    titleNp: "अंग्रेजी व्याकरण (SEE)",
                    formulaNotes: [
                        FormulaNote(id: "fn-e1", title: "Causative Verbs", body: "have / make + agent + V1 ;  get + agent + to + V1 ;  have / get + object + V3"),
                        FormulaNote(id: "fn-e2", title: "Conditional Sentences", body: "Type 1: If + V1/V5 → will + V1 | Type 2: If + V2 → would + V1 | Type 3: If + had + V3 → would have + V3")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "e-grm-1",
                            subjectId: .english,
                            chapterId: "eng-grammar",
                            promptEn: "Choose the correct tag question: 'Let's revise our SEE notes, _____?'",
                            promptNp: "सही Tag Question छान्नुहोस्: 'Let's revise our SEE notes, _____?'",
                            options: ["will you", "shall we", "don't we", "aren't we"],
                            correctIndex: 1,
                            explanation: "Sentences beginning with 'Let's' always take the question tag 'shall we?'."
                        ),
                        SEEQuestion(
                            id: "e-grm-2",
                            subjectId: .english,
                            chapterId: "eng-grammar",
                            promptEn: "Fill in the blank: 'If she had studied harder, she _____ scored an A+.'",
                            promptNp: "खाली ठाउँ भर्नुहोस्: 'If she had studied harder, she _____ scored an A+.'",
                            options: ["will have", "would have", "would", "had"],
                            correctIndex: 1,
                            explanation: "Type 3 conditional uses 'had + V3' in the if-clause and 'would have + V3' in the main clause."
                        ),
                        SEEQuestion(
                            id: "e-grm-3",
                            subjectId: .english,
                            chapterId: "eng-grammar",
                            promptEn: "Complete the causative sentence: 'I got my bicycle _____ yesterday.'",
                            promptNp: "Causative वाक्य पूरा गर्नुहोस्: 'I got my bicycle _____ yesterday.'",
                            options: ["repair", "to repair", "repaired", "repairing"],
                            correctIndex: 2,
                            explanation: "With an object (my bicycle) and no agent, use 'get + object + V3' (repaired)."
                        ),
                        SEEQuestion(
                            id: "e-grm-4",
                            subjectId: .english,
                            chapterId: "eng-grammar",
                            promptEn: "Choose the correct article: 'He is _____ honest student from Pokhara.'",
                            promptNp: "सही Article छान्नुहोस्: 'He is _____ honest student from Pokhara.'",
                            options: ["a", "an", "the", "no article"],
                            correctIndex: 1,
                            explanation: "'Honest' begins with a silent 'h' and a vowel sound (/ɒ/), so 'an' is used."
                        )
                    ]
                ),
                Chapter(
                    id: "eng-voice",
                    subjectId: .english,
                    titleEn: "Voice & Reported Speech",
                    titleNp: "वाच्य र अप्रत्यक्ष कथन",
                    formulaNotes: [
                        FormulaNote(id: "fn-e3", title: "Passive Voice", body: "Object + auxiliary (be) + V3 + (by + subject). Tense of 'be' matches active verb."),
                        FormulaNote(id: "fn-e4", title: "Reported Speech", body: "Simple Present → Simple Past; Present Perfect → Past Perfect; 'tomorrow' → 'the next day'.")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "e-voc-1",
                            subjectId: .english,
                            chapterId: "eng-voice",
                            promptEn: "Change into passive voice: 'The students planted trees.'",
                            promptNp: "Passive voice मा बदल्नुहोस्: 'The students planted trees.'",
                            options: [
                                "Trees are planted by the students.",
                                "Trees were planted by the students.",
                                "Trees have been planted by the students.",
                                "Trees will be planted by the students."
                            ],
                            correctIndex: 1,
                            explanation: "Simple past active ('planted') becomes 'were + V3' ('were planted') for plural subject 'Trees'."
                        ),
                        SEEQuestion(
                            id: "e-voc-2",
                            subjectId: .english,
                            chapterId: "eng-voice",
                            promptEn: "Indirect speech of: Sita said, 'I am preparing for SEE.'",
                            promptNp: "Indirect speech छान्नुहोस्: Sita said, 'I am preparing for SEE.'",
                            options: [
                                "Sita said that she is preparing for SEE.",
                                "Sita said that she was preparing for SEE.",
                                "Sita said that I was preparing for SEE.",
                                "Sita told she prepared for SEE."
                            ],
                            correctIndex: 1,
                            explanation: "Present continuous ('am preparing') shifts to past continuous ('was preparing') with pronoun 'she'."
                        )
                    ]
                )
            ]
        ),

        // 4. Social Studies
        SubjectInfo(
            id: .social,
            titleEn: "Social Studies",
            titleNp: "सामाजिक अध्ययन",
            shortTitle: "Social",
            iconName: "globe.asia.australia.fill",
            accentKey: "amber",
            chapters: [
                Chapter(
                    id: "soc-civics",
                    subjectId: .social,
                    titleEn: "Constitution & Federal Nepal",
                    titleNp: "संविधान र संघीय नेपाल",
                    formulaNotes: [
                        FormulaNote(id: "fn-so1", title: "Constitution of Nepal 2072", body: "Promulgated on Ashwin 3, 2072 BS (20 Sept 2015). 35 Parts, 308 Articles, 9 Schedules."),
                        FormulaNote(id: "fn-so2", title: "Three Tiers of Government", body: "Federal (1), Provincial (7 Provinces), Local (753 Local Levels).")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "so-civ-1",
                            subjectId: .social,
                            chapterId: "soc-civics",
                            promptEn: "When was the Constitution of Nepal (2072) promulgated?",
                            promptNp: "नेपालको संविधान २०७२ कहिले जारी भएको हो?",
                            options: ["Baisakh 11, 2063", "Ashwin 3, 2072", "Jestha 15, 2065", "Falgun 7, 2007"],
                            correctIndex: 1,
                            explanation: "The Constitution of Nepal was promulgated by the Constituent Assembly on Ashwin 3, 2072 BS (20 September 2015)."
                        ),
                        SEEQuestion(
                            id: "so-civ-2",
                            subjectId: .social,
                            chapterId: "soc-civics",
                            promptEn: "How many Fundamental Rights are guaranteed in Part 3 of the Constitution of Nepal?",
                            promptNp: "नेपालको संविधानको भाग ३ मा कति वटा मौलिक हकहरूको व्यवस्था छ?",
                            options: ["21", "27", "31", "35"],
                            correctIndex: 2,
                            explanation: "Articles 16 to 46 guarantee 31 Fundamental Rights in Part 3 of the Constitution of Nepal."
                        ),
                        SEEQuestion(
                            id: "so-civ-3",
                            subjectId: .social,
                            chapterId: "soc-civics",
                            promptEn: "How many total local levels (स्थानीय तह) exist in federal Nepal?",
                            promptNp: "संघीय नेपालमा जम्मा कति वटा स्थानीय तह छन्?",
                            options: ["77", "293", "460", "753"],
                            correctIndex: 3,
                            explanation: "Nepal has 753 local levels: 6 Metropolitan Cities, 11 Sub-Metropolitan Cities, 276 Municipalities, and 460 Rural Municipalities."
                        )
                    ]
                ),
                Chapter(
                    id: "soc-geo",
                    subjectId: .social,
                    titleEn: "Geography & World Heritage",
                    titleNp: "भूगोल र विश्व सम्पदा",
                    formulaNotes: [
                        FormulaNote(id: "fn-so3", title: "UNESCO Sites in Nepal", body: "Cultural: Kathmandu Valley & Lumbini; Natural: Sagarmatha National Park & Chitwan National Park."),
                        FormulaNote(id: "fn-so4", title: "Climate Belts", body: "Tropical (<1200m), Sub-tropical (1200–2100m), Temperate (2100–3300m), Alpine (3300–5000m), Tundra (>5000m).")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "so-geo-1",
                            subjectId: .social,
                            chapterId: "soc-geo",
                            promptEn: "Which of the following is a UNESCO Natural World Heritage Site of Nepal?",
                            promptNp: "तलका मध्ये नेपालको कुन स्थान युनेस्को प्राकृतिक विश्व सम्पदा सूचीमा पर्दछ?",
                            options: ["Lumbini", "Chitwan National Park", "Patan Durbar Square", "Janaki Temple"],
                            correctIndex: 1,
                            explanation: "Chitwan National Park (1984) and Sagarmatha National Park (1979) are Nepal's two UNESCO Natural World Heritage Sites."
                        ),
                        SEEQuestion(
                            id: "so-geo-2",
                            subjectId: .social,
                            chapterId: "soc-geo",
                            promptEn: "Which river is the longest river flowing through Nepal?",
                            promptNp: "नेपालको सबैभन्दा लामो नदी कुन हो?",
                            options: ["Koshi", "Gandaki", "Karnali", "Mahakali"],
                            correctIndex: 2,
                            explanation: "Karnali (approx. 507 km in Nepal) is the longest river of Nepal."
                        )
                    ]
                )
            ]
        ),

        // 5. Nepali
        SubjectInfo(
            id: .nepali,
            titleEn: "Compulsory Nepali",
            titleNp: "अनिवार्य नेपाली",
            shortTitle: "नेपाली",
            iconName: "character.book.closed.fill",
            accentKey: "rose",
            chapters: [
                Chapter(
                    id: "nep-vyakaran",
                    subjectId: .nepali,
                    titleEn: "Nepali Vyakaran (व्याकरण)",
                    titleNp: "नेपाली व्याकरण र शब्दभण्डार",
                    formulaNotes: [
                        FormulaNote(id: "fn-n1", title: "पदवर्ग (Parts of Speech)", body: "नाम, सर्वनाम, विशेषण, क्रियापद, नामयोगी, क्रियायोगी, संयोजक, विस्मयादिबोधक र निपात।"),
                        FormulaNote(id: "fn-n2", title: "समास र उपसर्ग/प्रत्यय", body: "शब्दको अगाडि लाग्ने उपसर्ग (अ, प्र, सु) र पछाडि लाग्ने प्रत्यय (आलु, ईय, पन)।")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "n-vya-1",
                            subjectId: .nepali,
                            chapterId: "nep-vyakaran",
                            promptEn: "Identify the prefix (उपसर्ग) in the Nepali word 'सुपुत्र':",
                            promptNp: "'सुपुत्र' शब्दमा लागेको उपसर्ग कुन हो?",
                            options: ["सु", "पु", "त्र", "पुत्र"],
                            correctIndex: 0,
                            explanation: "'सु' (असल/राम्रो) उपसर्ग 'पुत्र' आधार शब्दको अगाडि लागेर 'सुपुत्र' बनेको छ।"
                        ),
                        SEEQuestion(
                            id: "n-vya-2",
                            subjectId: .nepali,
                            chapterId: "nep-vyakaran",
                            promptEn: "Which word is a synonym (पर्यायवाची) of 'सूर्य'?",
                            promptNp: "'सूर्य' शब्दको पर्यायवाची शब्द कुन हो?",
                            options: ["चन्द्रमा", "दिवाकर", "जलद", "पवन"],
                            correctIndex: 1,
                            explanation: "दिवाकर, भास्कर, रवि र दिनकर 'सूर्य' का पर्यायवाची शब्दहरू हुन्।"
                        ),
                        SEEQuestion(
                            id: "n-vya-3",
                            subjectId: .nepali,
                            chapterId: "nep-vyakaran",
                            promptEn: "In the sentence 'ऊ छिटो दौडन्छ', what part of speech (पदवर्ग) is 'छिटो'?",
                            promptNp: "'ऊ छिटो दौडन्छ' वाक्यमा 'छिटो' कुन पदवर्ग हो?",
                            options: ["नाम", "विशेषण", "क्रियायोगी", "संयोजक"],
                            correctIndex: 2,
                            explanation: "'छिटो' ले 'दौडन्छ' क्रियापदको विशेषता बुझाएकाले यो क्रियायोगी (Adverb) हो।"
                        )
                    ]
                ),
                Chapter(
                    id: "nep-sahitya",
                    subjectId: .nepali,
                    titleEn: "Nepali Literature (साहित्य)",
                    titleNp: "नेपाली साहित्य र कृति",
                    formulaNotes: [
                        FormulaNote(id: "fn-n3", title: "प्रमुख साहित्यकार", body: "आदिकवि भानुभक्त आचार्य (रामायण), महाकवि लक्ष्मीप्रसाद देवकोटा (मुनामदन), युगकवि सिद्धिचरण श्रेष्ठ।")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "n-sah-1",
                            subjectId: .nepali,
                            chapterId: "nep-sahitya",
                            promptEn: "Who is the author of the iconic Nepali khandakavya 'Muna Madan'?",
                            promptNp: "प्रसिद्ध खण्डकाव्य 'मुनामदन' का रचनाकार को हुन्?",
                            options: ["भानुभक्त आचार्य", "लक्ष्मीप्रसाद देवकोटा", "लेखनाथ पौड्याल", "माधवप्रसाद घिमिरे"],
                            correctIndex: 1,
                            explanation: "महाकवि लक्ष्मीप्रसाद देवकोटाले झ्याउरे लयमा 'मुनामदन' रचना गरेका हुन्।"
                        ),
                        SEEQuestion(
                            id: "n-sah-2",
                            subjectId: .nepali,
                            chapterId: "nep-sahitya",
                            promptEn: "Who is known as 'Aadikavi' (आदिकवि) of Nepal?",
                            promptNp: "नेपालका 'आदिकवि' भनेर कसलाई चिनिन्छ?",
                            options: ["मोतीराम भट्ट", "भानुभक्त आचार्य", "बालकृष्ण सम", "पारिजात"],
                            correctIndex: 1,
                            explanation: "भानुभक्त आचार्यलाई नेपाली भाषाका आदिकवि भनिन्छ।"
                        )
                    ]
                )
            ]
        ),

        // 6. Optional Mathematics
        SubjectInfo(
            id: .optMath,
            titleEn: "Optional Mathematics",
            titleNp: "ऐच्छिक गणित",
            shortTitle: "Opt. Math",
            iconName: "angle",
            accentKey: "teal",
            chapters: [
                Chapter(
                    id: "opt-trig",
                    subjectId: .optMath,
                    titleEn: "Trigonometry (त्रिकोणमिति)",
                    titleNp: "त्रिकोणमिति र सूत्रहरू",
                    formulaNotes: [
                        FormulaNote(id: "fn-o1", title: "Double Angle Formulas", body: "sin 2A = 2 sin A cos A ;  cos 2A = cos²A − sin²A = 1 − 2 sin²A = 2 cos²A − 1"),
                        FormulaNote(id: "fn-o2", title: "Standard Values", body: "sin 30° = 1/2, cos 60° = 1/2, tan 45° = 1, sin 60° = √3/2")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "o-trg-1",
                            subjectId: .optMath,
                            chapterId: "opt-trig",
                            promptEn: "What is the value of sin 30° · cos 60° + cos 30° · sin 60°?",
                            promptNp: "sin 30° · cos 60° + cos 30° · sin 60° को मान कति हुन्छ?",
                            options: ["0", "1/2", "1", "√3/2"],
                            correctIndex: 2,
                            explanation: "Using sin(A + B) = sin A cos B + cos A sin B: sin(30° + 60°) = sin 90° = 1."
                        ),
                        SEEQuestion(
                            id: "o-trg-2",
                            subjectId: .optMath,
                            chapterId: "opt-trig",
                            promptEn: "Which identity is equal to cos 2A?",
                            promptNp: "cos 2A सँग बराबर हुने सूत्र कुन हो?",
                            options: ["2 sin A cos A", "1 − 2 sin²A", "1 + 2 sin²A", "sin²A − cos²A"],
                            correctIndex: 1,
                            explanation: "cos 2A = cos²A − sin²A = 1 − 2 sin²A = 2 cos²A − 1."
                        )
                    ]
                ),
                Chapter(
                    id: "opt-matrix",
                    subjectId: .optMath,
                    titleEn: "Matrices & Vectors",
                    titleNp: "म्याट्रिक्स र भेक्टर",
                    formulaNotes: [
                        FormulaNote(id: "fn-o3", title: "2×2 Determinant", body: "For A = [[a, b], [c, d]], |A| = ad − bc. Singular matrix has |A| = 0."),
                        FormulaNote(id: "fn-o4", title: "Dot Product", body: "a · b = |a||b| cos θ = x₁x₂ + y₁y₂. Perpendicular vectors have a · b = 0.")
                    ],
                    questions: [
                        SEEQuestion(
                            id: "o-mat-1",
                            subjectId: .optMath,
                            chapterId: "opt-matrix",
                            promptEn: "If matrix A = [[4, 2], [6, x]] is a singular matrix, what is the value of x?",
                            promptNp: "यदि म्याट्रिक्स A = [[4, 2], [6, x]] Singular matrix भए x को मान कति हुन्छ?",
                            options: ["2", "3", "4", "6"],
                            correctIndex: 1,
                            explanation: "For a singular matrix, |A| = 0 ⇒ 4x − 12 = 0 ⇒ x = 3."
                        ),
                        SEEQuestion(
                            id: "o-mat-2",
                            subjectId: .optMath,
                            chapterId: "opt-matrix",
                            promptEn: "What is the dot product of perpendicular vectors a and b?",
                            promptNp: "लम्ब (perpendicular) भेक्टरहरू a र b को dot product कति हुन्छ?",
                            options: ["1", "0", "-1", "|a| + |b|"],
                            correctIndex: 1,
                            explanation: "a · b = |a||b| cos 90° = 0."
                        )
                    ]
                )
            ]
        )
    ]

    static var allQuestions: [SEEQuestion] {
        subjects.flatMap { $0.allQuestions }
    }

    static func question(byId id: String) -> SEEQuestion? {
        allQuestions.first { $0.id == id }
    }

    static func subject(for id: SubjectID) -> SubjectInfo? {
        subjects.first { $0.id == id }
    }

    static let modelSets: [ModelTestSet] = [
        ModelTestSet(
            id: "set-full-a",
            titleEn: "SEE Complete Mixed Model Set A",
            titleNp: "SEE पूर्ण मिश्रित नमुना सेट (क)",
            subtitle: "All 6 compulsory & optional SEE subjects",
            durationMinutes: 15,
            difficulty: "Exam Standard",
            questionIds: [
                "m-set-1", "m-fin-1", "m-men-1",
                "s-frc-1", "s-elc-1", "s-chm-1",
                "e-grm-1", "e-grm-2", "e-voc-1",
                "so-civ-1", "so-geo-1",
                "n-vya-1", "n-sah-1",
                "o-trg-1", "o-mat-1"
            ]
        ),
        ModelTestSet(
            id: "set-stem",
            titleEn: "STEM Booster: Math + Science + Opt. Math",
            titleNp: "गणित, विज्ञान र ऐच्छिक गणित नमुना सेट",
            subtitle: "High-weightage numerical & formula questions",
            durationMinutes: 12,
            difficulty: "Challenging",
            questionIds: [
                "m-set-2", "m-fin-2", "m-fin-3", "m-men-2",
                "s-frc-2", "s-frc-3", "s-elc-2", "s-chm-2",
                "o-trg-1", "o-trg-2", "o-mat-1", "o-mat-2"
            ]
        ),
        ModelTestSet(
            id: "set-humanities",
            titleEn: "Language & Social Studies Set",
            titleNp: "अंग्रेजी, सामाजिक र नेपाली नमुना सेट",
            subtitle: "Grammar, Constitution, Geography & Nepali Vyakaran",
            durationMinutes: 10,
            difficulty: "Moderate",
            questionIds: [
                "e-grm-1", "e-grm-3", "e-grm-4", "e-voc-2",
                "so-civ-1", "so-civ-2", "so-civ-3", "so-geo-2",
                "n-vya-2", "n-vya-3", "n-sah-1", "n-sah-2"
            ]
        ),
        ModelTestSet(
            id: "set-sprint",
            titleEn: "5-Minute Daily SEE Sprint",
            titleNp: "५ मिनेट द्रुत SEE अभ्यास",
            subtitle: "Fast warm-up before school or evening revision",
            durationMinutes: 5,
            difficulty: "Quick Warm-Up",
            questionIds: [
                "m-set-1", "s-frc-1", "e-grm-4", "so-civ-2",
                "n-vya-1", "o-trg-1", "m-fin-1", "s-chm-1"
            ]
        )
    ]
}
