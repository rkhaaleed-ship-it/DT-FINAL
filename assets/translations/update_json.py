import json
import os

new_ar = {
    "AI simulation is off for this build (feature flag).": "محاكاة الذكاء الاصطناعي معطلة في هذه النسخة.",
    "Risk:": "الخطر:",
    "UNSTABLE": "غير مستقر",
    "STABLE": "مستقر",
    "AI Powered": "مدعوم بالذكاء الاصطناعي",
    "Demo": "تجريبي",
    "AI & CKM INSIGHTS": "تحليلات الذكاء الاصطناعي و CKM",
    "AI Diagnosis": "تشخيص الذكاء الاصطناعي",
    "98% Confidence": "نسبة الثقة 98%",
    "CKM Syndrome": "متلازمة CKM",
    " — Cardiovascular–Kidney–Metabolic overlap with high interdependence between Type 2 Diabetes, Hypertension, and early CKD progression.": " — تداخل قلبي وعائي-كلوي-أيضي مع ترابط قوي بين السكري من النوع 2، وارتفاع ضغط الدم، والتقدم المبكر لمرض الكلى المزمن.",
    "PREDICTED COMPLICATIONS": "المضاعفات المتوقعة",
    "Heart": "القلب",
    "Kidneys": "الكلى",
    "Metabolic": "التمثيل الغذائي",
    "High probability of heart failure within 18 months — highly interdependent with kidney function and metabolic health.": "احتمالية عالية للإصابة بقصور القلب خلال 18 شهرًا — مرتبط بشكل كبير بوظائف الكلى وصحة التمثيل الغذائي.",
    "CKD likely to progress to Stage 4 within 12 months — driven by cardiovascular strain and metabolic overlap.": "مرض الكلى المزمن مرشح للتقدم إلى المرحلة 4 خلال 12 شهرًا — مدفوعًا بالإجهاد القلبي والتداخل الأيضي.",
    "Metabolic syndrome with poor glycemic control — acting as a catalyst for rapid CKD and CVD progression.": "متلازمة التمثيل الغذائي مع ضعف التحكم في السكر — تعمل كمحفز للتقدم السريع لأمراض الكلى والقلب.",
    "Risk Assessment": "تقييم المخاطر",
    "Risk Level:": "مستوى الخطر:",
    "5yr CVD probability:": "احتمالية أمراض القلب في 5 سنوات:",
    "CKD progression:": "تطور مرض الكلى:",
    "AI Long-term Projections": "توقعات الذكاء الاصطناعي طويلة المدى",
    "2 YEAR OUTLOOK": "توقع لعامين",
    "Glycemic Instability": "عدم استقرار نسبة السكر",
    "Cardiac Stress Index": "مؤشر إجهاد القلب",
    "Renal Decline Risk": "خطر تدهور الكلى",
    "CKM Disease Correlation": "ترابط أمراض CKM",
    "Diabetes <> CKD": "السكري <> مرض الكلى",
    "Hypertension <> CVD": "ضغط الدم <> أمراض القلب",
    "Metabolic <> CKD": "التمثيل الغذائي <> مرض الكلى",
    "Open Treatment Lab": "فتح مختبر العلاج",
    "What-if now": "ابدأ المحاكاة الآن",
    "AI features are disabled (ENABLE_AI=false). Explanations below are static / demo only.": "ميزات الذكاء الاصطناعي معطلة. التفسيرات أدناه ثابتة / للعرض فقط.",
    "Sensors: 4/4 active": "الحساسات: 4/4 نشطة",
    "Last sync": "آخر مزامنة",
    "CKM stage": "مرحلة CKM",
    "Phone": "الهاتف",
    "CKM focus": "تركيز CKM",
    "CKD trajectory from twin + labs": "مسار مرض الكلى من التوأم والتحاليل",
    "Above typical glycemic target": "أعلى من الهدف النموذجي للسكر",
    "At or near target range": "في أو بالقرب من النطاق المستهدف",
    "Within monitoring band": "ضمن نطاق المراقبة",
    "Needs follow-up in twin plan": "يحتاج متابعة في خطة التوأم",
    "Reduced reserve — protect BP & glucose": "احتياطي منخفض — يجب حماية ضغط الدم والسكر",
    "Renal function acceptable for now": "وظائف الكلى مقبولة حالياً",
    "Weight": "الوزن",
    "Temperature": "الحرارة",
    "Heart rate": "نبض القلب",
    "Oxygen": "الأكسجين",
    "HEALTH TREND": "المسار الصحي",
    "Glucose": "السكر",
    "Blood pressure": "ضغط الدم",
    "mg/dL (7d)": "ملجم/ديسيلتر (7 أيام)",
    "mmHg sys (7d est.)": "ملم زئبق انقباضي (7 أيام)",
    "bpm (7d est.)": "نبضة/د (7 أيام)",
    "% (7d est.)": "% (7 أيام)",
    "Current:": "الحالي:",
    "Key labs (twin + profile)": "التحاليل الرئيسية (التوأم والملف)",
    "Adherence": "مدى الالتزام",
    "AI twin summary": "ملخص التوأم الاصطناعي",
    "LIVE": "مباشر",
    "is": "يعتبر",
    "above target": "أعلى من الهدف",
    "near target": "قريب من الهدف",
    "— adds metabolic load with BP": "— يضيف عبئاً أيضيًا مع ضغط الدم",
    "limits kidney reserve — risk rises when glucose/BP are suboptimal.": "يحد من احتياطي الكلى — يزداد الخطر عندما لا يكون السكر/الضغط في المستوى الأمثل.",
    "RISK OUTLOOK": "نظرة مستقبلية للمخاطر",
    "Cardiovascular": "القلب والأوعية الدموية",
    "Type 2 diabetes": "السكري من النوع 2",
    "CKD / kidney": "مرض الكلى المزمن",
    "BP + twin trajectory": "ضغط الدم ومسار التوأم",
    "Glycemia & duration": "نسبة السكر ومدته",
    "eGFR + protein load": "وظائف الكلى وحمل البروتين",
    "Planned": "مخطط",
    "Follow-up": "متابعة",
    "Twin check-up · review labs & BP": "فحص التوأم · مراجعة التحاليل والضغط",
    "Check-in & vitals link": "تسجيل الدخول ورابط العلامات الحيوية",
    "Consultation · CKM plan update": "استشارة · تحديث خطة CKM",
    "Chats": "المحادثات",
    "Search patients, IDs, alerts": "البحث عن المرضى، الأرقام، التنبيهات",
    "My chats": "محادثاتي",
    "High Risk": "عالي الخطورة",
    "Contact Information": "معلومات الاتصال",
    "Waiting for patient to reconnect...": "في انتظار إعادة اتصال المريض...",
    "Patient ID:": "رقم المريض:",
    "Switch": "تبديل",
    "Close dialog": "إغلاق النافذة",
    "Name:": "الاسم:",
    "Email:": "البريد الإلكتروني:",
    "Phone:": "الهاتف:",
    "Comment:": "التعليق:",
    "High": "عالي",
    "Moderate": "متوسط",
    "Low": "منخفض"
}

with open('en.json', 'r', encoding='utf-8') as f:
    en_data = json.load(f)

with open('ar.json', 'r', encoding='utf-8') as f:
    ar_data = json.load(f)

for k, v in new_ar.items():
    en_data[k] = k
    ar_data[k] = v

with open('en.json', 'w', encoding='utf-8') as f:
    json.dump(en_data, f, ensure_ascii=False, indent=2)

with open('ar.json', 'w', encoding='utf-8') as f:
    json.dump(ar_data, f, ensure_ascii=False, indent=2)

print("Updated translations successfully.")
