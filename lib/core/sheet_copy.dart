/// The words for the emergency sheet, in both languages.
///
/// Written as everyday Arabic, not as English word order with Arabic words.
/// The rule this table follows: no word that needs explaining. «ورقة» is the
/// thing the app makes - something you print and hand to a person - while «ملف»
/// stays in the app's name.
class SheetCopy {
  SheetCopy(this.arabic);

  final bool arabic;

  String get _lang => arabic ? 'ar' : 'en';

  String t(String key) => _table[key]?[_lang] ?? _table[key]?['en'] ?? key;

  static const Map<String, Map<String, String>> _table = <String, Map<String, String>>{
    'appSentence': <String, String>{
      'en': 'One sheet that tells your family everything they need, when you cannot tell them yourself.',
      'ar': 'ورقة واحدة تعرف بها أهلك كل ما يحتاجونه إذا لم تستطع أنت أن تخبرهم.',
    },
    'startSheet': <String, String>{'en': 'Start the emergency sheet', 'ar': 'ابدأ ورقة الطوارئ'},
    'fiveQuestions': <String, String>{'en': 'Five questions. Two minutes.', 'ar': 'خمسة أسئلة. دقيقتان.'},
    'haveSheet': <String, String>{'en': 'I already have a sheet', 'ar': 'عندي ورقة بالفعل'},
    'notNow': <String, String>{'en': 'Not now', 'ar': 'ليس الآن'},
    'next': <String, String>{'en': 'Next', 'ar': 'التالي'},
    'back': <String, String>{'en': 'Back', 'ar': 'رجوع'},
    'done': <String, String>{'en': 'Done', 'ar': 'تم'},

    'qHousehold': <String, String>{'en': 'Who lives with you?', 'ar': 'من يسكن معك؟'},
    'hHousehold': <String, String>{
      'en': 'Write the names the way you say them at home.',
      'ar': 'اكتب الأسماء كما تنادي بها في البيت.',
    },
    'qCall1': <String, String>{'en': 'Who do we call first?', 'ar': 'من نتصل به أولًا؟'},
    'qCall2': <String, String>{'en': 'Who do we call after that?', 'ar': 'من نتصل به بعد ذلك؟'},
    'hCall': <String, String>{'en': 'Name and number.', 'ar': 'الاسم والرقم.'},
    'qMeds': <String, String>{'en': 'What medicines and allergies?', 'ar': 'ما الأدوية والحساسية؟'},
    'hMeds': <String, String>{
      'en': 'For example: blood pressure, one tablet in the morning. Allergy to penicillin.',
      'ar': 'مثل: ضغط، حبة صباحًا. حساسية من البنسلين.',
    },
    'qPapers': <String, String>{'en': 'Where do you keep the important papers?', 'ar': 'أين تحفظ الأوراق المهمة؟'},
    'hPapers': <String, String>{
      'en': 'For example: blue folder in the study, second shelf.',
      'ar': 'مثل: ملف أزرق في المكتب، الدور الثاني.',
    },
    'qCopy': <String, String>{'en': 'Who else has a copy?', 'ar': 'من عنده نسخة غيرك؟'},
    'hCopy': <String, String>{'en': 'For example: my brother, or the lawyer.', 'ar': 'مثل: أخي، أو المحامي.'},

    'sheetTitle': <String, String>{'en': 'The emergency sheet', 'ar': 'ورقة الطوارئ'},
    'ready': <String, String>{'en': 'Ready', 'ar': 'جاهزة'},
    'lastUpdated': <String, String>{'en': 'Last updated', 'ar': 'آخر تحديث'},
    'readInMinute': <String, String>{'en': 'This sheet is read in a minute.', 'ar': 'هذه الورقة تُقرأ في دقيقة.'},
    'printIt': <String, String>{'en': 'Print it', 'ar': 'اطبعها'},
    'sendWhatsapp': <String, String>{'en': 'Send it on WhatsApp', 'ar': 'أرسلها على واتساب'},
    'savePdf': <String, String>{'en': 'Save it as a PDF', 'ar': 'احفظها PDF'},
    'shareCaption': <String, String>{
      'en': 'Our emergency sheet. Keep it with you.',
      'ar': 'ورقة طوارئ بيتنا. احتفظ بها عندك.',
    },

    'completeSheet': <String, String>{'en': 'Complete your sheet', 'ar': 'كمّل ورقتك'},
    'completeHint': <String, String>{
      'en': 'Everything you add here appears on the sheet.',
      'ar': 'كل ما تضيفه هنا يظهر في الورقة.',
    },
    'sendToTrusted': <String, String>{'en': 'Send the sheet to someone you trust', 'ar': 'أرسل الورقة لشخص تثق به'},
    'privacyLine': <String, String>{
      'en': 'Nothing goes to anyone you did not choose.',
      'ar': 'لا يصل شيء لأي شخص غير الذي تختاره.',
    },
    'sectionWho': <String, String>{'en': 'Who lives here', 'ar': 'من يسكن هنا'},
    'sectionCall': <String, String>{'en': 'Who to call', 'ar': 'من نتصل به'},
    'sectionMeds': <String, String>{'en': 'Medicines and allergies', 'ar': 'الأدوية والحساسية'},
    'sectionPapers': <String, String>{'en': 'Where the papers are', 'ar': 'أين الأوراق'},
    'sectionCopy': <String, String>{'en': 'Who else has a copy', 'ar': 'من عنده نسخة'},
    'edit': <String, String>{'en': 'Edit', 'ar': 'تعديل'},
    'shareFailed': <String, String>{
      'en': 'The sheet could not be prepared on this phone.',
      'ar': 'لم نتمكن من تجهيز الورقة على هذا الهاتف.',
    },
  };
}
