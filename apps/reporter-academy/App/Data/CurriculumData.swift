import Foundation

enum CurriculumData {
    static let modules: [CourseModule] = [
        CourseModule(
            id: "mod-writing",
            number: 1,
            icon: "doc.text.fill",
            accentName: "crimson",
            titleEn: "News Writing & Inverted Pyramid",
            titleNe: "समाचार लेखन र उल्टो पिरामिड",
            subtitleEn: "Master 5W1H leads, crisp structure, and neutral attribution for mobile readers.",
            subtitleNe: "५W१H लिड, स्पष्ट संरचना र निष्पक्ष समाचार लेखनको अभ्यास।",
            levelEn: "Foundation",
            levelNe: "आधारभूत",
            lessons: [
                Lesson(
                    id: "l-writing-1",
                    moduleId: "mod-writing",
                    number: 1,
                    titleEn: "Crafting a Sharp 5W1H Lead",
                    titleNe: "प्रभावकारी ५W१H लिड लेखन",
                    durationMinutes: 5,
                    summaryEn: "Put Who, What, Where, and When in the first 25–30 words so busy readers get the core fact immediately.",
                    summaryNe: "पहिलो २५–३० शब्दमै को, के, कहाँ र कहिले स्पष्ट राख्दा पाठकले तुरुन्त मूल समाचार बुझ्छन्।",
                    sections: [
                        LessonSection(
                            id: "s-w1-1",
                            headingEn: "Start with the Most Urgent Fact",
                            headingNe: "सबैभन्दा महत्त्वपूर्ण तथ्यबाट सुरु गर्नुहोस्",
                            bodyEn: "Mobile readers decide in three seconds whether to keep reading. Open with the concrete event or decision—not the date of a meeting or a ceremonial welcome speech.",
                            bodyNe: "मोबाइल पाठकले ३ सेकेन्डमै समाचार पढ्ने वा छाड्ने निर्णय गर्छन्। कार्यक्रमको औपचारिकता होइन, मुख्य घटना वा निर्णयबाट लिड सुरु गर्नुहोस्।"
                        ),
                        LessonSection(
                            id: "s-w1-2",
                            headingEn: "Keep Sentences Short and Active",
                            headingNe: "छोटो र सक्रिय वाक्य प्रयोग गर्नुहोस्",
                            bodyEn: "Prefer active verbs over passive phrasing. One idea per sentence keeps Nepali and English news copy crisp and easy to verify.",
                            bodyNe: "लामो र घुमाउरो वाक्यको सट्टा छोटो, सक्रिय क्रियापद प्रयोग गर्नुहोस्। एक वाक्यमा एउटै स्पष्ट तथ्य राख्नु उत्तम हुन्छ।"
                        )
                    ],
                    doItemEn: "Lead with the verified outcome and public impact.",
                    doItemNe: "प्रमाणित नतिजा र जनसरोकारको प्रभावबाट समाचार सुरु गर्नुहोस्।",
                    dontItemEn: "Bury the main news in the fifth paragraph.",
                    dontItemNe: "मुख्य समाचारलाई चौथो–पाँचौं अनुच्छेदमा नलुकाउनुहोस्।"
                ),
                Lesson(
                    id: "l-writing-2",
                    moduleId: "mod-writing",
                    number: 2,
                    titleEn: "Inverted Pyramid Structure",
                    titleNe: "उल्टो पिरामिड संरचना",
                    durationMinutes: 6,
                    summaryEn: "Arrange facts from most critical to background context so editors can trim from the bottom without losing meaning.",
                    summaryNe: "अति आवश्यक तथ्य माथि र पृष्ठभूमि तल राख्दा सम्पादन गर्दा मुख्य अर्थ हराउँदैन।",
                    sections: [
                        LessonSection(
                            id: "s-w2-1",
                            headingEn: "Three Clear Layers",
                            headingNe: "तीन स्पष्ट तह",
                            bodyEn: "Layer 1: Core lead (5W1H). Layer 2: Key supporting facts, numbers, and direct quotes from named sources. Layer 3: Historical background and next steps.",
                            bodyNe: "तह १: मुख्य लिड (५W१H)। तह २: प्रमाणित तथ्यांक, विवरण र आधिकारिक स्रोतको प्रत्यक्ष भनाइ। तह ३: पृष्ठभूमि र आगामी प्रक्रिया।"
                        ),
                        LessonSection(
                            id: "s-w2-2",
                            headingEn: "Use Direct Quotes with Purpose",
                            headingNe: "उद्धरणको सार्थक प्रयोग",
                            bodyEn: "Quote people for emotion, accountability, or official stance—paraphrase routine facts and numbers.",
                            bodyNe: "सामान्य तथ्यांक आफ्नै शब्दमा लेख्नुहोस्; जिम्मेवारी, आधिकारिक धारणा वा प्रत्यक्ष अनुभूतिका लागि मात्र उद्धरण राख्नुहोस्।"
                        )
                    ],
                    doItemEn: "Place verifiable figures and primary quotes right after the lead.",
                    doItemNe: "लिडपछि तुरुन्त प्रमाणित तथ्यांक र मुख्य स्रोतको भनाइ राख्नुहोस्।",
                    dontItemEn: "Repeat the exact same sentence in both the headline and lead.",
                    dontItemNe: "शीर्षक र लिडमा उही वाक्य जस्ताको तस्तै नदोहोर्‍याउनुहोस्।"
                ),
                Lesson(
                    id: "l-writing-3",
                    moduleId: "mod-writing",
                    number: 3,
                    titleEn: "Neutral Attribution & Honest Headlines",
                    titleNe: "निष्पक्ष स्रोत उल्लेख र सत्य शीर्षक",
                    durationMinutes: 5,
                    summaryEn: "Avoid clickbait and loaded adjectives. Attribute claims clearly to named officials, documents, or eyewitnesses.",
                    summaryNe: "अतिशयोक्ति र क्लिकबेटबाट जोगिनुहोस्। हरेक दाबीलाई स्पष्ट स्रोतसँग जोड्नुहोस्।",
                    sections: [
                        LessonSection(
                            id: "s-w3-1",
                            headingEn: "Use 'Said' Over Loaded Verbs",
                            headingNe: "तटस्थ क्रियापद प्रयोग गर्नुहोस्",
                            bodyEn: "Words like 'claimed', 'admitted', or 'exposed' inject reporter bias unless backed by proof. Stick to neutral attribution like 'said' or 'according to the audit report'.",
                            bodyNe: "'दाबी गरे' वा 'स्वीकारे' जस्ता शब्दले पक्षपात झल्काउन सक्छन्। प्रमाण अनुसार 'बताए' वा 'प्रतिवेदनअनुसार' प्रयोग गर्नुहोस्।"
                        ),
                        LessonSection(
                            id: "s-w3-2",
                            headingEn: "Headline Must Match the Facts",
                            headingNe: "शीर्षक र तथ्य मेल खानुपर्छ",
                            bodyEn: "Never promise a scandal in the headline that the story body cannot substantiate. Credibility is built one accurate headline at a time.",
                            bodyNe: "समाचारको भित्री तथ्यले पुष्टि नगर्ने उत्तेजक शीर्षक कहिल्यै नराख्नुहोस्। विश्वसनीयता नै पत्रकारको सबैभन्दा ठूलो पुँजी हो।"
                        )
                    ],
                    doItemEn: "Attribute every disputed claim to a specific named source or document.",
                    doItemNe: "विवादित हरेक दाबीको स्पष्ट स्रोत वा कागजात उल्लेख गर्नुहोस्।",
                    dontItemEn: "Use sensational ALL-CAPS or misleading clickbait headlines.",
                    dontItemNe: "भ्रामक वा उत्तेजक क्लिकबेट शीर्षक प्रयोग नगर्नुहोस्।"
                )
            ]
        ),
        CourseModule(
            id: "mod-factcheck",
            number: 2,
            icon: "checkmark.shield.fill",
            accentName: "navy",
            titleEn: "Fact-Checking & Verification",
            titleNe: "तथ्य जाँच र प्रमाणीकरण",
            subtitleEn: "Apply the two-source rule, inspect viral media, and defeat misinformation.",
            subtitleNe: "दुई-स्रोत नियम, भाइरल सामग्री जाँच र भ्रामक सूचना पहिचान।",
            levelEn: "Core Skill",
            levelNe: "मुख्य सीप",
            lessons: [
                Lesson(
                    id: "l-fc-1",
                    moduleId: "mod-factcheck",
                    number: 1,
                    titleEn: "The Two-Source Verification Rule",
                    titleNe: "दुई स्वतन्त्र स्रोतको नियम",
                    durationMinutes: 5,
                    summaryEn: "Confirm sensitive claims through at least two independent sources or one official primary document plus human confirmation.",
                    summaryNe: "संवेदनशील दाबीलाई कम्तीमा दुई स्वतन्त्र स्रोत वा आधिकारिक कागजातबाट पुष्टि गर्नुहोस्।",
                    sections: [
                        LessonSection(
                            id: "s-fc1-1",
                            headingEn: "Independence Matters",
                            headingNe: "स्रोतको स्वतन्त्रता आवश्यक छ",
                            bodyEn: "Two people repeating the same Facebook post are not two sources. Verify from separate vantage points—such as an official record and an eyewitness.",
                            bodyNe: "एउटै फेसबुक पोस्ट दोहोर्‍याउने दुई व्यक्ति दुई स्वतन्त्र स्रोत होइनन्। आधिकारिक कागजात र प्रत्यक्षदर्शी जस्ता फरक आधारबाट पुष्टि गर्नुहोस्।"
                        ),
                        LessonSection(
                            id: "s-fc1-2",
                            headingEn: "Primary Documents First",
                            headingNe: "प्राथमिक कागजातलाई प्राथमिकता",
                            bodyEn: "Whenever possible, inspect the original notice, tender PDF, budget sheet, or court order rather than relying on cropped screenshots.",
                            bodyNe: "क्रप गरिएको स्क्रिनसटमा होइन, मूल सूचना, बोलपत्र, बजेट विवरण वा आदेशको पूर्ण प्रति जाँच गर्नुहोस्।"
                        )
                    ],
                    doItemEn: "Cross-check dates, names, designations, and exact figures twice.",
                    doItemNe: "मिति, नाम, पद र संख्या कम्तीमा दुई पटक मिलान गर्नुहोस्।",
                    dontItemEn: "Publish unverified rumors just to be first.",
                    dontItemNe: "पहिलो हुने होडमा अपुष्ट हल्ला प्रकाशन नगर्नुहोस्।"
                ),
                Lesson(
                    id: "l-fc-2",
                    moduleId: "mod-factcheck",
                    number: 2,
                    titleEn: "Verifying Viral Photos & Videos",
                    titleNe: "भाइरल फोटो र भिडियो प्रमाणीकरण",
                    durationMinutes: 6,
                    summaryEn: "Check old recycled clips, landmarks, weather, signage, and reverse-image history before sharing breaking visuals.",
                    summaryNe: "पुरानो भिडियो, स्थान, मौसम, साइनबोर्ड र रिभर्स-इमेज जाँच नगरी भाइरल दृश्य नपठाउनुहोस्।",
                    sections: [
                        LessonSection(
                            id: "s-fc2-1",
                            headingEn: "Inspect Visual Clues",
                            headingNe: "दृश्यभित्रका संकेत हेर्नुहोस्",
                            bodyEn: "Look at vehicle number plates, shop signs, clothing season, shadows, and local dialect in audio. Recycled clips from past disasters often resurface during crises.",
                            bodyNe: "सवारी नम्बर प्लेट, पसलको बोर्ड, मौसमअनुसारको पहिरन र स्थानीय लवज ध्यानपूर्वक हेर्नुहोस्। पुराना विपद्का भिडियो फेरि भाइरल बनाइन्छन्।"
                        ),
                        LessonSection(
                            id: "s-fc2-2",
                            headingEn: "Verify the Uploader",
                            headingNe: "अपलोडरको पहिचान जाँच्नुहोस्",
                            bodyEn: "Ask the uploader: Did you film this yourself? Where were you standing? Can you share the original unedited file?",
                            bodyNe: "अपलोडरलाई सोध्नुहोस्: के यो तपाईंले आफैं खिच्नुभएको हो? कुन स्थानबाट खिच्नुभयो? मूल अनएडिटेड फाइल पठाउन सक्नुहुन्छ?"
                        )
                    ],
                    doItemEn: "Confirm location, date, and original recorder before crediting video.",
                    doItemNe: "स्थान, मिति र मूल खिच्ने व्यक्ति पुष्टि गरेर मात्र भिडियो प्रयोग गर्नुहोस्।",
                    dontItemEn: "Assume a high view count means a viral clip is authentic.",
                    dontItemNe: "धेरै भ्यूज भएको भरमा भाइरल भिडियो सत्य मान्ने गल्ती नगर्नुहोस्।"
                ),
                Lesson(
                    id: "l-fc-3",
                    moduleId: "mod-factcheck",
                    number: 3,
                    titleEn: "Corrections & Transparency",
                    titleNe: "गल्ती सच्याउने र पारदर्शिता",
                    durationMinutes: 4,
                    summaryEn: "When an error happens, correct it promptly and transparently—never silently delete history.",
                    summaryNe: "त्रुटि भएमा तुरुन्त र पारदर्शी रूपमा सच्याउनुहोस्; गल्ती लुकाउँदा विश्वसनीयता झन् घट्छ।",
                    sections: [
                        LessonSection(
                            id: "s-fc3-1",
                            headingEn: "How to Issue a Clean Correction",
                            headingNe: "स्पष्ट सुधार सूचना कसरी राख्ने",
                            bodyEn: "State clearly what was wrong, what the verified fact is, and when the update was made. Transparent corrections strengthen audience trust.",
                            bodyNe: "के गलत थियो, सही तथ्य के हो र कहिले सच्याइयो भन्ने स्पष्ट उल्लेख गर्नुहोस्। इमानदार सुधारले पाठकको विश्वास बढाउँछ।"
                        )
                    ],
                    doItemEn: "Alert your desk editor immediately if you spot a factual error.",
                    doItemNe: "तथ्यगत त्रुटि देखिनेबित्तिकै तुरुन्त डेस्क सम्पादकलाई जानकारी दिनुहोस्।",
                    dontItemEn: "Silently alter facts without noting a correction.",
                    dontItemNe: "जानकारी नदिई चुपचाप तथ्य परिवर्तन नगर्नुहोस्।"
                )
            ]
        ),
        CourseModule(
            id: "mod-mojo",
            number: 3,
            icon: "video.fill",
            accentName: "teal",
            titleEn: "Mobile Video & Audio Reporting",
            titleNe: "मोबाइल भिडियो र अडियो रिपोर्टिङ",
            subtitleEn: "Shoot steady 5-shot sequences, capture clean audio, and frame interviews like a pro.",
            subtitleNe: "स्थिर ५-सट भिडियो, स्पष्ट अडियो र व्यावसायिक मोबाइल फ्रेमिङ।",
            levelEn: "Field Craft",
            levelNe: "फिल्ड सीप",
            lessons: [
                Lesson(
                    id: "l-mojo-1",
                    moduleId: "mod-mojo",
                    number: 1,
                    titleEn: "The 5-Shot Mobile Video Sequence",
                    titleNe: "५-सट मोबाइल भिडियो सिक्वेन्स",
                    durationMinutes: 6,
                    summaryEn: "Capture 5 deliberate static shots (6–8 seconds each) instead of panning wildly across a scene.",
                    summaryNe: "क्यामेरा नहल्लाई ६–८ सेकेन्डका ५ फरक स्थिर सट खिच्दा समाचार भिडियो व्यावसायिक बन्छ।",
                    sections: [
                        LessonSection(
                            id: "s-m1-1",
                            headingEn: "The Five Essential Shots",
                            headingNe: "पाँच आवश्यक सटहरू",
                            bodyEn: "1. Close-up of the action (hands/object). 2. Close-up of the subject's face. 3. Wide establishing shot showing the place. 4. Over-the-shoulder perspective. 5. Creative/detail angle.",
                            bodyNe: "१. कार्यको क्लोज-अप (हात वा वस्तु)। २. पात्रको अनुहार। ३. स्थान देखाउने वाइड सट। ४. काँधपछाडिबाट (ओभर-द-सोल्डर) सट। ५. विशेष विवरणको सट।"
                        ),
                        LessonSection(
                            id: "s-m1-2",
                            headingEn: "Lock Orientation & Exposure",
                            headingNe: "फ्रेम र लाइट लक गर्नुहोस्",
                            bodyEn: "Use horizontal (16:9) for news desk packages and vertical (9:16) only when requested for Shorts/Reels. Keep the sun behind you—not behind the interviewee.",
                            bodyNe: "मुख्य समाचारका लागि होरिजोन्टल (१६:९) र सर्ट्स/रिल्सका लागि मात्र भर्टिकल (९:१६) खिच्नुहोस्। प्रकाश वक्ताको अनुहारमा पर्ने गरी उभिनुहोस्।"
                        )
                    ],
                    doItemEn: "Hold each shot steady for at least 6 seconds with both hands or a tripod.",
                    doItemNe: "प्रत्येक सट कम्तीमा ६ सेकेन्ड स्थिर भएर खिच्नुहोस्।",
                    dontItemEn: "Use digital zoom or whip-pan while recording.",
                    dontItemNe: "खिच्दै गर्दा डिजिटल जुम वा छिटो–छिटो क्यामेरा नघुमाउनुहोस्।"
                ),
                Lesson(
                    id: "l-mojo-2",
                    moduleId: "mod-mojo",
                    number: 2,
                    titleEn: "Clean Field Audio in Crowded Places",
                    titleNe: "भीडभाडमा स्पष्ट अडियो रेकर्डिङ",
                    durationMinutes: 5,
                    summaryEn: "Viewers forgive slightly imperfect video, never unintelligible audio. Get close and block wind.",
                    summaryNe: "दर्शकले सामान्य भिडियो स्वीकार्छन् तर नबुझिने अडियो कहिल्यै स्वीकार्दैनन्।",
                    sections: [
                        LessonSection(
                            id: "s-m2-1",
                            headingEn: "Mic Distance & Wind Shielding",
                            headingNe: "माइकको दूरी र हावा नियन्त्रण",
                            bodyEn: "Use a clip-on lavalier mic whenever possible. Without one, step within one arm's length of the speaker, turn your back to traffic, and enable Airplane Mode to avoid call interruptions.",
                            bodyNe: "सम्भव भएसम्म क्लिप-अन माइक प्रयोग गर्नुहोस्। नभए वक्ताको एक हात दूरीमा बस्नुहोस्, ट्राफिकपट्टि पिठ्युँ फर्काउनुहोस् र फोन एयरप्लेन मोडमा राख्नुहोस्।"
                        )
                    ],
                    doItemEn: "Record 10 seconds of ambient room tone and test playback before leaving.",
                    doItemNe: "स्थान छोड्नुअघि १० सेकेन्डको एम्बियन्ट साउन्ड र अडियो प्लेब्याक जाँच गर्नुहोस्।",
                    dontItemEn: "Interview someone standing right next to a generator or highway.",
                    dontItemNe: "जेनेरेटर वा मुख्य राजमार्गको छेउमै उभिएर अन्तर्वार्ता नलिनुहोस्।"
                ),
                Lesson(
                    id: "l-mojo-3",
                    moduleId: "mod-mojo",
                    number: 3,
                    titleEn: "B-Roll, Captions & Clean Delivery",
                    titleNe: "बी-रोल, क्याप्सन र फाइल पठाउने तरिका",
                    durationMinutes: 4,
                    summaryEn: "Label raw clips clearly with date, place, and speaker spelling so the newsroom can edit fast.",
                    summaryNe: "कच्चा भिडियोसँगै मिति, स्थान र वक्ताको सही नाम–पद पठाउँदा सम्पादन छिटो र त्रुटिरहित हुन्छ।",
                    sections: [
                        LessonSection(
                            id: "s-m3-1",
                            headingEn: "Send Complete Lower-Third Info",
                            headingNe: "वक्ताको पूर्ण परिचय पठाउनुहोस्",
                            bodyEn: "Always send the exact spelling of the interviewee's full name, official title, and location alongside the raw clip.",
                            bodyNe: "भिडियो पठाउँदा वक्ताको पूरा नाम, आधिकारिक पद र स्थानको शुद्ध हिज्जे अनिवार्य रूपमा लेखेर पठाउनुहोस्।"
                        )
                    ],
                    doItemEn: "Include B-roll showing the issue described in the interview.",
                    doItemNe: "अन्तर्वार्तामा बोलिएको विषय देखिने बी-रोल दृश्य अनिवार्य खिच्नुहोस्।",
                    dontItemEn: "Add heavy music or stickers over raw news footage.",
                    dontItemNe: "कच्चा समाचार फुटेजमा अनावश्यक संगीत वा स्टिकर नराख्नुहोस्।"
                )
            ]
        ),
        CourseModule(
            id: "mod-ethics",
            number: 4,
            icon: "person.2.wave.2.fill",
            accentName: "amber",
            titleEn: "Interview Ethics & Source Protection",
            titleNe: "अन्तर्वार्ता नैतिकता र स्रोत सुरक्षा",
            subtitleEn: "Handle informed consent, off-the-record rules, and vulnerable witnesses responsibly.",
            subtitleNe: "सचेत सहमति, गोपनीयता र संवेदनशील स्रोतको सुरक्षा।",
            levelEn: "Ethics",
            levelNe: "नैतिकता",
            lessons: [
                Lesson(
                    id: "l-eth-1",
                    moduleId: "mod-ethics",
                    number: 1,
                    titleEn: "Informed Consent Before Recording",
                    titleNe: "रेकर्डिङअघि सचेत सहमति",
                    durationMinutes: 5,
                    summaryEn: "Identify yourself as a journalist and explain where the interview will be published before pressing record.",
                    summaryNe: "रेकर्ड सुरु गर्नुअघि आफ्नो पत्रकार परिचय र सामग्री प्रकाशन हुने माध्यम स्पष्ट बताउनुहोस्।",
                    sections: [
                        LessonSection(
                            id: "s-e1-1",
                            headingEn: "Clear Identification",
                            headingNe: "स्पष्ट परिचय दिनुहोस्",
                            bodyEn: "State your name, Sidhakura Reporter affiliation (or citizen reporter role), and the story topic. Never secretly record ordinary citizens unless overriding public interest is approved by senior editors.",
                            bodyNe: "आफ्नो नाम, माध्यम र विषय स्पष्ट भन्नुहोस्। उच्च जनहित र वरिष्ठ सम्पादकीय स्वीकृतिबिना गोप्य रेकर्डिङ नगर्नुहोस्।"
                        )
                    ],
                    doItemEn: "Get parent or guardian consent before interviewing any minor.",
                    doItemNe: "बालबालिकासँग कुरा गर्दा अभिभावकको स्पष्ट सहमति अनिवार्य लिनुहोस्।",
                    dontItemEn: "Mislead sources about how their voice or image will be used.",
                    dontItemNe: "स्रोतलाई उनीहरूको आवाज वा दृश्य कसरी प्रयोग हुन्छ भन्नेबारे भ्रममा नराख्नुहोस्।"
                ),
                Lesson(
                    id: "l-eth-2",
                    moduleId: "mod-ethics",
                    number: 2,
                    titleEn: "On-the-Record vs. Off-the-Record",
                    titleNe: "अन-द-रेकर्ड र अफ-द-रेकर्ड नियम",
                    durationMinutes: 5,
                    summaryEn: "Agree on ground rules before sensitive answers—and honor every confidentiality promise you make.",
                    summaryNe: "संवेदनशील जानकारी लिनुअघि नै नियम तय गर्नुहोस् र गोपनीयताको वाचा कडाइका साथ पालना गर्नुहोस्।",
                    sections: [
                        LessonSection(
                            id: "s-e2-1",
                            headingEn: "Three Standard Terms",
                            headingNe: "तीन मुख्य सर्त",
                            bodyEn: "On-the-record: name and quotes can be published. On background: facts may be used without naming the person. Off-the-record: information is strictly for your understanding and cannot be published directly.",
                            bodyNe: "अन-द-रेकर्ड: नाम र भनाइ प्रकाशन गर्न सकिन्छ। ब्याकग्राउन्ड: नाम नखुलाई तथ्य प्रयोग गर्न सकिन्छ। अफ-द-रेकर्ड: प्रत्यक्ष प्रकाशन गर्न पाइँदैन, केवल विषय बुझ्नका लागि हो।"
                        )
                    ],
                    doItemEn: "Clarify attribution rules before the interviewee speaks.",
                    doItemNe: "अन्तर्वार्ता सुरु हुनुअघि नै नाम खुलाउने वा नखुलाउने स्पष्ट गर्नुहोस्।",
                    dontItemEn: "Reveal the identity of a confidential whistleblower.",
                    dontItemNe: "गोप्य सूचना दिने स्रोतको पहिचान कहिल्यै नखुलाउनुहोस्।"
                ),
                Lesson(
                    id: "l-eth-3",
                    moduleId: "mod-ethics",
                    number: 3,
                    titleEn: "Protecting Vulnerable Sources & Survivors",
                    titleNe: "पीडित र संवेदनशील स्रोतको सुरक्षा",
                    durationMinutes: 5,
                    summaryEn: "Minimize harm: protect identities of survivors of violence, minors, and victims of trafficking or abuse.",
                    summaryNe: "क्षति न्यूनीकरण गर्नुहोस्: हिंसा पीडित, बालबालिका र जोखिममा रहेका व्यक्तिको पहिचान सुरक्षित राख्नुहोस्।",
                    sections: [
                        LessonSection(
                            id: "s-e3-1",
                            headingEn: "Hide Identifying Clues Too",
                            headingNe: "अप्रत्यक्ष पहिचान पनि लुकाउनुहोस्",
                            bodyEn: "Blurring a face is not enough if the family name, school uniform, home gate, or village landmark makes the survivor easy to identify.",
                            bodyNe: "अनुहार धमिलो पारेर मात्र पुग्दैन—थर, विद्यालय पोशाक, घरको गेट वा टोलको स्पष्ट चिह्नले पनि पीडित चिनिन सक्छन्।"
                        )
                    ],
                    doItemEn: "Ask trauma-informed, non-judgmental questions at the survivor's pace.",
                    doItemNe: "पीडितको सहजताअनुसार संवेदनशील र सम्मानजनक भाषामा प्रश्न सोध्नुहोस्।",
                    dontItemEn: "Press grieving families for dramatic tears on camera.",
                    dontItemNe: "शोकमा परेका परिवारलाई क्यामेराअगाडि भावनात्मक दबाब नदिनुहोस्।"
                )
            ]
        ),
        CourseModule(
            id: "mod-law",
            number: 5,
            icon: "building.columns.fill",
            accentName: "purple",
            titleEn: "Press Law & Defamation Safety in Nepal",
            titleNe: "नेपालमा प्रेस कानून र मानहानि सुरक्षा",
            subtitleEn: "Navigate Press Council Nepal Code of Conduct, defamation risks, and Right of Reply.",
            subtitleNe: "प्रेस काउन्सिल आचारसंहिता, मानहानि जोखिम र खण्डनको अधिकार।",
            levelEn: "Legal Safety",
            levelNe: "कानूनी सुरक्षा",
            lessons: [
                Lesson(
                    id: "l-law-1",
                    moduleId: "mod-law",
                    number: 1,
                    titleEn: "Press Council Nepal Code of Conduct",
                    titleNe: "प्रेस काउन्सिल नेपाल पत्रकार आचारसंहिता",
                    durationMinutes: 6,
                    summaryEn: "Uphold accuracy, impartiality, human dignity, and editorial independence under Nepal's journalistic standards.",
                    summaryNe: "सत्यता, निष्पक्षता, मानवीय मर्यादा र सम्पादकीय स्वतन्त्रता पत्रकार आचारसंहिताका आधारस्तम्भ हुन्।",
                    sections: [
                        LessonSection(
                            id: "s-l1-1",
                            headingEn: "Core Pillars of the Code",
                            headingNe: "आचारसंहिताका मूल आधार",
                            bodyEn: "Never accept gifts or payments to shape or suppress a story. Clearly distinguish news reporting from opinion columns and paid advertisements.",
                            bodyNe: "समाचार लेख्न वा रोक्न कुनै आर्थिक लाभ वा उपहार स्वीकार नगर्नुहोस्। समाचार, विचार र विज्ञापनबीच स्पष्ट भेद राख्नुहोस्।"
                        )
                    ],
                    doItemEn: "Disclose any personal or financial conflict of interest to your editor.",
                    doItemNe: "कुनै व्यक्तिगत वा आर्थिक स्वार्थ बाझिएमा सम्पादकलाई अग्रिम जानकारी दिनुहोस्।",
                    dontItemEn: "Publish hate speech or content inciting communal hostility.",
                    dontItemNe: "सामाजिक सद्भाव खलल पार्ने वा घृणास्पद सामग्री प्रकाशन नगर्नुहोस्।"
                ),
                Lesson(
                    id: "l-law-2",
                    moduleId: "mod-law",
                    number: 2,
                    titleEn: "Avoiding Defamation & Libel",
                    titleNe: "मानहानि र गालीबेइज्जतीबाट जोगिने उपाय",
                    durationMinutes: 6,
                    summaryEn: "Understand Nepal's Muluki Criminal Code defamation provisions: stick to provable public-interest facts.",
                    summaryNe: "मुलुकी अपराध संहिताका मानहानि प्रावधान बुझ्नुहोस्: प्रमाणित जनहितका तथ्यमा मात्र आधारित रहनुहोस्।",
                    sections: [
                        LessonSection(
                            id: "s-l2-1",
                            headingEn: "Truth + Public Interest + Evidence",
                            headingNe: "सत्यता + जनहित + प्रमाण",
                            bodyEn: "Accusing an individual of corruption, fraud, or crime without documentary evidence or official charge sheets creates serious legal liability. Keep copies of all supporting records.",
                            bodyNe: "कागजी प्रमाण वा आधिकारिक अभियोगबिना कसैलाई भ्रष्टाचार वा अपराधको आरोप लगाउँदा गम्भीर कानूनी जोखिम हुन्छ। सबै प्रमाण सुरक्षित राख्नुहोस्।"
                        )
                    ],
                    doItemEn: "Use precise legal terms like 'accused' or 'charged' until a court convicts.",
                    doItemNe: "अदालतले दोषी ठहर नगरेसम्म 'आरोपित' वा 'अभियुक्त' जस्ता शुद्ध कानूनी शब्द प्रयोग गर्नुहोस्।",
                    dontItemEn: "Call a suspect a 'criminal' or 'corrupt' before conviction.",
                    dontItemNe: "अदालतको फैसलाअघि कसैलाई 'अपराधी' वा 'भ्रष्टाचारी' नलेख्नुहोस्।"
                ),
                Lesson(
                    id: "l-law-3",
                    moduleId: "mod-law",
                    number: 3,
                    titleEn: "Right of Reply & Fair Comment",
                    titleNe: "प्रतिक्रियाको अधिकार र सन्तुलन",
                    durationMinutes: 5,
                    summaryEn: "Always give the person or institution facing criticism a genuine, timely chance to respond before publishing.",
                    summaryNe: "आरोप वा आलोचना लागेको व्यक्ति वा निकायलाई प्रकाशनअघि प्रतिक्रिया दिने उचित अवसर दिनुहोस्।",
                    sections: [
                        LessonSection(
                            id: "s-l3-1",
                            headingEn: "Document Your Outreach",
                            headingNe: "सम्पर्क प्रयासको अभिलेख राख्नुहोस्",
                            bodyEn: "Call, message, or email the named party with specific questions and a reasonable deadline. If they decline to comment, state factually that they were contacted and declined or did not respond by deadline.",
                            bodyNe: "आरोपित पक्षलाई स्पष्ट प्रश्न र उचित समयसीमा सहित सम्पर्क गर्नुहोस्। प्रतिक्रिया नदिएमा कहिले सम्पर्क गरियो र प्रतिक्रिया प्राप्त भएन भन्ने तथ्य लेख्नुहोस्।"
                        )
                    ],
                    doItemEn: "Include the accused party's response fairly in the same story.",
                    doItemNe: "आरोपित पक्षको भनाइ सोही समाचारमा सन्तुलित रूपमा समावेश गर्नुहोस्।",
                    dontItemEn: "Send a message 5 minutes before publishing and claim 'no comment'.",
                    dontItemNe: "प्रकाशनको ५ मिनेटअघि मात्र म्यासेज गरेर 'प्रतिक्रिया दिएनन्' नलेख्नुहोस्।"
                )
            ]
        ),
        CourseModule(
            id: "mod-citizen",
            number: 6,
            icon: "megaphone.fill",
            accentName: "emerald",
            titleEn: "Citizen Reporting Standards",
            titleNe: "नागरिक पत्रकारिता मापदण्ड",
            subtitleEn: "Document public-interest issues safely and submit desk-ready evidence.",
            subtitleNe: "जनसरोकारका विषय सुरक्षित रूपमा अभिलेख गर्ने र प्रमाणसहित पठाउने तरिका।",
            levelEn: "Community",
            levelNe: "सामुदायिक",
            lessons: [
                Lesson(
                    id: "l-cit-1",
                    moduleId: "mod-citizen",
                    number: 1,
                    titleEn: "Documenting Public Issues Safely",
                    titleNe: "जनसरोकारका विषयको सुरक्षित अभिलेख",
                    durationMinutes: 5,
                    summaryEn: "Your personal safety comes before any photo or scoop. Assess crowd risk, traffic, and exits first.",
                    summaryNe: "कुनै पनि समाचारभन्दा तपाईंको व्यक्तिगत सुरक्षा पहिलो प्राथमिकता हो।",
                    sections: [
                        LessonSection(
                            id: "s-c1-1",
                            headingEn: "Field Safety Checklist",
                            headingNe: "फिल्ड सुरक्षाका नियम",
                            bodyEn: "Keep an exit route behind you during protests or disasters. Share your location with a trusted contact, keep phone battery above 40%, and never step into active conflict zones.",
                            bodyNe: "प्रदर्शन वा विपद्को बेला सुरक्षित बाहिरिने बाटो पछाडि राख्नुहोस्। विश्वासिलो व्यक्तिलाई लोकेसन सेयर गर्नुहोस् र जोखिमपूर्ण क्षेत्रमा नपस्नुहोस्।"
                        )
                    ],
                    doItemEn: "Film from a safe vantage point without obstructing emergency responders.",
                    doItemNe: "उद्धारकर्मीलाई अवरोध नगरी सुरक्षित स्थानबाट दृश्य खिच्नुहोस्।",
                    dontItemEn: "Put yourself or bystanders in physical danger for a close-up.",
                    dontItemNe: "क्लोज-अप सटका लागि आफू वा अरूलाई जोखिममा नपार्नुहोस्।"
                ),
                Lesson(
                    id: "l-cit-2",
                    moduleId: "mod-citizen",
                    number: 2,
                    titleEn: "Separating Evidence from Opinion",
                    titleNe: "प्रमाण र व्यक्तिगत धारणा छुट्याउने",
                    durationMinutes: 4,
                    summaryEn: "Report what you directly observed, measured, and documented—leave angry commentary out.",
                    summaryNe: "तपाईंले प्रत्यक्ष देखेको, नापेको र प्रमाणित गरेको कुरा मात्र लेख्नुहोस्; व्यक्तिगत आक्रोश नमिसाउनुहोस्।",
                    sections: [
                        LessonSection(
                            id: "s-c2-1",
                            headingEn: "Show, Don't Lecture",
                            headingNe: "तथ्य देखाउनुहोस्, भाषण होइन",
                            bodyEn: "Instead of writing 'the municipality is completely useless', write 'the road drainage project scheduled to finish on Ashar 15 remains incomplete after 90 days, affecting 140 shops'.",
                            bodyNe: "'नगरपालिका पूर्णतः असफल भयो' लेख्नुको सट्टा 'असार १५ मा सकिनुपर्ने ढल निर्माण ९० दिन बित्दा पनि अधुरै छ, जसले १४० पसल प्रभावित भएका छन्' लेख्नुहोस्।"
                        )
                    ],
                    doItemEn: "Back civic complaints with dates, locations, photos, and official responses.",
                    doItemNe: "नागरिक गुनासोमा मिति, स्थान, फोटो र आधिकारिक प्रतिक्रिया जोड्नुहोस्।",
                    dontItemEn: "Use abusive language or unverified personal attacks.",
                    dontItemNe: "अभद्र भाषा वा प्रमाणविहीन व्यक्तिगत आक्षेप प्रयोग नगर्नुहोस्।"
                ),
                Lesson(
                    id: "l-cit-3",
                    moduleId: "mod-citizen",
                    number: 3,
                    titleEn: "Submitting a Desk-Ready Report",
                    titleNe: "डेस्क-रेडी रिपोर्ट पठाउने मापदण्ड",
                    durationMinutes: 5,
                    summaryEn: "Package your 5W1H summary, source contacts, original media, and verification notes in one clean submission.",
                    summaryNe: "५W१H सारांश, स्रोतको सम्पर्क, मूल फोटो/भिडियो र प्रमाणीकरण विवरण एकैसाथ व्यवस्थित पठाउनुहोस्।",
                    sections: [
                        LessonSection(
                            id: "s-c3-1",
                            headingEn: "What Editors Need Immediately",
                            headingNe: "सम्पादकलाई तुरुन्त चाहिने विवरण",
                            bodyEn: "1. Clear working headline. 2. Exact ward, municipality, and district. 3. Verified 5W1H notes. 4. Contact numbers of at least two sources. 5. Unedited photos/videos with captions.",
                            bodyNe: "१. स्पष्ट शीर्षक। २. यकिन वडा, पालिका र जिल्ला। ३. प्रमाणित ५W१H विवरण। ४. कम्तीमा दुई स्रोतको सम्पर्क। ५. क्याप्सनसहितको मूल फोटो/भिडियो।"
                        )
                    ],
                    doItemEn: "Use the Field Kit checklist in this app before submitting any draft.",
                    doItemNe: "कुनै पनि ड्राफ्ट पठाउनुअघि यस एपको फिल्ड किट चेकलिस्ट पूरा गर्नुहोस्।",
                    dontItemEn: "Send blurry forwarded screenshots without context or dates.",
                    dontItemNe: "सन्दर्भ र मिति बिनाका धमिलो फरवार्ड स्क्रिनसट नपठाउनुहोस्।"
                )
            ]
        )
    ]

