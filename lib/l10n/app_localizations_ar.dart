// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تبيان';

  @override
  String get appTagline => 'تفسير وتلاوة وحفظ القرآن';

  @override
  String get homeComingTitle => 'قيد البناء';

  @override
  String get homeComingBody =>
      'هذه أول نسخة من تبيان: فيها الأشكال والإعدادات فقط. المصحف والتفسير والاستماع تأتي في المراحل القادمة إن شاء الله.';

  @override
  String get sectionMushaf => 'المصحف';

  @override
  String get sectionTafsir => 'التفسير';

  @override
  String get sectionListen => 'الاستماع';

  @override
  String get sectionHifz => 'الحفظ';

  @override
  String get sectionKhatma => 'الختمة';

  @override
  String get sectionSearch => 'البحث';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get appearanceTitle => 'شكل المصحف';

  @override
  String get modeLabel => 'وضع الإضاءة';

  @override
  String get modeSystem => 'تلقائي';

  @override
  String get modeSystemHint => 'يتبع إعداد الجهاز';

  @override
  String get modeLight => 'فاتح';

  @override
  String get modeWhite => 'أبيض زاهي';

  @override
  String get modeNight => 'ليلي';

  @override
  String get modeBlack => 'أسود';

  @override
  String get uiFontLabel => 'خط الواجهة';

  @override
  String get uiFontPlex => 'آي بي إم بلكس عربي';

  @override
  String get uiFontKfgqpcAn => 'خط المجمع (AN)';

  @override
  String get uiFontChanga => 'Changa';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get privacyTitle => 'الخصوصية';

  @override
  String get crashReportsLabel => 'إرسال تقارير الأعطال';

  @override
  String get crashReportsHint =>
      'يرسل تفاصيل تقنية عن الأعطال فقط، بلا أي بيانات شخصية. متوقف حتى توافق.';

  @override
  String get crashConsentTitle => 'ساعدنا على تحسين تبيان';

  @override
  String get crashConsentBody =>
      'إذا تعطّل التطبيق، يمكنه أن يرسل إلينا تقريرًا تقنيًا مجهولًا يصف موضع العطل وطراز الجهاز وإصدار النظام، لنصلحه سريعًا. لا يتضمن التقرير اسمك ولا بريدك ولا عنوان IP ولا شيئًا مما تقرؤه أو تسجّله. تُحفظ التقارير على خادم تبيان وحده، ويمكنك تغيير اختيارك في أي وقت من الإعدادات.';

  @override
  String get crashConsentAgree => 'أوافق';

  @override
  String get crashConsentDecline => 'لا، شكرًا';

  @override
  String get aboutTitle => 'عن التطبيق';

  @override
  String get aboutBody =>
      'تبيان تطبيق لقراءة القرآن الكريم وتدبّره، وشيفرته مفتوحة. كل نص فيه من مصدر موثق مذكور بجانبه.';

  @override
  String versionLabel(String version) {
    return 'الإصدار $version';
  }

  @override
  String get selected => 'محدد';

  @override
  String get onbLanguageTitle => 'اختر اللغة\nChoose your language';

  @override
  String get onbStyleTitle => 'اختر الشكل الذي يريح عينك';

  @override
  String get onbStyleHint => 'يمكنك تغييره في أي وقت من الإعدادات';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get skipLabel => 'تخطي';

  @override
  String get onbEditionTitle => 'اختر طبعة المصحف';

  @override
  String get editionNew => 'مصحف المدينة: الطبعة الحديثة';

  @override
  String get editionNewDesc =>
      'طبعة ١٤٤١هـ من مجمع الملك فهد، مع تظليل الآية أثناء التلاوة.';

  @override
  String get editionOld => 'مصحف المدينة: الطبعة القديمة';

  @override
  String get editionOldDesc =>
      'طبعة ١٤٠٥هـ المشهورة في التطبيقات القديمة، مع تظليل الكلمة.';

  @override
  String get editionShamarly => 'مصحف الشمرلي (الطبعة المصرية)';

  @override
  String get editionShamarlyDesc =>
      'طبعة الشمرلي المصرية المعروفة، ٥٢٢ صفحة، مع تظليل الآية وتظليل الكلمة في كثير من الآيات.';

  @override
  String get defaultTag => 'الافتراضية';

  @override
  String pagesDownloadNote(String size) {
    return 'صفحات هذا المصحف تُحمّل مرة واحدة (نحو $size ميجا)، ثم تعمل دون اتصال. وحتى يكتمل التحميل تقرأ في مصحف المدينة (الطبعة الحديثة) المدمج في التطبيق.';
  }

  @override
  String get downloadTitle => 'تحميل صفحات المصحف';

  @override
  String get downloadStart => 'ابدأ التحميل';

  @override
  String get downloadPause => 'إيقاف مؤقت';

  @override
  String get downloadResume => 'متابعة التحميل';

  @override
  String get downloadRetry => 'إعادة المحاولة';

  @override
  String get downloadVerifying => 'جارٍ التحقق من سلامة الملفات…';

  @override
  String get downloadInstalling => 'جارٍ تجهيز الصفحات…';

  @override
  String get downloadDone => 'اكتمل التحميل';

  @override
  String downloadFailed(String error) {
    return 'تعذّر التحميل: $error';
  }

  @override
  String downloadProgress(String received, String total) {
    return '$received من $total ميجا';
  }

  @override
  String get downloadWifiHint =>
      'يكمل التحميل من حيث توقف إذا انقطع الاتصال. يُفضّل الاتصال بشبكة Wi-Fi.';

  @override
  String get pagesCredit =>
      'صفحات مصحف المدينة من مجمع الملك فهد لطباعة المصحف الشريف.';

  @override
  String get pagesCreditOld =>
      'صفحات الطبعة القديمة (1405هـ) من مجمع الملك فهد لطباعة المصحف الشريف، ومصدرها موقع quran.com، وتُحمّل من خادم تبيان.';

  @override
  String get pagesCreditShamarly =>
      'مصحف الشمرلي بخط محمد سعد إبراهيم الشهير بحداد، والصفحات من أرشيف الإنترنت (archive.org)، وتُحمّل من خادم تبيان.';

  @override
  String get editionLabel => 'طبعة المصحف';

  @override
  String get viewPage => 'الصفحة';

  @override
  String get viewModeLabel => 'طريقة العرض';

  @override
  String get indexTitle => 'الفهرس';

  @override
  String get fawasilTitle => 'الفواصل';

  @override
  String get aboutMushafTitle => 'عن هذا المصحف';

  @override
  String juzPage(String juz, String page) {
    return 'الجزء $juz · الصفحة $page';
  }

  @override
  String surahWord(String name) {
    return 'سورة $name';
  }

  @override
  String verseSelected(String number) {
    return 'الآية $number محددة';
  }

  @override
  String get tapVerseHint => 'اضغط أي آية لتحديدها';

  @override
  String pageOf(String page) {
    return 'الصفحة $page';
  }

  @override
  String get indexSearchHint => 'اسم السورة، أو رقم صفحة، أو ٢:٢٥٥';

  @override
  String get tabSurahs => 'السور';

  @override
  String get tabJuz => 'الأجزاء';

  @override
  String get tabPages => 'الصفحات';

  @override
  String get meccan => 'مكية';

  @override
  String get medinan => 'مدنية';

  @override
  String ayahCount(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count آية',
      many: '$count آية',
      few: '$count آيات',
      two: 'آيتان',
      one: 'آية واحدة',
      zero: 'لا آيات',
    );
    return '$_temp0';
  }

  @override
  String juzLabel(String number) {
    return 'الجزء $number';
  }

  @override
  String juzStartsAt(String surah, String ayah) {
    return 'يبدأ من $surah $ayah';
  }

  @override
  String pageShort(String page) {
    return 'ص $page';
  }

  @override
  String get lastPosition => 'آخر موضع قراءة، يُحفظ تلقائيا';

  @override
  String get yourFawasil => 'فواصلك';

  @override
  String get fasilNew => 'فاصل جديد';

  @override
  String get fasilName => 'اسم الفاصل';

  @override
  String get fasilSaveHere => 'احفظ الموضع الحالي في فاصل';

  @override
  String fasilLastAt(String surah, String ayah, String page) {
    return 'آخر موضع: $surah $ayah · الصفحة $page';
  }

  @override
  String get fasilHint => 'لكل فاصل لون واسم، ويتحرك إلى آخر موضع قرأت عنده.';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get noFawasil => 'لا توجد فواصل بعد';

  @override
  String get readingTitle => 'القراءة';

  @override
  String get keepScreenOn => 'إبقاء الشاشة مضاءة أثناء القراءة';

  @override
  String get aboutMushafIntro =>
      'كل نص في تبيان منقول من مصدر موثق، ولا يُعدَّل بأيدينا. وهذه مصادر المصحف في التطبيق:';

  @override
  String licenseLabel(String license) {
    return 'الرخصة: $license';
  }

  @override
  String versionShort(String version) {
    return 'الإصدار: $version';
  }

  @override
  String get reviewNotesTitle => 'مسائل معروضة على المراجعة';

  @override
  String reviewNotesBody(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count موضع',
      many: '$count موضعًا',
      few: '$count مواضع',
      two: 'موضعان',
      one: 'موضع واحد',
      zero: 'لا مواضع',
    );
    return '$_temp0 يختلف فيها مصدرا النص (حدود جزأين، وأربعة مواضع في الرسم) معروضة على مراجع متخصص، ويتبع التطبيق نص تنزيل حتى يصدر القرار.';
  }

  @override
  String get mushafOpen => 'افتح المصحف';

  @override
  String get loadingLabel => 'جارٍ التحميل…';

  @override
  String hizbLabel(String number) {
    return 'الحزب $number';
  }

  @override
  String catchwordLabel(String word) {
    return 'الكلمة الأولى في الصفحة التالية: $word';
  }

  @override
  String get catchwordImageLabel => 'الكلمة الأولى في الصفحة التالية';

  @override
  String get tabHizb => 'الأحزاب';

  @override
  String get goToPage => 'انتقال إلى صفحة';

  @override
  String goToPageHint(String max) {
    return 'رقم الصفحة من ١ إلى $max';
  }

  @override
  String get goLabel => 'انتقال';

  @override
  String hizbStartsAt(String surah, String ayah) {
    return 'يبدأ من $surah $ayah';
  }

  @override
  String get selectionStart => 'بداية التحديد';

  @override
  String get selectionEnd => 'نهاية التحديد';

  @override
  String get servicesTitle => 'خدمات الآيات';

  @override
  String servicesVerse(String surah, String number) {
    return '$surah · الآية $number';
  }

  @override
  String get servicesTafsir => 'التفسير';

  @override
  String get servicesShare => 'مشاركة';

  @override
  String get servicesMore => 'المزيد';

  @override
  String get servicesLess => 'أقل';

  @override
  String get servicesMemorize => 'احفظ الآيات';

  @override
  String get servicesFasil => 'في فاصل';

  @override
  String get servicesVideo => 'مقطع فيديو';

  @override
  String get visitKept => 'موضعك محفوظ';

  @override
  String get visitBack => 'ارجع لموضعي';

  @override
  String get visitBackHint => 'العودة إلى موضع القراءة المحفوظ';

  @override
  String get visitContinue => 'تابع من هنا';

  @override
  String get visitContinueHint => 'اجعل هذه الصفحة موضع «تابع القراءة»';

  @override
  String get visitClose => 'أغلق';

  @override
  String get visitCloseHint =>
      'إخفاء هذا الشريط والبقاء في هذه الصفحة، ويبقى موضعك محفوظًا';

  @override
  String get markReading => 'قراءة';

  @override
  String get markReview => 'مراجعة';

  @override
  String get markHifz => 'حفظ';

  @override
  String get markTadabbur => 'تدبر';

  @override
  String autoFasil(String surah, String ayah) {
    return 'فاصل تلقائي عند $surah $ayah';
  }

  @override
  String markMoved(String mark, String surah, String ayah) {
    return '$mark: $surah $ayah';
  }

  @override
  String verseRange(String surah, String from, String to) {
    return '$surah $from–$to';
  }

  @override
  String versesCount(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count آية',
      many: '$count آية',
      few: '$count آيات',
      two: 'آيتان',
      one: 'آية واحدة',
      zero: 'لا آيات',
    );
    return '$_temp0';
  }

  @override
  String get twoVerses => 'آيتان';

  @override
  String get markerStyleLabel => 'شكل فواصل الآيات';

  @override
  String get markerTraditional => 'الفاصل التقليدي';

  @override
  String get markerRosette => 'وردة';

  @override
  String get markerTheme => 'حسب الثيم';

  @override
  String get markerThemeHint =>
      '«حسب الثيم» يرسم فاصل الثيم نفسه، وفي «تبيان» وردتها.';

  @override
  String get themeLabel => 'الثيم';

  @override
  String get markerTintLabel => 'لون الفواصل';

  @override
  String get markerTintNone => 'بلا لون';

  @override
  String get reciteMode => 'وضع التسميع';

  @override
  String get reciteLines => 'أسطر مكان الآيات في وضع التسميع';

  @override
  String get reciteLinesHint => 'عند إخفاء الآيات بزر العين في شاشة المصحف';

  @override
  String get autoScroll => 'التمرير التلقائي';

  @override
  String get resume => 'متابعة';

  @override
  String get downloadsSectionMushaf => 'المصاحف';

  @override
  String get downloadsSectionRecitations => 'القراءات الصوتية';

  @override
  String get downloadsSectionResources => 'الموارد';

  @override
  String downloadsOnDevice(String size) {
    return 'على الجهاز · $size ميجا';
  }

  @override
  String downloadsAvailable(String size) {
    return 'متاح للتحميل · $size ميجا';
  }

  @override
  String downloadsReciterOnDevice(String done, String total, String size) {
    return 'على الجهاز: $done / $total · $size ميجا';
  }

  @override
  String get downloadsAvailableShort => 'متاح للتحميل';

  @override
  String get downloadsGoesOn => 'يكمل التحميل في الخلفية';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get downloadsOpen => 'مركز التحميلات';

  @override
  String get downloadsOpenHint =>
      'المصاحف والقراءات الصوتية والموارد: ما على الجهاز وما يحمَّل وما هو متاح';

  @override
  String get audioDownloadResume => 'استئناف';

  @override
  String get slower => 'أبطأ';

  @override
  String get faster => 'أسرع';

  @override
  String get stopAutoScroll => 'إيقاف التمرير';

  @override
  String speedLabel(String speed) {
    return 'السرعة $speed';
  }

  @override
  String surahBannerTitle(String number, String name, String type) {
    return '($number) سورة $name · $type';
  }

  @override
  String surahBannerInfo(String count, String order, String after) {
    return 'آياتها $count · ترتيبها في النزول $order · نزلت بعد $after';
  }

  @override
  String surahBannerInfoFirst(String count, String order) {
    return 'آياتها $count · ترتيبها في النزول $order';
  }

  @override
  String quarterHizb(String number) {
    return 'ربع الحزب $number';
  }

  @override
  String halfHizb(String number) {
    return 'نصف الحزب $number';
  }

  @override
  String threeQuartersHizb(String number) {
    return 'ثلاثة أرباع الحزب $number';
  }

  @override
  String get coverTitle => 'القرآن الكريم';

  @override
  String get coverSubtitle => 'بالرسم العثماني';

  @override
  String get riwayaHafs => 'رواية حفص عن عاصم';

  @override
  String openingInfo(String type, String count, String number) {
    return '$type · آياتها $count · ترتيبها $number';
  }

  @override
  String revealedOrder(String order) {
    return 'ترتيبها في النزول $order';
  }

  @override
  String revealedAfter(String after) {
    return 'نزلت بعد $after';
  }

  @override
  String get multiSelect => 'تحديد عدة آيات';

  @override
  String get multiSelectHint =>
      'اسحب المقبضين، أو اقلب الصفحة واضغط آية لتمديد التحديد إليها';

  @override
  String get doneLabel => 'تم';

  @override
  String get markRemoved => 'أُزيل الفاصل';

  @override
  String get shareAsMushafPages => 'صفحات المصحف كما هي';

  @override
  String get shareAsMushafPagesHint =>
      'كل صورة صفحة من مصحفك كما تقرؤها، بدل كتابة الآيات من جديد';

  @override
  String get shareBrandColours => 'ألوان تبيان الأصلية';

  @override
  String get shareBrandColoursHint => 'بدلًا من ألوان الواجهة والمصحف الحالية';

  @override
  String get highlightDivineNames => 'تمييز لفظ الجلالة';

  @override
  String get highlightDivineNamesHint =>
      'تلوين «الله» و«رب» و«ربنا» في صفحات المصحف';

  @override
  String get tafsirTitle => 'التفسير والترجمة';

  @override
  String get tafsirSettings => 'إعدادات التفسير';

  @override
  String get tafsirFontLabel => 'خط التفسير';

  @override
  String get tafsirFontNaskh => 'نسخ عثمان طه';

  @override
  String get tafsirFontInterface => 'خط الواجهة';

  @override
  String get tafsirTextSize => 'حجم النص';

  @override
  String get tafsirShown => 'النصوص المعروضة';

  @override
  String get englishTafsirVisibilityLabel => 'التفسير الإنجليزي';

  @override
  String get tafsirNoneShown => 'كل النصوص مخفية. اختر نصا من إعدادات التفسير.';

  @override
  String get tafsirFootnotes => 'الحواشي';

  @override
  String get previousVerse => 'الآية السابقة';

  @override
  String get nextVerse => 'الآية التالية';

  @override
  String sourceVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String sourceRetrieved(String date) {
    return 'نسخة $date';
  }

  @override
  String get tafsirKashida => 'الشد بالكشيدة (تجربة)';

  @override
  String get tafsirKashidaHint =>
      'ضبط سطور التفسير بمدّ الحروف بدل توسيع المسافات. لا يمس الكلمات القرآنية بين الأقواس، والنسخ يأخذ النص الأصلي';

  @override
  String get copyText => 'نسخ النص';

  @override
  String get copied => 'تم النسخ';

  @override
  String get listen => 'استماع';

  @override
  String get reciterLabel => 'القارئ';

  @override
  String get murattal => 'مرتل';

  @override
  String get repeatLabel => 'عدد مرات التكرار';

  @override
  String get repeatForever => 'بلا توقف';

  @override
  String repeatTimes(String n) {
    return '×$n';
  }

  @override
  String get silenceLabel => 'سكوت بين كل تكرار والتالي (للترديد خلف القارئ)';

  @override
  String get silenceNone => 'بلا';

  @override
  String seconds(String n) {
    return '$n ث';
  }

  @override
  String get repeatVerse => 'كرر هذه الآية';

  @override
  String get playToEnd => 'أكمل السورة';

  @override
  String get sleepLabel => 'مؤقت النوم';

  @override
  String get sleepOff => 'إيقاف';

  @override
  String minutes(String n) {
    return '$n د';
  }

  @override
  String get sleepSurahEnd => 'نهاية السورة';

  @override
  String get followRecitation => 'تقليب الصفحات مع التلاوة';

  @override
  String get sajdahTimer => 'مؤقت سجدات التلاوة';

  @override
  String get sajdahTimerHint =>
      'عند آية السجدة يتوقف الشيخ وتظهر بطاقة بأدعية السجود وعدّ تنازلي، ثم تُستكمل التلاوة';

  @override
  String get sajdahTimerLength => 'مدة المؤقت';

  @override
  String get sajdahCardLabel => 'سجدة تلاوة';

  @override
  String get sajdahTapToContinue => 'اضغط للاستكمال';

  @override
  String get sajdahContinue => 'استكمال';

  @override
  String sajdahSecondsLeft(int seconds, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$n ثانية متبقية',
      many: '$n ثانية متبقية',
      few: '$n ثوانٍ متبقية',
      two: 'ثانيتان متبقيتان',
      one: 'ثانية واحدة متبقية',
      zero: 'لم تبقَ ثوانٍ',
    );
    return '$_temp0';
  }

  @override
  String get tapJumpLabel => 'عند لمس آية أثناء الاستماع';

  @override
  String get tapJumpHint => 'لمسة على آية في الصفحة تنقل الشيخ إليها';

  @override
  String get tapJumpVerseStart => 'من أول الآية';

  @override
  String get tapJumpFromWord => 'من الكلمة الملموسة';

  @override
  String get tapJumpNoTiming => 'هذه التلاوة لا تدعم الانتقال إلى آية';

  @override
  String get listenFromVerse => 'استمع من هذه الآية';

  @override
  String get audioDownloads => 'تحميل التلاوات';

  @override
  String get downloadAll => 'تحميل الكل';

  @override
  String get audioDownloaded => 'محملة على الجهاز';

  @override
  String get noTiming =>
      'هذه التلاوة بلا توقيت للآيات في هذه السورة: تُسمع كاملة بلا تظليل ولا تكرار آية';

  @override
  String get playerError =>
      'تعذر تشغيل التلاوة. تأكد من الاتصال بالإنترنت أو حمّل السورة.';

  @override
  String get playerSettings => 'إعدادات الاستماع';

  @override
  String get stopListening => 'إيقاف الاستماع';

  @override
  String repeatProgress(String done, String total) {
    return 'التكرار $done من $total';
  }

  @override
  String get audioCredit => 'التلاوات وتوقيت الآيات: mp3quran.net';

  @override
  String get tafsirAudioListen => 'استمع للتفسير';

  @override
  String get tafsirAudioListenSurah => 'استمع لتفسير السورة';

  @override
  String get translationAudioAfterVerse => 'الترجمة المسموعة بعد كل آية';

  @override
  String get translationAudioHint =>
      'تُسمع ترجمة كل آية بعد تلاوتها، حين تتوالى الآيات بلا تكرار';

  @override
  String clipTranslationOf(String ayah) {
    return 'ترجمة الآية $ayah';
  }

  @override
  String englishTafsirOffer(String title) {
    return 'تنزيل التفسير الإنجليزي: $title';
  }

  @override
  String get touchReading => 'القراءة اللمسية';

  @override
  String get touchReadingOn => 'القراءة اللمسية: المس الآية التي تقرؤها';

  @override
  String get editionOnDevice => 'على الجهاز';

  @override
  String editionNotDownloaded(String size) {
    return 'غير محمّل · $size ميجا';
  }

  @override
  String downloadAllEditions(String size) {
    return 'مركز التحميلات ($size ميجا متاحة)';
  }

  @override
  String get downloadInBackgroundNote =>
      'يمكنك الخروج من التطبيق: التحميل يكمل في الخلفية، ويصلك إشعار عند انتهائه.';

  @override
  String get notifDownloading => 'تحميل صفحات المصحف';

  @override
  String get notifComplete => 'اكتمل تحميل المصحف';

  @override
  String get notifFailed => 'تعذّر تحميل المصحف';

  @override
  String get notifPaused => 'التحميل متوقف مؤقتا';

  @override
  String get readInMadinaWhileDownloading =>
      'اقرأ في مصحف المدينة (الطبعة الحديثة) حتى يكتمل التحميل';

  @override
  String downloadingBanner(String name, String percent) {
    return 'يُحمَّل $name: $percent٪. تقرأ الآن في مصحف المدينة (الطبعة الحديثة)';
  }

  @override
  String get versePauseLabel => 'السكتة بين الآيات';

  @override
  String get versePauseAsRecorded => 'كما سُجّلت';

  @override
  String get versePauseSecond => 'ثانية';

  @override
  String get versePauseHalf => 'نصف ثانية';

  @override
  String get versePauseHint =>
      'يقصّر السكتات الطويلة بين الآيات دون المساس بالتلاوة نفسها';

  @override
  String get listenFromPage => 'استمع من أول الصفحة';

  @override
  String get repeatHint =>
      'إن لم تحدد مقطعًا تتكرر كل آية بهذا العدد ثم تليها التالية';

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get searchHint => 'ابحث في القرآن، أو اكتب «البقرة ٢٥٥»';

  @override
  String get searchIntro =>
      'اكتب كلمة أو أكثر من القرآن، بتشكيل أو دونه، أو اكتب موضعا مثل «٢:٢٥٥» أو «البقرة ٢٥٥».';

  @override
  String get searchGoTo => 'اذهب إلى الموضع';

  @override
  String get searchNothing => 'لا نتائج';

  @override
  String searchCount(int total, String count, int verseTotal, String verses) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$count موضع',
      many: '$count موضعًا',
      few: '$count مواضع',
      two: 'موضعان',
      one: 'موضع واحد',
      zero: 'لا مواضع',
    );
    String _temp1 = intl.Intl.pluralLogic(
      verseTotal,
      locale: localeName,
      other: 'في $verses آية',
      many: 'في $verses آية',
      few: 'في $verses آيات',
      two: 'في آيتين',
      one: 'في آية واحدة',
      zero: 'في لا آيات',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String searchMore(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'و$count آية أخرى',
      many: 'و$count آية أخرى',
      few: 'و$count آيات أخرى',
      two: 'وآيتان أخريان',
      one: 'وآية أخرى',
      zero: '',
    );
    return '$_temp0، ضيّق البحث لرؤيتها';
  }

  @override
  String get searchHistory => 'عمليات البحث السابقة';

  @override
  String get searchClearHistory => 'مسح';

  @override
  String get continueReading => 'متابعة القراءة';

  @override
  String continueReadingAt(String surah, String ayah, String page) {
    return '$surah | الآية $ayah · صفحة $page';
  }

  @override
  String get openLabel => 'افتح';

  @override
  String get wordStudy => 'دراسة الكلمة';

  @override
  String get wordMeanings => 'معاني الكلمات';

  @override
  String get wordPickHint => 'اضغط على الكلمة التي تريد دراستها';

  @override
  String get wordStudyChoose => 'اختر كلمة من كلمات الآية';

  @override
  String get wordMeaningTitle => 'المعنى';

  @override
  String get wordNoMeaning => 'لا شرح لهذه الكلمة في «الميسر في غريب القرآن».';

  @override
  String get wordRootTitle => 'الجذر';

  @override
  String get wordLemma => 'المدخل المعجمي';

  @override
  String get wordNoRoot => 'لا جذر لهذه الكلمة في المدونة القرآنية.';

  @override
  String get wordNoCorpusData => 'لا بيانات لهذه الكلمة في المدونة القرآنية.';

  @override
  String get wordIrabTitle => 'الإعراب';

  @override
  String get wordSarfTitle => 'الصرف';

  @override
  String get wordNoIrab => 'لا إعراب لهذه الكلمة في المصدر.';

  @override
  String get wordNoSarf => 'لا صرف لهذه الكلمة في المصدر.';

  @override
  String get wordHafsOnly =>
      'معنى الكلمة وجذرها وإعرابها وصرفها في المصادر على رواية حفص عن عاصم، وهذه الكلمة ليست مطابقة لها يقينًا في الرواية التي تقرأ بها، فلا يُعرض منها شيء هنا.';

  @override
  String get wordMeaningVerseDiffers =>
      'تشرح المصادر هذه الكلمة ضمن عبارة على رواية حفص عن عاصم، وليست كلمات العبارة كلها مطابقة لها يقينًا في الرواية التي تقرأ بها، فلا يُعرض شرحها هنا.';

  @override
  String get wordVerseInHafs =>
      'كلمات الآية هنا على رواية حفص عن عاصم، لا على الرواية التي تقرأ بها.';

  @override
  String get rootVersesInHafs =>
      'الآيات الآتية بنصها وعدّها على رواية حفص عن عاصم.';

  @override
  String get wordGrammarFromHafs =>
      'المصدر على رواية حفص عن عاصم، وهذه الكلمة مطابقة لها في الرواية التي تقرأ بها.';

  @override
  String get wordIrabVerseDiffers =>
      'الإعراب في المصدر لرواية حفص عن عاصم، وليست كلمات هذه الآية وما يتصل بها كلها مطابقة لها يقينًا في الرواية التي تقرأ بها، وقد يتغير الإعراب تبعًا لذلك، فلا يُعرض هنا.';

  @override
  String get rootOccurrencesTitle => 'مواضع الجذر';

  @override
  String rootOccurrencesCount(String words, String verses) {
    return 'الكلمات: $words، الآيات: $verses';
  }

  @override
  String get verseNoMeanings =>
      'لا شرح لكلمات هذه الآية في «الميسر في غريب القرآن».';

  @override
  String get verseMeaningsWithheld =>
      'بعض شروح هذه الآية في المصدر على رواية حفص عن عاصم، وليست كلماتها مطابقة لها يقينًا في الرواية التي تقرأ بها، فلا يُعرض هنا.';

  @override
  String wordStudyVerse(String surah, String ayah) {
    return '$surah، الآية $ayah';
  }

  @override
  String get downloadAllTitle => 'مركز التحميلات';

  @override
  String downloadAllCount(String done, String total) {
    return 'اكتمل $done من $total';
  }

  @override
  String get themeArtCredit =>
      'الزخارف: مشروع quran-assets من Quran.ws، تطوير Abdullah Ibeid (github.com/quran-ws/quran-assets). المنقول منها من المصاحف برخصة المشاع الإبداعي غير التجارية CC BY-NC-SA 4.0، وتصميمه لمجمع الملك فهد وناشرين آخرين.';

  @override
  String get khatmaTitle => 'الختمة';

  @override
  String get khatmaPrimaryLabel => 'الختمة الأساسية';

  @override
  String get khatmaOtherPlans => 'ختمات أخرى';

  @override
  String get khatmaSetPrimary => 'تعيين كأساسية';

  @override
  String get khatmaPause => 'إيقاف مؤقت';

  @override
  String get khatmaResume => 'استئناف';

  @override
  String get khatmaPaused => 'متوقفة مؤقتا';

  @override
  String get khatmaStepPlan => 'الخطة';

  @override
  String get khatmaStepSchedule => 'الجدول';

  @override
  String get khatmaStepReview => 'المراجعة';

  @override
  String khatmaLoadFailed(String error) {
    return 'تعذر تحميل بيانات إعداد الختمة: $error';
  }

  @override
  String khatmaCreateFailed(String error) {
    return 'تعذر إنشاء الختمة: $error';
  }

  @override
  String get khatmaKindLabel => 'نوع الخطة';

  @override
  String get khatmaSettings => 'إعدادات الختمة';

  @override
  String get khatmaTabPlan => 'الخطة';

  @override
  String get khatmaTabStats => 'الإحصاءات';

  @override
  String get khatmaStatsPageEquivalents => 'مكافئ الصفحات';

  @override
  String get khatmaStatsSessions => 'جلسات القراءة';

  @override
  String get khatmaStatsMinutes => 'دقائق القراءة';

  @override
  String get khatmaStatsNoActivity =>
      'لا توجد قراءة مسجلة لهذه الختمة في هذه الفترة.';

  @override
  String get khatmaStatsWeek => 'الأسبوع';

  @override
  String get khatmaStatsMonth => 'الشهر';

  @override
  String get khatmaStatsYear => 'السنة';

  @override
  String get khatmaStatsPreviousPeriod => 'الفترة السابقة';

  @override
  String get khatmaStatsNextPeriod => 'الفترة التالية';

  @override
  String khatmaReminderForPlan(String plan) {
    return 'الختمة: $plan';
  }

  @override
  String khatmaReminderMissedTitle(String plan) {
    return 'ما زال هناك وقت لورد $plan';
  }

  @override
  String khatmaReminderMissedBody(String from, String to) {
    return 'ورد اليوم: من صفحة $from إلى صفحة $to';
  }

  @override
  String khatmaReminderRecoveryTitle(String plan) {
    return 'خطة تعويض لطيفة لختمة $plan';
  }

  @override
  String khatmaReminderRecoveryBody(String from, String to) {
    return 'ورد اليوم من صفحة $from إلى صفحة $to. افتح الخطة للاطلاع على خيارات التعويض.';
  }

  @override
  String khatmaReminderTargetTitle(String plan) {
    return 'بقي يوم على موعد ختمة $plan';
  }

  @override
  String get khatmaReminderTargetBody => 'راجع تقدمك وخطتك قبل الموعد.';

  @override
  String khatmaReminderCompletedTitle(String plan) {
    return 'أتممت ختمة $plan';
  }

  @override
  String get khatmaReminderCompletedBody => 'أتممت الختمة. تقبّل الله منك.';

  @override
  String get khatmaReminderPlanLimit =>
      'يمكن تفعيل التذكيرات لعشرين ختمة مفتوحة كحد أقصى.';

  @override
  String get khatmaSaveSettings => 'حفظ الإعدادات';

  @override
  String khatmaSaveFailed(String error) {
    return 'تعذر حفظ إعدادات الختمة: $error';
  }

  @override
  String get khatmaAutoRestart => 'بدء الخطة من جديد عند إكمالها';

  @override
  String get khatmaReplan => 'تعديل الخطة';

  @override
  String get khatmaCatchUpToday => 'إنجاز الورد الفائت اليوم';

  @override
  String get khatmaCatchUpGradually => 'تعويض الورد تدريجيا';

  @override
  String get khatmaCompletionBody => 'أتممت هذه الختمة. تقبّل الله منك.';

  @override
  String get khatmaReusePlan => 'استخدام هذه الخطة مرة أخرى';

  @override
  String get khatmaKindFull => 'القرآن كاملا';

  @override
  String get khatmaKindPartial => 'نطاق محدد';

  @override
  String get khatmaKindDaily => 'ورد يومي';

  @override
  String get khatmaKindCustom => 'نطاق مخصص';

  @override
  String get khatmaPresetLabel => 'قالب جاهز';

  @override
  String get khatmaPresetCustom => 'خطة مخصصة';

  @override
  String get khatmaPresetMonth => 'ختمة في شهر';

  @override
  String khatmaPresetRamadan30(int n, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: 'لا أيام',
    );
    return 'رمضان: $_temp0';
  }

  @override
  String get khatmaPresetRamadanTwice => 'ختمتان في رمضان';

  @override
  String get khatmaPresetBeforeLastTen => 'قبل العشر الأواخر';

  @override
  String get khatmaPresetWeekly => 'ختمة في أسبوع';

  @override
  String get khatmaPresetDailyJuz => 'جزء يوميا';

  @override
  String get khatmaFromSurah => 'من سورة';

  @override
  String get khatmaToSurah => 'إلى سورة';

  @override
  String get khatmaFromAyah => 'من آية';

  @override
  String get khatmaToAyah => 'إلى آية';

  @override
  String get khatmaRangeError => 'اختر آية بداية تسبق آية النهاية.';

  @override
  String get khatmaScheduleMode => 'طريقة توزيع الورد';

  @override
  String get khatmaScheduleAdaptive => 'متغير حسب التقدم';

  @override
  String get khatmaScheduleFixed => 'جدول ثابت';

  @override
  String get khatmaRestDays => 'أيام راحة (اختياري)';

  @override
  String get khatmaAtLeastOneReadingDay =>
      'اترك يوما واحدا على الأقل للقراءة كل أسبوع.';

  @override
  String get khatmaCountingMode => 'طريقة احتساب القراءة';

  @override
  String get khatmaCountWirdConfirm => 'تأكيد إتمام الورد (الموصى به)';

  @override
  String get khatmaCountWirdConfirmSubtitle =>
      'لا يُحتسب ورد اليوم إلا بعد أن تؤكد إتمامه بنفسك';

  @override
  String get wirdConfirmDone => 'تأكيد إتمام الورد';

  @override
  String get wirdCompletedCelebration => 'مبارك! سُجِّل إتمام ورد اليوم';

  @override
  String get wirdEndOfPortion => 'وصلت لنهاية ورد اليوم';

  @override
  String get wirdEndOfPortionQuestion => 'هل أتممت قراءة ورد اليوم؟';

  @override
  String get wirdCompletedToday => 'تم إتمام ورد اليوم';

  @override
  String get wirdLater => 'لاحقاً';

  @override
  String get khatmaCountAuto => 'احتساب تلقائي';

  @override
  String get khatmaCountAsk => 'السؤال في كل مرة';

  @override
  String get khatmaCountManual => 'عند تحديدها كمقروءة فقط';

  @override
  String get khatmaMakePrimary => 'جعلها الختمة الأساسية';

  @override
  String get khatmaUnitRub => 'ربع حزب';

  @override
  String khatmaReviewRange(String from, String to) {
    return 'النطاق: $from–$to';
  }

  @override
  String get khatmaNew => 'ختمة جديدة';

  @override
  String get khatmaEmptyTitle => 'لا ختمة الآن';

  @override
  String get khatmaEmptyBody =>
      'ضع خطة لختم المصحف: حدد موعد الختم أو مقدار الورد اليومي. والصفحات التي تقرؤها في المصحف تُحسب تلقائيا.';

  @override
  String get khatmaDefaultName => 'ختمتي';

  @override
  String get khatmaNameLabel => 'الاسم';

  @override
  String get khatmaByDate => 'حسب موعد الختم';

  @override
  String get khatmaByAmount => 'حسب الورد اليومي';

  @override
  String get khatmaEndDateLabel => 'موعد الختم';

  @override
  String get khatmaAmountLabel => 'المقدار في اليوم';

  @override
  String get khatmaUnitPage => 'صفحة';

  @override
  String get khatmaUnitJuz => 'جزء';

  @override
  String get khatmaUnitHizb => 'حزب';

  @override
  String khatmaAboutPerDay(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count صفحة',
      many: '$count صفحة',
      few: '$count صفحات',
      two: 'صفحتين',
      one: 'صفحة واحدة',
      zero: 'لا صفحات',
    );
    return 'نحو $_temp0 في اليوم';
  }

  @override
  String khatmaDuration(int n, String count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: 'لا أيام',
    );
    return 'المدة: $_temp0، والختم يوم $date';
  }

  @override
  String khatmaEditionNote(String edition) {
    return 'بصفحات $edition';
  }

  @override
  String get khatmaReminder => 'تذكير يومي';

  @override
  String get khatmaReminderOff => 'بلا تذكير';

  @override
  String get khatmaStart => 'ابدأ الختمة';

  @override
  String get khatmaPrimaryHint =>
      'تتبع الصفحة الرئيسية والودجات ومؤشر الورد في المصحف ختمتك الأساسية. ومتابعة ختمة أخرى تجعلها الأساسية، وتبقى كل ختمة بخطتها وتقدمها.';

  @override
  String get khatmaSwitch => 'تبديل الختمة';

  @override
  String khatmaCardOf(String n, String total) {
    return 'الختمة $n من $total';
  }

  @override
  String get khatmaCardNext => 'الختمة التالية';

  @override
  String get khatmaCardPrevious => 'الختمة السابقة';

  @override
  String khatmaSwitched(String name) {
    return 'صارت «$name» ختمتك الأساسية';
  }

  @override
  String get khatmaMushafLabel => 'مصحف الختمة';

  @override
  String get khatmaMushafOpen => 'المصحف المفتوح';

  @override
  String get khatmaMushafHint =>
      'تظهر صفحات الختمة بهذا المصحف، ومتابعتها تفتحه. وما قرأته محفوظ بالآيات، فلا يتغير بتغيير المصحف.';

  @override
  String khatmaDeleteNamed(String name) {
    return 'تُحذف «$name» وسجل قراءتها، ولا تتأثر ختماتك الأخرى.';
  }

  @override
  String khatmaNumberedName(String number) {
    return 'ختمتي $number';
  }

  @override
  String get repeatPattern => 'طريقة التكرار';

  @override
  String get repeatPatternUsual => 'معتاد';

  @override
  String get repeatPatternCumulative => 'تراكمي';

  @override
  String get repeatCumulativeHint =>
      'الآية الأولى، ثم الثانية وحدها، ثم الأولى والثانية معًا، ثم الثالثة وحدها، ثم من الأولى إلى الثالثة، وهكذا إلى آخر المقطع.';

  @override
  String get repeatToSurah => 'إلى سورة';

  @override
  String get repeatNewVerse => 'تكرار الآية الجديدة وحدها';

  @override
  String get repeatGathered => 'تكرار ما سبق مجموعًا معها';

  @override
  String get repeatGatheredForeverHint =>
      '«بلا توقف» للمقطع كاملًا في آخره، وما قبله يُقرأ مرة واحدة.';

  @override
  String repeatProgressCumulative(
    String step,
    String steps,
    String done,
    String total,
  ) {
    return 'تراكمي $step من $steps · التكرار $done/$total';
  }

  @override
  String repeatProgressCumulativeShort(
    String step,
    String steps,
    String done,
    String total,
  ) {
    return 'الخطوة $step/$steps · المرة $done/$total';
  }

  @override
  String get khatmaToday => 'ورد اليوم';

  @override
  String khatmaPagesRange(String from, String to) {
    return 'من صفحة $from إلى صفحة $to';
  }

  @override
  String khatmaPagesCount(String count) {
    return 'عدد الصفحات: $count';
  }

  @override
  String get khatmaReadNow => 'اقرأ الآن';

  @override
  String get khatmaMarkRead => 'قرأته في مصحف آخر';

  @override
  String get khatmaTodayDone => 'ورد اليوم مقروء';

  @override
  String get khatmaContinue => 'تابع القراءة';

  @override
  String khatmaProgress(String done, int n, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$total صفحة',
      many: '$total صفحة',
      few: '$total صفحات',
      two: 'صفحتين',
      one: 'صفحة واحدة',
      zero: 'لا صفحات',
    );
    return '$done من $_temp0';
  }

  @override
  String khatmaDaysLeft(String count) {
    return 'الأيام الباقية: $count';
  }

  @override
  String khatmaEnds(String date) {
    return 'الختم يوم $date';
  }

  @override
  String khatmaBehindTitle(String count) {
    return 'صفحات من الأيام الماضية: $count';
  }

  @override
  String get khatmaBehindBody =>
      'ينضم ما فات إلى ورد اليوم. اختر إنجازه اليوم، أو تعويضه تدريجيا، أو توزيع الباقي، أو مد موعد الختم.';

  @override
  String get khatmaSpread => 'وزّعها على الأيام الباقية';

  @override
  String get khatmaExtend => 'أخّر موعد الختم';

  @override
  String get khatmaComplete => 'اكتملت الختمة';

  @override
  String khatmaCompletedOn(String date) {
    return 'اكتملت يوم $date';
  }

  @override
  String get khatmaPast => 'ختمات سابقة';

  @override
  String get khatmaDelete => 'حذف الختمة';

  @override
  String get khatmaDeleteBody => 'يُحذف سجل هذه الختمة.';

  @override
  String get khatmaTileStart => 'ابدأ';

  @override
  String khatmaTilePages(String count) {
    return 'ورد اليوم: $count';
  }

  @override
  String get khatmaReminderTitle => 'ورد الختمة';

  @override
  String khatmaReminderBody(String from, String to) {
    return 'ورد اليوم: من صفحة $from إلى صفحة $to';
  }

  @override
  String get khatmaReminderChannel => 'تذكير الختمة';

  @override
  String get homeTodayTitle => 'اليوم';

  @override
  String get widgetNoKhatma => 'ابدأ ختمة في تبيان';

  @override
  String get reportsTitle => 'تقارير القراءة';

  @override
  String get reportsWeek => 'آخر ٧ أيام';

  @override
  String get reportsMonth => 'آخر ٣٠ يوما';

  @override
  String get reportsDays => 'أيام القراءة';

  @override
  String get reportsPages => 'الصفحات';

  @override
  String get reportsReadingMinutes => 'دقائق القراءة';

  @override
  String get reportsListeningMinutes => 'دقائق الاستماع';

  @override
  String get reportsEmpty => 'تظهر هنا قراءتك واستماعك تلقائيا.';

  @override
  String get reportsDayRead => 'يوم فيه قراءة أو استماع';

  @override
  String get streakReadToday => 'قرأت اليوم.';

  @override
  String get streakWelcome => 'مرحبا بعودتك. تابع من حيث وقفت.';

  @override
  String readDaysOfLast(String read, int n, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'آخر $days يوم',
      many: 'آخر $days يومًا',
      few: 'آخر $days أيام',
      two: 'آخر يومين',
      one: 'آخر يوم',
      zero: 'لا أيام',
    );
    return 'قرأت $read من $_temp0';
  }

  @override
  String get streakNotesToggle => 'رسائل الاستمرار';

  @override
  String get streakNotesHint =>
      'ملاحظات هادئة عن قراءتك، لا تعدّ الأيام المتتالية ولا تعرض الأيام الفائتة.';

  @override
  String get journalTitle => 'دفتر التدبر';

  @override
  String get journalSearch => 'ابحث في ملاحظاتك';

  @override
  String get journalEmpty =>
      'لا ملاحظات بعد. اضغط مطولا على آية في المصحف واختر «ملاحظة تدبر».';

  @override
  String get journalNoMatch => 'لا ملاحظات فيها هذه الكلمات.';

  @override
  String get journalAdd => 'ملاحظة تدبر';

  @override
  String get journalHint => 'اكتب ملاحظتك على الآية';

  @override
  String get journalEdit => 'تعديل';

  @override
  String get journalOpenVerse => 'افتح الآية';

  @override
  String journalVersesRef(String surah, String from, String to) {
    return 'سورة $surah | الآيات $from–$to';
  }

  @override
  String journalVerseRef(String surah, String ayah) {
    return 'سورة $surah | آية $ayah';
  }

  @override
  String get journalSaved => 'حُفظت الملاحظة';

  @override
  String get journalEarlier => 'ملاحظاتك على هذه الآية';

  @override
  String get elderlyMode => 'وضع كبار السن';

  @override
  String get elderlyModeHint =>
      'خط أكبر، وأزرار أكبر بأسمائها، وألوان أوضح، وصفحة رئيسية فيها المهم فقط، وصفحة المصحف بأكبر حجم، وانتقالات أهدأ';

  @override
  String get searchModeWords => 'بالكلمات';

  @override
  String get searchModeMeaning => 'بالمعنى';

  @override
  String get searchMeaningHint => 'اكتب فكرة أو سؤالا بكلماتك';

  @override
  String get searchMeaningIntro =>
      'اكتب فكرة بكلماتك، بالعربية أو بالإنجليزية، مثل «الصبر على البلاء» أو «بر الوالدين»، فتظهر الآيات التي يتناولها معناها في التفسير الميسر والترجمتين. تظهر كل آية بنصها، ومعها النص الذي طابق كما هو من مصدره.';

  @override
  String searchMatchedIn(String source) {
    return 'طابق في: $source';
  }

  @override
  String searchMeaningCount(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count آية',
      many: '$count آية',
      few: '$count آيات',
      two: 'آيتان',
      one: 'آية واحدة',
      zero: 'لا آيات',
    );
    return '$_temp0';
  }

  @override
  String get semanticPackName => 'حزمة البحث بالمعنى';

  @override
  String semanticPackOffer(String size) {
    return 'البحث الآن بالكلمات داخل نصوص المعاني. نزّل حزمة البحث بالمعنى (نحو $size ميجا) ليجد البحث الآيات بمعناها وإن اختلفت الكلمات، دون اتصال.';
  }

  @override
  String get semanticPackDownload => 'تنزيل الحزمة';

  @override
  String semanticPackDownloading(String percent) {
    return 'يُنزَّل: $percent٪';
  }

  @override
  String get semanticPackVerifying => 'يُتحقَّق من الحزمة ويُثبَّت…';

  @override
  String get semanticPackFailed => 'تعذّر التنزيل. حاول مرة أخرى.';

  @override
  String get semanticPackLoading => 'يُجهَّز البحث بالمعنى…';

  @override
  String get semanticPackError =>
      'تعذّر فتح حزمة البحث بالمعنى، فالبحث الآن بالكلمات.';

  @override
  String get semanticResultsNote =>
      'نتائج تقريبية مرتبة بقرب المعنى. راجع الآية في موضعها وفي تفسيرها.';

  @override
  String verseLabel(String surah, String ayah) {
    return 'سورة $surah، الآية $ayah';
  }

  @override
  String pageLabelFull(String page, String surah) {
    return 'الصفحة $page، $surah';
  }

  @override
  String get markThisVerse => 'ضع علامة القراءة عند هذه الآية أو أزلها';

  @override
  String loadingPage(String page) {
    return 'تُحمَّل الصفحة $page';
  }

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get previousPageNumber => 'الصفحة السابقة';

  @override
  String get nextPageNumber => 'الصفحة التالية';

  @override
  String get showMenus => 'إظهار القوائم';

  @override
  String get hideMenus => 'إخفاء القوائم';

  @override
  String downloadSurah(String surah) {
    return 'تنزيل سورة $surah';
  }

  @override
  String retryDownloadSurah(String surah) {
    return 'أعد تنزيل سورة $surah';
  }

  @override
  String deleteSurahDownload(String surah) {
    return 'سورة $surah منزّلة. احذفها';
  }

  @override
  String deleteSurahDownloadTitle(String surah) {
    return 'حذف تنزيل سورة $surah؟';
  }

  @override
  String get deleteSurahDownloadBody =>
      'ستُحذف تلاوة هذه السورة المنزّلة من الجهاز، ويمكنك تنزيلها مرة أخرى متى شئت.';

  @override
  String downloadingSurah(String surah) {
    return 'تُنزَّل سورة $surah';
  }

  @override
  String verseCounter(String current, String total) {
    return 'الآية $current من $total';
  }

  @override
  String downloadPercentSpoken(String percent) {
    return 'اكتمل $percent٪ من التحميل';
  }

  @override
  String get hifzTitle => 'الحفظ';

  @override
  String get hifzTileNote => 'المراجعة والتسميع';

  @override
  String get hifzToday => 'مراجعة اليوم';

  @override
  String get hifzNothingDue => 'لا مراجعة مستحقة اليوم.';

  @override
  String get hifzNothingDueHint =>
      'سمّع صفحة أو ربعا أو سورة ثم قيّم تسميعك، فتدخل المراجعة المتباعدة.';

  @override
  String get hifzStartTest => 'ابدأ تسميعا';

  @override
  String get hifzClear => 'امسح حفظ هذه الآيات';

  @override
  String hifzClearBody(int n, String count, String where) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تعود $count آية في $where إلى «لم يُحفظ».',
      few: 'تعود $count آيات في $where إلى «لم يُحفظ».',
      two: 'تعود آيتان في $where إلى «لم يُحفظ».',
      one: 'تعود آية واحدة في $where إلى «لم يُحفظ».',
    );
    return '$_temp0 ويُمسح ذلك من أجهزتك الأخرى عند المزامنة.';
  }

  @override
  String get hifzClearDone => 'مُسح الحفظ';

  @override
  String get hifzClearNone => 'لا آيات محفوظة هنا';

  @override
  String get hifzMap => 'خريطة الحفظ';

  @override
  String get hifzMapHint =>
      'كل صفحة ملوّنة بقوة حفظها، ومعها علامة تقرأ دون ألوان.';

  @override
  String get hifzAllUnits => 'كل وحدات المراجعة';

  @override
  String get hifzDueToday => 'مستحقة اليوم';

  @override
  String hifzDueOn(String date) {
    return 'موعدها $date';
  }

  @override
  String hifzQuarter(String number) {
    return 'الربع $number';
  }

  @override
  String get hifzUnitPage => 'صفحة';

  @override
  String get hifzUnitQuarter => 'ربع';

  @override
  String get hifzUnitSurah => 'سورة';

  @override
  String get hifzChooseUnit => 'ماذا تسمّع؟';

  @override
  String hifzNumberRange(String max) {
    return 'الرقم، من ١ إلى $max';
  }

  @override
  String get hifzBegin => 'ابدأ';

  @override
  String get hifzRemove => 'احذف من المراجعة';

  @override
  String get revealNextWord => 'الكلمة التالية';

  @override
  String get revealNextVerse => 'الآية التالية';

  @override
  String get revealAll => 'الكل';

  @override
  String get endRecite => 'إنهاء التسميع';

  @override
  String get verseRemembered => 'حفظت';

  @override
  String get verseMissed => 'أخطأت';

  @override
  String testCounts(String remembered, String missed) {
    return 'حفظت $remembered · أخطأت $missed';
  }

  @override
  String get revealByLine =>
      'لا مواضع لكلمات هذه الآية في هذه الطبعة، فتُكشف سطرا سطرا.';

  @override
  String get gradeUnit => 'قيّم';

  @override
  String get gradeTitle => 'كيف كان تسميعك؟';

  @override
  String get gradeSuggested => 'الاختيار المقترح من نتائج الآيات';

  @override
  String get gradeAgain => 'أعِدها';

  @override
  String get gradeHard => 'صعبة';

  @override
  String get gradeGood => 'جيدة';

  @override
  String get gradeEasy => 'سهلة';

  @override
  String gradeSaved(String date) {
    return 'المراجعة القادمة: $date';
  }

  @override
  String get similarVerses => 'المتشابهات';

  @override
  String similarCount(String count) {
    return 'متشابهات ($count)';
  }

  @override
  String get similarThisVerse => 'الآية';

  @override
  String get similarFollowing => 'والآية بعدها';

  @override
  String get strengthNone => 'لم يُحفظ';

  @override
  String get strengthWeak => 'ضعيف';

  @override
  String get strengthFair => 'متوسط';

  @override
  String get strengthGood => 'جيد';

  @override
  String get strengthStrong => 'متقن';

  @override
  String get mapPages => 'الصفحات';

  @override
  String get mapSurahs => 'السور';

  @override
  String get mapZoomIn => 'تكبير';

  @override
  String get mushafResetZoom => 'إرجاع الصفحة إلى حجمها الأصلي';

  @override
  String get mapZoomOut => 'تصغير';

  @override
  String mapCell(String name, String strength) {
    return '$name: $strength';
  }

  @override
  String get tajweedColors => 'تلوين أحكام التجويد';

  @override
  String get tajweedColorsHint =>
      'تلوين الحروف التي يقع عليها الحكم فقط، بالألوان التي تختارها';

  @override
  String get tajweedLegend => 'مفتاح ألوان التجويد';

  @override
  String get tajweedRuleColors => 'لون كل حكم';

  @override
  String get tajweedNoColor => 'بلا لون';

  @override
  String get tajweedReset => 'إعادة الألوان الافتراضية';

  @override
  String tajweedPickColor(String rule) {
    return 'لون «$rule»';
  }

  @override
  String get tajweedSourceNote =>
      'مواضع الأحكام من بيانات quran-tajweed (Collin Fair، رخصة CC BY 4.0)، وهي مولّدة آليا ولم يراجعها متخصص بعد. وموضع الحرف داخل الكلمة تقديري، وفي الشمرلي حدود بعض الكلمات تقديرية أيضا.';

  @override
  String get tajweedLegendHint =>
      'اضغط مطولا على زر التلوين في الصفحة لعرض هذا المفتاح.';

  @override
  String get tajweedHueCrimson => 'أحمر داكن';

  @override
  String get tajweedHueRed => 'أحمر';

  @override
  String get tajweedHueOrange => 'برتقالي';

  @override
  String get tajweedHueGold => 'ذهبي';

  @override
  String get tajweedHueGreen => 'أخضر';

  @override
  String get tajweedHueLightGreen => 'أخضر فاتح';

  @override
  String get tajweedHueTeal => 'فيروزي';

  @override
  String get tajweedHueBlue => 'أزرق';

  @override
  String get tajweedHuePurple => 'بنفسجي';

  @override
  String get tajweedHuePink => 'وردي';

  @override
  String get tajweedHueGrey => 'رمادي';

  @override
  String get tajweedHueViolet => 'ليلكي';

  @override
  String get tajweedHueAmber => 'كهرماني';

  @override
  String get tajweedNoDataRiwaya =>
      'لا تلوين للتجويد في مصاحف الروايات (ورش وقالون والدوري والسوسي وشعبة): لا توجد بعد بيانات أحكام موثوقة لهذه الروايات، ولا نضع أحكاما بلا مصدر. التلوين يعمل في مصاحف حفص.';

  @override
  String get tajweedHamzatWasl => 'همزة الوصل';

  @override
  String get tajweedLamShamsiyyah => 'اللام الشمسية';

  @override
  String get tajweedSilent => 'الحروف التي لا تُنطق';

  @override
  String get tajweedMadd2 => 'المد الطبيعي (حركتان)';

  @override
  String get tajweedMadd246 => 'المد العارض واللين (٢ أو ٤ أو ٦ حركات)';

  @override
  String get tajweedMaddMuttasil => 'المد المتصل (٤ أو ٥ حركات)';

  @override
  String get tajweedMaddMunfasil => 'المد المنفصل (٤ أو ٥ حركات)';

  @override
  String get tajweedMadd6 => 'المد اللازم (٦ حركات)';

  @override
  String get tajweedGhunnah => 'الغنة';

  @override
  String get tajweedIkhfa => 'الإخفاء';

  @override
  String get tajweedIkhfaShafawi => 'الإخفاء الشفوي';

  @override
  String get tajweedIqlab => 'الإقلاب';

  @override
  String get tajweedIdghaamGhunnah => 'الإدغام بغنة';

  @override
  String get tajweedIdghaamNoGhunnah => 'الإدغام بلا غنة';

  @override
  String get tajweedIdghaamShafawi => 'الإدغام الشفوي';

  @override
  String get tajweedIdghaamMutajanisayn => 'إدغام المتجانسين';

  @override
  String get tajweedIdghaamMutaqaribayn => 'إدغام المتقاربين';

  @override
  String get tajweedQalqalah => 'القلقلة';

  @override
  String get editionWarsh => 'مصحف المدينة برواية ورش عن نافع';

  @override
  String get editionQalun => 'مصحف المدينة برواية قالون عن نافع';

  @override
  String get editionDouri => 'مصحف المدينة برواية الدوري عن أبي عمرو';

  @override
  String get editionSousi => 'مصحف المدينة برواية السوسي عن أبي عمرو';

  @override
  String get editionShubah => 'مصحف المدينة برواية شعبة عن عاصم';

  @override
  String get editionBazzi => 'مصحف المدينة برواية البزي عن ابن كثير';

  @override
  String get editionQunbul => 'مصحف المدينة برواية قنبل عن ابن كثير';

  @override
  String get editionKhalaf => 'المصحف برواية خلف عن حمزة';

  @override
  String get editionHisham => 'المصحف برواية هشام عن ابن عامر';

  @override
  String get riwayaWarsh => 'رواية ورش عن نافع';

  @override
  String get riwayaQalun => 'رواية قالون عن نافع';

  @override
  String get riwayaDouri => 'رواية الدوري عن أبي عمرو';

  @override
  String get riwayaSousi => 'رواية السوسي عن أبي عمرو';

  @override
  String get riwayaShubah => 'رواية شعبة عن عاصم';

  @override
  String get riwayaBazzi => 'رواية البزي عن ابن كثير';

  @override
  String get riwayaQunbul => 'رواية قنبل عن ابن كثير';

  @override
  String get riwayaKhalaf => 'رواية خلف عن حمزة';

  @override
  String get riwayaHisham => 'رواية هشام عن ابن عامر';

  @override
  String get newBadge => 'جديد';

  @override
  String get riwayatTitle => 'مصاحف الروايات';

  @override
  String get riwayaEditionDesc =>
      'صفحات مصحف المدينة لهذه الرواية من مجمع الملك فهد، بعدّ آياتها وترقيمها. التفسير والترجمة والفواصل تُربط بالآيات المقابلة في عدّ حفص.';

  @override
  String get riwayaGaps =>
      'في مصاحف الروايات: لا تظليل للكلمة أثناء التلاوة (تلاواتها موقّتة بالآيات وحدها). والأجزاء والأحزاب والأرباع بتقسيم المصحف المطبوع لكل رواية.';

  @override
  String get riwayaNoWordBoxes =>
      'صفحات هذه الرواية المنزّلة لا تحمل مربعات الكلمات، فلا تلوين فيها للفظ الجلالة ولا اختيار للكلمة. تحملها حزمة الصفحات الأحدث.';

  @override
  String get riwayaWordNoStudy =>
      'لا دراسة لهذه الكلمة هنا: دراسة الكلمة مبنية على كلمات رواية حفص، وتُفتح لكلمة الرواية حين تكون هي كلمة حفص نفسها في الآية نفسها، بحروفها.';

  @override
  String riwayaTafsirNote(
    String ayah,
    String surah,
    String riwaya,
    String hafs,
  ) {
    return 'الآية $ayah من سورة $surah في $riwaya يقابلها في عدّ حفص: $hafs. التفسير والترجمة ونص الآية أدناه بعدّ حفص وروايته.';
  }

  @override
  String get riwayaNoHafs => 'لا تقابلها آية في عدّ حفص';

  @override
  String hafsVerseOne(String number) {
    return 'الآية $number';
  }

  @override
  String hafsVerseRange(String from, String to) {
    return 'الآيات $from إلى $to';
  }

  @override
  String riwayaVerseText(String riwaya) {
    return 'نص الآية في $riwaya';
  }

  @override
  String riwayaNoRecitation(String riwaya) {
    return 'لا توجد في التطبيق بعد تلاوة لهذه الرواية: $riwaya.';
  }

  @override
  String riwayaRecitersNote(String riwaya) {
    return 'تلاوات $riwaya';
  }

  @override
  String get reciterPhotosTitle => 'صور القرّاء';

  @override
  String get reciterPhotosNote =>
      'من ويكيميديا كومنز، مصغّرة ومقصوصة في تبيان.';

  @override
  String reciterPhotoCredit(String author, String license) {
    return '$author، $license';
  }

  @override
  String get unknownAuthor => 'مصوّر غير معروف';

  @override
  String get reciterPhotoWithPermission => 'صور بترخيص المشاع الإبداعي';

  @override
  String get otherRiwayaReciters => 'قرّاء الروايات الأخرى';

  @override
  String get otherRiwayaHint =>
      'تُختار تلاواتهم من مصحف روايتهم، لأن ترقيم آياتها يختلف.';

  @override
  String reciterOfRiwaya(String riwaya) {
    return 'رواية $riwaya';
  }

  @override
  String get copyVerses => 'نسخ';

  @override
  String get shareVerseText => 'مشاركة نصًا';

  @override
  String get shareVerseImage => 'مشاركة كصورة';

  @override
  String get sharePreparing => 'جارٍ تجهيز الصورة…';

  @override
  String get shareImageFailed => 'تعذر تجهيز الصورة';

  @override
  String get shareSurahImage => 'مشاركة السورة كصورة';

  @override
  String get shareImageTitle => 'مشاركة كصورة';

  @override
  String shareImageOf(String n, String total) {
    return '$n من $total';
  }

  @override
  String get sharePreviousImage => 'الصورة السابقة';

  @override
  String get shareNextImage => 'الصورة التالية';

  @override
  String get shareButton => 'مشاركة';

  @override
  String get saveToPhotos => 'حفظ في الصور';

  @override
  String get savedToPhotos => 'حُفظت الصور';

  @override
  String savedToFolder(String folder) {
    return 'حُفظت الصور في $folder';
  }

  @override
  String get saveToPhotosFailed => 'تعذر الحفظ في الصور';

  @override
  String get shareImageRiwayaUnavailable =>
      'نص هذه الرواية وخطها غير متاحين على هذا الجهاز بعد، فلا تُشارك آياتها صورةً. نزّل صفحات الرواية أولا.';

  @override
  String get backupTitle => 'النسخ الاحتياطي';

  @override
  String get backupExport => 'حفظ نسخة احتياطية';

  @override
  String get backupExportHint =>
      'ملف واحد فيه فواصلك وعلاماتك وموضع القراءة والختمة والتقارير وملاحظات التدبر وتقدم الحفظ، وإعداداتك. احتفظ به أو أرسله لنفسك.';

  @override
  String get backupImport => 'استعادة من نسخة';

  @override
  String get backupImportHint =>
      'يدمج النسخة مع ما على جهازك: لا يحذف شيئا، ويأخذ الأحدث عند التعارض، ويعيد الإعدادات كما كانت في النسخة.';

  @override
  String backupDone(String added, String updated) {
    return 'تمت الاستعادة: $added جديد، $updated محدَّث';
  }

  @override
  String get backupInvalid => 'هذا الملف ليس نسخة احتياطية من تبيان';

  @override
  String get backupFailed => 'تعذرت العملية';

  @override
  String get playbackSpeedLabel => 'سرعة التلاوة';

  @override
  String playbackSpeedValue(String value) {
    return '×$value';
  }

  @override
  String get storageTitle => 'التخزين والتنزيلات';

  @override
  String get storageOpen => 'التخزين والتنزيلات';

  @override
  String get storageOpenHint =>
      'ما نُزِّل على الجهاز وأحجامه، وحذف ما لا تحتاجه';

  @override
  String get storageIntro =>
      'كل ما نزّله التطبيق على جهازك. يمكنك حذف أي منها وتنزيله لاحقا. بياناتك (الفواصل، الختمة، الملاحظات) لا تظهر هنا ولا تُمس.';

  @override
  String storageTotal(String size) {
    return 'المجموع: $size';
  }

  @override
  String get storageBundled => 'مضمّن مع التطبيق';

  @override
  String storageSize(String mb) {
    return '$mb ميجا';
  }

  @override
  String storageAudioOf(String name) {
    return 'تلاوات $name';
  }

  @override
  String get storageSemantic => 'حزمة البحث بالمعنى';

  @override
  String get storageTiming => 'تحديثات توقيت التلاوة';

  @override
  String get storagePartial => 'تنزيلات غير مكتملة';

  @override
  String get storagePartialHint => 'بقايا تنزيلات توقفت؛ حذفها آمن';

  @override
  String get storageClean => 'تنظيف';

  @override
  String storageDeleteAsk(String name, String size) {
    return 'حذف $name ($size)؟';
  }

  @override
  String storageFreed(String size) {
    return 'تم تحرير $size';
  }

  @override
  String get storageEmpty => 'لا شيء منزَّل غير ما يأتي مع التطبيق';

  @override
  String get storageUnknown => 'ملفات أخرى';

  @override
  String get asbabTitle => 'أسباب النزول';

  @override
  String asbabCount(String count) {
    return 'أسباب النزول ($count)';
  }

  @override
  String bookCitationTahqiq(String name) {
    return 'تحقيق $name';
  }

  @override
  String bookCitationVolume(String volume) {
    return 'ج $volume';
  }

  @override
  String bookCitationPage(String page) {
    return 'ص $page';
  }

  @override
  String bookCitationPages(String from, String to) {
    return 'ص $from–$to';
  }

  @override
  String storageBook(String title) {
    return 'كتاب «$title»';
  }

  @override
  String get storageBooksAvailable => 'كتب يمكن تنزيلها';

  @override
  String get bookPackDownload => 'تنزيل';

  @override
  String get munasabatTitle => 'المناسبات';

  @override
  String munasabatCount(String count) {
    return 'المناسبات ($count)';
  }

  @override
  String get wujuhTitle => 'الوجوه والنظائر';

  @override
  String get bookKindTafsir => 'تفسير';

  @override
  String bookEntryVerses(String from, String to) {
    return 'الآيات $from–$to';
  }

  @override
  String get continuousView => 'عرض متتالي';

  @override
  String get underVerseTitle => 'ما يظهر تحت الآية';

  @override
  String get underArabicOnly => 'عربي فقط';

  @override
  String get underTranslation => 'عربي مع ترجمة';

  @override
  String get underTranslationHint => 'اختر ترجمة أو اثنتين';

  @override
  String get underMuyassar => 'عربي مع التفسير الميسر';

  @override
  String get splitTranslationLabel => 'بجانب الصفحة على الشاشات العريضة';

  @override
  String get splitTranslationHint =>
      'الصفحة كما هي، وبجانبها ما اخترته لآياتها';

  @override
  String get nextSurah => 'السورة التالية';

  @override
  String get previousSurah => 'السورة السابقة';

  @override
  String get hafsTextNote => 'النص هنا برواية حفص';

  @override
  String get zoomControlsTitle => 'أزرار تكبير الصفحة وتصغيرها';

  @override
  String get zoomControlsHint =>
      'على الأجهزة اللوحية والكمبيوتر. والتكبير بإصبعين يعمل دائمًا';

  @override
  String get zoomControlsHintMac =>
      'والاختصارات تعمل دائمًا: ⌘ مع + للتكبير، و⌘ مع − للتصغير، و⌘ مع 0 للحجم الأصلي';

  @override
  String get zoomControlsHintDesktop =>
      'والاختصارات تعمل دائمًا: Ctrl مع + للتكبير، وCtrl مع − للتصغير، وCtrl مع 0 للحجم الأصلي';

  @override
  String get menuCloseWindow => 'إغلاق النافذة';

  @override
  String get twoPageSpread => 'صفحتان متقابلتان';

  @override
  String get twoPageSpreadHint =>
      'على الشاشات العريضة في الوضع الأفقي، كالمصحف المفتوح';

  @override
  String get landscapeFitLabel => 'الصفحة في الوضع الأفقي';

  @override
  String get landscapeFitWidth => 'بعرض الشاشة';

  @override
  String get landscapeFitWidthHint =>
      'الصفحة بعرض الشاشة، وتُقرأ بالتمرير لأسفل';

  @override
  String get landscapeFitPage => 'الصفحة كاملة';

  @override
  String get landscapeFitPageHint => 'الصفحة كلها على ارتفاع الشاشة';

  @override
  String get oneVerse => 'آية آية';

  @override
  String get oneVerseHint => 'آية واحدة في كل شاشة بخط كبير، والجهاز بالعرض';

  @override
  String get oneVerseAutoOff => 'الانتقال التلقائي متوقف. اضغط لتشغيله';

  @override
  String oneVerseAutoOn(int n, String seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'كل $seconds ثانية',
      many: 'كل $seconds ثانية',
      few: 'كل $seconds ثوانٍ',
      two: 'كل ثانيتين',
      one: 'كل ثانية',
      zero: 'فورًا',
    );
    return 'ينتقل للآية التالية $_temp0. اضغط للتغيير';
  }

  @override
  String get oneVerseAutoShort => 'تلقائي';

  @override
  String secondsShort(String n) {
    return '$n ث';
  }

  @override
  String get searchScopeAll => 'كل المصحف';

  @override
  String get searchScopeJuz => 'في جزء';

  @override
  String get searchScopeSurah => 'في سورة';

  @override
  String get whatsNewTitle => 'ما الجديد';

  @override
  String get whatsNewDone => 'حسنًا';

  @override
  String get newOneVerse => 'آية آية';

  @override
  String get newOneVerseBody =>
      'زر تحت الصفحة يقلب الجهاز بالعرض ويعرض آية واحدة بخط كبير، مع انتقال تلقائي اختياري.';

  @override
  String get newUnderVerse => 'الترجمة تحت الآية';

  @override
  String get newUnderVerseBody =>
      'العرض المتتالي من أدوات الصفحة: ترجمة أو اثنتان أو التفسير الميسر تحت كل آية.';

  @override
  String get newShare => 'النسخ والمشاركة';

  @override
  String get newShareBody =>
      'انسخ الآية أو شاركها نصا أو صورة بتصميم تبيان، ولو امتدت على صفحات. واضغط مطولا على اسم السورة أعلى الصفحة لمشاركة السورة كلها صورا.';

  @override
  String get newSpread => 'صفحتان متقابلتان';

  @override
  String get newSpreadBody =>
      'على التابلت والشاشات العريضة بالعرض يظهر المصحف مفتوحا.';

  @override
  String get newWidgets => 'أدوات الشاشة';

  @override
  String get newWidgetsBody =>
      'ورد الختمة واختصارات القراءة والاستماع على الشاشة الرئيسية، وزر استماع في الإعدادات السريعة.';

  @override
  String get newBackup => 'النسخة الاحتياطية';

  @override
  String get newBackupBody =>
      'احفظ فواصلك وختمتك وملاحظاتك وإعداداتك في ملف واحد، واستعدها على أي جهاز.';

  @override
  String get carContinue => 'تابع من موضع القراءة';

  @override
  String get carReciters => 'القراء';

  @override
  String get pagesMapCurrent => 'الصفحة الحالية';

  @override
  String get pagesMapRead => 'مقروءة في الختمة';

  @override
  String get pagesMapMarked => 'فيها فاصل';

  @override
  String pagesRange(String first, String last) {
    return 'ص $first–$last';
  }

  @override
  String pagesMapJuzRead(String read, String total) {
    return 'قُرئ $read من $total';
  }

  @override
  String get focusModeTitle => 'وضع التركيز';

  @override
  String get focusModeHint =>
      'الصفحة وحدها بلا إطار ولا شيء تحتها، وشريط رفيع في الأعلى';

  @override
  String get focusSystemBarsTitle => 'إظهار شريط التنقل دائمًا';

  @override
  String get focusSystemBarsHint =>
      'شريط أندرويد السفلي (الرئيسية والرجوع والتطبيقات) يظل ظاهرًا في وضع التركيز بدل أن يختفي حتى تلمس الصفحة';

  @override
  String get focusToolsLabel => 'إظهار الأدوات';

  @override
  String get focusToolsButton => 'الزرار البسيط';

  @override
  String get focusToolsButtonHint => 'ثلاثة أزرار صغيرة في الشريط العلوي';

  @override
  String get focusToolsMenu => 'القائمة';

  @override
  String get focusToolsMenuHint =>
      'ضغطة مطولة على الصفحة تفتح نافذة فيها كل الأدوات';

  @override
  String get pageTurnLabel => 'تأثير قلب الصفحة';

  @override
  String get pageTurnNormal => 'طبيعي';

  @override
  String get pageTurnNormalHint => 'تنزلق الصفحة جانبًا';

  @override
  String get pageTurnCurl => 'قلب ثلاثي الأبعاد';

  @override
  String get pageTurnCurlHint => 'تنقلب الصفحة كورق المصحف';

  @override
  String get pageTurnBend => 'انحناء الورقة';

  @override
  String get pageTurnBendHint => 'تلتف الصفحة مع إصبعك كالورق ويظهر ظهرها';

  @override
  String get pageTurnFold => 'انحناء خفيف';

  @override
  String get pageTurnFoldHint => 'ينثني طرف الصفحة مع إصبعك، أخف على الجهاز';

  @override
  String get pageTurnFade => 'تلاشي';

  @override
  String get pageTurnFadeHint => 'تظهر الصفحة التالية فوق السابقة بهدوء';

  @override
  String get pageFillLabel => 'ملء الشاشة';

  @override
  String get pageFillLines => 'توزيع السطور';

  @override
  String get pageFillLinesHint => 'كل سطر بعرض الشاشة، والسطور موزعة على طولها';

  @override
  String get pageFillStretch => 'توزيع + مط خفيف';

  @override
  String get pageFillStretchHint => 'ومط أفقي حتى ١٢٪ حيث تملأ الصفحة الطول';

  @override
  String get pageFillFull => 'مط كامل';

  @override
  String get pageFillFullHint =>
      'تملأ الصفحة الشاشة طولا وعرضا، ويتغير بذلك شكل الحروف';

  @override
  String get playerStyleLabel => 'شكل المشغل';

  @override
  String get playerStyleAuto => 'تلقائي';

  @override
  String get playerStyleAutoHint =>
      'العادي في القراءة، وشكل وضع التركيز مع وضع التركيز';

  @override
  String get playerStyleNormal => 'العادي';

  @override
  String get playerStylePill => 'وضع التركيز';

  @override
  String get playerStylePillHint => 'صغير وشفاف، فيه تشغيل وإعدادات وإغلاق';

  @override
  String get playerStyleButton => 'الزر الواحد';

  @override
  String get playerStyleButtonHint =>
      'زر صغير: ضغطة للتشغيل والإيقاف، وضغطة مطولة للقائمة';

  @override
  String get playerOpacityLabel => 'وضوح المشغل العائم';

  @override
  String get playerOpacityHint =>
      'في وضع التركيز والزر الواحد، وهو بعيد عن اللمس. يظهر كاملًا عند لمسه.';

  @override
  String playerOpacityValue(String percent) {
    return '$percent٪';
  }

  @override
  String get focusExit => 'إنهاء التركيز';

  @override
  String get focusTools => 'الأدوات';

  @override
  String get focusShowTools => 'إظهار الأدوات';

  @override
  String get focusHideTools => 'إخفاء الأدوات';

  @override
  String get focusMenus => 'القوائم';

  @override
  String get focusPageTools => 'أدوات الصفحة';

  @override
  String get playerFull => 'المشغل كاملًا';

  @override
  String get tajweedMarksSubtitle => 'أحكام التجويد: ألوانها ومواضعها';

  @override
  String get tajweedMarksHint =>
      'كل حكم بلونه في صفحات المصحف، ومواضعه في المصحف كله. اضغط الحكم لتعرض مواضعه، واضغط الموضع لتفتح صفحته.';

  @override
  String tajweedRuleCount(String verses, String letters) {
    return 'الآيات: $verses · الحروف الملونة: $letters';
  }

  @override
  String tajweedPlaceAt(String surah, String ayah, String page) {
    return '$surah $ayah · الصفحة $page';
  }

  @override
  String get tajweedIndexColorNote =>
      'الألوان كما تُرسم في الصفحات الآن: اختيارك، أو اللون الافتراضي. وتُغيَّر من «شكل المصحف».';

  @override
  String get tajweedIndexLoadError => 'تعذرت قراءة مواضع هذا الحكم.';

  @override
  String get tajweedMarksInkNote =>
      'حين يقع الحكم على علامة وحدها (مثل الميم الصغيرة) تبقى العلامة هنا بلون النص: الخط لا يلوّن العلامة دون جزء من حرفها. وتظهر ملونة في صفحة المصحف.';

  @override
  String get assistantTitle => 'المساعد';

  @override
  String get assistantIntro => 'المساعدة في استخدام التطبيق والمصحف';

  @override
  String get tajweedMarksTitle => 'علامات التجويد';

  @override
  String get moreLabel => 'المزيد';

  @override
  String wirdIndicator(String read, String total) {
    return 'ورد اليوم: $read من $total';
  }

  @override
  String get khatmaContinueMine => 'متابعة ختمتي';

  @override
  String askCreditLine(String plan) {
    return 'قراءة سابقة لك تدخل في «$plan». أتُحتسب لها؟';
  }

  @override
  String get askCreditCount => 'احتسب';

  @override
  String get askCreditNo => 'لا';

  @override
  String get khatmaPendingTitle => 'قراءات تنتظر الاحتساب';

  @override
  String khatmaPendingOn(String date) {
    return 'قراءة $date';
  }

  @override
  String get tasmeeTileLabel => 'التسميع';

  @override
  String get tasmeeTitle => 'التسميع';

  @override
  String get tasmeeDescription =>
      'اقرأ من حفظك؛ يسمعك تبيان على جهازك ويُظهر الكلمات ويعلّم مواضع الخطأ. لا يُرسل الصوت ولا يُقيَّم التجويد.';

  @override
  String get tasmeeSelectRange => 'اختر نطاق التسميع';

  @override
  String get tasmeeSurah => 'السورة';

  @override
  String get tasmeeJuz => 'الجزء';

  @override
  String get tasmeeHizb => 'الحزب';

  @override
  String get tasmeeFirstHalf => 'الأول';

  @override
  String get tasmeeSecondHalf => 'الثاني';

  @override
  String get tasmeeFromSecondQuarter => 'ابدأ من الربع الثاني';

  @override
  String get tasmeeMode => 'طريقة التسميع';

  @override
  String get tasmeeContinuous => 'متصل';

  @override
  String get tasmeeVerseByVerse => 'آية بآية';

  @override
  String get tasmeeInvalidRange => 'تحقق من أرقام النطاق.';

  @override
  String get tasmeeDownloadModel => 'تنزيل نموذج التسميع';

  @override
  String get tasmeeListening => 'أستمع إليك';

  @override
  String get tasmeeNotListening => 'اضغط للبدء واقرأ من حفظك';

  @override
  String get tasmeeModelLoad => 'جارٍ تجهيز النموذج';

  @override
  String get tasmeeWordWrong => 'خطأ';

  @override
  String get tasmeeWordSkipped => 'متجاوزة';

  @override
  String get tasmeeSessionComplete => 'انتهى التسميع';

  @override
  String tasmeeSessionDoubtful(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count كلمة مشكوك فيها، لم تُحسب في الدقة',
      many: '$count كلمة مشكوك فيها، لم تُحسب في الدقة',
      few: '$count كلمات مشكوك فيها، لم تُحسب في الدقة',
      two: 'كلمتان مشكوك فيهما، لم تُحسبا في الدقة',
      one: 'كلمة واحدة مشكوك فيها، لم تُحسب في الدقة',
      zero: 'لا كلمات مشكوك فيها',
    );
    return '$_temp0';
  }

  @override
  String get tasmeeAccuracy => 'الدقة';

  @override
  String get tasmeeAccuracyShort => 'الدقة';

  @override
  String tasmeeAcrossSurahs(
    String fromSurah,
    String fromAyah,
    String toSurah,
    String toAyah,
    String mode,
  ) {
    return '$fromSurah $fromAyah – $toSurah $toAyah · $mode';
  }

  @override
  String get tasmeeAyah => 'آية';

  @override
  String get tasmeeCancelDownload => 'إلغاء التنزيل';

  @override
  String get tasmeeClearHistory => 'مسح سجل التسميع';

  @override
  String get tasmeeClearHistoryBody =>
      'يُمسح ما يحفظه التطبيق عن جلساتك السابقة (آخر تسميع). لا يوجد صوت محفوظ أصلا.';

  @override
  String get tasmeeClearHistoryHint => 'آخر تسميع ونتيجته';

  @override
  String get tasmeeTrainTitle => 'ساعدنا في تحسين النموذج وتدريبه بتسجيلاتك';

  @override
  String get tasmeeTrainBody =>
      'على منصة «تدريب التسميع» تقرأ آيات من حفظك وتتبرّع بتسجيلك، ليتعلّم نموذج التسميع ويصبح أدق. المشاركة اختيارية بالكامل.';

  @override
  String get tasmeeTrainHowTitle => 'كيف تشارك؟';

  @override
  String get tasmeeTrainStep1 =>
      'أنشئ حسابًا ببريدك الإلكتروني ووافق على شروط المشاركة.';

  @override
  String get tasmeeTrainStep2 =>
      'اختر سورة ونطاق آيات، واقرأها من حفظك في الميكروفون. التسجيل الواحد حتى دقيقتين.';

  @override
  String get tasmeeTrainStep3 =>
      'سجّل في مكان هادئ وقريبًا من الميكروفون، بوضوح وبسرعة مريحة. القراءة الصحيحة والخطأ المتعمّد كلاهما مطلوب للتدريب.';

  @override
  String get tasmeeTrainStep4 =>
      'يراجع متطوعون تسجيلك قبل دخوله بيانات التدريب.';

  @override
  String get tasmeeTrainPrivacy =>
      'الخصوصية: نطلب بريدك الإلكتروني وسنة ميلادك فقط، ومن هم دون ١٨ يحتاجون موافقة ولي الأمر. التسجيلات المقبولة تُشارك برخصة CC BY 4.0، والملفات الخام لا تُعرض للعامة، ويمكنك حذف تسجيلاتك في أي وقت.';

  @override
  String get tasmeeTrainOpen => 'افتح منصة التدريب';

  @override
  String get tasmeeTrainOpenFailed =>
      'تعذّر فتح المتصفح. افتح train.altibyan.app يدويًا.';

  @override
  String get tasmeeClose => 'إغلاق';

  @override
  String get tasmeeConfirm => 'تأكيد';

  @override
  String get tasmeeContinueLast => 'أكمل';

  @override
  String get tasmeeContinuousHint =>
      'اقرأ متصلا؛ تظهر كل كلمة في موضعها لحظة قراءتها';

  @override
  String get tasmeeDefaultsNote => 'القيم الافتراضية من الإعدادات › التسميع';

  @override
  String get tasmeeDeleteModel => 'حذف النموذج';

  @override
  String get tasmeeDeleteModelBody =>
      'يُحذف نموذج التسميع من الجهاز. تحتاج إلى تنزيله ثانية قبل التسميع القادم.';

  @override
  String get tasmeeDone => 'تم';

  @override
  String get tasmeeDownloadShort => 'نزّل النموذج';

  @override
  String tasmeeDownloadSize(String size) {
    return 'نزّل ($size م.ب)';
  }

  @override
  String tasmeeDurationWords(
    String minutes,
    String seconds,
    int n,
    String words,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$words كلمة',
      many: '$words كلمة',
      few: '$words كلمات',
      two: 'كلمتان',
      one: 'كلمة واحدة',
      zero: 'لا كلمات',
    );
    return 'المدة $minutes د $seconds ث · $_temp0';
  }

  @override
  String get tasmeeElapsed => 'المدة';

  @override
  String get tasmeeEnd => 'إنهاء';

  @override
  String get tasmeeFeedback => 'أثناء التسميع';

  @override
  String get tasmeeFinishing => 'أنهي التسميع…';

  @override
  String get tasmeeFromPage => 'من صفحة';

  @override
  String get tasmeeFromSurah => 'من سورة';

  @override
  String get tasmeeHelp => 'المساعدة';

  @override
  String get tasmeeHint => 'تلميح';

  @override
  String get tasmeeHistory => 'السجل';

  @override
  String get tasmeeKindHalfHizb => 'نصف حزب';

  @override
  String get tasmeeKindHizb => 'حزب';

  @override
  String get tasmeeKindJuz => 'جزء';

  @override
  String get tasmeeKindPages => 'صفحات';

  @override
  String get tasmeeKindQuarter => 'ربع حزب';

  @override
  String get tasmeeKindSurah => 'سورة';

  @override
  String get tasmeeKindThreeQuarters => '٣ أرباع حزب';

  @override
  String get tasmeeKindVerses => 'آيات';

  @override
  String tasmeeLastSession(String range, String accuracy) {
    return 'آخر تسميع: $range · $accuracy';
  }

  @override
  String get tasmeeLenient => 'متسامح';

  @override
  String get tasmeeLenientHint => 'يقبل فرقا أكبر في نطق الكلمة';

  @override
  String get tasmeeLess => 'أقل';

  @override
  String tasmeeListeningVerse(String ayah) {
    return 'الآية $ayah: أستمع إليك';
  }

  @override
  String get tasmeeMarkAndGoOn => 'تابع وعلّمه';

  @override
  String get tasmeeMedium => 'متوسط';

  @override
  String get tasmeeMediumHint => 'يتجاوز عن حرف واحد في الكلمة الطويلة';

  @override
  String get tasmeeMicOff => 'الميكروفون غير مسموح';

  @override
  String get tasmeeMicPrivacy =>
      'التسميع يسمع قراءتك على جهازك فقط. لا يُرسل الصوت ولا يُحفظ.';

  @override
  String tasmeeMistakes(String count) {
    return '$count أخطاء';
  }

  @override
  String get tasmeeModelChecking => 'جارٍ معرفة الحجم…';

  @override
  String get tasmeeModelDetails => 'المصدر والرخصة في «عن المصحف» › المصادر';

  @override
  String get tasmeeModelFailed => 'تعذر الاتصال. تحقق من الإنترنت وحاول ثانية.';

  @override
  String tasmeeModelInstalled(String version) {
    return 'النموذج منزّل (الإصدار $version)';
  }

  @override
  String get tasmeeModelMissing => 'نموذج التسميع غير منزّل';

  @override
  String get tasmeeModelOffline => 'يعمل بعدها بلا إنترنت';

  @override
  String tasmeeModelProgress(String done, String total) {
    return '$done من $total م.ب';
  }

  @override
  String get tasmeeModelRemove => 'تحذفه متى شئت من الإعدادات › التسميع';

  @override
  String tasmeeModelSize(String size) {
    return '$size م.ب · مرة واحدة';
  }

  @override
  String get tasmeeModelSizeUnknown => 'مرة واحدة';

  @override
  String tasmeeModelSpace(String size) {
    return 'المساحة المستخدمة: $size م.ب';
  }

  @override
  String get tasmeeModelTitle => 'نموذج التسميع';

  @override
  String get tasmeeModelUpdate => 'تحديث النموذج';

  @override
  String tasmeeModelUpdateAvailable(String size) {
    return 'تحديث لنموذج التسميع متاح ($size م.ب)';
  }

  @override
  String get tasmeeModelUpdateKeeps =>
      'يبقى النموذج الحالي يعمل حتى يكتمل تنزيل الجديد، ثم يُحذف';

  @override
  String get tasmeeModelUpdateTitle => 'تحديث نموذج التسميع';

  @override
  String get tasmeeModelVoiceStays => 'صوتك يبقى على جهازك، لا يُرسل ولا يُحفظ';

  @override
  String get tasmeeModelWifiNote =>
      'يُفضَّل التنزيل عبر Wi‑Fi؛ قد تُحسب بيانات الهاتف';

  @override
  String get tasmeeMore => 'أكثر';

  @override
  String get tasmeeNew => 'تسميع جديد';

  @override
  String get tasmeeNoAudioKept => 'يُحفظ آخر تسميع لتكمل منه. لا يُحفظ أي صوت.';

  @override
  String get tasmeeNoMistakes => 'بلا أخطاء';

  @override
  String get tasmeeNotNow => 'ليس الآن';

  @override
  String get tasmeeNothingToReview => 'أحسنت، لا آيات تحتاج مراجعة.';

  @override
  String get tasmeeNoticeDeviceBody => 'صوتك لا يُرسل إلى أي خادم ولا يُحفظ.';

  @override
  String get tasmeeNoticeDeviceTitle => 'يعمل على جهازك';

  @override
  String get tasmeeNoticeMishearBody =>
      'الكلمة التي يشك فيها تُعلَّم بنقاط خفيفة ولا تُحسب عليك.';

  @override
  String get tasmeeNoticeMishearTitle => 'قد يخطئ في السماع';

  @override
  String get tasmeeNoticeOk => 'فهمت';

  @override
  String get tasmeeNoticeStart => 'فهمت، ابدأ';

  @override
  String get tasmeeNoticeTajweedBody =>
      'ولا المخارج ولا المدود ولا الوقف والابتداء.';

  @override
  String get tasmeeNoticeTajweedTitle => 'لا يقيّم التجويد ولا أحكام الأداء';

  @override
  String get tasmeeNoticeTitle => 'التسميع يختبر حفظك، لا تجويدك';

  @override
  String get tasmeeNoticeWordsBody => 'هل قرأت ما في المصحف كلمة كلمة؟';

  @override
  String get tasmeeNoticeWordsTitle => 'يتحقق من الكلمات وترتيبها';

  @override
  String get tasmeeOnError => 'عند الخطأ';

  @override
  String get tasmeeOneMistake => 'خطأ واحد';

  @override
  String tasmeeOneTo(String max) {
    return 'من ١ إلى $max';
  }

  @override
  String get tasmeeOpenDeviceSettings => 'افتح إعدادات الجهاز';

  @override
  String get tasmeeOtherEdition =>
      'التسميع يتبع صفحات مصحف المدينة الجديد (١٤٤١)؛ في طبعتك تظهر الكلمات هنا متتابعة.';

  @override
  String get tasmeePause => 'إيقاف مؤقت';

  @override
  String get tasmeePaused => 'متوقف مؤقتا';

  @override
  String get tasmeeProgress => 'ما سُمّع من النطاق';

  @override
  String get tasmeeQuarterOfHizb => 'الربع';

  @override
  String get tasmeeRange => 'النطاق';

  @override
  String tasmeeRangeSummary(
    String from,
    String to,
    int verseTotal,
    String verses,
    int wordTotal,
    String words,
    String pages,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      verseTotal,
      locale: localeName,
      other: '$verses آية',
      many: '$verses آية',
      few: '$verses آيات',
      two: 'آيتان',
      one: 'آية واحدة',
      zero: 'لا آيات',
    );
    String _temp1 = intl.Intl.pluralLogic(
      wordTotal,
      locale: localeName,
      other: '$words كلمة',
      many: '$words كلمة',
      few: '$words كلمات',
      two: 'كلمتان',
      one: 'كلمة واحدة',
      zero: 'لا كلمات',
    );
    return 'من $from إلى $to · $_temp0 · $_temp1 · ص $pages';
  }

  @override
  String get tasmeeReReadWord => 'أعد قراءة الكلمة المعلّمة بالأحمر';

  @override
  String get tasmeeReciteAgain => 'سمّع هذه الآيات ثانية';

  @override
  String get tasmeeReciteVerse => 'سمّع الآية';

  @override
  String get tasmeeRedownload => 'إعادة تنزيل النموذج';

  @override
  String get tasmeeRedownloadBody => 'يُحذف النموذج الحالي ثم يُنزّل من جديد.';

  @override
  String get tasmeeRepeat => 'أعد';

  @override
  String get tasmeeResume => 'متابعة';

  @override
  String get tasmeeRetry => 'حاول ثانية';

  @override
  String tasmeeReviewRow(String ayah, String accuracy) {
    return 'الآية $ayah، الدقة $accuracy';
  }

  @override
  String tasmeeRingSemantics(String title, String note, String value) {
    return '$title، $note: $value';
  }

  @override
  String tasmeeSeconds(String count) {
    return '$count ث';
  }

  @override
  String tasmeeSessionTitle(String surah) {
    return 'تسميع · $surah';
  }

  @override
  String get tasmeeSettingsNote => 'الطريقة، السلوك عند الخطأ، النموذج';

  @override
  String get tasmeeSkipWord => 'تجاوزها';

  @override
  String get tasmeeStart => 'ابدأ';

  @override
  String get tasmeeStartReciting => 'ابدأ التسميع';

  @override
  String get tasmeeStopToCorrect => 'توقّف للتصحيح';

  @override
  String get tasmeeStopToCorrectHint => 'لا يتقدم حتى تقرأ الكلمة الصحيحة';

  @override
  String get tasmeeStrict => 'صارم';

  @override
  String get tasmeeStrictHint => 'الكلمة كما هي حرفا حرفا';

  @override
  String get tasmeeStrictness => 'حساسية المطابقة';

  @override
  String get tasmeeSummary => 'الملخص';

  @override
  String get tasmeeTestByTouch => 'اختبر حفظك باللمس بدلا من ذلك';

  @override
  String get tasmeeThisVerse => 'دقة الآية';

  @override
  String get tasmeeToPage => 'إلى صفحة';

  @override
  String get tasmeeToReview => 'آيات تحتاج مراجعة';

  @override
  String get tasmeeToSurah => 'إلى سورة';

  @override
  String get tasmeeToastDuration => 'مدة ظهور نتيجة الآية';

  @override
  String get tasmeeVerseByVerseHint => 'اضغط، اقرأ آية، ثم تظهر كاملة بنتيجتها';

  @override
  String get tasmeeVerseDone => 'انتهت الآية';

  @override
  String tasmeeVerseNumber(String ayah) {
    return 'الآية $ayah';
  }

  @override
  String tasmeeVerseOf(String n, String count) {
    return 'الآية $n من $count: اضغط وسمّعها';
  }

  @override
  String tasmeeVerseResult(String ayah, String accuracy, String detail) {
    return 'الآية $ayah · $accuracy · $detail';
  }

  @override
  String get tasmeeVersesHeading => 'الآيات';

  @override
  String tasmeeVersesLine(String from, String to, String mode) {
    return 'الآيات $from–$to · $mode';
  }

  @override
  String get tasmeeVibration => 'الاهتزاز عند الخطأ';

  @override
  String get tasmeeVibrationHint =>
      'اهتزاز خفيف حين تُعلَّم كلمة خطأ أو متجاوزة';

  @override
  String get tasmeeWholeSession => 'للتسميع كله';

  @override
  String get tasmeeWordCorrectedShort => 'صُحّحت';

  @override
  String get tasmeeWordHinted => 'بتلميح';

  @override
  String get tasmeeAllowMicHint =>
      'افتح إعدادات الجهاز، ثم اسمح لتبيان باستخدام الميكروفون.';

  @override
  String get tasmeeAutoUpdateModel => 'تحديث النموذج تلقائيًا على الواي فاي';

  @override
  String get tasmeeAutoUpdateModelHint =>
      'يُنزَّل الإصدار الأحدث في الخلفية ويبقى الحالي يعمل حتى يكتمل';

  @override
  String tasmeeModelUpdated(String version) {
    return 'تم تحديث نموذج التسميع إلى الإصدار $version';
  }

  @override
  String sourceInstalledVersion(String version) {
    return 'الإصدار المثبّت: $version';
  }

  @override
  String sourceAlsoCredited(String names) {
    return 'ويُنسب أيضًا إلى: $names';
  }

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navGroupReading => 'القراءة';

  @override
  String get navGroupListening => 'الاستماع';

  @override
  String get navGroupWird => 'الورد والحفظ';

  @override
  String get navGroupPrayer => 'الصلاة';

  @override
  String get navCollapse => 'طيّ الشريط الجانبي';

  @override
  String get navExpand => 'توسيع الشريط الجانبي';

  @override
  String get homeContinueHint => 'تابع من حيث توقفت';

  @override
  String get interfaceStyleTitle => 'شكل الواجهة';

  @override
  String get interfaceStyleHint =>
      'شكل الرئيسية والفهرس والإعدادات والنوافذ، ولا يغيّر شكل صفحة المصحف';

  @override
  String get interfaceStyleMakhtuta => 'مخطوطة';

  @override
  String get homeCardsTitle => 'كروت الرئيسية';

  @override
  String get homeCardsHint =>
      'لإخفاء الكرت من الرئيسية فقط، ولا يؤثر في التنبيهات ولا الإشعارات';

  @override
  String get homeCardSuggestions => 'الاقتراحات';

  @override
  String get homeCardPlans => 'الخطة والخريطة والرحلة';

  @override
  String get homeCardWird => 'ورد اليوم';

  @override
  String get homeCardHifz => 'مسيرة الحفظ';

  @override
  String get homeCardNextPrayer => 'الصلاة القادمة';

  @override
  String get homeCardPrayed => 'سؤال هل صليت؟';

  @override
  String get interfaceStyleHandasi => 'هندسي';

  @override
  String get interfaceStyleLayli => 'ليلي ذهبي';

  @override
  String get settingsGroupAppearance => 'المظهر';

  @override
  String get settingsGroupListening => 'الاستماع والتسميع';

  @override
  String get settingsGroupData => 'البيانات والخصوصية';

  @override
  String get progressSaved => 'حُفظت النتيجة';

  @override
  String progressNewlyMastered(String count) {
    return 'أُتقنت آيات جديدة: $count';
  }

  @override
  String progressStillMastered(String count) {
    return 'متقن: $count';
  }

  @override
  String progressToReview(String count) {
    return 'تحتاج مراجعة: $count';
  }

  @override
  String get hifzTabToday => 'اليوم';

  @override
  String get hifzTabProgress => 'التقدّم';

  @override
  String get hifzTabHistory => 'السجل';

  @override
  String get hifzTabHardWords => 'الكلمات الصعبة';

  @override
  String get hifzTabGoals => 'الأهداف';

  @override
  String get hifzJourney => 'مسيرة الحفظ';

  @override
  String hifzJourneyLine(int n, String memorized, String mastered) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$memorized آية',
      many: '$memorized آية',
      few: '$memorized آيات',
      two: 'آيتان',
      one: 'آية واحدة',
      zero: 'لا آيات',
    );
    return 'محفوظ $_temp0، منها $mastered متقنة';
  }

  @override
  String get hifzJourneyEmpty => 'سمّع ما تحفظ فيُحفظ هنا تقدّمك.';

  @override
  String get progressOverall => 'في المجمل';

  @override
  String get progressJuzCount => 'أجزاء';

  @override
  String get progressPagesCount => 'صفحات';

  @override
  String get progressVersesCount => 'آيات';

  @override
  String get progressMemorized => 'محفوظ';

  @override
  String get progressMastered => 'متقن';

  @override
  String get progressNeedsReview => 'يحتاج مراجعة';

  @override
  String get progressAccuracy30 => 'متوسط الدقة في آخر ٣٠ يوما';

  @override
  String get progressBySurah => 'حسب السورة';

  @override
  String get progressByJuz => 'حسب الجزء';

  @override
  String progressLastRecited(String date) {
    return 'آخر تسميع $date';
  }

  @override
  String get progressNotRecited => 'لم يُسمَّع بعد';

  @override
  String progressShares(String memorized, String mastered) {
    return 'محفوظ $memorized · متقن $mastered';
  }

  @override
  String progressAccuracy(String value) {
    return 'الدقة $value';
  }

  @override
  String progressSuggestRecite(String count) {
    return 'آيات محفوظة لم تُسمَّع بعد: $count. سمّعها لتصير متقنة.';
  }

  @override
  String get progressMasteryRule =>
      'الآية تصير «متقنة» إذا سمّعتها بدقة ٩٠٪ أو أكثر.';

  @override
  String get progressEmpty =>
      'لم تعلّم حفظ شيء بعد. علّم ما تحفظ في الخريطة، أو سمّع.';

  @override
  String get progressOpenMap => 'افتح الخريطة';

  @override
  String get historyEmpty =>
      'لا تسميع محفوظ بعد. كل جلسة تسميع تُحفظ هنا وحدها، نتيجتها فقط دون صوت.';

  @override
  String get recitationVoice => 'بالصوت';

  @override
  String get recitationTouch => 'باللمس';

  @override
  String get recitationTest => 'اختبار الحفظ';

  @override
  String historyVerses(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count آية',
      many: '$count آية',
      few: '$count آيات',
      two: 'آيتان',
      one: 'آية واحدة',
      zero: 'لا آيات',
    );
    return '$_temp0';
  }

  @override
  String get sessionSummary => 'ملخّص الجلسة';

  @override
  String get sessionDelete => 'احذف من السجل';

  @override
  String sessionSensitivity(String level) {
    return 'حساسية المطابقة: $level';
  }

  @override
  String get sessionSlips => 'مواضع الخطأ';

  @override
  String get hardWordsEmpty =>
      'لا كلمات صعبة بعد. الكلمة التي تخطئ فيها أو تتخطاها أكثر من مرة تظهر هنا.';

  @override
  String hardWordsCount(int n, String count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count مرة',
      many: '$count مرة',
      few: '$count مرات',
      two: 'مرتان',
      one: 'مرة واحدة',
      zero: 'لا مرات',
    );
    return '$_temp0 · آخرها $date';
  }

  @override
  String get hardWordsHint => 'آيات هذه الكلمات تأتي أولا في المراجعة.';

  @override
  String get goalsEmpty => 'لا أهداف بعد. اختر هدفا جاهزا أو اصنع هدفك.';

  @override
  String get goalNew => 'هدف جديد';

  @override
  String get goalTemplateAmma => 'جزء عمّ في شهرين';

  @override
  String get goalTemplatePageDaily => 'صفحة يوميا';

  @override
  String get goalTemplateHizbWeekly => 'مراجعة حزب كل أسبوع';

  @override
  String get goalTemplateFixSurah => 'تثبيت سورة';

  @override
  String get goalOpen => 'هدف مفتوح';

  @override
  String get goalOpenHint => 'تختار النطاق والمدة والوحدة';

  @override
  String get goalFromSurah => 'من سورة';

  @override
  String get goalToSurah => 'إلى سورة';

  @override
  String get goalSurah => 'السورة';

  @override
  String get goalHizb => 'الحزب';

  @override
  String goalDays(int n, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: 'لا أيام',
    );
    return 'المدة: $_temp0';
  }

  @override
  String get goalUnit => 'الوحدة';

  @override
  String get goalCreate => 'أنشئ الهدف';

  @override
  String get goalTodayWird => 'ورد اليوم';

  @override
  String get goalMemorize => 'احفظ';

  @override
  String get goalReview => 'راجع';

  @override
  String goalReviewDue(String count) {
    return 'وحدات مستحقة للمراجعة: $count';
  }

  @override
  String goalReviewHard(String count) {
    return 'آيات فيها كلمات صعبة: $count';
  }

  @override
  String get goalNothingToday => 'لا ورد اليوم.';

  @override
  String goalMasteredShare(String value) {
    return 'متقن $value';
  }

  @override
  String goalLeft(int n, String pages) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تبقّى $pages صفحة',
      many: 'تبقّى $pages صفحة',
      few: 'تبقّت $pages صفحات',
      two: 'تبقّت صفحتان',
      one: 'تبقّت صفحة واحدة',
      zero: 'لم تبقَ صفحات',
    );
    return '$_temp0';
  }

  @override
  String goalUntil(String date) {
    return 'حتى $date';
  }

  @override
  String goalBehind(int n, String pages) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$pages صفحة',
      many: '$pages صفحة',
      few: '$pages صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
      zero: 'لا شيء',
    );
    return 'تبقّى من الأيام الماضية $_temp0';
  }

  @override
  String get goalCatchUp => 'عوّض على أيام';

  @override
  String get goalExtend => 'مد الموعد';

  @override
  String get goalPause => 'أوقف مؤقتا';

  @override
  String get goalResume => 'استأنف';

  @override
  String get goalDelete => 'احذف الهدف';

  @override
  String get goalReminder => 'تذكير يومي';

  @override
  String goalReminderAt(String time) {
    return 'تذكير $time';
  }

  @override
  String get goalReminderOff => 'أوقف التذكير';

  @override
  String get goalPaused => 'متوقف';

  @override
  String get goalComplete => 'اكتمل الهدف، بارك الله فيك.';

  @override
  String get goalCountedByMastery =>
      'يُحسب التقدّم بالتسميع المتقن، لا بالتعليم باليد.';

  @override
  String get goalReminderTitle => 'ورد الحفظ';

  @override
  String goalReminderBody(String from, String to) {
    return 'احفظ: الصفحات $from–$to';
  }

  @override
  String get goalRecite => 'سمّع';

  @override
  String get hifzMapShowMastery => 'الإتقان';

  @override
  String get hifzMapShowStrength => 'القوة';

  @override
  String get whatsNewHifzProgress => 'مسيرة الحفظ';

  @override
  String onbStepOf(String step, String total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get onbSkipAll => 'تخطَّ الكل';

  @override
  String get onbSkip => 'تخطَّ';

  @override
  String get onbInterfaceTitle => 'اختر شكل الواجهة وإضاءتها';

  @override
  String get onbPageTurnTitle => 'اختر كيف تُقلب صفحات المصحف';

  @override
  String get onbPageTitle => 'اختر شكل صفحة المصحف';

  @override
  String get onbReciterTitle => 'اسمع المصحف بصوت من تحب';

  @override
  String onbReciterSuggest(String name) {
    return 'نزّل المصحف كاملًا بصوت الشيخ $name';
  }

  @override
  String onbReciterSize(String size) {
    return 'نحو $size ميجا · يكمل في الخلفية وأنت تتابع';
  }

  @override
  String get onbReciterOther => 'اختر شيخًا آخر';

  @override
  String get onbReciterOnline =>
      'يمكنك الاستماع إلى أي قارئ عبر الإنترنت دون تحميل';

  @override
  String onbDownloadingBg(String done, String total) {
    return 'يُنزَّل في الخلفية: $done من $total';
  }

  @override
  String get onbPrayerTitle => 'مواقيت الصلاة والأذان';

  @override
  String get onbPrayerOn => 'تنبيهات الصلاة مفعّلة';

  @override
  String get onbAdhkarTitle => 'أذكار الصباح والمساء';

  @override
  String get onbAdhkarBody =>
      'ذكِّرك تبيان بأذكار الصباح والمساء في وقتهما، وبتكرار «الصلاة على النبي» بصوت الشيخ الذي تختاره.';

  @override
  String get onbAdhkarMorning => 'تذكير بأذكار الصباح';

  @override
  String get onbAdhkarEvening => 'تذكير بأذكار المساء';

  @override
  String get onbAdhkarSalawat => 'تذكير بتكرار «الصلاة على النبي»';

  @override
  String get onbAdhkarEnable => 'فعّل التذكيرات';

  @override
  String get onbAdhkarOn => 'تذكيرات الأذكار مفعّلة';

  @override
  String get onbAdhkarSettings => 'تعديل المواعيد من الإعدادات';

  @override
  String get onbTasmeeTitle => 'التسميع بصوتك';

  @override
  String get onbTasmeeBody =>
      'يستمع تبيان لتلاوتك وينبّهك عند الخطأ، على جهازك ومن غير إنترنت. يحتاج نموذج تعرّف على الصوت يُنزَّل مرة واحدة.';

  @override
  String get onbTasmeeDownload => 'نزّل النموذج';

  @override
  String onbTasmeeDownloading(String percent) {
    return 'يُنزَّل النموذج في الخلفية: $percent٪';
  }

  @override
  String get onbTasmeeReady => 'نموذج التسميع جاهز';

  @override
  String get onbTasmeeFailed =>
      'تعذّر التنزيل. يمكنك تنزيله لاحقًا من الإعدادات › الحفظ والتسميع.';

  @override
  String get onbStart => 'ابدأ القراءة';

  @override
  String get settingsSectionAppearance => 'المظهر';

  @override
  String get settingsSectionAppearanceHint => 'الواجهة، الإضاءة، اللغة، الخط';

  @override
  String get settingsSectionMushaf => 'المصحف';

  @override
  String get settingsSectionMushafHint =>
      'الطبعة، شكل الصفحة، التجويد، التركيز';

  @override
  String get settingsSectionListening => 'الاستماع';

  @override
  String get settingsSectionListeningHint => 'القرّاء، المشغّل، مؤقت السجدة';

  @override
  String get settingsSectionHifz => 'الحفظ والتسميع';

  @override
  String get settingsSectionHifzHint => 'الحفظ، التسميع، نموذج الصوت';

  @override
  String get settingsSectionKhatma => 'الختمة والتذكيرات';

  @override
  String get settingsSectionKhatmaHint => 'الخطط، التذكيرات، الورد';

  @override
  String get settingsSectionStorage => 'التخزين والنسخ الاحتياطي';

  @override
  String get settingsSectionStorageHint => 'المساحة، النسخ، الاستعادة';

  @override
  String get settingsSectionAssistant => 'المساعد';

  @override
  String get settingsSectionAssistantHint =>
      'المساعدة في استخدام التطبيق والمصحف';

  @override
  String get settingsSectionAbout => 'عن تبيان';

  @override
  String get settingsSectionAboutHint => 'الجديد، المصادر، الإصدار';

  @override
  String get settingsSearchHint => 'ابحث في الإعدادات';

  @override
  String get settingsSearchEmpty => 'لا إعداد بهذا الاسم. جرّب كلمة أخرى.';

  @override
  String get settingsKhatmaPlans => 'خطط الختمة وتذكيراتها';

  @override
  String get settingsWirdIndicator => 'مؤشر الورد فوق المصحف';

  @override
  String get settingsCountListening => 'احتساب الاستماع من الورد';

  @override
  String get emptyOpenMushaf => 'افتح المصحف حيث توقفت';

  @override
  String get journalAddNote => 'أضف ملاحظة';

  @override
  String get tasbihStart => 'ابدأ التسبيح';

  @override
  String get zeroLabel => 'صفر';

  @override
  String get settingsHifzOpen => 'افتح الحفظ';

  @override
  String get tasmeeSettingsTitle => 'إعدادات التسميع';

  @override
  String get settingsHifzGoals => 'أهداف الحفظ وتذكيراتها';

  @override
  String get digitsFontTitle => 'خط الأرقام في الواجهة (Tibyan Digits)';

  @override
  String get digitsFontNote =>
      'أرقام الواجهة كلها بخط واحد واضح: مقتطع من IBM Plex Sans Arabic (حقوقه لشركة IBM، 2017) يضم الأرقام وحدها، وسُمّي باسم جديد لأن «Plex» اسم محجوز. الرخصة: رخصة الخطوط المفتوحة SIL OFL 1.1، وهي تبيح الاقتطاع والتعديل بشرط تغيير الاسم وبقاء الرخصة نفسها.';

  @override
  String get reportProblemTitle => 'الإبلاغ عن مشكلة';

  @override
  String get reportProblemHint => 'أرسل لنا عطلا أو مشكلة أو اقتراحا';

  @override
  String get reportType => 'نوع البلاغ';

  @override
  String get reportTypeBug => 'عطل';

  @override
  String get reportTypeProblem => 'مشكلة';

  @override
  String get reportTypeSuggestion => 'تحسين مقترح';

  @override
  String get reportTypeOther => 'أخرى';

  @override
  String get reportDescription => 'الوصف';

  @override
  String get reportDescriptionHint => 'اكتب ما حدث، وأين، وما توقعت أن يحدث';

  @override
  String get reportDescriptionShort => 'اكتب خمسة أحرف على الأقل';

  @override
  String get reportPhone => 'رقم الهاتف (اختياري)';

  @override
  String get reportPhoneInvalid => 'رقم الهاتف غير صحيح';

  @override
  String get reportEmail => 'البريد الإلكتروني (اختياري)';

  @override
  String get reportEmailInvalid => 'البريد الإلكتروني غير صحيح';

  @override
  String get reportContactNote =>
      'الهاتف والبريد اختياريان، نستخدمهما للرد عليك فقط، ويُحذفان من جهازك بعد إرسال البلاغ.';

  @override
  String get reportDeviceTitle => 'يُرفق مع البلاغ';

  @override
  String reportDeviceVersion(String version) {
    return 'إصدار التطبيق: $version';
  }

  @override
  String reportDeviceSystem(String platform, String os) {
    return 'النظام: $platform $os';
  }

  @override
  String get reportSend => 'إرسال البلاغ';

  @override
  String get reportSent => 'وصل بلاغك، شكرا لك.';

  @override
  String get reportQueued =>
      'لا اتصال الآن. حُفظ البلاغ وسيُرسل وحده حين يعود الاتصال.';

  @override
  String get reportFailed => 'تعذّر إرسال البلاغ. راجع ما كتبت وحاول مرة أخرى.';

  @override
  String get reportRateLimited => 'أرسلت بلاغات كثيرة للتو. حاول بعد قليل.';

  @override
  String reportPendingCount(int n) {
    return 'بلاغات تنتظر الإرسال: $n';
  }

  @override
  String get helpGroupUsage => 'استخدام التطبيق';

  @override
  String get helpGroupMarks => 'التجويد والضبط';

  @override
  String get helpGroupFaq => 'أسئلة شائعة وحلول';

  @override
  String get onbTasmeeChecking => 'نتحقق من حجم النموذج…';

  @override
  String get onbTasmeeManifestFailed =>
      'تعذّر جلب معلومات النموذج. تأكد من اتصالك بالإنترنت ثم أعد المحاولة.';

  @override
  String get onbTasmeeUnsupported =>
      'التسميع بالصوت غير متاح على هذا الجهاز بعد. يمكنك المتابعة واستخدام بقية التطبيق.';

  @override
  String get menuGo => 'انتقال';

  @override
  String get menuPlayback => 'التلاوة';

  @override
  String get menuView => 'عرض';

  @override
  String get menuWindow => 'نافذة';

  @override
  String get menuHelp => 'مساعدة';

  @override
  String get aboutApp => 'عن تبيان';

  @override
  String get playPause => 'تشغيل أو إيقاف مؤقت';

  @override
  String get verseOfDayTitle => 'آية اليوم';

  @override
  String get widgetsTitle => 'الودجات';

  @override
  String get widgetVerseHint => 'آية من القرآن كل يوم، تفتحها في المصحف بلمسة';

  @override
  String get widgetKhatmaHint => 'ورد اليوم من الختمة وأول آية فيه';

  @override
  String get widgetActionsTitle => 'تبيان: اختصارات';

  @override
  String get widgetActionsHint =>
      'متابعة القراءة، الاستماع، البحث، وتسجيل ورد اليوم';

  @override
  String get widgetPrayerHint =>
      'الصلاة القادمة ووقتها والعدّ التنازلي لها، تفتح مواقيت الصلاة بلمسة';

  @override
  String get widgetTasbihHint => 'عدّاد التسبيح، وتفتح المسبحة بلمسة';

  @override
  String get widgetAdd => 'إضافة';

  @override
  String get widgetHowToIos =>
      'للإضافة: اضغط مطولًا على الشاشة الرئيسية، ثم «+»، وابحث عن «تبيان».';

  @override
  String get widgetHowToMac =>
      'للإضافة: انقر بزر الفأرة الأيمن على سطح المكتب، ثم «تعديل الأدوات»، وابحث عن «تبيان».';

  @override
  String get widgetHowToAndroid =>
      'للإضافة: اضغط مطولًا على الشاشة الرئيسية، ثم «الأدوات»، واختر «تبيان».';

  @override
  String get widgetRefresh => 'تحديث الودجات الآن';

  @override
  String get widgetRefreshed => 'حُدّثت الودجات';

  @override
  String playSurahNamed(String surah) {
    return 'استمع إلى سورة $surah';
  }

  @override
  String get listenNowPlaying => 'تُتلى الآن';

  @override
  String get listenChooseReciter => 'اختر القارئ';

  @override
  String get listenSurahs => 'السور';

  @override
  String get listenOtherRiwayaNote =>
      'لا يتابعها المصحف المفتوح لاختلاف ترقيم الآيات، ولا تُحتسب في الختمة.';

  @override
  String get sectionTasbih => 'المسبحة';

  @override
  String get tasbihTitle => 'المسبحة';

  @override
  String tasbihTileToday(String count) {
    return 'اليوم $count';
  }

  @override
  String get tasbihTileStart => 'ابدأ العدّ';

  @override
  String get tasbihCountAction => 'عد';

  @override
  String tasbihCountOf(String count, String target) {
    return '$count من $target';
  }

  @override
  String tasbihRounds(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count دورة',
      many: '$count دورة',
      few: '$count دورات',
      two: 'دورتان',
      one: 'دورة واحدة',
      zero: 'لا دورات',
    );
    return '$_temp0';
  }

  @override
  String tasbihRoundLabel(String count) {
    return 'الدورة $count';
  }

  @override
  String tasbihRoundClosed(String count) {
    return 'اكتملت الدورة $count';
  }

  @override
  String tasbihTimes(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count مرة',
      many: '$count مرة',
      few: '$count مرات',
      two: 'مرتان',
      one: 'مرة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get tasbihTarget => 'الهدف';

  @override
  String get tasbihNoTarget => 'بلا هدف';

  @override
  String get tasbihTargetMore => 'زيادة الهدف';

  @override
  String get tasbihTargetLess => 'إنقاص الهدف';

  @override
  String get tasbihReset => 'ابدأ الدورة من جديد';

  @override
  String get tasbihChooseDhikr => 'اختر الذكر';

  @override
  String get tasbihAppAdhkar => 'من المصدر';

  @override
  String get tasbihMyAdhkar => 'أذكاري';

  @override
  String get tasbihMine => 'من إضافتك';

  @override
  String get tasbihAddDhikr => 'أضف ذكرًا خاصًا بك';

  @override
  String get tasbihEditDhikr => 'تعديل الذكر';

  @override
  String get tasbihDeleteDhikr => 'حذف الذكر';

  @override
  String get tasbihDhikrText => 'النص';

  @override
  String get tasbihDhikrTextHint => 'اكتب الذكر كما تحب أن تراه';

  @override
  String get tasbihDhikrReference => 'المرجع (اختياري)';

  @override
  String get tasbihMineNote => 'يظهر بعلامة «من إضافتك» ولا يُنسب لأي مصدر.';

  @override
  String get tasbihSave => 'احفظ الذكر';

  @override
  String tasbihSourceLine(String source, String license) {
    return 'المصدر: $source، برخصة $license';
  }

  @override
  String get tasbihEmpty => 'لا أذكار بعد. أضف ذكرًا خاصًا بك لتبدأ.';

  @override
  String get tasbihLog => 'سجل الأيام';

  @override
  String get tasbihLogHint => 'مجموع كل ذكر في يومه، لآخر ثلاثين يومًا.';

  @override
  String get tasbihLogEmpty => 'لم تعدّ شيئًا بعد.';

  @override
  String get tasbihToday => 'اليوم';

  @override
  String get tasbihYesterday => 'أمس';

  @override
  String get tasbihDeletedDhikr => 'ذكر محذوف';

  @override
  String get tasbihDragHint => 'اسحب الحبة لأسفل، أو اضغط';

  @override
  String get tasbihDragHintReal => 'اضغط أو اسحب للعدّ';

  @override
  String get tasbihScreenHint => 'اضغط في أي مكان للعدّ، واسحب لأسفل للخروج';

  @override
  String get tasbihLcdHint => 'اضغط مطولًا على R لتصفير الدورة';

  @override
  String get settingsSectionTasbih => 'المسبحة';

  @override
  String get settingsSectionTasbihHint => 'الشكل والخامة والاهتزاز والصوت';

  @override
  String get tasbihStyle => 'شكل المسبحة';

  @override
  String get tasbihStyleMisbaha => 'مسبحة ثلاثية الأبعاد';

  @override
  String get tasbihStyleButton => 'زر كبير';

  @override
  String get tasbihStyleLcd => 'عداد إلكتروني';

  @override
  String get tasbihStyleScreen => 'الشاشة كلها';

  @override
  String get tasbihSuggestedElderly => 'مقترح لوضع كبار السن';

  @override
  String get tasbihRender => 'طريقة رسم الحبات';

  @override
  String get tasbihRenderSuggested => 'إيحاء ثلاثي الأبعاد';

  @override
  String get tasbihRenderSuggestedHint => 'حبات مظللة، خفيفة على كل الأجهزة';

  @override
  String get tasbihRenderReal => 'ثلاثي الأبعاد حقيقي';

  @override
  String get tasbihRenderRealHint => 'كرات في فراغ ثلاثي بمنظور وإضاءة';

  @override
  String get tasbihMaterial => 'خامة الحبات';

  @override
  String get tasbihMaterialAmber => 'كهرمان';

  @override
  String get tasbihMaterialWood => 'خشب';

  @override
  String get tasbihMaterialPearl => 'لؤلؤ';

  @override
  String get tasbihMaterialRosewood => 'خشب الورد';

  @override
  String get tasbihMaterialTurquoise => 'فيروز';

  @override
  String get tasbihMaterialYusr => 'يُسر';

  @override
  String get tasbihHaptics => 'اهتزاز خفيف مع كل عدّة';

  @override
  String get tasbihHapticsHint => 'واهتزازة أقوى عند تمام الدورة';

  @override
  String get tasbihSound => 'صوت نقرة الحبة';

  @override
  String get tasbihKeepScreenOn => 'إبقاء الشاشة مضاءة في المسبحة';

  @override
  String get tasbihVolumeKeys => 'العدّ بأزرار الصوت';

  @override
  String get tasbihVolumeKeysHint =>
      'والمسبحة مفتوحة، كل ضغطة تعدّ ولا يتغير الصوت';

  @override
  String get tasbihSourcesTitle => 'مصدر أذكار المسبحة';

  @override
  String get tasbihOpen => 'فتح المسبحة';

  @override
  String get tasbihClickNote =>
      'صوت نقرة الحبة مُولَّد برمجيًا داخل المشروع، وهو برخصة CC0.';

  @override
  String tasbihStageLine(String stage, String stages, String count, String of) {
    return '$stage/$stages · $count/$of';
  }

  @override
  String tasbihStageAnnounce(String stage, String stages) {
    return 'المرحلة $stage من $stages';
  }

  @override
  String get tasbihStagesFixed => 'الهدف من مراحل الذكر';

  @override
  String get fasilStyleLabel => 'شكل الفاصلة';

  @override
  String get fasilStyleHint => 'كيف تظهر فواصلك المسمّاة على الصفحة';

  @override
  String get fasilStyleTint => 'صفحة ملوّنة';

  @override
  String get fasilStyleTintHint => 'تتلوّن الآية بلون الفاصلة، أخفّ الأشكال';

  @override
  String get fasilStyleRibbon => 'شريطة قماش';

  @override
  String get fasilStyleRibbonHint => 'شريطة تتدلّى على الصفحة كالمصحف المطبوع';

  @override
  String get fasilStyleTab => 'لسان مقوّى';

  @override
  String get fasilStyleTabHint => 'بطاقة بقبّة مزخرفة تطلّ من أعلى الصفحة';

  @override
  String get fasilChooserTitle => 'اختر شكل فواصلك';

  @override
  String get fasilChooserHint => 'يمكنك تغييره في أي وقت من الإعدادات › المصحف';

  @override
  String get fasilPlaceLabel => 'مكانها على الصفحة';

  @override
  String get fasilPlaceTop => 'الحافة العليا';

  @override
  String get fasilPlaceSide => 'الحافة الجانبية';

  @override
  String get fasilMaterialLabel => 'الخامة';

  @override
  String get fasilSilk => 'حرير';

  @override
  String get fasilLinen => 'كتّان';

  @override
  String get fasilVelvet => 'قطيفة';

  @override
  String get fasilTassel => 'شُرّابة في طرف الشريطة';

  @override
  String get fasilSuggestHifz => 'حفظ';

  @override
  String get fasilSuggestTilawa => 'تلاوة';

  @override
  String get fasilSuggestReview => 'مراجعة';

  @override
  String get fasilRename => 'إعادة تسمية';

  @override
  String get fasilColor => 'اللون';

  @override
  String get fasilMoveHere => 'نقل إلى الصفحة الحالية';

  @override
  String get fasilDeleted => 'حُذفت الفاصلة';

  @override
  String get fasilUndo => 'تراجع';

  @override
  String get fasilPreview => 'معاينة';

  @override
  String fasilDeleteConfirm(String name) {
    return 'حذف الفاصلة «$name»؟';
  }

  @override
  String fasilOnPage(String name, String page) {
    return 'فاصلة $name، الصفحة $page';
  }

  @override
  String get memorizeMode => 'وضع الحفظ';

  @override
  String get memorizeVerses => 'احفظ هذه الآيات';

  @override
  String get memorizeStart => 'الحفظ بإخفاء الكلمات';

  @override
  String get memorizeStyleTitle => 'طريقة الإخفاء';

  @override
  String get memorizeStyleAll => 'إخفاء كل الكلمات';

  @override
  String get memorizeStyleFirstLetter => 'إظهار أول حرف من كل آية';

  @override
  String get memorizeStyleFirstWord => 'إظهار أول كلمة من كل آية';

  @override
  String get memorizeStyleAlternate => 'إخفاء كلمة وإظهار كلمة';

  @override
  String get memorizeStyleProgressive => 'إخفاء متدرج مع كل تكرار';

  @override
  String get memorizeRevealVerse => 'اكشف الآية';

  @override
  String get memorizeRevealAll => 'اكشف الكل';

  @override
  String get memorizeHideAll => 'أخفِ الكل';

  @override
  String get memorizeRepeat => 'كرّر';

  @override
  String get memorizeMastered => 'أتقنتها';

  @override
  String get memorizeMissed => 'أخطأت';

  @override
  String get memorizeClose => 'إنهاء الحفظ';

  @override
  String get memorizeHint =>
      'المس كلمة لكشفها، أو اضغط مطولًا واسحب لكشف عدة كلمات.';

  @override
  String get memorizeProgressiveHint =>
      'اقرأ الصفحة، ثم اضغط «كرّر» ليُخفى المزيد.';

  @override
  String memorizeLevel(String level, String total) {
    return 'المرحلة $level من $total';
  }

  @override
  String get memorizeByVoice => 'الكشف بالتسميع';

  @override
  String get memorizeByVoiceHint => 'تظهر الكلمات كلما قرأتها بصوتك.';

  @override
  String get memorizeVoiceNeedsModel =>
      'حمّل نموذج التسميع من إعدادات التسميع لتكشف الكلمات بصوتك.';

  @override
  String get memorizeVoiceEdition => 'الكشف بالتسميع متاح في طبعات رواية حفص.';

  @override
  String get memorizeListening => 'يستمع…';

  @override
  String get memorizeNoWords =>
      'لا تتوفر مواضع الكلمات في هذه الصفحة من هذه الطبعة، فتُخفى الآيات كاملة وتُكشف آيةً آية.';

  @override
  String get memorizeSomeVerses =>
      'بعض الآيات بلا مواضع للكلمات في هذه الطبعة، فتُخفى كاملة.';

  @override
  String get memorizeOutOfScope => 'الآيات المختارة ليست في هذه الصفحة.';

  @override
  String get gkTitle => 'ختمة جماعية';

  @override
  String get gkSubtitle => 'وزّع الأجزاء على أهلك وأصحابك برابط، بلا حساب.';

  @override
  String get gkCreate => 'إنشاء ختمة جماعية';

  @override
  String get gkJoin => 'الانضمام برابط';

  @override
  String get gkMine => 'ختماتي الجماعية';

  @override
  String get gkNone => 'لم تنضمّ إلى ختمة جماعية بعد.';

  @override
  String get gkKhatmaName => 'اسم الختمة (اختياري)';

  @override
  String get gkOrganizerName => 'اسمك منظّمًا (اختياري)';

  @override
  String get gkUnitJuz => '٣٠ جزءًا';

  @override
  String get gkUnitHizb => '٦٠ حزبًا';

  @override
  String get gkTargetDate => 'موعد الختم (اختياري)';

  @override
  String get gkNoDate => 'بلا موعد';

  @override
  String get gkCreateAction => 'إنشاء';

  @override
  String get gkLinkHint => 'الصق رابط الختمة';

  @override
  String get gkLinkInvalid => 'هذا ليس رابط ختمة جماعية.';

  @override
  String get gkOpen => 'فتح';

  @override
  String gkProgress(int taken, int done, int total) {
    return 'محجوز $taken من $total · تمّ $done';
  }

  @override
  String gkJuzN(int n) {
    return 'الجزء $n';
  }

  @override
  String gkHizbN(int n) {
    return 'الحزب $n';
  }

  @override
  String get gkOpenPart => 'متاح';

  @override
  String get gkTakenPart => 'محجوز';

  @override
  String get gkDonePart => 'تمّ';

  @override
  String get gkClaim => 'احجز';

  @override
  String get gkYourName => 'اسمك كما سيظهر للمشاركين';

  @override
  String get gkMarkDone => 'تمّت قراءته';

  @override
  String get gkUndoDone => 'لم أُتمّه بعد';

  @override
  String get gkRelease => 'تراجع عن الحجز';

  @override
  String get gkReleaseOther => 'تحرير الجزء';

  @override
  String get gkShare => 'مشاركة الرابط';

  @override
  String gkShareText(String title, String link) {
    return 'شارك معنا في «$title»: اختر جزءًا واكتب اسمك.\n$link';
  }

  @override
  String get gkRename => 'إعادة التسمية';

  @override
  String get gkDelete => 'حذف الختمة';

  @override
  String get gkDeleteConfirm => 'ستُحذف الختمة عند جميع المشاركين.';

  @override
  String get gkForget => 'إزالة من قائمتي';

  @override
  String get gkCancel => 'إلغاء';

  @override
  String get gkSave => 'حفظ';

  @override
  String get gkOfflineCached => 'لا اتصال بالإنترنت. هذه آخر حالة محفوظة.';

  @override
  String get gkErrOffline => 'تعذّر الاتصال. حاول مرة أخرى.';

  @override
  String get gkErrNotFound => 'هذه الختمة غير موجودة؛ ربما حُذفت.';

  @override
  String get gkErrTaken => 'سبقك أحد إلى هذا الجزء.';

  @override
  String get gkErrForbidden => 'لا يمكنك تعديل هذا الجزء من هذا الجهاز.';

  @override
  String get gkErrBusy => 'محاولات كثيرة، حاول بعد قليل.';

  @override
  String get gkErrInvalid => 'تحقّق ممّا كتبت.';

  @override
  String gkOrganizer(String name) {
    return 'ينظّمها $name';
  }

  @override
  String gkTarget(String date) {
    return 'الموعد $date';
  }

  @override
  String get gkYou => 'أنت';

  @override
  String get gkCompleted => 'اكتملت الختمة.';

  @override
  String get gkRemind => 'ذكّرني بجزئي';

  @override
  String gkReminderSet(String date) {
    return 'تذكير: $date';
  }

  @override
  String get gkReminderCancel => 'إلغاء التذكير';

  @override
  String gkReminderBody(String part) {
    return 'حان وقت قراءة $part في الختمة الجماعية.';
  }

  @override
  String get gkPrivacyNote =>
      'يحفظ خادم تبيان اسم الختمة والأسماء المكتوبة وحالة الأجزاء فقط، ويحذفها تلقائيًا بعد انتهاء الختمة.';

  @override
  String get settingsSectionAccessibility => 'إمكانية الوصول';

  @override
  String get settingsSectionAccessibilityHint => 'تقليل الحركة، قارئ الشاشة';

  @override
  String get reduceMotionLabel => 'تقليل الحركة';

  @override
  String get reduceMotionHint =>
      'يتبع إعداد الجهاز تلقائيًا، ويمكنك تفعيله هنا دائمًا: انتقالات بلا انزلاق وحركات أقل';

  @override
  String get announceVerseNumberLabel => 'قراءة رقم الآية مع نصها';

  @override
  String get announceVerseNumberHint =>
      'في قارئ الشاشة: اسم السورة ورقم الآية قبل نص الآية';

  @override
  String get systemAccessibilitySettings => 'إعدادات إمكانية الوصول في الجهاز';

  @override
  String get systemAccessibilitySettingsHint =>
      'حجم الخط، قارئ الشاشة، تقليل الحركة على مستوى الجهاز';

  @override
  String get systemSettingsUnavailable => 'تعذّر فتح إعدادات الجهاز';

  @override
  String get weeklyReportTitle => 'التقرير الأسبوعي';

  @override
  String get weeklyReportHint => 'ملخص هادئ لقراءتك وحفظك في سبعة أيام';

  @override
  String weeklyRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get weeklyThisWeek => 'آخر سبعة أيام';

  @override
  String get weeklyPrevious => 'الأسبوع السابق';

  @override
  String get weeklyNext => 'الأسبوع التالي';

  @override
  String get weeklyNoteFresh =>
      'أسبوع جديد وبداية جديدة. صفحة واحدة تكفي لتبدأ.';

  @override
  String get weeklyNoteSome => 'بارك الله في وقتك. كل صفحة تقرؤها خير.';

  @override
  String weeklyMissedDays(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count يوم بلا ورد هذا الأسبوع',
      many: '$count يومًا بلا ورد هذا الأسبوع',
      few: '$count أيام بلا ورد هذا الأسبوع',
      two: 'يومان بلا ورد هذا الأسبوع',
      one: 'يوم واحد بلا ورد هذا الأسبوع',
    );
    return '$_temp0';
  }

  @override
  String get weeklyNoteMost =>
      'ما شاء الله، كان القرآن رفيقك في أكثر أيام هذا الأسبوع.';

  @override
  String get weeklyDailyChart => 'دقائق القراءة والاستماع في كل يوم';

  @override
  String weeklyDayMinutes(String day, String minutes) {
    return '$day: $minutes دقيقة';
  }

  @override
  String get weeklyActiveDays => 'أيام فيها قراءة أو ذكر';

  @override
  String get weeklyRecitations => 'جلسات التسميع';

  @override
  String get weeklyVersesRecited => 'آيات سمّعتها';

  @override
  String get weeklyTasbih => 'التسبيحات';

  @override
  String get weeklyKhatmas => 'الختمات';

  @override
  String weeklyKhatmaProgress(String percent) {
    return '$percent٪ من الختمة';
  }

  @override
  String weeklyKhatmaGained(String percent) {
    return 'قرأت $percent٪ منها هذا الأسبوع';
  }

  @override
  String get weeklyEmptyBody =>
      'لم يُسجَّل شيء في هذه الأيام، ولا بأس. ستظهر هنا قراءتك واستماعك وتسميعك تلقائيًا.';

  @override
  String get weeklyReminderToggle => 'تذكير أسبوعي بالتقرير';

  @override
  String get weeklyReminderHint =>
      'إشعار على هذا الجهاز في اليوم والوقت اللذين تختارهما';

  @override
  String get weeklyReminderWhen => 'يوم التذكير ووقته';

  @override
  String get weeklyReminderTitle => 'تقريرك الأسبوعي جاهز';

  @override
  String get weeklyReminderBody => 'ألقِ نظرة هادئة على أسبوعك مع القرآن.';

  @override
  String get weeklyReminderChannel => 'التقرير الأسبوعي';

  @override
  String get kahfReminderToggle => 'تذكير الجمعة بسورة الكهف';

  @override
  String get kahfReminderHint =>
      'إشعار على هذا الجهاز صباح كل جمعة يفتح سورة الكهف';

  @override
  String get kahfReminderTitle => 'تذكير: سورة الكهف';

  @override
  String get kahfReminderBody => 'اضغط لفتح السورة.';

  @override
  String get kahfReminderChannel => 'تذكير الجمعة';

  @override
  String liveActivityVerse(String number) {
    return 'الآية $number';
  }

  @override
  String get liveActivityPlay => 'تشغيل';

  @override
  String get liveActivityPreviousVerse => 'الآية السابقة';

  @override
  String get liveActivityNextVerse => 'الآية التالية';

  @override
  String get syncTitle => 'المزامنة';

  @override
  String get syncHint =>
      'بين أجهزتك عبر iCloud أو Google Drive، دون حساب في تبيان';

  @override
  String get syncSwitch => 'مزامنة بين أجهزتي';

  @override
  String get syncViaICloud => 'عبر حسابك في iCloud';

  @override
  String get syncViaDrive =>
      'عبر حسابك في Google Drive، في مجلد خاص بالتطبيق لا يظهر بين ملفاتك';

  @override
  String get syncWhat =>
      'يُزامَن: الفواصل والعلامات، والختمات وتقدمها، والمسبحة، وسجل الحفظ، والمواقيت والأذان والقبلة، والأذكار وتقدمها، والاقتراحات، وسجل البحث، وإعدادات المظهر والقراءة والتلاوة والتفسير والرئيسية، وأسماء ما نزّلته على أجهزتك. لا تُزامَن ملفات التنزيل نفسها ولا إعدادات الجهاز الخاصة (اللغة والنافذة وتقارير الأعطال).';

  @override
  String get syncPrivacy =>
      'تبقى البيانات في حسابك أنت، ولا يصل إليها تبيان. وتعمل دون اتصال، وتُزامَن عند عودة الاتصال.';

  @override
  String get syncNow => 'زامن الآن';

  @override
  String syncLast(String time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String get syncNever => 'لم تتم المزامنة بعد';

  @override
  String get syncRunning => 'جارٍ المزامنة…';

  @override
  String get syncFailed => 'تعذرت المزامنة، وستُعاد المحاولة تلقائيًا.';

  @override
  String get syncNotInBuild => 'غير متاحة في هذه النسخة';

  @override
  String get syncNoAccountICloud =>
      'سجّل الدخول إلى iCloud في إعدادات الجهاز وفعّل iCloud Drive لهذا التطبيق.';

  @override
  String get syncNoAccountDrive => 'اختر حساب Google لتفعيل المزامنة.';

  @override
  String get syncUnsupported => 'المزامنة غير متاحة على هذا الجهاز.';

  @override
  String get syncNoGoogleServices =>
      'تحتاج مزامنة Google Drive إلى خدمات Google Play، وهي غير متوفرة على هذا الجهاز. لنقل بياناتك استخدم «النسخ الاحتياطي» في الإعدادات.';

  @override
  String get syncDeleteCloud => 'إيقاف المزامنة وحذف بيانات السحابة';

  @override
  String get syncDeleteConfirmTitle => 'حذف بيانات المزامنة من السحابة؟';

  @override
  String get syncDeleteConfirmBody =>
      'تتوقف المزامنة ويُحذف ما رفعته أجهزتك إلى السحابة. تبقى بياناتك على هذا الجهاز كما هي. وإن بقيت المزامنة مفعّلة على جهاز آخر رفع بياناته من جديد.';

  @override
  String get syncDeleted => 'حُذفت بيانات المزامنة من السحابة.';

  @override
  String get syncDeleteFailed => 'تعذر الوصول إلى السحابة، فلم يُحذف شيء.';

  @override
  String get syncSignInCancelled =>
      'لم يكتمل تسجيل الدخول إلى Google، فبقيت المزامنة متوقفة.';

  @override
  String syncSignInFailed(String reason) {
    return 'تعذّر تسجيل الدخول إلى Google، فبقيت المزامنة متوقفة. السبب: $reason';
  }

  @override
  String get syncUseDrive => 'استخدام Google Drive بدلًا من iCloud';

  @override
  String get syncUseICloud => 'استخدام iCloud بدلًا من Google Drive';

  @override
  String syncConnectFailed(String name) {
    return 'تعذّر الاتصال بـ$name، فلم يتغيّر المزوّد.';
  }

  @override
  String syncSwitchTitle(String name) {
    return 'تبديل المزوّد إلى $name؟';
  }

  @override
  String syncSwitchBody(
    String from,
    int fromDevices,
    String to,
    int toDevices,
  ) {
    return '$from فيه $fromDevices من ملفات الأجهزة، و$to فيه $toDevices. لن يُحذف شيء من أي منهما: تبقى نسخة كل سحابة كما هي، وهذا الجهاز يرفع بياناته إلى $to من جديد.';
  }

  @override
  String get syncSwitchConfirm => 'بدّل المزوّد';

  @override
  String syncSwitched(String name) {
    return 'تم التبديل إلى $name ومزامنة بياناتك معه.';
  }

  @override
  String get downloadsFromDevicesTitle => 'منزَّل على أجهزتك الأخرى';

  @override
  String get downloadsFromDevicesHint =>
      'عناصر نزّلتها على جهاز آخر بـ «المزامنة». نزّلها هنا لتعمل بلا إنترنت.';

  @override
  String get downloadsFromDevicesDownload => 'تنزيل';

  @override
  String get downloadsReciterHint =>
      'اضغط على اسم القارئ لعرض سورِه وتحميلها منفردة بدلًا من تحميل المصحف كاملًا.';

  @override
  String get downloadsFromDevicesNotice =>
      'عندك عناصر منزّلة على أجهزتك الأخرى؛ تجدها في مركز التنزيلات لتنزيلها هنا.';

  @override
  String get shareVerseVideo => 'مشاركة كمقطع فيديو';

  @override
  String get shareVideoTitle => 'مقطع فيديو للتلاوة';

  @override
  String get shareVideoFrom => 'من الآية';

  @override
  String get shareVideoTo => 'إلى الآية';

  @override
  String get shareVideoReciter => 'القارئ';

  @override
  String shareVideoLength(String seconds) {
    return 'مدة المقطع نحو $seconds ثانية';
  }

  @override
  String shareVideoTooLong(String max) {
    return 'المقطع أطول من $max ثانية، اختر آيات أقل.';
  }

  @override
  String get shareVideoWordsNote => 'تُضاء الكلمة المتلوة كلمةً كلمة.';

  @override
  String get shareVideoAyahNote =>
      'لا توقيت كلمات لهذا القارئ، فتُضاء الآية كلها.';

  @override
  String get shareVideoNoTimings =>
      'لا توقيت آيات لهذا القارئ في هذه السورة، فلا يمكن صنع مقطع بتلاوته.';

  @override
  String get shareVideoRiwaya => 'مقاطع الفيديو متاحة الآن لرواية حفص فقط.';

  @override
  String get shareVideoMake => 'اصنع المقطع';

  @override
  String get shareVideoAudio => 'جارٍ تحميل التلاوة…';

  @override
  String shareVideoRendering(String percent) {
    return 'جارٍ صنع المقطع… $percent٪';
  }

  @override
  String get shareVideoSaving => 'جارٍ حفظ المقطع…';

  @override
  String get shareVideoReady => 'المقطع جاهز';

  @override
  String get shareVideoShare => 'مشاركة المقطع';

  @override
  String get shareVideoFailed => 'تعذر صنع المقطع';

  @override
  String get shareVideoOffline =>
      'التلاوة غير محمّلة على الجهاز ولا اتصال بالإنترنت.';

  @override
  String get shareVideoUnsupported =>
      'صنع مقاطع الفيديو غير متاح على هذا الجهاز.';

  @override
  String get reelHeading => 'من القرآن الكريم';

  @override
  String reelVoice(String name) {
    return 'بصوت الشيخ $name';
  }

  @override
  String reelCredit(String name, String source) {
    return 'تلاوة الشيخ $name · $source';
  }

  @override
  String get reelJoin => 'حمّل التطبيق الآن';

  @override
  String reelVerse(String n) {
    return 'الآية $n';
  }

  @override
  String reelVerses(String from, String to) {
    return 'الآيات $from إلى $to';
  }

  @override
  String get tabFawasil => 'الفواصل';

  @override
  String get fasilMoveTo => 'انقل إلى…';

  @override
  String fasilMoveTitle(String name) {
    return 'انقل «$name» إلى';
  }

  @override
  String get fasilMoveBySurah => 'سورة وآية';

  @override
  String get fasilMoveByPage => 'رقم الصفحة';

  @override
  String get fasilMoveCurrent => 'موضع القراءة الحالي';

  @override
  String get fasilSurah => 'السورة';

  @override
  String get fasilAyah => 'الآية';

  @override
  String get fasilPage => 'الصفحة';

  @override
  String get fasilMove => 'انقل';

  @override
  String get fasilMoved => 'نُقلت الفاصلة';

  @override
  String get fasilRenameAction => 'أعد التسمية';

  @override
  String get fasilChangeStyle => 'غيّر الشكل والخامة واللون';

  @override
  String fasilStyleTitle(String name) {
    return 'مظهر «$name»';
  }

  @override
  String get fasilFollowDefault => 'اتبع الإعداد الافتراضي';

  @override
  String get fasilDefaultOption => 'الافتراضي';

  @override
  String fasilLimitTitle(int max) {
    return 'بلغت الحدّ الأقصى: $max فواصل، منها العلامات الثابتة';
  }

  @override
  String get fasilLimitHint =>
      'تُحسب العلامات الثابتة التي وضعتها (قراءة، مراجعة، حفظ، تدبر) ضمن الحدّ. انقل إحدى فواصلك إلى هذا الموضع، أو احذف واحدة لتضيف فاصلة جديدة.';

  @override
  String fasilLimitOver(int count, int keep) {
    return 'لديك $count فواصل وُضعت قبل تحديد الحدّ، وهي محفوظة كلها. لتضيف فاصلة جديدة احذف حتى يبقى $keep أو أقل.';
  }

  @override
  String get fasilMoveHereShort => 'انقلها إلى هنا';

  @override
  String get fasilReorderHint =>
      'اسحب الفاصلة لترتيبها كما تظهر على حافة الصفحة.';

  @override
  String fasilItemLabel(String name, String surah, String ayah, String page) {
    return 'فاصلة $name، $surah الآية $ayah، الصفحة $page';
  }

  @override
  String get fasilInvalidPlace => 'موضع غير صحيح';

  @override
  String fasilCount(int count, int max) {
    return '$count من $max';
  }

  @override
  String get fasilMoveUp => 'قدّمها';

  @override
  String get fasilMoveDown => 'أخّرها';

  @override
  String get whatsNewIntro => 'ما أضفناه وحسّنّاه في التحديثات الأخيرة.';

  @override
  String get whatsNewTry => 'جرّبها';

  @override
  String get wn220RecitePrint => 'طباعة صفحة التسميع';

  @override
  String get wn220RecitePrintBody =>
      'اطبع الصفحة المفتوحة مباشرةً من وضع التسميع، مع أسطر للكتابة أو من دونها حسب اختيارك.';

  @override
  String get wn220WritingLines => 'أسطر كتابة أوضح';

  @override
  String get wn220WritingLinesBody =>
      'تحسّن انتظام الأسطر حول فواصل الآيات، وطباعة الحروف في الصفحات ذات النص الباهت.';

  @override
  String get wn220ReciterPortraits => 'صور القرّاء';

  @override
  String get wn220ReciterPortraitsBody =>
      'تظهر صورتا الشيخ أحمد نعينع والشيخ محمود عبد الحكم في قوائم القرّاء.';

  @override
  String wn210RiwayatTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'روايات جديدة',
      two: 'روايتان جديدتان',
      one: 'رواية جديدة',
    );
    return '$_temp0';
  }

  @override
  String wn210RiwayatBody(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'مصاحف روايات $names متاحة الآن في التطبيق. نزّل ما تريده منها واختره من قائمة المصاحف.',
      two:
          'مصحفا روايتي $names متاحان الآن في التطبيق. نزّلهما واخترهما من قائمة المصاحف.',
      one:
          'مصحف رواية $names متاح الآن في التطبيق. نزّله واختره من قائمة المصاحف.',
    );
    return '$_temp0';
  }

  @override
  String get wn210RiwayaSusi => 'السوسي عن أبي عمرو';

  @override
  String get wn210RiwayaBazzi => 'البزي عن ابن كثير';

  @override
  String get wn210RiwayaQunbul => 'قنبل عن ابن كثير';

  @override
  String get wn210RiwayaBazziQunbul => 'البزي وقنبل عن ابن كثير';

  @override
  String get wn210RiwayaKhalaf => 'خلف عن حمزة';

  @override
  String get wn210RiwayaHisham => 'هشام عن ابن عامر';

  @override
  String wn210RecitersTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قرّاء جدد',
      two: 'قارئان جديدان',
      one: 'قارئ جديد',
    );
    return '$_temp0';
  }

  @override
  String wn210RecitersBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تلاوات مرتلة جديدة برواية حفص عن عاصم.',
      two: 'تلاوتان مرتلتان جديدتان برواية حفص عن عاصم.',
      one: 'تلاوة مرتلة جديدة برواية حفص عن عاصم.',
    );
    return '$_temp0';
  }

  @override
  String wn210RecitersSheikh(String name) {
    return 'الشيخ $name';
  }

  @override
  String get wn210RecitersListen => 'استمع الآن';

  @override
  String get wn210Hidden => 'إخفاء كامل عند الحفظ';

  @override
  String get wn210HiddenBody =>
      'عند الحفظ بإخفاء الكلمات لا يبقى من الكلمة المخفية أي أثر على الصفحة، في كل المصاحف.';

  @override
  String get wn210Writing => 'أسطر للكتابة ونص باهت';

  @override
  String get wn210WritingBody =>
      'في أوضاع الإخفاء: أسطر مكان الكلمات المخفية، أو نص باهت جدًا تكتب فوقه.';

  @override
  String get wn210Print => 'الطباعة وملفات PDF';

  @override
  String get wn210PrintBody =>
      'اطبع صفحة أو سورة أو جزءًا أو حزبًا، أو احفظها في ملف PDF.';

  @override
  String get wn210Hold => 'مشاركة السورة والجزء والحزب';

  @override
  String get wn210Tajweed => 'أحكام التجويد في خدمات الآية';

  @override
  String get wn210TajweedBody =>
      'حدّد آية في مصاحف حفص لترى أحكامها بألوانها، واضغط عليها لتعرف كلمات كل حكم.';

  @override
  String get verseTajweedCard => 'أحكام التجويد في الآية';

  @override
  String get verseTajweedTitle => 'أحكام التجويد';

  @override
  String get verseTajweedError => 'تعذرت قراءة أحكام هذه الآية.';

  @override
  String get wn210SearchServices => 'خدمات الآية من نتائج البحث';

  @override
  String get wn210SearchServicesBody =>
      'اضغط مطولًا على أي نتيجة لتفتح خدمات الآية دون أن تغادر البحث.';

  @override
  String get searchOpenVerseServices => 'فتح خدمات الآية';

  @override
  String get searchServicesUnavailable => 'تعذّر تحديد الآية في المصحف الحالي.';

  @override
  String get wn210HoldBody =>
      'اضغط مطولًا على اسم السورة أو الجزء أو الحزب لمشاركته أو طباعته.';

  @override
  String get wn210Irab => 'الإعراب والصرف';

  @override
  String get wn210IrabBody => 'تعرض شاشة الكلمة الآن إعرابها وصرفها.';

  @override
  String get wn210Khatmas => 'أكثر من ختمة معًا';

  @override
  String get wn210KhatmasBody => 'ابدأ أكثر من ختمة، وتابعها كلها في وقت واحد.';

  @override
  String get wn210Cumulative => 'تكرار تراكمي للحفظ';

  @override
  String get wn210CumulativeBody =>
      'تُضاف إلى التكرار آية بعد آية، ويُعاد معها ما سبقها.';

  @override
  String get wn210AutoScroll => 'التمرير التلقائي والهاتف بالعرض';

  @override
  String get wn210AutoScrollBody =>
      'صارت الصفحة بعرض الشاشة وبخط واضح، بعد أن كان الخط يصغر جدًا. وإن أدرت الهاتف أثناء التمرير بقيت في موضعك.';

  @override
  String get wn205Quarter => 'ربع الحزب أعلى الصفحة';

  @override
  String get wn205QuarterBody =>
      'يظهر أعلى صفحة المصحف رقم الحزب والربع الذي تقرأ فيه، في كل المصاحف.';

  @override
  String get wn205Place => 'موضع قراءتك محفوظ';

  @override
  String get wn205PlaceBody =>
      'لا يغيّره البحث ولا الفهرس ولا الروابط. وبعد أي انتقال يظهر شريط فيه «ارجع لموضعي» و«تابع من هنا».';

  @override
  String get wn205Services => 'خدمات الآية أقصر وأوضح';

  @override
  String get wn205ServicesBody =>
      'الأهم أولًا في أزرار متجاورة، ثم الفواصل، والباقي في «المزيد» و«مشاركة».';

  @override
  String get wn205Glow => 'إطار ذهبي حول الآية';

  @override
  String get wn205GlowBody =>
      'الآية التي تصل إليها من البحث أو من رابط أو فاصل يحيط بها إطار ذهبي، ويزول بأول لمسة.';

  @override
  String get wn205Zoom => 'أزرار تكبير الصفحة';

  @override
  String get wn205ZoomBody =>
      'صارت زجاجية شفافة، ويمكن إخفاؤها من «القراءة» في الإعدادات.';

  @override
  String get wn205ZoomBodyMac =>
      'صارت زجاجية شفافة، ويمكن إخفاؤها من «القراءة» في الإعدادات. والاختصارات: ⌘ مع + أو − أو 0، و⌘ مع W لإغلاق النافذة.';

  @override
  String get wn205ZoomBodyCtrl =>
      'صارت زجاجية شفافة، ويمكن إخفاؤها من «القراءة» في الإعدادات. والاختصارات: Ctrl مع + أو − أو 0.';

  @override
  String get wn205Fixes => 'إصلاحات وتحسينات';

  @override
  String get wn205FixesBody =>
      'يكتمل تحميل السور كلها بعد مغادرة الشاشة، وصار الانتقال إلى صفحة أكثر ثباتًا، والرجوع من نتيجة البحث يعيدك إلى النتائج.';

  @override
  String get wn222Salawat => 'تذكير الصلاة على النبي بتصميم جديد';

  @override
  String get wn222SalawatBody =>
      'شاشة جديدة لتذكير الصلاة على النبي: مشهد المسجد، وصورة الشيخ المختار، وشريط تقدّم للمقطع، وتكرار لا يقل عن ١٥ دقيقة، وإغلاق تلقائي عند انتهاء المقطع، وإشعار هادئ لا يظهر فوق الشاشة.';

  @override
  String get wn222WordTiming => 'توقيت الكلمات لثلاثة قرّاء';

  @override
  String get wn222WordTimingBody =>
      'توقيت الكلمات للشيخ عبد الباسط عبد الصمد برواية ورش عن نافع، والشيخ نورين محمد صديق برواية الدوري عن أبي عمرو، والشيخ علي الحذيفي برواية شعبة عن عاصم، مع تظليل الكلمات المتزامن في الآيات التي يتوفر توقيتها.';

  @override
  String get wn222Fixes => 'إصلاحات وتحسينات';

  @override
  String get wn222FixesBody =>
      'تسجيل «نعم، صليت» من الإشعار يُسجَّل فورًا ويلغي سؤاله، وتسجيل الصلاة من التطبيق يُخفي الإشعار فورًا. وفي شاشة الأذان: إشعار هادئ لا يظهر فوق الشاشة، ومفتاح الكتم في الشاشة يتبع أزرار الصوت.';

  @override
  String get wn220WordTiming => 'تظليل الكلمات في ورش والدوري';

  @override
  String get wn220WordTimingBody =>
      'تابع تلاوة الشيخ محمود خليل الحصري بروايتَي الدوري عن أبي عمرو وورش عن نافع، وتلاوة الشيخ ياسين الجزائري برواية ورش عن نافع، مع تظليل الكلمات المتزامن في الآيات التي يتوفر توقيتها.';

  @override
  String get wn220Prayer => 'تغطية أطول للأذان ومواقيت الصلاة';

  @override
  String get wn220PrayerBody =>
      'يُجدول التطبيق تنبيهات الصلاة لمدة تصل إلى ١٢ يومًا، ويجهّز مواقيت ويدجت الصلاة القادمة لمدة ١٤ يومًا، مع مراعاة تغيّر التوقيت الصيفي. ويعرض إشعار الصلاة على النبي اسم القارئ المختار.';

  @override
  String get wn220Widgets => 'معاينات الويدجت';

  @override
  String get wn220WidgetsBody =>
      'معاينات مصوّرة لكل ويدجت ولكل مقاس متاح في معرض الويدجت.';

  @override
  String get wn220Sync => 'المزامنة بين أجهزتك';

  @override
  String get wn220SyncBody =>
      'إعداداتك ومصحفك وأذكارك ووِردك وسجل تحميلاتك تنتقل بين هاتفك وحاسوبك. تتعدد مزوّدات المزامنة، ولكل مزوّد معاينة قبل تبديلك إليه.';

  @override
  String get wn220Downloads => 'مركز تحميلات مطوّر';

  @override
  String get wn220DownloadsBody =>
      'كل ما نزّلته أجهزتك الأخرى في بطاقة واحدة، مع زر «تحميل الكل» وتنزيل لكل عنصر، وتتحدث البطاقة وحدها عند انتهاء أي تحميل، ويأخذك الإشعار إلى المركز بضغطة.';

  @override
  String get wn220Names => 'اسم الملف في كل رسالة';

  @override
  String get wn220NamesBody =>
      'رسالة اكتمال التحميل وقائمة التحميلات ورسائل المزامنة تعرض اسم الملف الحقيقي: السورة والقارئ، والأذان مع نسخة الفجر، والمصاحف والتفاسير والأذكار والأدوات.';

  @override
  String get wn220Surahs => 'نزّل السور التي تريدها وحدها';

  @override
  String get wn220SurahsBody =>
      'في القراءات الصوتية اضغط على اسم القارئ ليعرض سوره وحده، ثم نزّل ما شئت منها بدلًا من تحميل المصحف كاملًا.';

  @override
  String get wn220Percent => 'نسبة التحميل داخل الدائرة';

  @override
  String get wn220PercentBody =>
      'تظهر النسبة المئوية داخل دائرة التقدم لكل ملف أثناء تنزيله، حتى أثناء تشغيل السورة من شاشة الاستماع.';

  @override
  String get wn220Fixes => 'إصلاحات وتحسينات';

  @override
  String get wn220FixesBody =>
      'صور الشيخين أحمد نعينع ومحمود عبد الحكم ظاهرة في مركز التحميلات وشاشة الاستماع، ورسالة انتهاء التحميل لا تتكرر عند كل تشغيل، وما هو موجود على جهازك لا يُعرض عليك مرة أخرى كأنه من جهاز آخر.';

  @override
  String get khatmaPlansLoadFailed =>
      'تعذّر تحميل الختمات. أعد المحاولة بعد قليل.';

  @override
  String fasilColorOption(int n, int count) {
    return 'اللون $n من $count';
  }

  @override
  String get widgetListen => 'استمع';

  @override
  String get widgetAyahWord => 'آية';

  @override
  String get widgetTimeLeft => 'حتى الأذان';

  @override
  String get widgetPrayerIn => 'بعد';

  @override
  String get widgetPrayerDescription => 'الصلاة القادمة وعدّ تنازلي لأذانها';

  @override
  String get widgetTodayWird => 'ورد اليوم';

  @override
  String get widgetStartWird => 'ابدأ الورد';

  @override
  String widgetDayOf(String n, String m) {
    return 'اليوم $n من $m';
  }

  @override
  String get widgetTileContinue => 'متابعة';

  @override
  String get widgetTileListen => 'استماع';

  @override
  String get widgetTileSearch => 'بحث';

  @override
  String get widgetTileRead => 'قرأت الورد';

  @override
  String get widgetTileDone => 'تم';

  @override
  String get updateCheckTitle => 'البحث عن تحديثات';

  @override
  String get updateChecking => 'جارٍ البحث عن تحديث…';

  @override
  String get updateUpToDate => 'لديك أحدث إصدار.';

  @override
  String updateDownloading(String version, String percent) {
    return 'جارٍ تنزيل الإصدار $version $percent';
  }

  @override
  String updateReady(String version) {
    return 'الإصدار $version جاهز للتثبيت.';
  }

  @override
  String get updateRestart => 'أعد التشغيل للتحديث';

  @override
  String get updateFailed => 'تعذّر البحث عن تحديث. حاول لاحقًا.';

  @override
  String get storePrivacyTitle => 'سياسة الخصوصية';

  @override
  String get storePrivacyBody =>
      'لا يحتاج تبيان إلى حساب، ولا يجمع أي بيانات شخصية، وتبقى بياناتك على جهازك. يُرجى قراءة سياسة الخصوصية قبل المتابعة.';

  @override
  String get storePrivacyRead => 'اقرأ سياسة الخصوصية';

  @override
  String get storePrivacyAccept => 'موافق';

  @override
  String get storePrivacyExit => 'خروج';

  @override
  String get tafsirCompare => 'قارن';

  @override
  String get tafsirCompareHint => 'عرض كل النصوص المختارة معا';

  @override
  String get tafsirChoices => 'التفاسير والترجمات';

  @override
  String get tafsirReadMore => 'اقرأ المزيد';

  @override
  String get tafsirShowLess => 'عرض أقل';

  @override
  String get tafsirGoToVerse => 'اذهب لآية';

  @override
  String get tafsirChooseTexts => 'اختار التفاسير';

  @override
  String get tafsirShareText => 'مشاركة النص';

  @override
  String get tafsirPlayVerse => 'استمع للآية';

  @override
  String get khatmaActGroup => 'جماعية';

  @override
  String get khatmaActReports => 'التقارير';

  @override
  String get khatmaActJournal => 'التدبر';

  @override
  String get cellularDownloadsToggle => 'التحميل عبر بيانات الجوال';

  @override
  String get cellularDownloadsHint =>
      'عند الإيقاف تنتظر التحميلات شبكة Wi‑Fi، ويسألك التطبيق قبل استخدام بيانات الجوال';

  @override
  String get cellularPausedTitle => 'التحميلات متوقفة: أنت على بيانات الجوال';

  @override
  String cellularPausedBody(String size) {
    return 'تبقّى نحو $size ميجا، وتكمل تلقائيًا عند الاتصال بشبكة Wi‑Fi.';
  }

  @override
  String get cellularPausedBodyNoSize =>
      'تكمل تلقائيًا عند الاتصال بشبكة Wi‑Fi.';

  @override
  String get offlinePausedTitle => 'التحميلات متوقفة: لا اتصال بالإنترنت';

  @override
  String get offlinePausedBody => 'تكمل تلقائيًا عند عودة الاتصال.';

  @override
  String get cellularContinue => 'متابعة عبر البيانات';

  @override
  String get cellularWait => 'انتظار Wi‑Fi';

  @override
  String get prayerTimesTitle => 'مواقيت الصلاة';

  @override
  String get prayerTileNote => 'المواقيت والأذان';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerShuruq => 'الشروق';

  @override
  String get prayerDuha => 'الضحى';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerJumuah => 'الجمعة';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get timeAm => 'ص';

  @override
  String get timePm => 'م';

  @override
  String prayerAdhanNow(String prayer) {
    return 'حان الآن موعد أذان $prayer';
  }

  @override
  String prayerTimeOf(String prayer) {
    return 'حان وقت $prayer';
  }

  @override
  String get prayerIftarNow => 'حان موعد الإفطار: أذان المغرب';

  @override
  String prayerBefore(int count, String n, String prayer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $n دقيقة على أذان $prayer',
      few: 'بقي $n دقائق على أذان $prayer',
      two: 'بقيت دقيقتان على أذان $prayer',
      one: 'بقيت دقيقة على أذان $prayer',
    );
    return '$_temp0';
  }

  @override
  String prayerBeforeImsak(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $n دقيقة على الإمساك',
      few: 'بقي $n دقائق على الإمساك',
      two: 'بقيت دقيقتان على الإمساك',
      one: 'بقيت دقيقة على الإمساك',
    );
    return '$_temp0';
  }

  @override
  String prayerBeforeIftar(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $n دقيقة على الإفطار',
      few: 'بقي $n دقائق على الإفطار',
      two: 'بقيت دقيقتان على الإفطار',
      one: 'بقيت دقيقة على الإفطار',
    );
    return '$_temp0';
  }

  @override
  String get prayerChannel => 'الأذان ومواقيت الصلاة';

  @override
  String get prayerReminderChannel => 'التذكير قبل الصلاة';

  @override
  String prayerIn(String time) {
    return 'بعد $time';
  }

  @override
  String prayerHoursMinutes(int hc, String h, int mc, String m) {
    String _temp0 = intl.Intl.pluralLogic(
      hc,
      locale: localeName,
      other: '$h ساعة',
      many: '$h ساعة',
      few: '$h ساعات',
      two: 'ساعتين',
      one: 'ساعة',
    );
    String _temp1 = intl.Intl.pluralLogic(
      mc,
      locale: localeName,
      other: ' و$m دقيقة',
      many: ' و$m دقيقة',
      few: ' و$m دقائق',
      two: ' ودقيقتين',
      one: ' ودقيقة',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String prayerMinutesOnly(int mc, String m) {
    String _temp0 = intl.Intl.pluralLogic(
      mc,
      locale: localeName,
      other: '$m دقيقة',
      many: '$m دقيقة',
      few: '$m دقائق',
      two: 'دقيقتين',
      one: 'دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get prayerChangePlace => 'تغيير';

  @override
  String get prayerEnableTitle => 'فعّل مواقيت الصلاة';

  @override
  String get prayerEnableBody =>
      'تُحسب المواقيت على جهازك دون اتصال، ويصلك تنبيه عند كل صلاة.';

  @override
  String get prayerEnable => 'تفعيل';

  @override
  String get prayerEnabledSwitch => 'تنبيهات الصلاة';

  @override
  String get prayerLocateMe => 'حدّد موقعي';

  @override
  String get prayerLocateNote => 'مرة واحدة، بدقة تقريبية، ولا يُتتبَّع موقعك.';

  @override
  String get prayerLocateFailed =>
      'تعذّر تحديد الموقع. اختر مدينتك من القائمة.';

  @override
  String get prayerChooseCity => 'اختر المدينة';

  @override
  String get prayerSearchCity => 'ابحث عن مدينة';

  @override
  String get prayerNoCity => 'لا توجد مدينة بهذا الاسم';

  @override
  String prayerMethodLine(String method, String asr) {
    return 'طريقة الحساب: $method · العصر: $asr';
  }

  @override
  String get prayerSettingsTitle => 'إعدادات المواقيت';

  @override
  String get prayerSectionPlace => 'الموقع';

  @override
  String get prayerSectionCalc => 'الحساب';

  @override
  String get prayerSectionAdhan => 'الأذان';

  @override
  String get prayerSectionExtra => 'تنبيهات إضافية';

  @override
  String get prayerSectionRamadan => 'رمضان';

  @override
  String get prayerSectionDesktop => 'سطح المكتب';

  @override
  String get prayerMethod => 'طريقة الحساب';

  @override
  String prayerMethodAuto(String method) {
    return 'تلقائي حسب البلد ($method)';
  }

  @override
  String get methodEgyptian => 'الهيئة المصرية العامة للمساحة';

  @override
  String get methodUmmAlQura => 'أم القرى، مكة المكرمة';

  @override
  String get methodMwl => 'رابطة العالم الإسلامي';

  @override
  String get methodKarachi => 'جامعة العلوم الإسلامية، كراتشي';

  @override
  String get methodNorthAmerica => 'الجمعية الإسلامية لأمريكا الشمالية';

  @override
  String get methodDubai => 'دبي';

  @override
  String get methodKuwait => 'الكويت';

  @override
  String get methodQatar => 'قطر';

  @override
  String get methodSingapore => 'سنغافورة';

  @override
  String get methodTurkey => 'رئاسة الشؤون الدينية التركية';

  @override
  String get methodMoonsighting => 'لجنة رؤية الهلال';

  @override
  String get prayerAsrRule => 'حساب العصر';

  @override
  String get asrShafii => 'الجمهور (شافعي)';

  @override
  String get asrHanafi => 'حنفي';

  @override
  String get prayerHijriOffset => 'تعديل التاريخ الهجري';

  @override
  String get prayerHijriOffsetNote =>
      'تقويم أم القرى، مع تعديل يوم أو يومين لمطابقة بلدك';

  @override
  String prayerDays(String n) {
    return '$n يوم';
  }

  @override
  String get prayerSoundAtTime => 'الصوت عند دخول الوقت';

  @override
  String get soundSilent => 'إشعار صامت';

  @override
  String get soundTone => 'نغمة هادئة';

  @override
  String get soundAdhan => 'أذان';

  @override
  String get prayerMuezzin => 'المؤذن';

  @override
  String prayerMuezzinState(String name, String state) {
    return '$name · $state';
  }

  @override
  String get adhanDownloaded => 'محمّل';

  @override
  String get adhanNotDownloaded => 'غير محمّل';

  @override
  String adhanDownloading(String percent) {
    return 'جاري التحميل… $percent';
  }

  @override
  String get adhanPausedState => 'متوقف مؤقتًا';

  @override
  String get adhanFailedState => 'تعذّر التحميل';

  @override
  String get adhanUntilDownloaded =>
      'حتى يكتمل تحميل الأذان تُستعمل النغمة الهادئة.';

  @override
  String get prayerReminderBefore => 'تذكير قبل الأذان';

  @override
  String get reminderNone => 'بدون';

  @override
  String reminderMinutes(String n) {
    return '$n د';
  }

  @override
  String get prayerOffset => 'تعديل الوقت يدويًا';

  @override
  String get prayerOffsetNote => 'لمطابقة مسجد الحي';

  @override
  String prayerOffsetValue(String value) {
    return '$value د';
  }

  @override
  String get minuteLess => 'دقيقة أقل';

  @override
  String get minuteMore => 'دقيقة أكثر';

  @override
  String get prayerApplyAll => 'تطبيق على كل الصلوات';

  @override
  String get prayerApplied => 'طُبّق على كل الصلوات';

  @override
  String get adhanLength => 'طول الأذان';

  @override
  String get adhanFull => 'الأذان كاملًا';

  @override
  String get adhanShort => 'أذان مختصر (أقل من 30 ثانية)';

  @override
  String get adhanAppleNote =>
      'في آيفون وماك يُسمع في الإشعار مطلع الأذان فقط (٣٠ ثانية بحد أقصى)، والضغط على الإشعار يكمل الأذان في التطبيق.';

  @override
  String get salawatAdhanTitle => 'الصلاة على النبي مع الأذان';

  @override
  String get salawatAdhanNote =>
      'التسجيل الذي تختاره من المكتبة، ولا يتأخر الأذان عن وقته أبدًا';

  @override
  String get salawatBeforeAdhan => 'قبل الأذان';

  @override
  String get salawatAfterAdhan => 'بعد الأذان';

  @override
  String get salawatBeforeNote =>
      'يبدأ التسجيل قبل موعد الأذان بقدر مدته مع مهلة قصيرة للتشغيل. إذا فات وقته، يُشغَّل كاملًا بعد الأذان.';

  @override
  String get salawatAfterNote =>
      'تُشغَّل الصلاة على النبي بعد اكتمال الأذان. لو فعّلت الدعاء أيضًا، اختر ترتيب المقطعين بعد الأذان.';

  @override
  String get salawatBeforeAdhanOf => 'الصلاة على النبي قبل الأذان';

  @override
  String get salawatAfterAdhanOf => 'الصلاة على النبي بعد الأذان';

  @override
  String get salawatOrderTitle => 'الترتيب بعد الأذان';

  @override
  String get salawatOrderDuaFirst => 'الدعاء أولًا';

  @override
  String get salawatOrderSalawatFirst => 'الصلاة على النبي أولًا';

  @override
  String get prayerDuaAfter => 'الدعاء بعد الأذان';

  @override
  String get prayerDuaAfterNote =>
      'دعاء الشيخ الشعراوي. يُشغَّل بعد اكتمال الأذان فقط.';

  @override
  String get prayerShuruqAlert => 'تنبيه الشروق';

  @override
  String get prayerDuhaAlert => 'تنبيه الضحى';

  @override
  String get prayerDuhaNote => 'بعد الشروق بعشرين دقيقة';

  @override
  String get prayerSuhoorAlert => 'تذكير قبل الإمساك';

  @override
  String get prayerIftarAlert => 'تذكير قبل الإفطار';

  @override
  String get prayerRamadanNote => 'تعمل هذه التنبيهات تلقائيًا في رمضان فقط';

  @override
  String get prayerTray => 'البقاء في شريط النظام';

  @override
  String get prayerTrayNote =>
      'إغلاق النافذة يبقي التطبيق ليشغّل الأذان كاملًا';

  @override
  String get prayerLaunchAtLogin => 'التشغيل عند بدء الجهاز';

  @override
  String get prayerDesktopAskTitle => 'الأذان على الكمبيوتر';

  @override
  String get prayerDesktopAskBody =>
      'ليُسمع الأذان كاملًا يلزم أن يبقى التطبيق يعمل في شريط النظام. هل تريد إبقاءه هناك وتشغيله عند بدء الجهاز؟';

  @override
  String get prayerDesktopYes => 'نعم';

  @override
  String get prayerDesktopNo => 'ليس الآن';

  @override
  String get prayerTrayShow => 'فتح تبيان';

  @override
  String get prayerTrayQuit => 'إنهاء';

  @override
  String get prayerExactTitle => 'السماح بالتنبيه في الوقت تمامًا';

  @override
  String get prayerExactBody =>
      'ليبدأ الأذان في وقته تمامًا، اسمح لتبيان بضبط المنبّهات من إعدادات النظام. بدونه يصلك إشعار بالنغمة.';

  @override
  String get prayerExactOpen => 'فتح الإعدادات';

  @override
  String get prayerFullScreenTitle => 'شاشة الأذان الكاملة';

  @override
  String get prayerFullScreenBody =>
      'ليظهر الأذان بملء الشاشة فوق شاشة القفل عند دخول الوقت، اسمح لتبيان بعرض الإشعارات بملء الشاشة من إعدادات النظام. بدونه يصلك إشعار الأذان المعتاد.';

  @override
  String get prayerFullScreenTile =>
      'اسمح بعرض شاشة الأذان فوق شاشة القفل عند دخول الوقت.';

  @override
  String get prayerFullScreenOn => 'تفعيل';

  @override
  String get prayerNotifDenied => 'التنبيهات متوقفة لتبيان من إعدادات النظام.';

  @override
  String get adhanLibraryTitle => 'مكتبة الأذان';

  @override
  String get adhanLibraryIntro =>
      'اختر المؤذن، واستمع للمعاينة قبل التحميل. يُحمَّل كل أذان مرة واحدة ويعمل بعدها دون اتصال.';

  @override
  String get adhkarLibraryIntro =>
      'اختر الشيخ الذي تسمع منه الصلاة على النبي مع الأذان وفي التذكير، واستمع للمعاينة قبل التحميل.';

  @override
  String get salawatTestMissing =>
      'لم تُحمَّل الصلاة على النبي بعد، ويجري تحميلها الآن؛ يعمل هذا الاختبار بدونها.';

  @override
  String adhanLicense(String license) {
    return 'تحت رخصة المشاع الإبداعي $license';
  }

  @override
  String get adhanSelected => 'المختار';

  @override
  String get adhanSelect => 'اختيار';

  @override
  String adhanPreview(String name) {
    return 'معاينة $name';
  }

  @override
  String get adhanHasFajr => 'له أذان فجر';

  @override
  String adhanFajrPreview(String name) {
    return 'معاينة أذان الفجر بصوت $name';
  }

  @override
  String adhanDownload(String name) {
    return 'تحميل $name';
  }

  @override
  String adhanDelete(String name) {
    return 'حذف $name';
  }

  @override
  String adhanDeleteTitle(String name) {
    return 'حذف أذان $name؟';
  }

  @override
  String get adhanDeleteBody => 'يُحذف من جهازك، ويمكنك تحميله مرة أخرى.';

  @override
  String adhanByMuezzin(String name) {
    return 'بصوت الشيخ $name';
  }

  @override
  String get adhanStop => 'إيقاف الأذان';

  @override
  String get adhanOpenTimes => 'فتح المواقيت';

  @override
  String get adhanNowLabel => 'حان الآن موعد';

  @override
  String adhanMissedEarlier(String prayer, String time) {
    return 'فاتك أذان $prayer ($time)';
  }

  @override
  String get adhanNowDua => 'الدعاء بعد الأذان — بصوت الشيخ الشعراوي';

  @override
  String get adhanNowSalawat => 'الصلاة على النبي — بصوت الشيخ المنشاوي';

  @override
  String adhanOf(String prayer) {
    return 'أذان $prayer';
  }

  @override
  String get downloadsSectionAdhan => 'الأذان';

  @override
  String get adhanSourcesTitle => 'مكتبة الأذان';

  @override
  String adhanSourcesBody(String license) {
    return 'تسجيلات الأذان والدعاء من مكتبة تبيان، تحت رخصة المشاع الإبداعي $license.';
  }

  @override
  String get iconsSourceTitle => 'أيقونات المناسبات';

  @override
  String get iconsSourceBody =>
      'علامات المناسبات مرسومة على نمط Tabler Icons ‏(tabler.io/icons) ومن عناصره، برخصة MIT.';

  @override
  String get citiesSourceTitle => 'قائمة المدن';

  @override
  String get citiesSourceBody =>
      'GeoNames (geonames.org)، تحت رخصة المشاع الإبداعي CC BY 4.0.';

  @override
  String get adhanTest => 'جرّب الأذان';

  @override
  String get adhanTestBody => 'تجربة الأذان';

  @override
  String get adhanTestScheduled =>
      'يبدأ الأذان بعد ١٠ ثوانٍ. اقفل الشاشة لترى شاشة الأذان كما ستظهر وقت الصلاة.';

  @override
  String get adhanVolume => 'مستوى صوت الأذان';

  @override
  String get adhanVolumeNote =>
      'يُسمع الأذان بهذا المستوى ولو كان الجرس أو الوسائط صامتة، ثم يعود صوت الجهاز كما كان. أزرار الصوت تخفضه أثناء الأذان.';

  @override
  String get adhanVolumeAppleNote =>
      'في آيفون وماك يتبع صوت التنبيه مستوى صوت الجهاز؛ هذا المستوى للأذان داخل التطبيق فقط.';

  @override
  String get adhanVolumePreview => 'معاينة المستوى';

  @override
  String get adhanPlay => 'تشغيل الأذان';

  @override
  String get adhanInUseTitle => 'عندما يكون الهاتف قيد الاستخدام';

  @override
  String get adhanInUseNote =>
      'أي عندما تكون الشاشة مفتوحة وغير مقفلة، أو يعمل فيديو أو صوت آخر. أثناء المكالمات يصل إشعار صامت فقط مع زر «تشغيل الأذان».';

  @override
  String get adhanInUseNotify => 'إشعار فقط';

  @override
  String get adhanInUseShort => 'الأذان المختصر فقط';

  @override
  String get adhanInUseFull => 'الأذان كاملًا';

  @override
  String get hijriCalendarTitle => 'التقويم الهجري';

  @override
  String get hijriOpenCalendar => 'افتح التقويم الهجري';

  @override
  String get hijriPrevMonth => 'الشهر السابق';

  @override
  String get hijriNextMonth => 'الشهر التالي';

  @override
  String get hijriBackToToday => 'اليوم';

  @override
  String get hijriTodayLabel => 'اليوم';

  @override
  String hijriAdjustment(String days) {
    return 'تعديل التاريخ: $days يوم';
  }

  @override
  String get occasionsTitle => 'المناسبات';

  @override
  String get occasionNext => 'المناسبة القادمة';

  @override
  String get occasionRamadan => 'رمضان';

  @override
  String get occasionFirstTen => 'العشر الأوائل من ذي الحجة';

  @override
  String get occasionIsra => 'الإسراء والمعراج';

  @override
  String get occasionQiblaChange => 'تحويل القبلة';

  @override
  String get occasionShawwalSix => 'الست من شوال';

  @override
  String occasionTodayLabel(String name) {
    return 'اليوم: $name';
  }

  @override
  String occasionNameIn(int count, String name, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name بعد $n يومًا',
      few: '$name بعد $n أيام',
      two: '$name بعد يومين',
      one: '$name غدًا',
    );
    return '$_temp0';
  }

  @override
  String get occasionNewYear => 'رأس السنة الهجرية';

  @override
  String get occasionAshura => 'عاشوراء';

  @override
  String get occasionRamadanStart => 'أول رمضان';

  @override
  String get occasionLastTen => 'العشر الأواخر من رمضان';

  @override
  String get occasionEidFitr => 'عيد الفطر';

  @override
  String get occasionArafah => 'يوم عرفة';

  @override
  String get occasionEidAdha => 'عيد الأضحى';

  @override
  String get occasionTashreeq => 'أيام التشريق';

  @override
  String occasionIn(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعد $n يومًا',
      few: 'بعد $n أيام',
      two: 'بعد يومين',
      one: 'غدًا',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String get occasionOngoing => 'جارية الآن';

  @override
  String occasionTomorrow(String name) {
    return 'غدًا: $name';
  }

  @override
  String get occasionChannel => 'تذكير المناسبات';

  @override
  String get occasionRemindersTitle => 'تذكير قبل المناسبات بيوم';

  @override
  String get occasionRemindersNote => 'إشعار في المساء قبل كل مناسبة';

  @override
  String get hifzRepeat => 'كرر للحفظ';

  @override
  String get hifzRepeatTitle => 'التكرار للحفظ';

  @override
  String get repeatFromVerse => 'من الآية';

  @override
  String get repeatToVerse => 'إلى الآية';

  @override
  String get repeatEachVerse => 'تكرار كل آية';

  @override
  String get repeatWholeRange => 'تكرار المقطع كاملًا';

  @override
  String get repeatPause => 'سكوت بين التكرارات';

  @override
  String get repeatStart => 'ابدأ التكرار';

  @override
  String get chooseRepeatRange => 'اختر آيات للتكرار';

  @override
  String repeatProgressVerse(
    String done,
    String total,
    String rangeDone,
    String rangeTotal,
  ) {
    return 'الآية $done/$total · التكرار $rangeDone/$rangeTotal';
  }

  @override
  String get qiblaTitle => 'القبلة';

  @override
  String get qiblaOpen => 'اتجاه القبلة';

  @override
  String qiblaFrom(String place) {
    return 'من $place';
  }

  @override
  String qiblaDegrees(String deg) {
    return '$deg° من الشمال الحقيقي';
  }

  @override
  String qiblaDistance(String km) {
    return 'المسافة إلى الكعبة: $km كم';
  }

  @override
  String get qiblaAligned => 'أنت في اتجاه القبلة';

  @override
  String qiblaTurnRight(String deg) {
    return 'استدر يمينًا $deg°';
  }

  @override
  String qiblaTurnLeft(String deg) {
    return 'استدر يسارًا $deg°';
  }

  @override
  String get qiblaCalibrate => 'حرّك الجهاز على شكل ∞ لتصبح البوصلة دقيقة';

  @override
  String get qiblaInterference =>
      'دقة البوصلة منخفضة: ابتعد عن المعادن والأجهزة الكهربائية وأغطية الهاتف المغناطيسية.';

  @override
  String get qiblaNoSensor => 'لا توجد بوصلة في هذا الجهاز.';

  @override
  String qiblaStaticSteps(String deg) {
    return 'حدّد اتجاه الشمال (بخريطة أو بوصلة)، ثم استدر $deg° باتجاه عقارب الساعة.';
  }

  @override
  String get qiblaNoPlace => 'اختر مدينتك أولًا لمعرفة اتجاه القبلة.';

  @override
  String get searchModeRoot => 'بالجذر';

  @override
  String get searchRootHint => 'اكتب جذرًا، مثل «رحم» أو «ر ح م»';

  @override
  String searchRootFound(String root) {
    return 'الجذر «$root»';
  }

  @override
  String get searchRootNone => 'لا جذر بهذه الحروف';

  @override
  String get trackerTitle => 'صلواتي';

  @override
  String get trackerOpen => 'صلواتي: سجل صلواتك';

  @override
  String get prayedAction => 'صليت';

  @override
  String get prayedQuestion => 'صليت؟';

  @override
  String get prayedOnTime => 'في وقتها';

  @override
  String get prayedLate => 'متأخرة';

  @override
  String get prayedJamaah => 'في جماعة';

  @override
  String get prayedMissed => 'لم أصلِّ';

  @override
  String get prayedCardJamaah => 'جماعة';

  @override
  String get prayedCardOnTime => 'في وقتها';

  @override
  String get prayedCardLate => 'متأخر';

  @override
  String get prayedCardMissed => 'لم أصلِّ';

  @override
  String prayedAfterIqama(String prayer) {
    return 'بعد إقامة $prayer';
  }

  @override
  String get prayedClose => 'إغلاق';

  @override
  String prayedSaved(String prayer) {
    return 'سُجِّلت $prayer في «صلواتي»';
  }

  @override
  String get prayedBarDismiss => 'لاحقًا';

  @override
  String get prayedClear => 'إلغاء التسجيل';

  @override
  String prayedAsk(String prayer) {
    return 'كيف صليت $prayer؟';
  }

  @override
  String get trackerNotMarked => 'لم تُسجَّل';

  @override
  String get trackerPrevDay => 'اليوم السابق';

  @override
  String get trackerNextDay => 'اليوم التالي';

  @override
  String get qadaTitle => 'القضاء';

  @override
  String get qadaNote => 'عدّاد خاص بك: أضف ما فاتك، وسجّل ما قضيته.';

  @override
  String qadaAdd(String prayer) {
    return 'أضف $prayer فائتة';
  }

  @override
  String qadaSettle(String prayer) {
    return 'قضيت $prayer';
  }

  @override
  String get weekTitle => 'آخر سبعة أيام';

  @override
  String weekSummary(String n, String total) {
    return 'سجّلت $n من $total صلاة';
  }

  @override
  String weekBreakdown(String onTime, String late, String jamaah) {
    return 'في وقتها $onTime · متأخرة $late · في جماعة $jamaah';
  }

  @override
  String get weekGentle =>
      'كل صلاة تسجّلها تُحسب، ويمكنك البدء من جديد في أي يوم.';

  @override
  String get adhkarTitle => 'الأذكار';

  @override
  String get adhkarMorning => 'الصباح';

  @override
  String get adhkarEvening => 'المساء';

  @override
  String get adhkarReset => 'إعادة العد';

  @override
  String get adhkarSettingsTitle => 'إعدادات الأذكار';

  @override
  String adhkarProgress(String done, String total) {
    return 'أتممت $done من $total';
  }

  @override
  String adhkarCount(String n, String count) {
    return '$n / $count';
  }

  @override
  String get adhkarDetails => 'الفضل والمصدر';

  @override
  String get adhkarFadl => 'الفضل';

  @override
  String get adhkarSource => 'المصدر';

  @override
  String get adhkarChannel => 'تذكير الأذكار';

  @override
  String get adhkarMorningNotice => 'أذكار الصباح';

  @override
  String get adhkarEveningNotice => 'أذكار المساء';

  @override
  String get adhkarMorningReminder => 'تذكير بأذكار الصباح';

  @override
  String get adhkarEveningReminder => 'تذكير بأذكار المساء';

  @override
  String adhkarReminderTime(String time) {
    return 'الوقت: $time';
  }

  @override
  String get salawatTitle => 'تكرار «الصلاة على النبي»';

  @override
  String get salawatNote =>
      'يشغّل الصلاة على النبي بالمقرئ الذي تختاره، على الفترات التي تحددها';

  @override
  String salawatAudioName(String name) {
    return 'الصلاة على النبي — $name';
  }

  @override
  String get salawatPlay => 'تشغيل الصلاة على النبي';

  @override
  String get salawatNoticeTitle => 'الصلاة على النبي';

  @override
  String get salawatReciterTitle => 'مقرئ الصلاة على النبي';

  @override
  String get salawatReciterNote => 'يُستخدم مع الأذان وتذكير الصلاة على النبي';

  @override
  String get salawatReminderHeader => 'تذكير';

  @override
  String get salawatReminderStop => 'إيقاف التذكير';

  @override
  String get salawatReminderMute => 'كتم الصوت';

  @override
  String get salawatReminderUnmute => 'إعادة الصوت';

  @override
  String get salawatReminderClose => 'إغلاق';

  @override
  String get salawatReminderEnded => 'انتهى المقطع. يمكنك تشغيله من جديد.';

  @override
  String get salawatReminderNotLoaded =>
      'التسجيل ليس على الجهاز بعد، ويجري تحميله الآن.';

  @override
  String get salawatTryReminder => 'جرّب التذكير';

  @override
  String get adhkarLibrarySection => 'أذكار وإبتهالات';

  @override
  String get salawatEvery => 'التكرار كل';

  @override
  String get salawatLess => 'أقل';

  @override
  String get salawatMore => 'أكثر';

  @override
  String get salawatMinutes => 'دقائق';

  @override
  String get salawatHours => 'ساعات';

  @override
  String salawatMinNote(String n) {
    return 'أقل فترة $n دقيقة';
  }

  @override
  String get salawatWindow => 'خلال ساعات محددة فقط';

  @override
  String salawatFrom(String time) {
    return 'من: $time';
  }

  @override
  String salawatTo(String time) {
    return 'إلى: $time';
  }

  @override
  String get salawatRulesNote =>
      'لا يُشغَّل الصوت أثناء المكالمات، ويتبع إعداد «عندما يكون الهاتف قيد الاستخدام» في إعدادات الأذان.';

  @override
  String get salawatUnsupported =>
      'تذكير «الصلاة على النبي» متاح على أندرويد وآيفون وماك.';

  @override
  String get prayerPerPrayerTitle => 'أذان كل صلاة';

  @override
  String get prayerPerPrayerNote =>
      'لكل صلاة مؤذنها وطول أذانها إن شئت؛ وإلا فحسب الإعدادات العامة.';

  @override
  String get prayerFollowGeneral => 'حسب الإعدادات العامة';

  @override
  String get prayerGeneralShort => 'حسب العام';

  @override
  String get prayerCustomSetup => 'إعداد خاص';

  @override
  String get prayerSameAsGeneral => 'نفس العام';

  @override
  String get prayerOwnVolume => 'مستوى الصوت';

  @override
  String prayerDownloadMuezzin(String name) {
    return 'تنزيل $name';
  }

  @override
  String get prayerMuezzinFallback =>
      'حتى يكتمل تنزيله يُرفع الأذان بصوت المؤذن العام، ثم بالنغمة الهادئة.';

  @override
  String get prayerTryOwn => 'جرّب';

  @override
  String prayerAdhanSummaryLabel(String prayer, String summary) {
    return '$prayer: $summary';
  }

  @override
  String get qiblaOpenCamera => 'افتح الكاميرا';

  @override
  String get qiblaCloseCamera => 'أغلق الكاميرا';

  @override
  String get qiblaCameraHint =>
      'أمسك الهاتف قائمًا واستدر حتى تصير الكعبة في الوسط.';

  @override
  String get qiblaPlacesTitle => 'أماكني';

  @override
  String qiblaPlacesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n مكان محفوظ',
      many: '$n مكانًا محفوظًا',
      few: '$n أماكن محفوظة',
      two: 'مكانان محفوظان',
      one: 'مكان واحد محفوظ',
    );
    return '$_temp0';
  }

  @override
  String get qiblaPlacesEmpty =>
      'احفظ اتجاه القبلة في بيتك وعملك لتعود إليه بسهولة';

  @override
  String get qiblaPlacesNone =>
      'لا أماكن محفوظة بعد. حين تتجه إلى القبلة في مكان جديد سيقترح تبيان حفظه.';

  @override
  String get qiblaSaveAsk => 'احفظ هذا الاتجاه؟';

  @override
  String get qiblaSaveBody =>
      'احفظ المكان لتجد القبلة فيه لاحقًا بصورة أو علامة.';

  @override
  String get qiblaSave => 'احفظ';

  @override
  String get qiblaNotNow => 'ليس الآن';

  @override
  String qiblaHere(String place) {
    return 'أنت في: $place';
  }

  @override
  String get qiblaAddRoom => 'أضف غرفة';

  @override
  String get qiblaRoomName => 'اسم الغرفة';

  @override
  String get qiblaPlaceName => 'اسم المكان';

  @override
  String get qiblaTakePhoto => 'التقط صورة';

  @override
  String get qiblaRetakePhoto => 'أعد التقاط الصورة';

  @override
  String get qiblaShare => 'مشاركة';

  @override
  String qiblaShareCaption(String room, String place) {
    return 'اتجاه القبلة في $room · $place';
  }

  @override
  String get qiblaMark => 'علامة مكتوبة';

  @override
  String get qiblaMarkHint => 'مثال: القبلة ناحية الشباك';

  @override
  String get qiblaRename => 'إعادة التسمية';

  @override
  String get qiblaChangeKind => 'تغيير النوع';

  @override
  String get qiblaDelete => 'حذف';

  @override
  String qiblaDeleteAsk(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String qiblaSavedAt(String date) {
    return 'حُفظ في $date';
  }

  @override
  String qiblaAccuracy(String deg) {
    return 'دقة البوصلة ±$deg°';
  }

  @override
  String get qiblaPhotoMissing => 'لم تصل الصورة بعد من جهازك الآخر.';

  @override
  String get qiblaLocating => 'جارٍ تحديد موقعك بدقة…';

  @override
  String get qiblaPhotoSaved => 'حُفظت الصورة';

  @override
  String get qiblaPhotoInstruction => 'القبلة في اتجاه السهم';

  @override
  String qiblaRooms(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n غرفة',
      many: '$n غرفة',
      few: '$n غرف',
      two: 'غرفتان',
      one: 'غرفة واحدة',
      zero: 'لا غرف بعد',
    );
    return '$_temp0';
  }

  @override
  String get qiblaKindHome => 'المنزل';

  @override
  String get qiblaKindWork => 'العمل';

  @override
  String get qiblaKindMosque => 'مسجد أو مصلّى';

  @override
  String get qiblaKindFamily => 'بيت العائلة';

  @override
  String get qiblaKindStudy => 'الجامعة أو المدرسة';

  @override
  String get qiblaKindTravel => 'فندق أو سفر';

  @override
  String get qiblaKindOther => 'مكان غير معلوم';

  @override
  String get qiblaRoomLiving => 'غرفة المعيشة';

  @override
  String get qiblaRoomKids => 'غرفة الأطفال';

  @override
  String get qiblaRoomBedroom => 'غرفة النوم';

  @override
  String get qiblaRoomHall => 'الصالة';

  @override
  String get qiblaRoomOffice => 'المكتب';

  @override
  String get qiblaRoomOther => 'غرفة أخرى';

  @override
  String get qiblaCameraDenied =>
      'لم يُسمح باستخدام الكاميرا. يمكنك السماح بها من إعدادات الجهاز، أو متابعة البوصلة.';

  @override
  String get qiblaCameraUnavailable => 'تعذّر تشغيل الكاميرا على هذا الجهاز.';

  @override
  String get qiblaCameraLabel => 'عرض الكاميرا مع سهم اتجاه القبلة';

  @override
  String get qiblaKaaba => 'الكعبة';

  @override
  String get qiblaYou => 'موقعك';

  @override
  String get qiblaDesktopNote =>
      'لا توجد بوصلة في الحاسوب: اتبع الخط على الخريطة وزاوية الاتجاه من الشمال.';

  @override
  String get qiblaMapOffline => 'تعذّر تحميل الخريطة، فرُسم الخط بدونها.';

  @override
  String get qiblaMapAttribution => '© مساهمو OpenStreetMap';

  @override
  String qiblaMapLabel(String place) {
    return 'خريطة: خط من $place إلى الكعبة';
  }

  @override
  String qiblaGuideRightSlight(String deg) {
    return 'لفّ يميناً قليلاً $deg°';
  }

  @override
  String qiblaGuideRight(String deg) {
    return 'لفّ يميناً $deg°';
  }

  @override
  String qiblaGuideLeftSlight(String deg) {
    return 'لفّ شمالاً قليلاً $deg°';
  }

  @override
  String qiblaGuideLeft(String deg) {
    return 'لفّ شمالاً $deg°';
  }

  @override
  String get qiblaToastTitle => 'أنت الآن في اتجاه القبلة';

  @override
  String get qiblaToastSub => 'ثبّت الجهاز';

  @override
  String qiblaBearingRow(String deg) {
    return 'الزاوية من الشمال: $deg°';
  }

  @override
  String qiblaDistanceRow(String km) {
    return 'المسافة: $km كم';
  }

  @override
  String get tafsirSectionTafsirs => 'التفاسير';

  @override
  String get tafsirSectionTranslations => 'الترجمات';

  @override
  String get tafsirKeepOne => 'يبقى نص واحد ظاهرا على الأقل';

  @override
  String get tafsirLibrary => 'مكتبة التفاسير';

  @override
  String get tafsirLibraryHint =>
      'تفاسير أخرى تنزّلها عند الحاجة، تظهر بعد التنزيل في قائمة التفاسير';

  @override
  String tafsirLibraryAuthor(String author, String year) {
    return '$author (ت $yearهـ)';
  }

  @override
  String get tafsirPackDelete => 'حذف';

  @override
  String tafsirPackDeleteLabel(String title) {
    return 'حذف $title';
  }

  @override
  String tafsirPackDownloadLabel(String title) {
    return 'تنزيل $title';
  }

  @override
  String get tafsirPackInstalled => 'منزّل';

  @override
  String deleteDownloadTitle(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String get deleteDownloadBody =>
      'سيُحذف من جهازك ويمكنك تنزيله مرة أخرى في أي وقت.';

  @override
  String deleteDownloadSize(String size) {
    return 'تتوفر بحذفه مساحة $size.';
  }

  @override
  String downloadDoneOne(String name) {
    return 'اكتمل تنزيل «$name»';
  }

  @override
  String downloadDoneTwo(String a, String b) {
    return 'اكتمل تنزيل «$a» و«$b»';
  }

  @override
  String downloadDoneMany(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اكتمل تنزيل $n عنصرًا',
      few: 'اكتمل تنزيل $n عناصر',
      two: 'اكتمل تنزيل عنصرين',
    );
    return '$_temp0';
  }

  @override
  String downloadFailedOne(String name) {
    return 'تعذّر تنزيل «$name»';
  }

  @override
  String downloadFailedTwo(String a, String b) {
    return 'تعذّر تنزيل «$a» و«$b»';
  }

  @override
  String downloadFailedMany(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّر تنزيل $n عنصرًا',
      few: 'تعذّر تنزيل $n عناصر',
      two: 'تعذّر تنزيل عنصرين',
    );
    return '$_temp0';
  }

  @override
  String get tasmeeModelName => 'نموذج التسميع';

  @override
  String tafsirVerseHeader(String surah, String ayah) {
    return '$surah · الآية $ayah';
  }

  @override
  String get tafsirPauseVerse => 'إيقاف مؤقت';

  @override
  String get tafsirRepeatVerse => 'كرّر الآية';

  @override
  String get downloadsSectionTafsir => 'التفاسير ومعاني القرآن';

  @override
  String get downloadsGroupTafsir => 'التفاسير';

  @override
  String get downloadsGroupSciences => 'علوم القرآن';

  @override
  String get downloadsGroupTranslations => 'الترجمات';

  @override
  String get downloadsSectionTools => 'أدوات';

  @override
  String downloadsCentury(String n) {
    return 'القرن $n الهجري';
  }

  @override
  String get downloadAllGroup => 'تنزيل الكل';

  @override
  String downloadAllConfirmTitle(String count) {
    return 'تنزيل $count من الكتب؟';
  }

  @override
  String downloadAllConfirmBody(String size) {
    return 'الحجم الإجمالي: $size. يُنزَّل في الخلفية، ويمكنك إيقافه في أي وقت.';
  }

  @override
  String get downloadAllConfirmOk => 'تنزيل';

  @override
  String get librarySearchHint => 'ابحث بالاسم أو المؤلف';

  @override
  String get libraryFilterAll => 'الكل';

  @override
  String get libraryFilterOnDevice => 'على الجهاز';

  @override
  String get libraryFilterAvailable => 'متاح';

  @override
  String libraryShowInTafsir(String title) {
    return 'إظهار «$title» في التفسير';
  }

  @override
  String downloadCancelItem(String title) {
    return 'إلغاء تنزيل $title';
  }

  @override
  String downloadItem(String title) {
    return 'تنزيل $title';
  }

  @override
  String get libraryNoMatch => 'لا نتائج';

  @override
  String tafsirCoverage(String percent) {
    return 'التغطية $percent٪';
  }

  @override
  String tafsirPackNotCovered(String title) {
    return 'لا يذكر «$title» شيئًا في هذه الآية';
  }

  @override
  String get tafsirPackPreviousCovered => 'الآية السابقة التي يفسّرها';

  @override
  String get tafsirPackNextCovered => 'الآية التالية التي يفسّرها';

  @override
  String get tafsirCoverageFull => 'القرآن كاملًا';

  @override
  String get tafsirOpenIndex => 'فتح الفهرس للانتقال إلى سورة أو آية';

  @override
  String get trackerMarkAll => 'صلّيت الكل';

  @override
  String get trackerMarkAllHint => 'يتاح بعد دخول وقت العشاء';

  @override
  String get tasbihPostPrayer => 'تسبيح ختام الصلاة';

  @override
  String get tasbihPostPrayer99 => '٩٩: ثلاث وثلاثون لكلٍّ';

  @override
  String get tasbihPostPrayer100 => '١٠٠: والتمام بالتهليل';

  @override
  String get nextPrayerLabel => 'الصلاة القادمة';

  @override
  String nextPrayerAdhanAt(String time) {
    return 'الأذان $time';
  }

  @override
  String get nextPrayerSetupBody =>
      'اختر مدينتك لتظهر الصلاة القادمة والوقت المتبقي على أذانها.';

  @override
  String get nextPrayerOpenHint => 'يفتح مواقيت الصلاة';

  @override
  String get homeContinueButton => 'تابع القراءة';

  @override
  String get hifzLadderMemorized => 'محفوظ';

  @override
  String get hifzLadderMastered => 'متقن';

  @override
  String get hifzLadderRange => 'من الجزء ١ إلى ٣٠';

  @override
  String hifzLadderJuz(String juz, String memorized, String mastered) {
    return 'الجزء $juz: محفوظ $memorized٪، متقن $mastered٪';
  }

  @override
  String get downloadsStorageTitle => 'المساحة المستخدمة';

  @override
  String downloadsStorageTotal(String size) {
    return '$size على جهازك';
  }

  @override
  String get downloadsStorageOther => 'أخرى';

  @override
  String downloadsSizeGb(String gb) {
    return '$gb جيجا';
  }

  @override
  String get downloadsSearchAll => 'ابحث في كل التحميلات…';

  @override
  String get downloadsSearchSection => 'ابحث في هذا القسم…';

  @override
  String downloadsActiveBanner(String count, String percent) {
    return '$count قيد التحميل · $percent';
  }

  @override
  String get downloadsActiveShow => 'عرض';

  @override
  String get downloadsActiveTitle => 'التحميلات الجارية';

  @override
  String get downloadsActiveNone => 'لا تحميلات جارية الآن';

  @override
  String downloadsTileOnDevice(String count, String size) {
    return '$count على جهازك · $size';
  }

  @override
  String downloadsTileNone(String count) {
    return '$count متاح للتنزيل';
  }

  @override
  String downloadsCountOf(String count, String total) {
    return '$count من $total';
  }

  @override
  String get downloadsHeaderOnDevice => 'على جهازك';

  @override
  String get downloadsHeaderAvailable => 'متاح للتنزيل';

  @override
  String get downloadsFilterOnDevice => 'على جهازي';

  @override
  String get adhanSettingsCard => 'إعدادات الأذان';

  @override
  String searchScopeTooltip(String scope) {
    return 'النطاق: $scope';
  }

  @override
  String get backAgainToExit => 'اضغط مرة أخرى للخروج';

  @override
  String get homeStartButton => 'ابدأ القراءة';

  @override
  String get adhanPreviewMissing =>
      'صوت المؤذن المختار غير محمّل على الجهاز. حمّله من مكتبة الأذان أولًا.';

  @override
  String get settingsGroupDesktop => 'على الكمبيوتر';

  @override
  String get desktopPlaceMac => 'في شريط القوائم أعلى الشاشة';

  @override
  String get desktopPlaceWindows => 'بجانب الساعة';

  @override
  String get desktopPlaceLinux => 'في شريط النظام';

  @override
  String get desktopCloseAskTitle => 'إبقاء تبيان يعمل في الخلفية؟';

  @override
  String desktopCloseAskBody(String place) {
    return 'لديك تنبيهات مفعّلة، مثل الأذان أو الأذكار، ولن تصل إذا أُغلق التطبيق تمامًا. يمكن أن يبقى يعمل $place ويبدأ مع تشغيل الجهاز، ويمكنك تغيير ذلك من الإعدادات.';
  }

  @override
  String get desktopCloseKeep => 'إبقاؤه في الخلفية';

  @override
  String get desktopCloseQuit => 'إغلاقه تمامًا';

  @override
  String get desktopOnClose => 'عند إغلاق النافذة';

  @override
  String get desktopCloseBackground => 'يبقى يعمل في الخلفية';

  @override
  String desktopCloseBackgroundHint(String place) {
    return 'تبقى أيقونة تبيان $place، فيصل الأذان والتذكيرات';
  }

  @override
  String get desktopCloseQuitOption => 'يُغلق تمامًا';

  @override
  String get desktopCloseQuitHint =>
      'ينتهي التطبيق مع النافذة، ولا يُسمع الأذان حتى تفتحه';

  @override
  String get desktopCloseAskOption => 'يسأل عند الإغلاق';

  @override
  String get desktopCloseAskHint => 'إذا كان لديك تنبيه مفعّل';

  @override
  String get desktopOnMinimize => 'عند التصغير';

  @override
  String desktopMinimizeNormal(String bar) {
    return 'يُصغَّر إلى $bar';
  }

  @override
  String desktopMinimizeTray(String place) {
    return 'يختفي وتبقى أيقونته $place';
  }

  @override
  String get desktopTaskbar => 'شريط المهام';

  @override
  String get desktopTaskbarMac => 'شريط Dock';

  @override
  String get backgroundExitTitle => 'إبقاء تبيان في الخلفية؟';

  @override
  String get backgroundExitBody =>
      'يمكنك الرجوع إلى الشاشة الرئيسية للجهاز وإبقاء تبيان في الخلفية.';

  @override
  String get backgroundExitRemember => 'تذكّر اختياري دائمًا';

  @override
  String get backgroundExitReset => 'إعادة ضبط اختيار الإبقاء في الخلفية';

  @override
  String get desktopRememberChoice => 'تذكّر اختياري';

  @override
  String get desktopShortcutAdd => 'إضافة اختصار على سطح المكتب';

  @override
  String get desktopShortcutDone => 'أُضيف اختصار تبيان إلى سطح المكتب';

  @override
  String get desktopShortcutFailed => 'تعذّرت إضافة الاختصار إلى سطح المكتب';

  @override
  String get desktopQuitAskTitle => 'إنهاء تبيان؟';

  @override
  String desktopQuitAskBody(String place) {
    return 'لديك تنبيهات مفعّلة، مثل الأذان أو الأذكار. إذا أُنهي التطبيق فلن يُسمع الأذان حتى تفتحه مرة أخرى. يمكن أن يبقى يعمل $place.';
  }

  @override
  String get homeMushafHint => 'القراءة في صفحات المصحف';

  @override
  String get homeListenHint => 'التلاوات والقرّاء';

  @override
  String sgDays(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String sgPages(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count صفحة',
      many: '$count صفحة',
      few: '$count صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
    );
    return '$_temp0';
  }

  @override
  String sgPagesObl(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count صفحة',
      many: '$count صفحة',
      few: '$count صفحات',
      two: 'صفحتين',
      one: 'صفحة واحدة',
    );
    return '$_temp0';
  }

  @override
  String sgDaysObl(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومين',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String sgDaysBy(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'بـ$count يوم',
      many: 'بـ$count يومًا',
      few: 'بـ$count أيام',
      two: 'بيومين',
      one: 'بيوم واحد',
    );
    return '$_temp0';
  }

  @override
  String sgWords(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count كلمة',
      many: '$count كلمة',
      few: '$count كلمات',
      two: 'كلمتان',
      one: 'كلمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String sgSessions(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count جلسة',
      many: '$count جلسة',
      few: '$count جلسات',
      two: 'جلستان',
      one: 'جلسة واحدة',
    );
    return '$_temp0';
  }

  @override
  String sgNotes(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count ملاحظة',
      many: '$count ملاحظة',
      few: '$count ملاحظات',
      two: 'ملاحظتان',
      one: 'ملاحظة واحدة',
    );
    return '$_temp0';
  }

  @override
  String sgMinutes(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتين',
      one: 'دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String sgTimes(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count مرة',
      many: '$count مرة',
      few: '$count مرات',
      two: 'مرتان',
      one: 'مرة واحدة',
    );
    return '$_temp0';
  }

  @override
  String sgSurahs(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count سورة',
      many: '$count سورة',
      few: '$count سور',
      two: 'سورتان',
      one: 'سورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get sgKindMemoryReview => 'مراجعة الحفظ';

  @override
  String get sgKindMutashabihat => 'المتشابهات';

  @override
  String get sgKindWirdPace => 'الورد';

  @override
  String get sgKindKhatmaSchedule => 'الختمة في موعدها';

  @override
  String get sgKindAdhanIqama => 'بين الأذان والإقامة';

  @override
  String get sgKindReflectVerses => 'آيات للتدبّر';

  @override
  String get sgKindAfterLapse => 'بعد الانقطاع';

  @override
  String get sgKindWeeklySummary => 'ملخص الأسبوع';

  @override
  String get sgKindReflectionNotes => 'ملاحظات التدبّر';

  @override
  String get sgKindTafsir => 'التفسير';

  @override
  String get sgKindAdhkar => 'التسبيح والأذكار';

  @override
  String get sgKindDiscover => 'اكتشف تبيان';

  @override
  String get sgLater => 'لاحقًا';

  @override
  String get sgWhy => 'لماذا؟';

  @override
  String get sgWhyTitle => 'لماذا هذا الاقتراح؟';

  @override
  String get sgKindOff => 'لا تقترح هذا النوع مرة أخرى';

  @override
  String get sgKindOffDone => 'لن يُقترح هذا النوع. يمكنك إعادته من الإعدادات.';

  @override
  String get sgOnDevice =>
      'هذه المعلومات محسوبة على جهازك فقط، ولا يخرج منها شيء إلى أي خادم.';

  @override
  String sgVerse(String surah, String ayah) {
    return '$surah $ayah';
  }

  @override
  String sgMemoryTitle(String surah) {
    return 'سورة $surah تحتاج مراجعة';
  }

  @override
  String sgMemoryDueBody(String days) {
    return 'حلّ موعد مراجعتها منذ $days.';
  }

  @override
  String get sgMemoryDueToday => 'حلّ موعد مراجعتها اليوم.';

  @override
  String sgMemorySlipsBody(String words) {
    return '$words في تسميعك الأخير لها.';
  }

  @override
  String get sgTasmeeNow => 'سمّع الآن';

  @override
  String get sgMutTitle => 'تخلط بين آيتين متشابهتين';

  @override
  String sgMutBody(String a, String b) {
    return '$a و$b.';
  }

  @override
  String get sgMutAction => 'قارن الآيتين';

  @override
  String sgWirdTitle(String pages, String juz) {
    return 'بقيت $pages لإتمام الجزء $juz';
  }

  @override
  String sgWirdTitleNoJuz(String pages) {
    return 'بقيت $pages من ورد اليوم';
  }

  @override
  String sgWirdBody(String minutes) {
    return 'نحو $minutes بسرعتك المعتادة.';
  }

  @override
  String get sgReadNow => 'اقرأ الآن';

  @override
  String sgLateTitle(String days) {
    return 'على سرعتك ستختم بعد موعدك $days';
  }

  @override
  String sgLateBody(String pages) {
    return 'أنت متأخر $pages، ويمكنك تعديل الوتيرة.';
  }

  @override
  String get sgLateAction => 'عدّل الوتيرة';

  @override
  String sgIqamaTitle(String minutes, String pages) {
    return 'لديك نحو $minutes: $pages من وردك';
  }

  @override
  String get sgIqamaBody => 'يظهر هذا بعد الأذان فقط.';

  @override
  String get sgReflectTitle => 'آية قريبة في المعنى من ملاحظتك الأخيرة';

  @override
  String sgReflectBody(String verse) {
    return '$verse، وجدها البحث بالمعنى في التطبيق.';
  }

  @override
  String get sgReflectAction => 'تدبّر الآية';

  @override
  String get sgLapseTitle => 'ورد أخفّ ليومين حتى تعود لعادتك';

  @override
  String sgLapseBody(String pages, String usual) {
    return '$pages بدل $usual.';
  }

  @override
  String get sgStart => 'ابدأ';

  @override
  String get sgWeekTitle => 'أسبوعك مع القرآن';

  @override
  String sgWeekBody(String pages, String days, String surahs) {
    return '$pages في $days، وسمّعت $surahs.';
  }

  @override
  String sgWeekBodyRead(String pages, String days) {
    return '$pages في $days.';
  }

  @override
  String sgSurahsObl(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count سورة',
      many: '$count سورة',
      few: '$count سور',
      two: 'سورتين',
      one: 'سورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String sgWeekWeakest(String surah) {
    return 'تحتاج سورة $surah إلى مراجعة هذا الأسبوع.';
  }

  @override
  String sgWeekAction(String surah) {
    return 'ابدأ بسورة $surah';
  }

  @override
  String get sgWeekOpen => 'افتح الملخص';

  @override
  String sgNotesTitle(String notes, String surah) {
    return 'لك $notes على سورة $surah';
  }

  @override
  String get sgNotesBody => 'اقرأها قبل ورد اليوم.';

  @override
  String get sgNotesAction => 'افتح الملاحظات';

  @override
  String get sgTafsirTitle => 'تفسير ورد اليوم جاهز';

  @override
  String sgTafsirBody(String verse) {
    return 'يبدأ من $verse.';
  }

  @override
  String get sgTafsirAction => 'افتح التفسير';

  @override
  String get sgAdhkarMorningTitle => 'لم تقرأ أذكار الصباح بعد';

  @override
  String get sgAdhkarEveningTitle => 'لم تقرأ أذكار المساء بعد';

  @override
  String get sgAdhkarBody => 'مضى وقتك المعتاد لها.';

  @override
  String get sgAdhkarAction => 'اقرأ الأذكار';

  @override
  String get sgDiscTasmeeTitle => 'تبيان يسمع تلاوتك ويصحّحها';

  @override
  String get sgDiscTasmeeBody =>
      'اقرأ من حفظك، ويُظهر لك التطبيق مواضع الخطأ كلمةً كلمة، على جهازك دون إنترنت.';

  @override
  String get sgDiscTasmeeAction => 'جرّب التسميع';

  @override
  String get sgDiscWidgetTitle => 'ضع آية اليوم على الشاشة الرئيسية لهاتفك';

  @override
  String get sgDiscWidgetBody =>
      'أدوات تبيان تعرض الآية وورد اليوم دون فتح التطبيق.';

  @override
  String get sgDiscWidgetAction => 'اعرف الطريقة';

  @override
  String get sgDiscNightTitle => 'جرّب الوضع الليلي للقراءة مساءً';

  @override
  String get sgDiscNightBody => 'تقرأ ليلًا بالشكل الفاتح.';

  @override
  String get sgDiscNightAction => 'افتح المظهر';

  @override
  String get sgDiscTafsirTitle => 'نزّل التفسير للقراءة دون إنترنت';

  @override
  String get sgDiscTafsirBody =>
      'تفتح التفسير كثيرًا، ويمكنك تنزيل تفاسير أخرى إلى جهازك.';

  @override
  String get sgDiscTafsirAction => 'افتح التنزيلات';

  @override
  String get sgDiscQiblaTitle => 'احفظ القبلة في أماكنك';

  @override
  String get sgDiscQiblaBody => 'تفتح القبلة كثيرًا؛ احفظ اتجاهها في «أماكني».';

  @override
  String get sgDiscQiblaAction => 'افتح أماكني';

  @override
  String get syncGroupTitle => 'مزامنة بين أجهزتك';

  @override
  String get sgDiscSyncTitle => 'زامن بين أجهزتك';

  @override
  String get sgDiscSyncBody =>
      'فعّل المزامنة مرة واحدة، وتنتقل الفواصل والعلامات والختمات والمسبحة بين أجهزتك تلقائيًا عبر حسابك أنت، دون حساب في تبيان.';

  @override
  String get sgDiscSyncAction => 'افتح المزامنة';

  @override
  String sgRsSrsDue(String days) {
    return 'حلّ موعد مراجعتها في المراجعة المتباعدة منذ $days.';
  }

  @override
  String get sgRsSrsToday => 'حلّ اليوم موعد مراجعتها في المراجعة المتباعدة.';

  @override
  String sgRsMistakes(String surah, String words) {
    return 'في تسميعك الأخير لسورة $surah: $words.';
  }

  @override
  String sgRsConfused(String sessions) {
    return 'تكرّر الخلط بين الآيتين في $sessions تسميع.';
  }

  @override
  String sgRsWirdLeft(String pages, String minutes) {
    return 'بقي من ورد اليوم $pages، نحو $minutes.';
  }

  @override
  String sgRsLate(String days) {
    return 'على سرعتك الحالية تنتهي الختمة بعد موعدها $days.';
  }

  @override
  String get sgRsAdhan => 'أُذِّن للصلاة قبل قليل، وفي وردك صفحات باقية.';

  @override
  String sgRsLatestNote(String verse) {
    return 'كتبت ملاحظتك الأخيرة على $verse.';
  }

  @override
  String get sgRsMeaning => 'وُجدت الآية بالبحث بالمعنى في التطبيق، على جهازك.';

  @override
  String sgRsNoReading(String days) {
    return 'لم تقرأ منذ $days.';
  }

  @override
  String get sgRsFriday => 'اليوم الجمعة، وهذا ملخص أسبوعك.';

  @override
  String sgRsNotes(String notes, String surah) {
    return 'كتبت $notes على سورة $surah، وفيها ورد اليوم.';
  }

  @override
  String sgRsTafsir(String uses) {
    return 'فتحت التفسير $uses.';
  }

  @override
  String get sgRsAdhkarMorning =>
      'مضى وقتك المعتاد لأذكار الصباح ولم تُقرأ بعد.';

  @override
  String get sgRsAdhkarEvening =>
      'مضى وقتك المعتاد لأذكار المساء ولم تُقرأ بعد.';

  @override
  String get sgRsUnused =>
      'لم تستخدم هذه الميزة بعد، ولا يُقترح عليك إلا مرة واحدة.';

  @override
  String get sgSettingsTitle => 'الاقتراحات';

  @override
  String get sgSettingsHint =>
      'كارت واحد في الرئيسية يتعلّم من قراءتك على جهازك';

  @override
  String get sgSettingsCard => 'كارت الاقتراحات في الرئيسية';

  @override
  String get sgSettingsNotify => 'إشعار الاقتراحات';

  @override
  String get sgSettingsNotifyHint =>
      'إشعار واحد في اليوم على الأكثر، في وقت قراءتك المعتاد، ويُدمج مع تذكير الورد.';

  @override
  String get sgSettingsKinds => 'الأنواع';

  @override
  String get sgSettingsPrivacy =>
      'تُحسب الاقتراحات على جهازك من قراءتك وتسميعك، ولا يخرج منها شيء إلى أي خادم. وما تعلّمه التطبيق يُنسخ احتياطيًا ويتزامن مع أجهزتك عبر حسابك فقط.';

  @override
  String get sgClear => 'امسح ما تعلّمه التطبيق';

  @override
  String get sgClearConfirm =>
      'سيُمسح ما تعلّمه التطبيق على هذا الجهاز، وعلى أجهزتك الأخرى عند المزامنة. لا تتأثر قراءتك ولا حفظك ولا ملاحظاتك.';

  @override
  String get sgClearDone => 'مُسح ما تعلّمه التطبيق.';

  @override
  String get sgCancel => 'إلغاء';

  @override
  String get sgMore => 'المزيد';

  @override
  String get sgRamadanPreview => 'معاينة خطة رمضان';

  @override
  String get sgNotifyChannel => 'الاقتراحات';

  @override
  String get sgNotifyTitle => 'تبيان';

  @override
  String get sgCompareTitle => 'آيتان متشابهتان';

  @override
  String get sgCompareHint => 'الكلمات المختلفة بين الآيتين مميّزة.';

  @override
  String get sgCompareTasmee => 'سمّع الآيتين';

  @override
  String get hpTitle => 'خطة الحفظ';

  @override
  String get hpNewToday => 'الحفظ الجديد اليوم';

  @override
  String hpNewAmount(String verses, String surah) {
    return '$verses من سورة $surah';
  }

  @override
  String hpLowered(String base, String retention) {
    return 'خُفّضت من $base لأن تثبيت الأسبوع الماضي $retention. حين يتجاوز ٨٥٪ تعود إلى $base.';
  }

  @override
  String hpRaised(String base, String retention) {
    return 'رُفعت من $base لأن تثبيت الأسبوع الماضي $retention.';
  }

  @override
  String hpKept(String retention) {
    return 'تثبيت الأسبوع الماضي $retention، فبقي المقدار كما هو.';
  }

  @override
  String hpNoData(String base) {
    return 'لا تسميع في الأسبوع الماضي بعد؛ المقدار المعتاد $base.';
  }

  @override
  String get hpWeekly => 'تثبيت كل أسبوع';

  @override
  String get hpThisWeek => 'هذا الأسبوع';

  @override
  String get hpStart => 'ابدأ الحفظ';

  @override
  String get hpReviewFirst => 'راجع أولًا';

  @override
  String get hpReviewToday => 'مراجعة اليوم';

  @override
  String get hpWeakVerses => 'آيات ضعيفة';

  @override
  String get hpPace => 'الوتيرة المقترحة';

  @override
  String hpPaceValue(String from, String to) {
    return '$from–$to آيات يوميًا';
  }

  @override
  String get hpNothingDue => 'لا مراجعة مستحقة';

  @override
  String get hpReviewNote => 'المراجعة تسبق الحفظ الجديد دائمًا.';

  @override
  String get hpDone => 'أتممت المصحف حفظًا، فالخطة مراجعة فقط.';

  @override
  String jrTitle(String surah) {
    return 'رحلة سورة $surah';
  }

  @override
  String get jrRead => 'اقرأ السورة';

  @override
  String get jrListen => 'استمع إليها';

  @override
  String get jrTafsir => 'اقرأ تفسيرها';

  @override
  String get jrTadabbur => 'تدبّر آية';

  @override
  String get jrMemorize => 'احفظها';

  @override
  String get jrTasmee => 'سمّعها';

  @override
  String jrContinue(String step) {
    return 'تابع: $step';
  }

  @override
  String get jrDone => 'أتممت رحلة هذه السورة.';

  @override
  String get jrHint =>
      'الخطوات تُسجَّل وحدها من استخدامك، وكل خطوة تفتح مكانها.';

  @override
  String get jrPick => 'اختر سورة';

  @override
  String get jrNoteHint => 'اكتب ملاحظة';

  @override
  String jrMemorized(String n) {
    return '$n آية محفوظة';
  }

  @override
  String get mapTitle => 'خريطة المصحف';

  @override
  String get mapRead => 'قرأت';

  @override
  String get mapMemorized => 'حفظت';

  @override
  String get mapUnread => 'لم تُقرأ';

  @override
  String get mapReadLegend => 'قُرئت';

  @override
  String get mapMemorizedLegend => 'محفوظة';

  @override
  String get mapReview => 'تحتاج مراجعة';

  @override
  String mapPagesValue(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n صفحة',
      many: '$n صفحة',
      few: '$n صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
      zero: 'لا صفحات',
    );
    return '$_temp0';
  }

  @override
  String mapSurahsValue(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n سورة',
      many: '$n سورة',
      few: '$n سور',
      two: 'سورتان',
      one: 'سورة واحدة',
      zero: 'لا سور',
    );
    return '$_temp0';
  }

  @override
  String get mapHint =>
      'اضغط أي مربع يفتح الصفحة في المصحف. المربعات البرتقالية تفتح تسميعها.';

  @override
  String get mapSurahHint =>
      'في هذه الرواية تُعرض السور، واضغط أي سورة لتفتحها.';

  @override
  String mapCellPage(String n) {
    return 'صفحة $n';
  }

  @override
  String rmTitle(String year) {
    return 'خطة رمضان $year';
  }

  @override
  String rmBefore(String days) {
    return 'قبل رمضان $days';
  }

  @override
  String get rmHeadlineTwo => 'ختمتان في رمضان؟ ممكن على سرعتك';

  @override
  String get rmHeadlineOne => 'ختمة في رمضان على سرعتك';

  @override
  String rmBody(String minutes, String pages, String perPrayer, String each) {
    return 'سرعتك نحو $minutes للصفحة. تحتاج $pages يوميًا: $perPrayer بعد كل صلاة، نحو $each.';
  }

  @override
  String get rmAfterFajr => 'بعد الفجر';

  @override
  String get rmAfterDhuhrAsr => 'بعد الظهر والعصر';

  @override
  String get rmAfterMaghribIsha => 'بعد المغرب والعشاء';

  @override
  String get rmLastTen => 'العشر الأواخر';

  @override
  String get rmLastTenValue => 'مراجعة جزء عمّ';

  @override
  String get rmAdopt => 'اعتمد الخطة';

  @override
  String get rmOne => 'ختمة واحدة';

  @override
  String get rmTwo => 'ختمتان';

  @override
  String get rmAdopted => 'أُنشئت الختمة وتذكيراتها.';

  @override
  String rmKhatmaTitle(String year) {
    return 'ختمة رمضان $year';
  }

  @override
  String get rmNotYet => 'تظهر خطة رمضان قبل رمضان بأسبوعين وفي أثنائه.';

  @override
  String get rmTimesNote => 'المواعيد من مواقيت الصلاة في مدينتك.';

  @override
  String get rmPreviewNote => 'معاينة بتاريخ تجريبي.';

  @override
  String rmDaysLeft(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return 'باقي $_temp0 من رمضان';
  }

  @override
  String get rmCardTitle => 'خطة رمضان جاهزة';

  @override
  String get sgHomeMore => 'الخطة والخريطة والرحلة';

  @override
  String get sgKindAdhanHealth => 'الأذان';

  @override
  String get sgRsAdhanBlocked =>
      'الأذان مفعَّل، وإعداد في الجهاز يمنعه من العمل كما ينبغي.';

  @override
  String get sgAdhanFixed => 'تمّ: الأذان جاهز.';

  @override
  String get sgAdhanNotifTitle => 'الأذان لن يظهر: الإشعارات مقفولة';

  @override
  String get sgAdhkarNotifTitle => 'تذكيرات الأذكار لن تصلك: الإشعارات مقفولة';

  @override
  String get sgAdhkarNotifBody =>
      'اسمح لتبيان بالإشعارات لتصلك تذكيرات أذكار الصباح والمساء و«الصلاة على النبي» في وقتها.';

  @override
  String get sgAdhkarNotifAction => 'اسمح بالإشعارات';

  @override
  String get sgAdhkarChannelTitle =>
      'إشعارات «تذكير الأذكار» مكتومة أو مخفَّضة';

  @override
  String get sgAdhkarChannelBody =>
      'فعِّل إشعارات «تذكير الأذكار» واجعلها بارزة لتظهر في وقتها.';

  @override
  String get sgAdhkarChannelAction => 'افتح إعداد إشعارات الأذكار';

  @override
  String get sgAdhkarExactTitle =>
      'تذكير «الصلاة على النبي» قد يتأخر: إذن المنبّهات مقفول';

  @override
  String get sgAdhkarExactBody =>
      'فعِّل «المنبّهات والتذكيرات» لتبيان ليأتي التذكير في وقته تمامًا.';

  @override
  String get sgAdhkarExactAction => 'فعِّل المنبّهات';

  @override
  String get sgAdhkarAudioTitle =>
      'تسجيل الشيخ المختار للصلاة على النبي غير محمَّل';

  @override
  String get sgAdhkarAudioBody =>
      'حمِّل تسجيل الشيخ الذي اخترته ليُسمع التذكير بصوته.';

  @override
  String get sgAdhkarAudioAction => 'حمِّل التسجيل';

  @override
  String get sgAdhkarBatteryTitle => 'توفير البطارية قد يؤخّر تذكيرات الأذكار';

  @override
  String get sgAdhkarBatteryBody =>
      'افتح «البطارية» واختر «غير مقيّد» ليصل التذكير في وقته.';

  @override
  String get sgAdhkarBatteryAction => 'افتح إعداد البطارية';

  @override
  String get sgAdhkarFixed => 'تمّ: تذكيرات الأذكار جاهزة.';

  @override
  String get sgAdhanNotifBody => 'اسمح لتبيان بالإشعارات ليصلك الأذان في وقته.';

  @override
  String get sgAdhanNotifAction => 'اسمح بالإشعارات';

  @override
  String get sgAdhanExactTitle => 'الأذان لن يعمل في وقته: إذن المنبّهات مقفول';

  @override
  String get sgAdhanExactBody =>
      'فعِّل «المنبّهات والتذكيرات» لتبيان ليُرفع الأذان في وقته تمامًا.';

  @override
  String get sgAdhanExactAction => 'فعِّل المنبّهات';

  @override
  String get sgAdhanChannelTitle => 'إشعارات الأذان مكتومة أو مخفَّضة';

  @override
  String get sgAdhanChannelBody =>
      'اجعل أهمية إشعارات الأذان «عاجلة» ليظهر ويُسمع.';

  @override
  String get sgAdhanChannelAction => 'افتح إعداد إشعارات الأذان';

  @override
  String get sgAdhanFullTitle => 'لن يظهر الأذان بملء الشاشة على شاشة القفل';

  @override
  String get sgAdhanFullBody =>
      'اسمح لتبيان بإشعارات ملء الشاشة ليظهر الأذان والهاتف مقفول.';

  @override
  String get sgAdhanFullAction => 'اسمح بملء الشاشة';

  @override
  String get sgAdhanBatteryTitle => 'توفير البطارية قد يؤخّر الأذان';

  @override
  String get sgAdhanBatteryBody =>
      'افتح «البطارية» واختر «غير مقيّد» ليُرفع الأذان في وقته.';

  @override
  String get sgAdhanBatteryAction => 'افتح إعداد البطارية';

  @override
  String get iqamaSection => 'الإقامة';

  @override
  String get iqamaNote =>
      'الدقائق بين الأذان والإقامة لكل صلاة، كما في أغلب مساجد مصر. يأتي سؤال «هل صليت؟» بعد الإقامة بخمس دقائق، ويستعملها اقتراح «بين الأذان والإقامة».';

  @override
  String iqamaReset(String minutes) {
    return 'استعادة الافتراضي ($minutes)';
  }

  @override
  String iqamaLess(String prayer) {
    return 'إنقاص دقائق إقامة $prayer';
  }

  @override
  String iqamaMore(String prayer) {
    return 'زيادة دقائق إقامة $prayer';
  }

  @override
  String iqamaValue(String prayer, String minutes) {
    return 'إقامة $prayer بعد الأذان بـ $minutes';
  }

  @override
  String prayedAskTitle(String prayer) {
    return 'هل صليت $prayer؟';
  }

  @override
  String get prayedAskBody => 'اضغط «نعم، صليت» لتسجيلها في «صلواتي».';

  @override
  String get prayedAskYes => 'نعم، صليت';

  @override
  String get prayedAskChannel => 'هل صليت؟';

  @override
  String hcHifzDue(String count) {
    return 'المراجعة المستحقة اليوم: $count';
  }

  @override
  String hcHifzNew(String verses) {
    return 'الجديد اليوم: $verses';
  }

  @override
  String hcMapRead(String percent) {
    return '$percent من المصحف مقروء';
  }

  @override
  String hcJourneyStep(String surah, String step, String total) {
    return '$surah: الخطوة $step من $total';
  }

  @override
  String hcJourneyDone(String surah) {
    return '$surah: أتممت الرحلة';
  }

  @override
  String get sgPreviewGroup => 'معاينة';

  @override
  String get sgRamadanPreviewNote =>
      'تظهر الخطة قبل رمضان بأسبوعين وفي أثنائه؛ هذه معاينة لها الآن.';

  @override
  String get deleteDownloadOk => 'احذف';

  @override
  String deleteDownloadButton(String name) {
    return 'حذف $name';
  }

  @override
  String deleteInUseTitle(String name) {
    return '«$name» مفتوح للقراءة';
  }

  @override
  String get deleteInUseBody =>
      'لا يُحذف المصحف الذي تقرأ به الآن. انتقل إلى مصحف آخر أولًا.';

  @override
  String deleteInUseSwitch(String name) {
    return 'انتقل إلى $name واحذف';
  }

  @override
  String get guideHow => 'كيف؟';

  @override
  String get guideSheetTitle => 'خطوات الإعداد';

  @override
  String guideStepLabel(String n) {
    return 'الخطوة $n';
  }

  @override
  String get guideOpen => 'افتح الإعداد';

  @override
  String get guideDone => 'تمّ';

  @override
  String get guideOpens => 'يفتح الزر صفحة تبيان في إعدادات الجهاز.';

  @override
  String get guideComeBack => 'ثم عُد إلى تبيان، وسيتحقق التطبيق تلقائيًا.';

  @override
  String guideTap(String item) {
    return 'اضغط «$item».';
  }

  @override
  String guideTurnOn(String item) {
    return 'فعِّل «$item».';
  }

  @override
  String guideChoose(String item) {
    return 'اختر «$item».';
  }

  @override
  String get gmSettings => 'الإعدادات';

  @override
  String get gmApps => 'التطبيقات';

  @override
  String get gmAppInfo => 'معلومات التطبيق';

  @override
  String get gmNotifications => 'الإشعارات';

  @override
  String get gmAllowNotifications => 'السماح بالإشعارات';

  @override
  String get gmAdhanChannel => 'الأذان';

  @override
  String get gmAdhkarChannel => 'تذكير الأذكار';

  @override
  String get gmAlarms => 'المنبّهات والتذكيرات';

  @override
  String get gmAllowAlarms => 'السماح بضبط المنبّهات والتذكيرات';

  @override
  String get gmFullScreen => 'الإشعارات بملء الشاشة';

  @override
  String get gmAllowFullScreen => 'السماح بالإشعارات بملء الشاشة';

  @override
  String get gmBatteryUsage => 'استخدام بطارية التطبيق';

  @override
  String get gmBackgroundUsage => 'السماح بالاستخدام في الخلفية';

  @override
  String get gmUnrestricted => 'غير مقيَّد';

  @override
  String get gmOptimized => 'مُحسَّن';

  @override
  String get gmRestricted => 'مقيَّد';

  @override
  String get gmBattery => 'البطارية';

  @override
  String get gmBatterySaver => 'توفير البطارية';

  @override
  String get gmNoRestrictions => 'لا قيود';

  @override
  String get gmAppLaunch => 'تشغيل التطبيق';

  @override
  String get gmManageAuto => 'إدارة تلقائية';

  @override
  String get gmManageManually => 'إدارة يدوية';

  @override
  String get gmPermissions => 'الأذونات';

  @override
  String get gmLocation => 'الموقع';

  @override
  String get gmMicrophone => 'الميكروفون';

  @override
  String get gmCamera => 'الكاميرا';

  @override
  String get gmStorage => 'مساحة التخزين';

  @override
  String get gmAllowWhileUsing => 'السماح فقط أثناء استخدام التطبيق';

  @override
  String get gmDontAllow => 'عدم السماح';

  @override
  String get gmWhileUsing => 'أثناء استخدام التطبيق';

  @override
  String get gmNever => 'أبدًا';

  @override
  String get gmPrivacy => 'الخصوصية والأمن';

  @override
  String get gmSystem => 'النظام';

  @override
  String get sgReflectRead => 'اقرأ الآية';

  @override
  String get reflectionRemove => 'إزالة التظليل والملاحظة';

  @override
  String get reflectionRemoveTitle => 'إزالة الملاحظة؟';

  @override
  String get reflectionRemoveBody =>
      'ستُحذف ملاحظة التدبّر ويزول تظليل آياتها.';

  @override
  String get reflectionVerseMenu => 'خدمات الآية';

  @override
  String get khatmDuaTitle => 'دعاء ختم القرآن';

  @override
  String get khatmDuaSource => 'دعاء مأثور مما يُطبع في آخر المصاحف المصرية';

  @override
  String get khatmDuaEndTitle => 'بلغتَ آخر المصحف';

  @override
  String get khatmDuaSwipeHint => 'اسحب بعد الصفحة الأخيرة لدعاء ختم القرآن';

  @override
  String get sgSettingsPlansCard => 'كارت «الخطة والخريطة والرحلة» في الرئيسية';

  @override
  String get sgAdhanAudioTitle => 'صوت الأذان غير محمَّل';

  @override
  String get sgAdhanAudioBody =>
      'ستسمع نغمة قصيرة بدلًا من الأذان حتى يُحمَّل صوت المؤذن.';

  @override
  String get sgAdhanAudioAction => 'حمِّل';

  @override
  String adhanDuaTitle(String prayer) {
    return 'دعاء ما بعد صلاة $prayer';
  }

  @override
  String get adhanSalawatTitle => 'الصلاة والسلام على رسول الله';

  @override
  String get adhanVoiceShaarawy => 'بصوت الشيخ الشعراوي';

  @override
  String get adhanVoiceMinshawi => 'بصوت الشيخ المنشاوي';

  @override
  String get duaAudioName => 'دعاء الشيخ الشعراوي';

  @override
  String get tilawaSectionTitle => 'محرك تلاوة دون اتصال';

  @override
  String get tilawaTierLite => 'تلاوة v3 الخفيف (افتراضي)';

  @override
  String get tilawaTierLiteHint =>
      'نحو ٢٥ م.ب + المرجع + مدقق التجويد V5 · الأسرع على معالجات الهواتف';

  @override
  String get tilawaTierFull => 'تلاوة v3 الكامل';

  @override
  String get tilawaTierFullHint => 'نحو ٦٨ م.ب · دقة أعلى للأجهزة القوية';

  @override
  String get tilawaReadyOffline => 'جاهز دون اتصال';

  @override
  String get tilawaNotDownloaded => 'غير محمّل بعد';

  @override
  String get tilawaDownloadModel => 'تحميل نموذج تلاوة';

  @override
  String tilawaDownloading(String stage, String percent) {
    return 'جارٍ التحميل: $stage ($percent%)';
  }

  @override
  String get tilawaDeleteModel => 'مسح ذاكرة تلاوة';

  @override
  String get tilawaShaVerified => 'تم التحقق بـ SHA-256';

  @override
  String get tilawaHafsOnlyNotice =>
      'يدعم محرك تلاوة رواية حفص فقط. الروايات الأخرى تعود تلقائيًا إلى المحرك السابق.';

  @override
  String get tilawaPronunciationMode => 'وضع النطق والتجويد (v5)';

  @override
  String get tilawaPronunciationModeHint =>
      'يدقق الحركات والشدة والمد والغنة والتفخيم والقلقلة والمخارج دون اتصال';

  @override
  String get tilawaImmediateConfirm => 'تأكيد فوري للأخطاء';

  @override
  String get tilawaImmediateConfirmHint =>
      'ينبه للخطأ فور بدء الكلمة التالية (موصى به)';

  @override
  String get tilawaCountSelfCorrections => 'احتساب التصحيح الذاتي';

  @override
  String get tilawaCountSelfCorrectionsHint =>
      'تضمين الأخطاء التي صححتها فورًا في إجمالي الأخطاء';

  @override
  String get tilawaAttributionTitle => 'محرك تلاوة للتعرف الصوتي دون اتصال';

  @override
  String get tilawaAttributionPublisher => 'مشروع تلاوة (yazinsai/tilawa)';

  @override
  String get tilawaAttributionLicense =>
      'الشيفرة: MIT · أوزان النموذج: CC BY 4.0';

  @override
  String get tilawaAttributionCredit =>
      'متابعة التلاوة وتدقيق النطق والتجويد v5 على الجهاز عبر محرك تلاوة (MIT) وأوزان نماذج تلاوة (CC BY 4.0). يبقى الصوت على جهازك بالكامل.';

  @override
  String get memorizePlaceTitle => 'مكان الكلمات المخفية';

  @override
  String get placeBlank => 'فارغ';

  @override
  String get placeLines => 'أسطر للكتابة';

  @override
  String get placeFaint => 'نص باهت';

  @override
  String get printPdf => 'طباعة / PDF';

  @override
  String get printTitle => 'طباعة';

  @override
  String get printWhat => 'ما يُطبع';

  @override
  String get printScopePage => 'صفحة';

  @override
  String get printScopeQuarter => 'ربع';

  @override
  String get printScopeHizb => 'حزب';

  @override
  String get printScopeJuz => 'جزء';

  @override
  String get printScopeSurah => 'سورة';

  @override
  String get printScopeRange => 'من – إلى';

  @override
  String get printFrom => 'من صفحة';

  @override
  String get printTo => 'إلى صفحة';

  @override
  String get printContent => 'المحتوى';

  @override
  String get printHidden => 'إخفاء بلا أسطر';

  @override
  String get printAsIs => 'كما في المصحف';

  @override
  String get printOriginal => 'صفحة الأصل بعدها للتصحيح';

  @override
  String get printPaper => 'الورق';

  @override
  String get printPaperTwo => 'صفحتان على A4';

  @override
  String get printFrame => 'الإطار';

  @override
  String get printFrameLine => 'خط بسيط';

  @override
  String get printFrameTheme => 'إطار المظهر';

  @override
  String get printFrameNone => 'بلا إطار';

  @override
  String get printBlackWhite => 'أبيض وأسود';

  @override
  String printPages(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n صفحة',
      few: '$n صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
    );
    return '$_temp0';
  }

  @override
  String printSheets(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ورقة',
      few: '$n ورقات',
      two: 'ورقتان',
      one: 'ورقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String printWithOriginal(String sheets) {
    return '$sheets مع الأصل';
  }

  @override
  String get printSavePdf => 'حفظ PDF';

  @override
  String printPreparing(String n, String total) {
    return 'جارٍ تجهيز الصفحة $n من $total';
  }

  @override
  String get printFailed => 'تعذر تجهيز الصفحات للطباعة';

  @override
  String get printUnavailable =>
      'نافذة الطباعة غير متاحة على هذا الجهاز؛ احفظ ملف PDF واطبعه منه.';

  @override
  String get printTooLarge =>
      'الملف كبير على نافذة الطباعة؛ احفظ ملف PDF واطبعه منه.';

  @override
  String get printSaved => 'حُفظ ملف PDF';

  @override
  String get printOptions => 'خيارات الطباعة';

  @override
  String get scopeShareImage => 'صورة';

  @override
  String get scopeShareText => 'نص';

  @override
  String get scopeShareVideo => 'فيديو';
}
