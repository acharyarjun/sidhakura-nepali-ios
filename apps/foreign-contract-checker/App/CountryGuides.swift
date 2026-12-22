import Foundation

enum CountryGuidesData {
    static let all: [CountryGuide] = [
        CountryGuide(
            id: "qatar",
            flag: "🇶🇦",
            name: BilingualText(en: "Qatar", ne: "कतार"),
            currency: .qar,
            minMonthlySalary: 1000,
            standardWeeklyHours: 48,
            overtimeMultiplier: 1.25,
            freeVisaFreeTicketEligible: true,
            maxLegalRecruitmentFeeNPR: 10000,
            minWageSummary: BilingualText(
                en: "Legal minimum basic wage is 1,000 QAR/month, plus 300 QAR for food and 500 QAR for housing if not provided by employer.",
                ne: "कानूनी न्यूनतम आधारभूत तलब १,००० कतारी रियाल/महिना हो। रोजगारदाताले खाना र आवास नदिएमा थप ३०० रियाल खाना र ५०० रियाल आवास भत्ता पाउनुपर्छ।"
            ),
            visaPolicySummary: BilingualText(
                en: "Covered under Nepal's Free Visa, Free Ticket policy (max NPR 10,000 service fee if employer does not pay agency commission).",
                ne: "नेपालको 'फ्री भिसा, फ्री टिकट' नीति लागू हुने देश। अधिकतम रु. १०,००० सेवा शुल्क मात्र लिन पाइन्छ।"
            ),
            overtimeSummary: BilingualText(
                en: "Max 48 hours/week (8 hrs/day). Overtime paid at least 1.25x normal hourly rate (1.5x at night or on rest days).",
                ne: "अधिकतम ४८ घण्टा/हप्ता (दैनिक ८ घण्टा)। ओभरटाइम कम्तीमा १.२५ गुणा र राति वा बिदाको दिन १.५ गुणा पाउनुपर्छ।"
            ),
            checklist: [
                BilingualText(en: "Verify QID & work visa status on Qatar MOI portal before travel.", ne: "उड्नुअघि कतार MOI पोर्टलमा भिसा र कामको विवरण जाँच गर्नुहोस्।"),
                BilingualText(en: "Employer is legally prohibited from keeping your passport.", ne: "रोजगारदाताले तपाईंको राहदानी (पासपोर्ट) राख्न कानुनी रूपमा निषेध छ।"),
                BilingualText(en: "Salary must be paid electronically via WPS (Wage Protection System).", ne: "तलब अनिवार्य रूपमा बैंक (WPS) मार्फत पाउनुपर्छ।")
            ],
            embassyName: BilingualText(en: "Embassy of Nepal, Doha", ne: "नेपाली राजदूतावास, दोहा"),
            embassyPhone: "+974 4467 5681 / +974 4467 5683",
            embassyAddress: "Villa No. 13, Street 810, Zone 42, Al Hilal, Doha",
            dofeNote: BilingualText(
                en: "Nepal DoFE Helpline: 1141 / 16600109999 (Toll-Free)",
                ne: "वैदेशिक रोजगार विभाग (DoFE) हेल्पलाइन: ११४१ / १६६००१०९९९९"
            )
        ),
        CountryGuide(
            id: "uae",
            flag: "🇦🇪",
            name: BilingualText(en: "United Arab Emirates (UAE)", ne: "संयुक्त अरब इमिरेट्स (युएई)"),
            currency: .aed,
            minMonthlySalary: 1000,
            standardWeeklyHours: 48,
            overtimeMultiplier: 1.25,
            freeVisaFreeTicketEligible: true,
            maxLegalRecruitmentFeeNPR: 10000,
            minWageSummary: BilingualText(
                en: "Typical Nepal Embassy reference minimum is 1,000–1,200 AED/month basic plus food & accommodation (varies by skill category).",
                ne: "नेपाली दूतावासको सन्दर्भ न्यूनतम आधारभूत तलब सामान्य कामदारका लागि १,०००–१,२०० दिराम/महिना + खाना र आवास हो।"
            ),
            visaPolicySummary: BilingualText(
                en: "Covered under Nepal's Free Visa, Free Ticket policy. Under UAE labor law, employers must bear recruitment and visa costs.",
                ne: "फ्री भिसा, फ्री टिकट नीति अन्तर्गत पर्छ। युएई श्रम कानूनअनुसार भिसा र भर्ना खर्च रोजगारदाताले व्यहोर्नुपर्छ।"
            ),
            overtimeSummary: BilingualText(
                en: "Standard 48 hours/week (8 hrs/day). Overtime at least 1.25x basic hourly wage (1.5x between 10 PM – 4 AM or on rest days).",
                ne: "सामान्य ४८ घण्टा/हप्ता। ओभरटाइम कम्तीमा १.२५ गुणा र राति १० देखि बिहान ४ बजे वा बिदामा १.५ गुणा हुन्छ।"
            ),
            checklist: [
                BilingualText(en: "Verify MOHRE offer letter before signing; never travel on a visit visa for work.", ne: "MOHRE को आधिकारिक अफर लेटर जाँच गर्नुहोस्; भिजिट भिसामा काम गर्न नजानुहोस्।"),
                BilingualText(en: "Passport confiscation is illegal in the UAE.", ne: "युएईमा पासपोर्ट जफत गर्नु गैरकानुनी हो।"),
                BilingualText(en: "Confirm free return ticket upon contract completion.", ne: "करार सकिएपछि निःशुल्क फिर्ती टिकट उल्लेख छ कि छैन जाँच्नुहोस्।")
            ],
            embassyName: BilingualText(en: "Embassy of Nepal, Abu Dhabi", ne: "नेपाली राजदूतावास, अबुधाबी"),
            embassyPhone: "+971 2 634 4767 / +971 2 634 4385",
            embassyAddress: "Villa No. 11, Plot 47, Sector W-59/02, Al Mushrif, Abu Dhabi",
            dofeNote: BilingualText(
                en: "MOHRE UAE Helpline: 80084 | DoFE Nepal: 1141",
                ne: "MOHRE युएई हेल्पलाइन: 80084 | DoFE नेपाल: ११४१"
            )
        ),
        CountryGuide(
            id: "saudi",
            flag: "🇸🇦",
            name: BilingualText(en: "Saudi Arabia", ne: "साउदी अरेबिया"),
            currency: .sar,
            minMonthlySalary: 1000,
            standardWeeklyHours: 48,
            overtimeMultiplier: 1.5,
            freeVisaFreeTicketEligible: true,
            maxLegalRecruitmentFeeNPR: 10000,
            minWageSummary: BilingualText(
                en: "Typical reference minimum for unskilled workers is 1,000 SAR basic + 300 SAR food allowance (or free food) + accommodation.",
                ne: "अदक्ष कामदारको सन्दर्भ न्यूनतम तलब १,००० रियाल + ३०० रियाल खाना भत्ता (वा निःशुल्क खाना) र आवास हो।"
            ),
            visaPolicySummary: BilingualText(
                en: "Covered under Nepal's Free Visa, Free Ticket policy. Iqama (residence permit) and work permit fees must be paid by employer.",
                ne: "फ्री भिसा, फ्री टिकट नीति लागू हुन्छ। इकामा (Iqama) र श्रम स्वीकृति खर्च रोजगारदाताले तिर्नुपर्छ।"
            ),
            overtimeSummary: BilingualText(
                en: "Standard 48 hours/week (8 hrs/day). Overtime is paid at 1.5x (hourly wage + 50% of basic hourly wage).",
                ne: "सामान्य ४८ घण्टा/हप्ता। ओभरटाइम आधारभूत घण्टा दरको १.५ गुणा (थप ५०%) पाउनुपर्छ।"
            ),
            checklist: [
                BilingualText(en: "Check that your job title on the visa matches your actual contract.", ne: "भिसामा भएको कामको पद र करारपत्रको पद मिलेको छ कि छैन जाँच्नुहोस्।"),
                BilingualText(en: "Employer must issue Iqama within 90 days at their own expense.", ne: "९० दिनभित्र रोजगारदाताकै खर्चमा इकामा (Iqama) बनाइदिनुपर्छ।"),
                BilingualText(en: "Keep a copy of your Qiwa digital contract.", ne: "Qiwa डिजिटल करारपत्रको प्रतिलिपि आफूसँग सुरक्षित राख्नुहोस्।")
            ],
            embassyName: BilingualText(en: "Embassy of Nepal, Riyadh", ne: "नेपाली राजदूतावास, रियाद"),
            embassyPhone: "+966 11 461 1108 / +966 11 464 5170",
            embassyAddress: "Al Sulaimaniyah District, Riyadh",
            dofeNote: BilingualText(
                en: "Saudi Labor Helpline: 19911 | DoFE Nepal: 1141",
                ne: "साउदी श्रम हेल्पलाइन: 19911 | DoFE नेपाल: ११४१"
            )
        ),
        CountryGuide(
            id: "malaysia",
            flag: "🇲🇾",
            name: BilingualText(en: "Malaysia", ne: "मलेसिया"),
            currency: .myr,
            minMonthlySalary: 1700,
            standardWeeklyHours: 45,
            overtimeMultiplier: 1.5,
            freeVisaFreeTicketEligible: true,
            maxLegalRecruitmentFeeNPR: 10000,
            minWageSummary: BilingualText(
                en: "Malaysia statutory minimum wage is 1,700 MYR/month. Verify basic salary meets current Malaysian minimum wage order.",
                ne: "मलेसियाको कानुनी न्यूनतम तलब १,७०० रिंगिट/महिना हो। करारमा कम्तीमा यही आधारभूत तलब हुनुपर्छ।"
            ),
            visaPolicySummary: BilingualText(
                en: "Nepal–Malaysia MoU establishes a zero-cost recruitment framework: employer pays airfare, visa, levy, and agency fees.",
                ne: "नेपाल–मलेसिया श्रम समझदारीअनुसार शून्य लागत (Zero-Cost) व्यवस्था छ — टिकट, भिसा र लेभी रोजगारदाताले तिर्नुपर्छ।"
            ),
            overtimeSummary: BilingualText(
                en: "Standard 45 hours/week under Employment Act. Overtime paid at 1.5x on normal days, 2.0x on rest days, 3.0x on public holidays.",
                ne: "सामान्य कार्यसमय ४५ घण्टा/हप्ता। ओभरटाइम सामान्य दिनमा १.५ गुणा, साप्ताहिक बिदामा २ गुणा र सार्वजनिक बिदामा ३ गुणा।"
            ),
            checklist: [
                BilingualText(en: "Never allow employer to deduct levy or hold your passport.", ne: "लेभी कटौती गर्न वा पासपोर्ट राख्न नदिनुहोस् — यो गैरकानुनी हो।"),
                BilingualText(en: "Confirm SOCSO (injury insurance) coverage is included.", ne: "SOCSO दुर्घटना बीमा समावेश छ कि छैन यकिन गर्नुहोस्।"),
                BilingualText(en: "Verify calling visa and FWCMS details before paying anything.", ne: "पैसा तिर्नुअघि कलिङ भिसा र श्रम स्वीकृति विवरण जाँच्नुहोस्।")
            ],
            embassyName: BilingualText(en: "Embassy of Nepal, Kuala Lumpur", ne: "नेपाली राजदूतावास, क्वालालम्पुर"),
            embassyPhone: "+60 3 2020 1898 / +60 3 2020 1899",
            embassyAddress: "Wisma Paradise, No. 63 Jalan Ampang, Kuala Lumpur",
            dofeNote: BilingualText(
                en: "DoFE Nepal Helpline: 1141 / 16600109999",
                ne: "वैदेशिक रोजगार विभाग हेल्पलाइन: ११४१ / १६६००१०९९९९"
            )
        ),
        CountryGuide(
            id: "kuwait",
            flag: "🇰🇼",
            name: BilingualText(en: "Kuwait", ne: "कुवेत"),
            currency: .kwd,
            minMonthlySalary: 75,
            standardWeeklyHours: 48,
            overtimeMultiplier: 1.25,
            freeVisaFreeTicketEligible: true,
            maxLegalRecruitmentFeeNPR: 10000,
            minWageSummary: BilingualText(
                en: "Statutory private sector minimum is 75 KWD/month; typical Nepali reference salary is 90–120 KWD + food & housing.",
                ne: "निजी क्षेत्रको न्यूनतम तलब ७५ केडी हो; नेपाली कामदारका लागि सामान्य सन्दर्भ ९०–१२० केडी + खाना र आवास हो।"
            ),
            visaPolicySummary: BilingualText(
                en: "Covered under Nepal's Free Visa, Free Ticket policy (max NPR 10,000 service charge).",
                ne: "नेपालको फ्री भिसा, फ्री टिकट नीति लागू हुन्छ (अधिकतम रु. १०,००० सेवा शुल्क)।"
            ),
            overtimeSummary: BilingualText(
                en: "Standard 48 hours/week. Overtime at least 1.25x normal rate (1.5x on weekly rest day, 2.0x on public holidays).",
                ne: "सामान्य ४८ घण्टा/हप्ता। ओभरटाइम कम्तीमा १.२५ गुणा र बिदाको दिन १.५–२ गुणा पाउनुपर्छ।"
            ),
            checklist: [
                BilingualText(en: "Confirm Kuwait Civil ID & work permit costs are paid by employer.", ne: "सिभिल आईडी र वर्क परमिट खर्च रोजगारदाताले तिर्ने उल्लेख हुनुपर्छ।"),
                BilingualText(en: "Employer cannot legally retain your passport.", ne: "रोजगारदाताले तपाईंको पासपोर्ट राख्न पाउँदैन।"),
                BilingualText(en: "Verify annual paid leave (30 days) and end-of-service indemnity.", ne: "वार्षिक ३० दिन तलबसहित बिदा र सेवा-अन्त्य उपदान उल्लेख छ कि छैन हेर्नुहोस्।")
            ],
            embassyName: BilingualText(en: "Embassy of Nepal, Kuwait", ne: "नेपाली राजदूतावास, कुवेत"),
            embassyPhone: "+965 2532 1603 / +965 2532 1604",
            embassyAddress: "Jabriya, Block 8, Street 13, House 516, Kuwait",
            dofeNote: BilingualText(
                en: "DoFE Nepal Helpline: 1141 / 16600109999",
                ne: "वैदेशिक रोजगार विभाग हेल्पलाइन: ११४१ / १६६००१०९९९९"
            )
        ),
        CountryGuide(
            id: "south_korea",
            flag: "🇰🇷",
            name: BilingualText(en: "South Korea (EPS)", ne: "दक्षिण कोरिया (EPS)"),
            currency: .krw,
            minMonthlySalary: 2096270,
            standardWeeklyHours: 40,
            overtimeMultiplier: 1.5,
            freeVisaFreeTicketEligible: false,
            maxLegalRecruitmentFeeNPR: 150000,
            minWageSummary: BilingualText(
                en: "Korean statutory minimum wage is ~2,096,270 KRW/month (209 hrs base). Same minimum wage applies equally to Korean and EPS foreign workers.",
                ne: "कोरियाको कानुनी न्यूनतम तलब करिब २०,९६,२७० वन/महिना हो। कोरियन र EPS विदेशी कामदारलाई समान न्यूनतम तलब लागू हुन्छ।"
            ),
            visaPolicySummary: BilingualText(
                en: "Government-to-Government (G2G) EPS system ONLY via EPS Nepal Section. Never pay private brokers or agents.",
                ne: "EPS प्रणाली पूर्ण रूपमा सरकार-सरकार (G2G) हो। कुनै पनि निजी एजेन्ट वा दलाललाई पैसा नतिर्नुहोस्।"
            ),
            overtimeSummary: BilingualText(
                en: "Standard 40 hours/week (max 12 hrs OT/week). Overtime, night shift, and holiday work paid at 1.5x hourly rate.",
                ne: "सामान्य ४० घण्टा/हप्ता (अधिकतम १२ घण्टा ओभरटाइम)। ओभरटाइम, रात्रि र बिदाको काम १.५ गुणा भुक्तानी हुन्छ।"
            ),
            checklist: [
                BilingualText(en: "Apply strictly through DoFE EPS Korea Section (epsnepal.gov.np).", ne: "केवल वैदेशिक रोजगार विभाग EPS कोरिया शाखा (epsnepal.gov.np) मार्फत मात्र प्रक्रिया गर्नुहोस्।"),
                BilingualText(en: "Check housing/meal deduction caps stated in the Standard Labor Contract.", ne: "Standard Labor Contract मा खाना र आवास कटौती सीमा कति छ ध्यानपूर्वक पढ्नुहोस्।"),
                BilingualText(en: "Verify Departure Guarantee Insurance & National Pension coverage.", ne: "बीमा र पेन्सन सुविधा समावेश भएको यकिन गर्नुहोस्।")
            ],
            embassyName: BilingualText(en: "Embassy of Nepal, Seoul", ne: "नेपाली राजदूतावास, सिओल"),
            embassyPhone: "+82 2 3789 9770 / +82 2 3789 9771",
            embassyAddress: "19 Seonjam-ro 2-gil, Seongbuk-gu, Seoul",
            dofeNote: BilingualText(
                en: "EPS Korea Counseling: 1577-0071 | DoFE Nepal: 1141",
                ne: "EPS कोरिया परामर्श: 1577-0071 | DoFE नेपाल: ११४१"
            )
        ),
        CountryGuide(
            id: "japan",
            flag: "🇯🇵",
            name: BilingualText(en: "Japan (SSW / TITP)", ne: "जापान (SSW / TITP)"),
            currency: .jpy,
            minMonthlySalary: 180000,
            standardWeeklyHours: 40,
            overtimeMultiplier: 1.25,
            freeVisaFreeTicketEligible: false,
            maxLegalRecruitmentFeeNPR: 150000,
            minWageSummary: BilingualText(
                en: "Prefectural minimum hourly wages apply (typically ~180,000–210,000 JPY/month gross for full-time SSW workers).",
                ne: "प्रान्तअनुसार न्यूनतम घण्टा दर लागू हुन्छ (पूर्णकालीन SSW कामदारका लागि सामान्यतया १,८०,०००–२,१०,००० येन/महिना)।"
            ),
            visaPolicySummary: BilingualText(
                en: "Equal pay to Japanese workers is legally required under SSW. Beware of agencies charging illegal multi-lakh deposits.",
                ne: "SSW अन्तर्गत जापानी कामदारसरह समान तलब अनिवार्य छ। लाखौं धरौटी वा अवैध शुल्क माग्ने एजेन्टबाट सावधान रहनुहोस्।"
            ),
            overtimeSummary: BilingualText(
                en: "Standard 40 hours/week (8 hrs/day). Overtime at least 1.25x (1.5x for >60 OT hrs/month, 1.35x on statutory holidays).",
                ne: "सामान्य ४० घण्टा/हप्ता। ओभरटाइम कम्तीमा १.२५ गुणा (महिनामा ६० घण्टाभन्दा बढी भए १.५ गुणा) पाउनुपर्छ।"
            ),
            checklist: [
                BilingualText(en: "Review itemized deductions: income tax, health insurance, pension, and rent.", ne: "कर, स्वास्थ्य बीमा, पेन्सन र कोठा भाडाको स्पष्ट विवरण करारमा हेर्नुहोस्।"),
                BilingualText(en: "Keep your Residence Card (Zairyu Card) and passport in your own possession.", ne: "आफ्नो रेसिडेन्स कार्ड र पासपोर्ट सधैं आफैंसँग राख्नुहोस्।"),
                BilingualText(en: "Verify your Registered Support Organization (RSO) contact details.", ne: "सपोर्ट संस्था (RSO) को सम्पर्क विवरण पुष्टि गर्नुहोस्।")
            ],
            embassyName: BilingualText(en: "Embassy of Nepal, Tokyo", ne: "नेपाली राजदूतावास, टोकियो"),
            embassyPhone: "+81 3 3713 6241 / +81 3 3713 6242",
            embassyAddress: "6-20-28 Shimomeguro, Meguro-ku, Tokyo",
            dofeNote: BilingualText(
                en: "OTIT / Labor Consultation Japan | DoFE Nepal: 1141",
                ne: "जापान श्रम परामर्श सेवा | DoFE नेपाल: ११४१"
            )
        ),
        CountryGuide(
            id: "romania",
            flag: "🇷🇴",
            name: BilingualText(en: "Romania / Europe", ne: "रोमानिया / युरोप"),
            currency: .eur,
            minMonthlySalary: 550,
            standardWeeklyHours: 40,
            overtimeMultiplier: 1.75,
            freeVisaFreeTicketEligible: false,
            maxLegalRecruitmentFeeNPR: 150000,
            minWageSummary: BilingualText(
                en: "Reference net minimum ~520–650 EUR/month (gross ~810+ EUR/month). Always confirm whether quoted salary is GROSS or NET.",
                ne: "सन्दर्भ खुद (Net) न्यूनतम तलब करिब ५२०–६५० युरो/महिना। करारमा लेखिएको तलब Gross (करअघिको) हो कि Net (हातमा आउने) स्पष्ट गर्नुहोस्।"
            ),
            visaPolicySummary: BilingualText(
                en: "Verify work permit (Aviz de Munca) authenticity directly and confirm total service cost before paying any deposit.",
                ne: "रोमानियाको वर्क परमिट (Aviz de Munca) आधिकारिक हो कि होइन जाँच्नुहोस् र अनावश्यक धरौटी नतिर्नुहोस्।"
            ),
            overtimeSummary: BilingualText(
                en: "Standard 40 hours/week (max 48 hrs/week including overtime). Overtime compensated with paid time off or at least 1.75x pay.",
                ne: "सामान्य ४० घण्टा/हप्ता (ओभरटाइमसहित अधिकतम ४८ घण्टा)। ओभरटाइमको सट्टा बिदा वा कम्तीमा १.७५ गुणा भुक्तानी हुनुपर्छ।"
            ),
            checklist: [
                BilingualText(en: "Confirm whether accommodation and meals are free or deducted from salary.", ne: "खाना र आवास निःशुल्क हो कि तलबबाट कटौती हुन्छ स्पष्ट पार्नुहोस्।"),
                BilingualText(en: "Must have a written EU employment contract registered before arrival.", ne: "दर्ता भएको लिखित युरोपेली रोजगार करारपत्र अनिवार्य हुनुपर्छ।"),
                BilingualText(en: "Do not surrender your passport or EU residence permit to any broker.", ne: "कुनै पनि एजेन्ट वा रोजगारदातालाई पासपोर्ट वा रेसिडेन्स कार्ड नदिनुहोस्।")
            ],
            embassyName: BilingualText(en: "Embassy of Nepal, Berlin / Vienna (Accredited)", ne: "नेपाली राजदूतावास, बर्लिन / भियना"),
            embassyPhone: "+49 30 3435 9920 / +43 1 236 1676",
            embassyAddress: "Guerickestrasse 27, 10587 Berlin (Romania accreditation)",
            dofeNote: BilingualText(
                en: "DoFE Nepal Helpline: 1141 / 16600109999",
                ne: "वैदेशिक रोजगार विभाग हेल्पलाइन: ११४१ / १६६००१०९९९९"
            )
        )
    ]

    static func byId(_ id: String) -> CountryGuide {
        all.first(where: { $0.id == id }) ?? all[0]
    }
}