    static let dailyTips: [DailyTip] = [
        DailyTip(
            id: "tip-1",
            categoryEn: "News Writing",
            categoryNe: "समाचार लेखन",
            textEn: "Read your lead aloud. If you run out of breath before the period, split it into two crisp sentences.",
            textNe: "आफ्नो समाचारको लिड ठूलो स्वरमा पढ्नुहोस्। पूर्णविरामअगावै सास फुल्छ भने त्यसलाई दुई छोटा वाक्यमा बाँड्नुहोस्।"
        ),
        DailyTip(
            id: "tip-2",
            categoryEn: "Verification",
            categoryNe: "तथ्य जाँच",
            textEn: "Never trust a viral screenshot alone—find the original PDF, official portal notice, or two independent witnesses.",
            textNe: "भाइरल स्क्रिनसटको भरमा मात्र समाचार नलेख्नुहोस्—मूल कागजात, आधिकारिक सूचना वा दुई स्वतन्त्र स्रोतबाट पुष्टि गर्नुहोस्।"
        ),
        DailyTip(
            id: "tip-3",
            categoryEn: "Mobile Video",
            categoryNe: "मोबाइल भिडियो",
            textEn: "Clean your phone lens with a soft cloth and turn on Airplane Mode before every field interview.",
            textNe: "हरेक फिल्ड अन्तर्वार्ताअघि मोबाइलको लेन्स सफा गर्नुहोस् र कल नआओस् भन्न एयरप्लेन मोड अन गर्नुहोस्।"
        ),
        DailyTip(
            id: "tip-4",
            categoryEn: "Ethics",
            categoryNe: "पत्रकारिता नैतिकता",
            textEn: "Always give the person criticized in your report a fair, documented opportunity to respond before publication.",
            textNe: "समाचारमा आलोचना वा आरोप लागेको पक्षलाई प्रकाशनअघि प्रतिक्रिया दिने उचित र अभिलेखित अवसर दिनुहोस्।"
        ),
        DailyTip(
            id: "tip-5",
            categoryEn: "Legal Safety",
            categoryNe: "कानूनी सुरक्षा",
            textEn: "Use 'accused' or 'charged'—never 'guilty' or 'corrupt'—until a court issues a final verdict.",
            textNe: "अदालतको अन्तिम फैसला नआएसम्म 'दोषी' वा 'भ्रष्टाचारी' होइन, 'आरोपित' वा 'अभियुक्त' शब्द प्रयोग गर्नुहोस्।"
        ),
        DailyTip(
            id: "tip-6",
            categoryEn: "Field Audio",
            categoryNe: "अडियो रिपोर्टिङ",
            textEn: "Step away from generators and main roads; clear audio matters more than fancy camera angles.",
            textNe: "जेनेरेटर र मुख्य सडकको हल्लाबाट टाढा बस्नुहोस्; आकर्षक एङ्गलभन्दा स्पष्ट अडियो धेरै महत्त्वपूर्ण हुन्छ।"
        )
    ]

    static let checklistCategories: [ChecklistCategory] = [
        ChecklistCategory(
            id: "chk-5w1h",
            titleEn: "5W1H Core Facts",
            titleNe: "५W१H मूल तथ्य जाँच",
            icon: "list.bullet.clipboard.fill",
            items: [
                ChecklistItem(
                    id: "c-5w-1",
                    titleEn: "Who, What, Where, When in the lead",
                    titleNe: "लिडमा को, के, कहाँ र कहिले स्पष्ट छ",
                    detailEn: "First paragraph answers core facts without jargon.",
                    detailNe: "पहिलो अनुच्छेदले मुख्य घटना सिधा भाषामा बताउँछ।"
                ),
                ChecklistItem(
                    id: "c-5w-2",
                    titleEn: "Exact names, designations & spellings checked",
                    titleNe: "नाम, पद र हिज्जे दोहोर्‍याएर जाँचियो",
                    detailEn: "Verified against official ID, letterhead, or notice.",
                    detailNe: "आधिकारिक कागजात वा सूचनासँग मिलान गरियो।"
                ),
                ChecklistItem(
                    id: "c-5w-3",
                    titleEn: "Numbers, dates & locations verified",
                    titleNe: "संख्या, मिति र स्थान यकिन गरियो",
                    detailEn: "BS/AD dates, rupee figures, and ward numbers match.",
                    detailNe: "वि.सं./ई.सं. मिति, रकम र वडा नम्बर सही छन्।"
                ),
                ChecklistItem(
                    id: "c-5w-4",
                    titleEn: "Headline matches verified body facts",
                    titleNe: "शीर्षक र समाचारको तथ्य मेल खान्छ",
                    detailEn: "No clickbait or exaggeration beyond evidence.",
                    detailNe: "प्रमाणभन्दा बाहिरको उत्तेजक दाबी छैन।"
                )
            ]
        ),
        ChecklistCategory(
            id: "chk-sources",
            titleEn: "Two-Source & Verification",
            titleNe: "दुई-स्रोत र प्रमाणीकरण",
            icon: "checkmark.seal.fill",
            items: [
                ChecklistItem(
                    id: "c-src-1",
                    titleEn: "Two independent sources or primary document",
                    titleNe: "दुई स्वतन्त्र स्रोत वा प्राथमिक कागजात पुष्टि",
                    detailEn: "Sensitive claims are not based on a single rumor.",
                    detailNe: "संवेदनशील दाबी एकल हल्लामा आधारित छैन।"
                ),
                ChecklistItem(
                    id: "c-src-2",
                    titleEn: "Right of Reply offered to affected party",
                    titleNe: "आरोपित पक्षलाई प्रतिक्रियाको अवसर दिइयो",
                    detailEn: "Response included or outreach time documented.",
                    detailNe: "प्रतिक्रिया समावेश गरियो वा सम्पर्क समय टिपियो।"
                ),
                ChecklistItem(
                    id: "c-src-3",
                    titleEn: "Photos & videos verified for date and place",
                    titleNe: "फोटो/भिडियोको मिति र स्थान पुष्टि भयो",
                    detailEn: "Not recycled from an older event or another district.",
                    detailNe: "पुरानो वा अन्य जिल्लाको सामग्री होइन।"
                ),
                ChecklistItem(
                    id: "c-src-4",
                    titleEn: "Supporting documents archived securely",
                    titleNe: "प्रमाणका कागजात सुरक्षित राखियो",
                    detailEn: "Copies of notices, audio, and notes saved.",
                    detailNe: "सूचना, अडियो र टिपोटको प्रति सुरक्षित छ।"
                )
            ]
        ),
        ChecklistCategory(
            id: "chk-ethics",
            titleEn: "Consent & Legal Safety",
            titleNe: "सहमति र कानूनी सुरक्षा",
            icon: "hand.raised.fill",
            items: [
                ChecklistItem(
                    id: "c-eth-1",
                    titleEn: "Informed consent obtained before recording",
                    titleNe: "रेकर्डिङअघि सचेत सहमति लिइयो",
                    detailEn: "Interviewee knew they were speaking for publication.",
                    detailNe: "वक्तालाई प्रकाशनका लागि बोलिएको जानकारी थियो।"
                ),
                ChecklistItem(
                    id: "c-eth-2",
                    titleEn: "Minors & vulnerable identities protected",
                    titleNe: "बालबालिका र पीडितको पहिचान सुरक्षित छ",
                    detailEn: "No identifying names, uniforms, or home landmarks.",
                    detailNe: "चिनिने नाम, पोशाक वा घरको चिह्न हटाइएको छ।"
                ),
                ChecklistItem(
                    id: "c-eth-3",
                    titleEn: "Defamation & legal phrasing reviewed",
                    titleNe: "मानहानि र कानूनी भाषा जाँचियो",
                    detailEn: "Uses 'accused' / 'alleged' where appropriate.",
                    detailNe: "फैसला नभएसम्म 'आरोपित' जस्ता शब्द प्रयोग छन्।"
                ),
                ChecklistItem(
                    id: "c-eth-4",
                    titleEn: "Confidential sources shielded",
                    titleNe: "गोप्य स्रोतको पहिचान पूर्ण सुरक्षित छ",
                    detailEn: "Metadata and identifying clues removed.",
                    detailNe: "मेटाडेटा र चिनिने संकेत हटाइएको छ।"
                )
            ]
        ),
        ChecklistCategory(
            id: "chk-safety",
            titleEn: "Field & Digital Safety",
            titleNe: "फिल्ड र डिजिटल सुरक्षा",
            icon: "shield.lefthalf.filled",
            items: [
                ChecklistItem(
                    id: "c-saf-1",
                    titleEn: "Safe vantage point and clear exit path",
                    titleNe: "सुरक्षित स्थान र बाहिरिने बाटो यकिन छ",
                    detailEn: "No obstruction to police, medics, or rescuers.",
                    detailNe: "उद्धार वा सुरक्षाकर्मीलाई अवरोध गरिएको छैन।"
                ),
                ChecklistItem(
                    id: "c-saf-2",
                    titleEn: "Phone battery, storage & backup ready",
                    titleNe: "ब्याट्री, स्टोरेज र ब्याकअप तयार छ",
                    detailEn: "Power bank available and raw clips backed up.",
                    detailNe: "पावर बैंक साथमा छ र मुख्य क्लिप सुरक्षित छ।"
                ),
                ChecklistItem(
                    id: "c-saf-3",
                    titleEn: "Check-in shared with trusted contact/editor",
                    titleNe: "विश्वासिलो व्यक्ति वा डेस्कलाई लोकेसन जानकारी",
                    detailEn: "Someone knows where you are reporting from.",
                    detailNe: "तपाईं कहाँ रिपोर्टिङ गर्दै हुनुहुन्छ भन्ने जानकारी छ।"
                ),
                ChecklistItem(
                    id: "c-saf-4",
                    titleEn: "No personal opinion mixed into news copy",
                    titleNe: "समाचारमा व्यक्तिगत धारणा मिसाइएको छैन",
                    detailEn: "Strictly factual, balanced, and verifiable.",
                    detailNe: "पूर्णतः तथ्यपरक, सन्तुलित र प्रमाणित छ।"
                )
            ]
        )
    ]

    static let quizQuestions: [QuizQuestion] = [
        // Module 1: Writing
        QuizQuestion(
            id: "q-w-1",
            moduleId: "mod-writing",
            promptEn: "Where should the most important verified fact appear in an inverted pyramid news story?",
            promptNe: "उल्टो पिरामिड समाचार संरचनामा सबैभन्दा महत्त्वपूर्ण प्रमाणित तथ्य कहाँ राखिनुपर्छ?",
            optionsEn: [
                "In the final paragraph for suspense",
                "In the opening lead paragraph",
                "Only inside a direct quote",
                "In the author bio"
            ],
            optionsNe: [
                "सस्पेन्सका लागि अन्तिम अनुच्छेदमा",
                "सुरुवाती लिड अनुच्छेदमा",
                "केवल उद्धरणभित्र मात्र",
                "लेखकको परिचयमा"
            ],
            correctIndex: 1,
            explanationEn: "The inverted pyramid puts the core 5W1H fact in the very first paragraph so mobile readers get the news immediately.",
            explanationNe: "उल्टो पिरामिडमा मुख्य ५W१H तथ्य पहिलो अनुच्छेदमै राखिन्छ ताकि पाठकले तुरुन्त समाचार बुझून्।"
        ),
        QuizQuestion(
            id: "q-w-2",
            moduleId: "mod-writing",
            promptEn: "Which attribution verb is most neutral in hard news reporting?",
            promptNe: "समाचार लेखनमा कुन क्रियापद सबैभन्दा तटस्थ मानिन्छ?",
            optionsEn: ["Admitted", "Said", "Bragged", "Confessed"],
            optionsNe: ["स्वीकारे", "बताए / भने", "गफ हाँके", "कबुल गरे"],
            correctIndex: 1,
            explanationEn: "'Said' attributes a statement accurately without injecting reporter bias or judgment.",
            explanationNe: "'बताए / भने' ले पत्रकारको पक्षपात नदेखाई भनाइलाई तटस्थ रूपमा प्रस्तुत गर्छ।"
        ),
        QuizQuestion(
            id: "q-w-3",
            moduleId: "mod-writing",
            promptEn: "What makes a news headline trustworthy?",
            promptNe: "समाचारको शीर्षकलाई कुन कुराले विश्वसनीय बनाउँछ?",
            optionsEn: [
                "Using ALL-CAPS and exclamation marks",
                "Accurately reflecting the verified facts inside the story",
                "Promising a shocking twist not in the text",
                "Hiding the main subject to force clicks"
            ],
            optionsNe: [
                "अत्यधिक विस्मयादिबोधक चिह्न राख्दा",
                "समाचारभित्रका प्रमाणित तथ्यसँग ठ्याक्कै मेल खाँदा",
                "भित्री पाठमा नभएको सनसनीपूर्ण दाबी गर्दा",
                "क्लिकका लागि मुख्य विषय लुकाउँदा"
            ],
            correctIndex: 1,
            explanationEn: "Credible headlines match the verified facts in the body and avoid misleading clickbait.",
            explanationNe: "विश्वसनीय शीर्षक सधैं समाचारभित्रका प्रमाणित तथ्यसँग मेल खाने र क्लिकबेटमुक्त हुन्छ।"
        ),

        // Module 2: Fact-Checking
        QuizQuestion(
            id: "q-fc-1",
            moduleId: "mod-factcheck",
            promptEn: "Two people forward you the exact same viral Facebook screenshot. Does this satisfy the two-source rule?",
            promptNe: "दुई व्यक्तिले एउटै भाइरल फेसबुक स्क्रिनसट फरवार्ड गरे। के यसले दुई-स्रोत नियम पूरा गर्छ?",
            optionsEn: [
                "Yes, because two people sent it",
                "No, both trace back to the same single unverified post",
                "Yes, if it has more than 1,000 shares",
                "Yes, if the screenshot has a logo"
            ],
            optionsNe: [
                "हो, किनकि दुई जनाले पठाए",
                "होइन, दुवै एउटै अपुष्ट पोस्टमा आधारित छन्",
                "हो, यदि १,००० भन्दा बढी सेयर छ भने",
                "हो, यदि स्क्रिनसटमा लोगो छ भने"
            ],
            correctIndex: 1,
            explanationEn: "Independent verification requires separate sources—such as an official document plus an independent witness.",
            explanationNe: "दुई-स्रोत नियमका लागि फरक र स्वतन्त्र आधार (जस्तै आधिकारिक कागजात र प्रत्यक्षदर्शी) चाहिन्छ।"
        ),
        QuizQuestion(
            id: "q-fc-2",
            moduleId: "mod-factcheck",
            promptEn: "Which clue helps verify whether a viral flood video is actually from today's event in your district?",
            promptNe: "भाइरल बाढी भिडियो आजकै र सम्बन्धित जिल्लाकै हो कि होइन भनी जाँच्न कुन संकेत उपयोगी हुन्छ?",
            optionsEn: [
                "Local signage, vehicle plates, weather, and contacting the original uploader",
                "Checking how emotional the comments are",
                "Counting how many pages reposted it",
                "Looking only at the caption text"
            ],
            optionsNe: [
                "स्थानीय बोर्ड, नम्बर प्लेट, मौसम र मूल अपलोडरसँग पुष्टि",
                "कमेन्ट कति भावुक छन् भनेर हेर्नु",
                "कति पेजले रिपोस्ट गरे भनेर गन्नु",
                "क्याप्सन मात्र पढ्नु"
            ],
            correctIndex: 0,
            explanationEn: "Physical landmarks, plates, weather, and original-file verification expose recycled footage.",
            explanationNe: "स्थानीय चिह्न, नम्बर प्लेट, मौसम र मूल फाइल जाँच्दा पुरानो रिसाइकल भिडियो तुरुन्त चिनिन्छ।"
        ),
        QuizQuestion(
            id: "q-fc-3",
            moduleId: "mod-factcheck",
            promptEn: "What is the ethical way to handle a factual mistake after publishing?",
            promptNe: "प्रकाशनपछि तथ्यगत त्रुटि भेटिएमा नैतिक उपाय के हो?",
            optionsEn: [
                "Ignore it so nobody notices",
                "Silently edit it without telling readers",
                "Correct it promptly with a transparent correction note",
                "Blame the reader in comments"
            ],
            optionsNe: [
                "कसैले नदेखोस् भनी बेवास्ता गर्ने",
                "पाठकलाई नबताई चुपचाप सच्याउने",
                "तुरुन्त र पारदर्शी सुधार सूचना सहित सच्याउने",
                "कमेन्टमा पाठकलाई दोष दिने"
            ],
            correctIndex: 2,
            explanationEn: "Prompt, transparent corrections protect credibility and follow international newsroom standards.",
            explanationNe: "तुरुन्त र पारदर्शी सुधारले पत्रकारिताको विश्वसनीयता अझ बलियो बनाउँछ।"
        ),

        // Module 3: Mobile Video & Audio
        QuizQuestion(
            id: "q-mj-1",
            moduleId: "mod-mojo",
            promptEn: "How long should you hold each static shot in a 5-shot mobile video sequence?",
            promptNe: "५-सट मोबाइल भिडियो सिक्वेन्समा प्रत्येक स्थिर सट कति समयसम्म खिच्नुपर्छ?",
            optionsEn: ["1 second", "6 to 8 seconds", "45 seconds while panning", "0.5 seconds"],
            optionsNe: ["१ सेकेन्ड", "६ देखि ८ सेकेन्ड", "क्यामेरा घुमाउँदै ४५ सेकेन्ड", "०.५ सेकेन्ड"],
            correctIndex: 1,
            explanationEn: "Holding steady shots for 6–8 seconds gives editors clean handles for smooth cuts.",
            explanationNe: "६–८ सेकेन्ड स्थिर खिच्दा सम्पादनमा सहज र आकर्षक कट राख्न सकिन्छ।"
        ),
        QuizQuestion(
            id: "q-mj-2",
            moduleId: "mod-mojo",
            promptEn: "Where should the main light source (like the sun) be positioned during an outdoor interview?",
            promptNe: "बाहिर अन्तर्वार्ता खिच्दा मुख्य प्रकाश (जस्तै घाम) कता पर्नुपर्छ?",
            optionsEn: [
                "Directly behind the interviewee's head",
                "Behind the reporter, illuminating the interviewee's face",
                "Turned off completely",
                "Shining straight into the camera lens"
            ],
            optionsNe: [
                "वक्ताको टाउकोको ठ्याक्कै पछाडि",
                "रिपोर्टरको पछाडि, वक्ताको अनुहार उज्यालो पार्ने गरी",
                "पूर्ण अँध्यारोमा",
                "क्यामेराको लेन्समा सिधै पर्ने गरी"
            ],
            correctIndex: 1,
            explanationEn: "Backlighting turns the interviewee into a dark silhouette; front/side natural light keeps faces clear.",
            explanationNe: "वक्ताको पछाडि घाम पर्दा अनुहार कालो देखिन्छ; अनुहारतर्फ प्राकृतिक प्रकाश पर्दा दृश्य स्पष्ट हुन्छ।"
        ),
        QuizQuestion(
            id: "q-mj-3",
            moduleId: "mod-mojo",
            promptEn: "Why should you enable Airplane Mode while recording a mobile interview?",
            promptNe: "मोबाइलमा अन्तर्वार्ता रेकर्ड गर्दा एयरप्लेन मोड किन अन गर्नुपर्छ?",
            optionsEn: [
                "To make the lens wider",
                "To prevent incoming calls or notifications from interrupting the recording",
                "To boost internet speed",
                "To add background music"
            ],
            optionsNe: [
                "लेन्स चौडा बनाउन",
                "इनकमिङ कल वा नोटिफिकेसनले रेकर्डिङ नरोकोस् भन्न",
                "इन्टरनेट गति बढाउन",
                "पृष्ठभूमि संगीत थप्न"
            ],
            correctIndex: 1,
            explanationEn: "A single incoming call can ruin an irreplaceable quote mid-recording.",
            explanationNe: "रेकर्डिङको बीचमा एउटै फोन कल आएमा महत्त्वपूर्ण भनाइ बिग्रन सक्छ।"
        ),

        // Module 4: Ethics & Sources
        QuizQuestion(
            id: "q-et-1",
            moduleId: "mod-ethics",
            promptEn: "What must you obtain before interviewing a child or minor?",
            promptNe: "बालबालिकासँग अन्तर्वार्ता लिनुअघि के अनिवार्य लिनुपर्छ?",
            optionsEn: [
                "No permission is needed in public",
                "Informed consent from a parent or legal guardian",
                "Only a thumbs-up on camera",
                "Permission from a bystander"
            ],
            optionsNe: [
                "सार्वजनिक स्थानमा अनुमति चाहिँदैन",
                "अभिभावक वा कानूनी संरक्षकको सचेत सहमति",
                "क्यामेरामा थम्स-अप मात्र",
                "नजिकको दर्शकको अनुमति"
            ],
            correctIndex: 1,
            explanationEn: "Protecting minors requires explicit guardian consent and careful harm assessment.",
            explanationNe: "बालबालिकाको सुरक्षाका लागि अभिभावकको स्पष्ट सहमति र क्षति मूल्याङ्कन अनिवार्य छ।"
        ),
        QuizQuestion(
            id: "q-et-2",
            moduleId: "mod-ethics",
            promptEn: "If a source gives you information strictly 'off-the-record', what can you do with it?",
            promptNe: "कुनै स्रोतले 'अफ-द-रेकर्ड' भनी जानकारी दिएमा के गर्न पाइन्छ?",
            optionsEn: [
                "Publish it with their full name",
                "Use it only for your background understanding, not direct publication",
                "Post it on personal social media",
                "Sell it to another outlet"
            ],
            optionsNe: [
                "उनीहरूको पूरा नामसहित प्रकाशन गर्ने",
                "प्रत्यक्ष प्रकाशन नगरी विषय बुझ्न मात्र प्रयोग गर्ने",
                "व्यक्तिगत सामाजिक सञ्जालमा राख्ने",
                "अर्को माध्यमलाई दिने"
            ],
            correctIndex: 1,
            explanationEn: "Honoring off-the-record agreements is essential to journalistic integrity and source safety.",
            explanationNe: "अफ-द-रेकर्ड वाचा पालना गर्नु पत्रकारिताको इमानदारी र स्रोत सुरक्षाको मूल आधार हो।"
        ),
        QuizQuestion(
            id: "q-et-3",
            moduleId: "mod-ethics",
            promptEn: "When protecting a survivor's identity in video, is blurring the face alone always enough?",
            promptNe: "भिडियोमा पीडितको पहिचान जोगाउन अनुहार मात्र धमिलो पार्नु सधैं पर्याप्त हुन्छ?",
            optionsEn: [
                "Yes, always",
                "No—voice, family name, uniforms, or home landmarks can still identify them",
                "Yes, if recorded at night",
                "Only if the clip is under 30 seconds"
            ],
            optionsNe: [
                "हो, सधैं पर्याप्त हुन्छ",
                "होइन—आवाज, थर, पोशाक वा घरको चिह्नले पनि पहिचान खुल्न सक्छ",
                "राति खिचेमा मात्र पुग्छ",
                "३० सेकेन्डभन्दा छोटो भए पुग्छ"
            ],
            correctIndex: 1,
            explanationEn: "True identity protection removes indirect visual and audio clues too.",
            explanationNe: "वास्तविक पहिचान सुरक्षाका लागि आवाज र वरपरका अप्रत्यक्ष चिह्नसमेत जोगाउनुपर्छ।"
        ),

        // Module 5: Press Law
        QuizQuestion(
            id: "q-lw-1",
            moduleId: "mod-law",
            promptEn: "Before a court convicts a suspect in a criminal case, how should a reporter describe them?",
            promptNe: "अदालतले दोषी ठहर नगरेसम्म फौजदारी मुद्दाका संदिग्धलाई पत्रकारले कसरी उल्लेख गर्नुपर्छ?",
            optionsEn: [
                "Convicted criminal",
                "Accused or charged (with attribution to police/charge sheet)",
                "Proven guilty",
                "Corrupt mastermind"
            ],
            optionsNe: [
                "प्रमाणित अपराधी",
                "आरोपित वा अभियुक्त (प्रहरी/अभियोगपत्र उद्धृत गर्दै)",
                "दोषी ठहर",
                "भ्रष्ट नाइके"
            ],
            correctIndex: 1,
            explanationEn: "Presumption of innocence protects both fair trial rights and journalists from defamation claims.",
            explanationNe: "अदालतको फैसलाअघि 'आरोपित' लेख्दा निष्पक्ष न्याय र पत्रकारको कानूनी सुरक्षा दुवै कायम रहन्छ।"
        ),
        QuizQuestion(
            id: "q-lw-2",
            moduleId: "mod-law",
            promptEn: "What does 'Right of Reply' require before publishing serious allegations against a person or office?",
            promptNe: "कुनै व्यक्ति वा निकायविरुद्ध गम्भीर आरोप प्रकाशन गर्नुअघि 'प्रतिक्रियाको अधिकार' ले के माग गर्छ?",
            optionsEn: [
                "Publishing first and asking next week",
                "Giving them a genuine, timely chance to respond and reflecting it fairly",
                "Only asking their political rivals",
                "Skipping contact to keep the story secret"
            ],
            optionsNe: [
                "पहिले प्रकाशन गरेर अर्को हप्ता सोध्ने",
                "प्रकाशनअघि उचित समय दिएर प्रतिक्रिया माग्ने र सन्तुलित रूपमा राख्ने",
                "उनीहरूका विपक्षीलाई मात्र सोध्ने",
                "गोप्य राख्न सम्पर्क नै नगर्ने"
            ],
            correctIndex: 1,
            explanationEn: "Offering a documented, reasonable chance to respond is a core rule of fairness and defamation defense.",
            explanationNe: "प्रकाशनअघि सन्तुलित प्रतिक्रिया माग्नु निष्पक्ष पत्रकारिता र कानूनी सुरक्षाको आधारभूत नियम हो।"
        ),
        QuizQuestion(
            id: "q-lw-3",
            moduleId: "mod-law",
            promptEn: "Under the Press Council Nepal Code of Conduct, how should paid promotions appear?",
            promptNe: "प्रेस काउन्सिल नेपाल आचारसंहिताअनुसार सशुल्क प्रचार सामग्री कसरी प्रस्तुत हुनुपर्छ?",
            optionsEn: [
                "Disguised as investigative news",
                "Clearly labeled and separated from independent news reporting",
                "Mixed inside breaking news alerts",
                "Without any disclosure"
            ],
            optionsNe: [
                "खोजी समाचारको रूपमा लुकाएर",
                "स्वतन्त्र समाचारभन्दा स्पष्ट छुट्याएर र विज्ञापन उल्लेख गरेर",
                "ब्रेकिङ न्युजमा मिसाएर",
                "कुनै जानकारी नदिई"
            ],
            correctIndex: 1,
            explanationEn: "Audiences must always be able to distinguish independent journalism from paid advertisements.",
            explanationNe: "पाठकले स्वतन्त्र समाचार र सशुल्क विज्ञापनबीच सधैं स्पष्ट फरक छुट्याउन सक्नुपर्छ।"
        ),

        // Module 6: Citizen Reporting
        QuizQuestion(
            id: "q-ct-1",
            moduleId: "mod-citizen",
            promptEn: "What is the number-one priority when covering a protest, landslide, or flood as a citizen reporter?",
            promptNe: "नागरिक पत्रकारका रूपमा प्रदर्शन, पहिरो वा बाढी कभर गर्दा पहिलो प्राथमिकता के हो?",
            optionsEn: [
                "Getting the closest dramatic shot",
                "Personal safety and not obstructing emergency responders",
                "Going live without checking surroundings",
                "Arguing with officials on camera"
            ],
            optionsNe: [
                "सबैभन्दा नजिकको नाटकीय सट खिच्ने",
                "व्यक्तिगत सुरक्षा र उद्धारकर्मीलाई अवरोध नगर्ने",
                "वरपर नहेरी लाइभ जाने",
                "क्यामेराअगाडि अधिकारीसँग बहस गर्ने"
            ],
            correctIndex: 1,
            explanationEn: "No story or shot is worth risking your life or blocking emergency rescue work.",
            explanationNe: "कुनै पनि समाचार वा दृश्यभन्दा मानव जीवन र उद्धार कार्यको सुरक्षा सर्वोच्च हुन्छ।"
        ),
        QuizQuestion(
            id: "q-ct-2",
            moduleId: "mod-citizen",
            promptEn: "Which sentence best separates verifiable evidence from personal opinion?",
            promptNe: "कुन वाक्यले व्यक्तिगत धारणाभन्दा प्रमाणित तथ्यलाई सही रूपमा प्रस्तुत गर्छ?",
            optionsEn: [
                "The ward office is totally shameless and lazy.",
                "The culvert repair scheduled for Ashar 15 remained incomplete 60 days later, according to local receipts and site photos.",
                "Everyone knows nothing ever works here.",
                "Officials clearly hate citizens."
            ],
            optionsNe: [
                "वडा कार्यालय पूर्णतः लाजमर्दो र अल्छी छ।",
                "असार १५ मा सकिनुपर्ने कल्भर्ट मर्मत ६० दिन बित्दा पनि अधुरै रहेको स्थलगत फोटो र विवरणले देखाउँछ।",
                "यहाँ कहिल्यै केही काम हुँदैन भन्ने सबैलाई थाहा छ।",
                "अधिकारीहरू नागरिकलाई हेला गर्छन्।"
            ],
            correctIndex: 1,
            explanationEn: "Specific dates, counts, and documented site evidence let facts speak far louder than insults.",
            explanationNe: "यकिन मिति, विवरण र स्थलगत प्रमाणले गालीगलौजभन्दा धेरै प्रभावकारी पत्रकारिता गर्छ।"
        ),
        QuizQuestion(
            id: "q-ct-3",
            moduleId: "mod-citizen",
            promptEn: "What should accompany raw photos/videos when submitting a citizen report to the news desk?",
            promptNe: "समाचार डेस्कमा नागरिक रिपोर्ट पठाउँदा कच्चा फोटो/भिडियोसँगै के पठाउनुपर्छ?",
            optionsEn: [
                "Only emojis",
                "Exact location, date/time, 5W1H summary, and source contacts",
                "Heavy filter edits and background music",
                "Anonymous rumors only"
            ],
            optionsNe: [
                "इमोजी मात्र",
                "यकिन स्थान, मिति/समय, ५W१H सारांश र स्रोतको सम्पर्क",
                "फिल्टर र पृष्ठभूमि संगीत",
                "अपुष्ट हल्ला मात्र"
            ],
            correctIndex: 1,
            explanationEn: "Complete metadata, 5W1H notes, and verifiable contacts enable the desk to fact-check and publish quickly.",
            explanationNe: "यकिन स्थान, मिति, ५W१H र स्रोतको सम्पर्क हुँदा डेस्कले छिटो प्रमाणीकरण र प्रकाशन गर्न सक्छ।"
        )
    ]
}
