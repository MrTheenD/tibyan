import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'تبيان'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In ar, this message translates to:
  /// **'تفسير وتلاوة وحفظ القرآن'**
  String get appTagline;

  /// No description provided for @homeComingTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيد البناء'**
  String get homeComingTitle;

  /// No description provided for @homeComingBody.
  ///
  /// In ar, this message translates to:
  /// **'هذه أول نسخة من تبيان: فيها الأشكال والإعدادات فقط. المصحف والتفسير والاستماع تأتي في المراحل القادمة إن شاء الله.'**
  String get homeComingBody;

  /// No description provided for @sectionMushaf.
  ///
  /// In ar, this message translates to:
  /// **'المصحف'**
  String get sectionMushaf;

  /// No description provided for @sectionTafsir.
  ///
  /// In ar, this message translates to:
  /// **'التفسير'**
  String get sectionTafsir;

  /// No description provided for @sectionListen.
  ///
  /// In ar, this message translates to:
  /// **'الاستماع'**
  String get sectionListen;

  /// No description provided for @sectionHifz.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ'**
  String get sectionHifz;

  /// No description provided for @sectionKhatma.
  ///
  /// In ar, this message translates to:
  /// **'الختمة'**
  String get sectionKhatma;

  /// No description provided for @sectionSearch.
  ///
  /// In ar, this message translates to:
  /// **'البحث'**
  String get sectionSearch;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @openSettings.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get openSettings;

  /// No description provided for @appearanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'شكل المصحف'**
  String get appearanceTitle;

  /// No description provided for @modeLabel.
  ///
  /// In ar, this message translates to:
  /// **'وضع الإضاءة'**
  String get modeLabel;

  /// No description provided for @modeSystem.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get modeSystem;

  /// No description provided for @modeSystemHint.
  ///
  /// In ar, this message translates to:
  /// **'يتبع إعداد الجهاز'**
  String get modeSystemHint;

  /// No description provided for @modeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get modeLight;

  /// No description provided for @modeWhite.
  ///
  /// In ar, this message translates to:
  /// **'أبيض زاهي'**
  String get modeWhite;

  /// No description provided for @modeNight.
  ///
  /// In ar, this message translates to:
  /// **'ليلي'**
  String get modeNight;

  /// No description provided for @modeBlack.
  ///
  /// In ar, this message translates to:
  /// **'أسود'**
  String get modeBlack;

  /// No description provided for @uiFontLabel.
  ///
  /// In ar, this message translates to:
  /// **'خط الواجهة'**
  String get uiFontLabel;

  /// No description provided for @uiFontPlex.
  ///
  /// In ar, this message translates to:
  /// **'آي بي إم بلكس عربي'**
  String get uiFontPlex;

  /// No description provided for @uiFontKfgqpcAn.
  ///
  /// In ar, this message translates to:
  /// **'خط المجمع (AN)'**
  String get uiFontKfgqpcAn;

  /// No description provided for @uiFontChanga.
  ///
  /// In ar, this message translates to:
  /// **'Changa'**
  String get uiFontChanga;

  /// No description provided for @languageLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In ar, this message translates to:
  /// **'لغة الجهاز'**
  String get languageSystem;

  /// No description provided for @languageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @privacyTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get privacyTitle;

  /// No description provided for @crashReportsLabel.
  ///
  /// In ar, this message translates to:
  /// **'إرسال تقارير الأعطال'**
  String get crashReportsLabel;

  /// No description provided for @crashReportsHint.
  ///
  /// In ar, this message translates to:
  /// **'يرسل تفاصيل تقنية عن الأعطال فقط، بلا أي بيانات شخصية. متوقف حتى توافق.'**
  String get crashReportsHint;

  /// No description provided for @crashConsentTitle.
  ///
  /// In ar, this message translates to:
  /// **'ساعدنا على تحسين تبيان'**
  String get crashConsentTitle;

  /// No description provided for @crashConsentBody.
  ///
  /// In ar, this message translates to:
  /// **'إذا تعطّل التطبيق، يمكنه أن يرسل إلينا تقريرًا تقنيًا مجهولًا يصف موضع العطل وطراز الجهاز وإصدار النظام، لنصلحه سريعًا. لا يتضمن التقرير اسمك ولا بريدك ولا عنوان IP ولا شيئًا مما تقرؤه أو تسجّله. تُحفظ التقارير على خادم تبيان وحده، ويمكنك تغيير اختيارك في أي وقت من الإعدادات.'**
  String get crashConsentBody;

  /// No description provided for @crashConsentAgree.
  ///
  /// In ar, this message translates to:
  /// **'أوافق'**
  String get crashConsentAgree;

  /// No description provided for @crashConsentDecline.
  ///
  /// In ar, this message translates to:
  /// **'لا، شكرًا'**
  String get crashConsentDecline;

  /// No description provided for @aboutTitle.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In ar, this message translates to:
  /// **'تبيان تطبيق لقراءة القرآن الكريم وتدبّره، وشيفرته مفتوحة. كل نص فيه من مصدر موثق مذكور بجانبه.'**
  String get aboutBody;

  /// No description provided for @versionLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {version}'**
  String versionLabel(String version);

  /// No description provided for @selected.
  ///
  /// In ar, this message translates to:
  /// **'محدد'**
  String get selected;

  /// No description provided for @onbLanguageTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر اللغة\nChoose your language'**
  String get onbLanguageTitle;

  /// No description provided for @onbStyleTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر الشكل الذي يريح عينك'**
  String get onbStyleTitle;

  /// No description provided for @onbStyleHint.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك تغييره في أي وقت من الإعدادات'**
  String get onbStyleHint;

  /// No description provided for @continueLabel.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueLabel;

  /// No description provided for @skipLabel.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get skipLabel;

  /// No description provided for @onbEditionTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر طبعة المصحف'**
  String get onbEditionTitle;

  /// No description provided for @editionNew.
  ///
  /// In ar, this message translates to:
  /// **'مصحف المدينة: الطبعة الحديثة'**
  String get editionNew;

  /// No description provided for @editionNewDesc.
  ///
  /// In ar, this message translates to:
  /// **'طبعة ١٤٤١هـ من مجمع الملك فهد، مع تظليل الآية أثناء التلاوة.'**
  String get editionNewDesc;

  /// No description provided for @editionOld.
  ///
  /// In ar, this message translates to:
  /// **'مصحف المدينة: الطبعة القديمة'**
  String get editionOld;

  /// No description provided for @editionOldDesc.
  ///
  /// In ar, this message translates to:
  /// **'طبعة ١٤٠٥هـ المشهورة في التطبيقات القديمة، مع تظليل الكلمة.'**
  String get editionOldDesc;

  /// No description provided for @editionShamarly.
  ///
  /// In ar, this message translates to:
  /// **'مصحف الشمرلي (الطبعة المصرية)'**
  String get editionShamarly;

  /// No description provided for @editionShamarlyDesc.
  ///
  /// In ar, this message translates to:
  /// **'طبعة الشمرلي المصرية المعروفة، ٥٢٢ صفحة، مع تظليل الآية وتظليل الكلمة في كثير من الآيات.'**
  String get editionShamarlyDesc;

  /// No description provided for @defaultTag.
  ///
  /// In ar, this message translates to:
  /// **'الافتراضية'**
  String get defaultTag;

  /// No description provided for @pagesDownloadNote.
  ///
  /// In ar, this message translates to:
  /// **'صفحات هذا المصحف تُحمّل مرة واحدة (نحو {size} ميجا)، ثم تعمل دون اتصال. وحتى يكتمل التحميل تقرأ في مصحف المدينة (الطبعة الحديثة) المدمج في التطبيق.'**
  String pagesDownloadNote(String size);

  /// No description provided for @downloadTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحميل صفحات المصحف'**
  String get downloadTitle;

  /// No description provided for @downloadStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التحميل'**
  String get downloadStart;

  /// No description provided for @downloadPause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get downloadPause;

  /// No description provided for @downloadResume.
  ///
  /// In ar, this message translates to:
  /// **'متابعة التحميل'**
  String get downloadResume;

  /// No description provided for @downloadRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get downloadRetry;

  /// No description provided for @downloadVerifying.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق من سلامة الملفات…'**
  String get downloadVerifying;

  /// No description provided for @downloadInstalling.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تجهيز الصفحات…'**
  String get downloadInstalling;

  /// No description provided for @downloadDone.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل التحميل'**
  String get downloadDone;

  /// No description provided for @downloadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحميل: {error}'**
  String downloadFailed(String error);

  /// No description provided for @downloadProgress.
  ///
  /// In ar, this message translates to:
  /// **'{received} من {total} ميجا'**
  String downloadProgress(String received, String total);

  /// No description provided for @downloadWifiHint.
  ///
  /// In ar, this message translates to:
  /// **'يكمل التحميل من حيث توقف إذا انقطع الاتصال. يُفضّل الاتصال بشبكة Wi-Fi.'**
  String get downloadWifiHint;

  /// No description provided for @pagesCredit.
  ///
  /// In ar, this message translates to:
  /// **'صفحات مصحف المدينة من مجمع الملك فهد لطباعة المصحف الشريف.'**
  String get pagesCredit;

  /// No description provided for @pagesCreditOld.
  ///
  /// In ar, this message translates to:
  /// **'صفحات الطبعة القديمة (1405هـ) من مجمع الملك فهد لطباعة المصحف الشريف، ومصدرها موقع quran.com، وتُحمّل من خادم تبيان.'**
  String get pagesCreditOld;

  /// No description provided for @pagesCreditShamarly.
  ///
  /// In ar, this message translates to:
  /// **'مصحف الشمرلي بخط محمد سعد إبراهيم الشهير بحداد، والصفحات من أرشيف الإنترنت (archive.org)، وتُحمّل من خادم تبيان.'**
  String get pagesCreditShamarly;

  /// No description provided for @editionLabel.
  ///
  /// In ar, this message translates to:
  /// **'طبعة المصحف'**
  String get editionLabel;

  /// No description provided for @viewPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة'**
  String get viewPage;

  /// No description provided for @viewModeLabel.
  ///
  /// In ar, this message translates to:
  /// **'طريقة العرض'**
  String get viewModeLabel;

  /// No description provided for @indexTitle.
  ///
  /// In ar, this message translates to:
  /// **'الفهرس'**
  String get indexTitle;

  /// No description provided for @fawasilTitle.
  ///
  /// In ar, this message translates to:
  /// **'الفواصل'**
  String get fawasilTitle;

  /// No description provided for @aboutMushafTitle.
  ///
  /// In ar, this message translates to:
  /// **'عن هذا المصحف'**
  String get aboutMushafTitle;

  /// No description provided for @juzPage.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {juz} · الصفحة {page}'**
  String juzPage(String juz, String page);

  /// No description provided for @surahWord.
  ///
  /// In ar, this message translates to:
  /// **'سورة {name}'**
  String surahWord(String name);

  /// No description provided for @verseSelected.
  ///
  /// In ar, this message translates to:
  /// **'الآية {number} محددة'**
  String verseSelected(String number);

  /// No description provided for @tapVerseHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط أي آية لتحديدها'**
  String get tapVerseHint;

  /// No description provided for @pageOf.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة {page}'**
  String pageOf(String page);

  /// No description provided for @indexSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم السورة، أو رقم صفحة، أو ٢:٢٥٥'**
  String get indexSearchHint;

  /// No description provided for @tabSurahs.
  ///
  /// In ar, this message translates to:
  /// **'السور'**
  String get tabSurahs;

  /// No description provided for @tabJuz.
  ///
  /// In ar, this message translates to:
  /// **'الأجزاء'**
  String get tabJuz;

  /// No description provided for @tabPages.
  ///
  /// In ar, this message translates to:
  /// **'الصفحات'**
  String get tabPages;

  /// No description provided for @meccan.
  ///
  /// In ar, this message translates to:
  /// **'مكية'**
  String get meccan;

  /// No description provided for @medinan.
  ///
  /// In ar, this message translates to:
  /// **'مدنية'**
  String get medinan;

  /// No description provided for @ayahCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا آيات} =1{آية واحدة} =2{آيتان} few{{count} آيات} many{{count} آية} other{{count} آية}}'**
  String ayahCount(int n, String count);

  /// No description provided for @juzLabel.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {number}'**
  String juzLabel(String number);

  /// No description provided for @juzStartsAt.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ من {surah} {ayah}'**
  String juzStartsAt(String surah, String ayah);

  /// No description provided for @pageShort.
  ///
  /// In ar, this message translates to:
  /// **'ص {page}'**
  String pageShort(String page);

  /// No description provided for @lastPosition.
  ///
  /// In ar, this message translates to:
  /// **'آخر موضع قراءة، يُحفظ تلقائيا'**
  String get lastPosition;

  /// No description provided for @yourFawasil.
  ///
  /// In ar, this message translates to:
  /// **'فواصلك'**
  String get yourFawasil;

  /// No description provided for @fasilNew.
  ///
  /// In ar, this message translates to:
  /// **'فاصل جديد'**
  String get fasilNew;

  /// No description provided for @fasilName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الفاصل'**
  String get fasilName;

  /// No description provided for @fasilSaveHere.
  ///
  /// In ar, this message translates to:
  /// **'احفظ الموضع الحالي في فاصل'**
  String get fasilSaveHere;

  /// No description provided for @fasilLastAt.
  ///
  /// In ar, this message translates to:
  /// **'آخر موضع: {surah} {ayah} · الصفحة {page}'**
  String fasilLastAt(String surah, String ayah, String page);

  /// No description provided for @fasilHint.
  ///
  /// In ar, this message translates to:
  /// **'لكل فاصل لون واسم، ويتحرك إلى آخر موضع قرأت عنده.'**
  String get fasilHint;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @saved.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ'**
  String get saved;

  /// No description provided for @noFawasil.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فواصل بعد'**
  String get noFawasil;

  /// No description provided for @readingTitle.
  ///
  /// In ar, this message translates to:
  /// **'القراءة'**
  String get readingTitle;

  /// No description provided for @keepScreenOn.
  ///
  /// In ar, this message translates to:
  /// **'إبقاء الشاشة مضاءة أثناء القراءة'**
  String get keepScreenOn;

  /// No description provided for @aboutMushafIntro.
  ///
  /// In ar, this message translates to:
  /// **'كل نص في تبيان منقول من مصدر موثق، ولا يُعدَّل بأيدينا. وهذه مصادر المصحف في التطبيق:'**
  String get aboutMushafIntro;

  /// No description provided for @licenseLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرخصة: {license}'**
  String licenseLabel(String license);

  /// No description provided for @versionShort.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار: {version}'**
  String versionShort(String version);

  /// No description provided for @reviewNotesTitle.
  ///
  /// In ar, this message translates to:
  /// **'مسائل معروضة على المراجعة'**
  String get reviewNotesTitle;

  /// No description provided for @reviewNotesBody.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا مواضع} =1{موضع واحد} =2{موضعان} few{{count} مواضع} many{{count} موضعًا} other{{count} موضع}} يختلف فيها مصدرا النص (حدود جزأين، وأربعة مواضع في الرسم) معروضة على مراجع متخصص، ويتبع التطبيق نص تنزيل حتى يصدر القرار.'**
  String reviewNotesBody(int n, String count);

  /// No description provided for @mushafOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح المصحف'**
  String get mushafOpen;

  /// No description provided for @loadingLabel.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل…'**
  String get loadingLabel;

  /// No description provided for @hizbLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحزب {number}'**
  String hizbLabel(String number);

  /// No description provided for @catchwordLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة الأولى في الصفحة التالية: {word}'**
  String catchwordLabel(String word);

  /// No description provided for @catchwordImageLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة الأولى في الصفحة التالية'**
  String get catchwordImageLabel;

  /// No description provided for @tabHizb.
  ///
  /// In ar, this message translates to:
  /// **'الأحزاب'**
  String get tabHizb;

  /// No description provided for @goToPage.
  ///
  /// In ar, this message translates to:
  /// **'انتقال إلى صفحة'**
  String get goToPage;

  /// No description provided for @goToPageHint.
  ///
  /// In ar, this message translates to:
  /// **'رقم الصفحة من ١ إلى {max}'**
  String goToPageHint(String max);

  /// No description provided for @goLabel.
  ///
  /// In ar, this message translates to:
  /// **'انتقال'**
  String get goLabel;

  /// No description provided for @hizbStartsAt.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ من {surah} {ayah}'**
  String hizbStartsAt(String surah, String ayah);

  /// No description provided for @selectionStart.
  ///
  /// In ar, this message translates to:
  /// **'بداية التحديد'**
  String get selectionStart;

  /// No description provided for @selectionEnd.
  ///
  /// In ar, this message translates to:
  /// **'نهاية التحديد'**
  String get selectionEnd;

  /// No description provided for @servicesTitle.
  ///
  /// In ar, this message translates to:
  /// **'خدمات الآيات'**
  String get servicesTitle;

  /// No description provided for @servicesVerse.
  ///
  /// In ar, this message translates to:
  /// **'{surah} · الآية {number}'**
  String servicesVerse(String surah, String number);

  /// No description provided for @servicesTafsir.
  ///
  /// In ar, this message translates to:
  /// **'التفسير'**
  String get servicesTafsir;

  /// No description provided for @servicesShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get servicesShare;

  /// No description provided for @servicesMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get servicesMore;

  /// No description provided for @servicesLess.
  ///
  /// In ar, this message translates to:
  /// **'أقل'**
  String get servicesLess;

  /// No description provided for @servicesMemorize.
  ///
  /// In ar, this message translates to:
  /// **'احفظ الآيات'**
  String get servicesMemorize;

  /// No description provided for @servicesFasil.
  ///
  /// In ar, this message translates to:
  /// **'في فاصل'**
  String get servicesFasil;

  /// No description provided for @servicesVideo.
  ///
  /// In ar, this message translates to:
  /// **'مقطع فيديو'**
  String get servicesVideo;

  /// No description provided for @visitKept.
  ///
  /// In ar, this message translates to:
  /// **'موضعك محفوظ'**
  String get visitKept;

  /// No description provided for @visitBack.
  ///
  /// In ar, this message translates to:
  /// **'ارجع لموضعي'**
  String get visitBack;

  /// No description provided for @visitBackHint.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى موضع القراءة المحفوظ'**
  String get visitBackHint;

  /// No description provided for @visitContinue.
  ///
  /// In ar, this message translates to:
  /// **'تابع من هنا'**
  String get visitContinue;

  /// No description provided for @visitContinueHint.
  ///
  /// In ar, this message translates to:
  /// **'اجعل هذه الصفحة موضع «تابع القراءة»'**
  String get visitContinueHint;

  /// No description provided for @visitClose.
  ///
  /// In ar, this message translates to:
  /// **'أغلق'**
  String get visitClose;

  /// No description provided for @visitCloseHint.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء هذا الشريط والبقاء في هذه الصفحة، ويبقى موضعك محفوظًا'**
  String get visitCloseHint;

  /// No description provided for @markReading.
  ///
  /// In ar, this message translates to:
  /// **'قراءة'**
  String get markReading;

  /// No description provided for @markReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get markReview;

  /// No description provided for @markHifz.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get markHifz;

  /// No description provided for @markTadabbur.
  ///
  /// In ar, this message translates to:
  /// **'تدبر'**
  String get markTadabbur;

  /// No description provided for @autoFasil.
  ///
  /// In ar, this message translates to:
  /// **'فاصل تلقائي عند {surah} {ayah}'**
  String autoFasil(String surah, String ayah);

  /// No description provided for @markMoved.
  ///
  /// In ar, this message translates to:
  /// **'{mark}: {surah} {ayah}'**
  String markMoved(String mark, String surah, String ayah);

  /// No description provided for @verseRange.
  ///
  /// In ar, this message translates to:
  /// **'{surah} {from}–{to}'**
  String verseRange(String surah, String from, String to);

  /// No description provided for @versesCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا آيات} =1{آية واحدة} =2{آيتان} few{{count} آيات} many{{count} آية} other{{count} آية}}'**
  String versesCount(int n, String count);

  /// No description provided for @twoVerses.
  ///
  /// In ar, this message translates to:
  /// **'آيتان'**
  String get twoVerses;

  /// No description provided for @markerStyleLabel.
  ///
  /// In ar, this message translates to:
  /// **'شكل فواصل الآيات'**
  String get markerStyleLabel;

  /// No description provided for @markerTraditional.
  ///
  /// In ar, this message translates to:
  /// **'الفاصل التقليدي'**
  String get markerTraditional;

  /// No description provided for @markerRosette.
  ///
  /// In ar, this message translates to:
  /// **'وردة'**
  String get markerRosette;

  /// No description provided for @markerTheme.
  ///
  /// In ar, this message translates to:
  /// **'حسب الثيم'**
  String get markerTheme;

  /// No description provided for @markerThemeHint.
  ///
  /// In ar, this message translates to:
  /// **'«حسب الثيم» يرسم فاصل الثيم نفسه، وفي «تبيان» وردتها.'**
  String get markerThemeHint;

  /// No description provided for @themeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الثيم'**
  String get themeLabel;

  /// No description provided for @markerTintLabel.
  ///
  /// In ar, this message translates to:
  /// **'لون الفواصل'**
  String get markerTintLabel;

  /// No description provided for @markerTintNone.
  ///
  /// In ar, this message translates to:
  /// **'بلا لون'**
  String get markerTintNone;

  /// No description provided for @reciteMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع التسميع'**
  String get reciteMode;

  /// No description provided for @reciteLines.
  ///
  /// In ar, this message translates to:
  /// **'أسطر مكان الآيات في وضع التسميع'**
  String get reciteLines;

  /// No description provided for @reciteLinesHint.
  ///
  /// In ar, this message translates to:
  /// **'عند إخفاء الآيات بزر العين في شاشة المصحف'**
  String get reciteLinesHint;

  /// No description provided for @autoScroll.
  ///
  /// In ar, this message translates to:
  /// **'التمرير التلقائي'**
  String get autoScroll;

  /// No description provided for @resume.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get resume;

  /// No description provided for @downloadsSectionMushaf.
  ///
  /// In ar, this message translates to:
  /// **'المصاحف'**
  String get downloadsSectionMushaf;

  /// No description provided for @downloadsSectionRecitations.
  ///
  /// In ar, this message translates to:
  /// **'القراءات الصوتية'**
  String get downloadsSectionRecitations;

  /// No description provided for @downloadsSectionResources.
  ///
  /// In ar, this message translates to:
  /// **'الموارد'**
  String get downloadsSectionResources;

  /// No description provided for @downloadsOnDevice.
  ///
  /// In ar, this message translates to:
  /// **'على الجهاز · {size} ميجا'**
  String downloadsOnDevice(String size);

  /// No description provided for @downloadsAvailable.
  ///
  /// In ar, this message translates to:
  /// **'متاح للتحميل · {size} ميجا'**
  String downloadsAvailable(String size);

  /// No description provided for @downloadsReciterOnDevice.
  ///
  /// In ar, this message translates to:
  /// **'على الجهاز: {done} / {total} · {size} ميجا'**
  String downloadsReciterOnDevice(String done, String total, String size);

  /// No description provided for @downloadsAvailableShort.
  ///
  /// In ar, this message translates to:
  /// **'متاح للتحميل'**
  String get downloadsAvailableShort;

  /// No description provided for @downloadsGoesOn.
  ///
  /// In ar, this message translates to:
  /// **'يكمل التحميل في الخلفية'**
  String get downloadsGoesOn;

  /// No description provided for @pause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get pause;

  /// No description provided for @downloadsOpen.
  ///
  /// In ar, this message translates to:
  /// **'مركز التحميلات'**
  String get downloadsOpen;

  /// No description provided for @downloadsOpenHint.
  ///
  /// In ar, this message translates to:
  /// **'المصاحف والقراءات الصوتية والموارد: ما على الجهاز وما يحمَّل وما هو متاح'**
  String get downloadsOpenHint;

  /// No description provided for @audioDownloadResume.
  ///
  /// In ar, this message translates to:
  /// **'استئناف'**
  String get audioDownloadResume;

  /// No description provided for @slower.
  ///
  /// In ar, this message translates to:
  /// **'أبطأ'**
  String get slower;

  /// No description provided for @faster.
  ///
  /// In ar, this message translates to:
  /// **'أسرع'**
  String get faster;

  /// No description provided for @stopAutoScroll.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف التمرير'**
  String get stopAutoScroll;

  /// No description provided for @speedLabel.
  ///
  /// In ar, this message translates to:
  /// **'السرعة {speed}'**
  String speedLabel(String speed);

  /// No description provided for @surahBannerTitle.
  ///
  /// In ar, this message translates to:
  /// **'({number}) سورة {name} · {type}'**
  String surahBannerTitle(String number, String name, String type);

  /// No description provided for @surahBannerInfo.
  ///
  /// In ar, this message translates to:
  /// **'آياتها {count} · ترتيبها في النزول {order} · نزلت بعد {after}'**
  String surahBannerInfo(String count, String order, String after);

  /// No description provided for @surahBannerInfoFirst.
  ///
  /// In ar, this message translates to:
  /// **'آياتها {count} · ترتيبها في النزول {order}'**
  String surahBannerInfoFirst(String count, String order);

  /// No description provided for @quarterHizb.
  ///
  /// In ar, this message translates to:
  /// **'ربع الحزب {number}'**
  String quarterHizb(String number);

  /// No description provided for @halfHizb.
  ///
  /// In ar, this message translates to:
  /// **'نصف الحزب {number}'**
  String halfHizb(String number);

  /// No description provided for @threeQuartersHizb.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثة أرباع الحزب {number}'**
  String threeQuartersHizb(String number);

  /// No description provided for @coverTitle.
  ///
  /// In ar, this message translates to:
  /// **'القرآن الكريم'**
  String get coverTitle;

  /// No description provided for @coverSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'بالرسم العثماني'**
  String get coverSubtitle;

  /// No description provided for @riwayaHafs.
  ///
  /// In ar, this message translates to:
  /// **'رواية حفص عن عاصم'**
  String get riwayaHafs;

  /// No description provided for @openingInfo.
  ///
  /// In ar, this message translates to:
  /// **'{type} · آياتها {count} · ترتيبها {number}'**
  String openingInfo(String type, String count, String number);

  /// No description provided for @revealedOrder.
  ///
  /// In ar, this message translates to:
  /// **'ترتيبها في النزول {order}'**
  String revealedOrder(String order);

  /// No description provided for @revealedAfter.
  ///
  /// In ar, this message translates to:
  /// **'نزلت بعد {after}'**
  String revealedAfter(String after);

  /// No description provided for @multiSelect.
  ///
  /// In ar, this message translates to:
  /// **'تحديد عدة آيات'**
  String get multiSelect;

  /// No description provided for @multiSelectHint.
  ///
  /// In ar, this message translates to:
  /// **'اسحب المقبضين، أو اقلب الصفحة واضغط آية لتمديد التحديد إليها'**
  String get multiSelectHint;

  /// No description provided for @doneLabel.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get doneLabel;

  /// No description provided for @markRemoved.
  ///
  /// In ar, this message translates to:
  /// **'أُزيل الفاصل'**
  String get markRemoved;

  /// No description provided for @shareAsMushafPages.
  ///
  /// In ar, this message translates to:
  /// **'صفحات المصحف كما هي'**
  String get shareAsMushafPages;

  /// No description provided for @shareAsMushafPagesHint.
  ///
  /// In ar, this message translates to:
  /// **'كل صورة صفحة من مصحفك كما تقرؤها، بدل كتابة الآيات من جديد'**
  String get shareAsMushafPagesHint;

  /// No description provided for @shareBrandColours.
  ///
  /// In ar, this message translates to:
  /// **'ألوان تبيان الأصلية'**
  String get shareBrandColours;

  /// No description provided for @shareBrandColoursHint.
  ///
  /// In ar, this message translates to:
  /// **'بدلًا من ألوان الواجهة والمصحف الحالية'**
  String get shareBrandColoursHint;

  /// No description provided for @highlightDivineNames.
  ///
  /// In ar, this message translates to:
  /// **'تمييز لفظ الجلالة'**
  String get highlightDivineNames;

  /// No description provided for @highlightDivineNamesHint.
  ///
  /// In ar, this message translates to:
  /// **'تلوين «الله» و«رب» و«ربنا» في صفحات المصحف'**
  String get highlightDivineNamesHint;

  /// No description provided for @tafsirTitle.
  ///
  /// In ar, this message translates to:
  /// **'التفسير والترجمة'**
  String get tafsirTitle;

  /// No description provided for @tafsirSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات التفسير'**
  String get tafsirSettings;

  /// No description provided for @tafsirFontLabel.
  ///
  /// In ar, this message translates to:
  /// **'خط التفسير'**
  String get tafsirFontLabel;

  /// No description provided for @tafsirFontNaskh.
  ///
  /// In ar, this message translates to:
  /// **'نسخ عثمان طه'**
  String get tafsirFontNaskh;

  /// No description provided for @tafsirFontInterface.
  ///
  /// In ar, this message translates to:
  /// **'خط الواجهة'**
  String get tafsirFontInterface;

  /// No description provided for @tafsirTextSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم النص'**
  String get tafsirTextSize;

  /// No description provided for @tafsirShown.
  ///
  /// In ar, this message translates to:
  /// **'النصوص المعروضة'**
  String get tafsirShown;

  /// No description provided for @englishTafsirVisibilityLabel.
  ///
  /// In ar, this message translates to:
  /// **'التفسير الإنجليزي'**
  String get englishTafsirVisibilityLabel;

  /// No description provided for @tafsirNoneShown.
  ///
  /// In ar, this message translates to:
  /// **'كل النصوص مخفية. اختر نصا من إعدادات التفسير.'**
  String get tafsirNoneShown;

  /// No description provided for @tafsirFootnotes.
  ///
  /// In ar, this message translates to:
  /// **'الحواشي'**
  String get tafsirFootnotes;

  /// No description provided for @previousVerse.
  ///
  /// In ar, this message translates to:
  /// **'الآية السابقة'**
  String get previousVerse;

  /// No description provided for @nextVerse.
  ///
  /// In ar, this message translates to:
  /// **'الآية التالية'**
  String get nextVerse;

  /// No description provided for @sourceVersion.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {version}'**
  String sourceVersion(String version);

  /// No description provided for @sourceRetrieved.
  ///
  /// In ar, this message translates to:
  /// **'نسخة {date}'**
  String sourceRetrieved(String date);

  /// No description provided for @tafsirKashida.
  ///
  /// In ar, this message translates to:
  /// **'الشد بالكشيدة (تجربة)'**
  String get tafsirKashida;

  /// No description provided for @tafsirKashidaHint.
  ///
  /// In ar, this message translates to:
  /// **'ضبط سطور التفسير بمدّ الحروف بدل توسيع المسافات. لا يمس الكلمات القرآنية بين الأقواس، والنسخ يأخذ النص الأصلي'**
  String get tafsirKashidaHint;

  /// No description provided for @copyText.
  ///
  /// In ar, this message translates to:
  /// **'نسخ النص'**
  String get copyText;

  /// No description provided for @copied.
  ///
  /// In ar, this message translates to:
  /// **'تم النسخ'**
  String get copied;

  /// No description provided for @listen.
  ///
  /// In ar, this message translates to:
  /// **'استماع'**
  String get listen;

  /// No description provided for @reciterLabel.
  ///
  /// In ar, this message translates to:
  /// **'القارئ'**
  String get reciterLabel;

  /// No description provided for @murattal.
  ///
  /// In ar, this message translates to:
  /// **'مرتل'**
  String get murattal;

  /// No description provided for @repeatLabel.
  ///
  /// In ar, this message translates to:
  /// **'عدد مرات التكرار'**
  String get repeatLabel;

  /// No description provided for @repeatForever.
  ///
  /// In ar, this message translates to:
  /// **'بلا توقف'**
  String get repeatForever;

  /// No description provided for @repeatTimes.
  ///
  /// In ar, this message translates to:
  /// **'×{n}'**
  String repeatTimes(String n);

  /// No description provided for @silenceLabel.
  ///
  /// In ar, this message translates to:
  /// **'سكوت بين كل تكرار والتالي (للترديد خلف القارئ)'**
  String get silenceLabel;

  /// No description provided for @silenceNone.
  ///
  /// In ar, this message translates to:
  /// **'بلا'**
  String get silenceNone;

  /// No description provided for @seconds.
  ///
  /// In ar, this message translates to:
  /// **'{n} ث'**
  String seconds(String n);

  /// No description provided for @repeatVerse.
  ///
  /// In ar, this message translates to:
  /// **'كرر هذه الآية'**
  String get repeatVerse;

  /// No description provided for @playToEnd.
  ///
  /// In ar, this message translates to:
  /// **'أكمل السورة'**
  String get playToEnd;

  /// No description provided for @sleepLabel.
  ///
  /// In ar, this message translates to:
  /// **'مؤقت النوم'**
  String get sleepLabel;

  /// No description provided for @sleepOff.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get sleepOff;

  /// No description provided for @minutes.
  ///
  /// In ar, this message translates to:
  /// **'{n} د'**
  String minutes(String n);

  /// No description provided for @sleepSurahEnd.
  ///
  /// In ar, this message translates to:
  /// **'نهاية السورة'**
  String get sleepSurahEnd;

  /// No description provided for @followRecitation.
  ///
  /// In ar, this message translates to:
  /// **'تقليب الصفحات مع التلاوة'**
  String get followRecitation;

  /// No description provided for @sajdahTimer.
  ///
  /// In ar, this message translates to:
  /// **'مؤقت سجدات التلاوة'**
  String get sajdahTimer;

  /// No description provided for @sajdahTimerHint.
  ///
  /// In ar, this message translates to:
  /// **'عند آية السجدة يتوقف الشيخ وتظهر بطاقة بأدعية السجود وعدّ تنازلي، ثم تُستكمل التلاوة'**
  String get sajdahTimerHint;

  /// No description provided for @sajdahTimerLength.
  ///
  /// In ar, this message translates to:
  /// **'مدة المؤقت'**
  String get sajdahTimerLength;

  /// No description provided for @sajdahCardLabel.
  ///
  /// In ar, this message translates to:
  /// **'سجدة تلاوة'**
  String get sajdahCardLabel;

  /// No description provided for @sajdahTapToContinue.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للاستكمال'**
  String get sajdahTapToContinue;

  /// No description provided for @sajdahContinue.
  ///
  /// In ar, this message translates to:
  /// **'استكمال'**
  String get sajdahContinue;

  /// No description provided for @sajdahSecondsLeft.
  ///
  /// In ar, this message translates to:
  /// **'{seconds, plural, =0{لم تبقَ ثوانٍ} =1{ثانية واحدة متبقية} =2{ثانيتان متبقيتان} few{{n} ثوانٍ متبقية} many{{n} ثانية متبقية} other{{n} ثانية متبقية}}'**
  String sajdahSecondsLeft(int seconds, String n);

  /// No description provided for @tapJumpLabel.
  ///
  /// In ar, this message translates to:
  /// **'عند لمس آية أثناء الاستماع'**
  String get tapJumpLabel;

  /// No description provided for @tapJumpHint.
  ///
  /// In ar, this message translates to:
  /// **'لمسة على آية في الصفحة تنقل الشيخ إليها'**
  String get tapJumpHint;

  /// No description provided for @tapJumpVerseStart.
  ///
  /// In ar, this message translates to:
  /// **'من أول الآية'**
  String get tapJumpVerseStart;

  /// No description provided for @tapJumpFromWord.
  ///
  /// In ar, this message translates to:
  /// **'من الكلمة الملموسة'**
  String get tapJumpFromWord;

  /// No description provided for @tapJumpNoTiming.
  ///
  /// In ar, this message translates to:
  /// **'هذه التلاوة لا تدعم الانتقال إلى آية'**
  String get tapJumpNoTiming;

  /// No description provided for @listenFromVerse.
  ///
  /// In ar, this message translates to:
  /// **'استمع من هذه الآية'**
  String get listenFromVerse;

  /// No description provided for @audioDownloads.
  ///
  /// In ar, this message translates to:
  /// **'تحميل التلاوات'**
  String get audioDownloads;

  /// No description provided for @downloadAll.
  ///
  /// In ar, this message translates to:
  /// **'تحميل الكل'**
  String get downloadAll;

  /// No description provided for @audioDownloaded.
  ///
  /// In ar, this message translates to:
  /// **'محملة على الجهاز'**
  String get audioDownloaded;

  /// No description provided for @noTiming.
  ///
  /// In ar, this message translates to:
  /// **'هذه التلاوة بلا توقيت للآيات في هذه السورة: تُسمع كاملة بلا تظليل ولا تكرار آية'**
  String get noTiming;

  /// No description provided for @playerError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تشغيل التلاوة. تأكد من الاتصال بالإنترنت أو حمّل السورة.'**
  String get playerError;

  /// No description provided for @playerSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الاستماع'**
  String get playerSettings;

  /// No description provided for @stopListening.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الاستماع'**
  String get stopListening;

  /// No description provided for @repeatProgress.
  ///
  /// In ar, this message translates to:
  /// **'التكرار {done} من {total}'**
  String repeatProgress(String done, String total);

  /// No description provided for @audioCredit.
  ///
  /// In ar, this message translates to:
  /// **'التلاوات وتوقيت الآيات: mp3quran.net'**
  String get audioCredit;

  /// No description provided for @tafsirAudioListen.
  ///
  /// In ar, this message translates to:
  /// **'استمع للتفسير'**
  String get tafsirAudioListen;

  /// No description provided for @tafsirAudioListenSurah.
  ///
  /// In ar, this message translates to:
  /// **'استمع لتفسير السورة'**
  String get tafsirAudioListenSurah;

  /// No description provided for @translationAudioAfterVerse.
  ///
  /// In ar, this message translates to:
  /// **'الترجمة المسموعة بعد كل آية'**
  String get translationAudioAfterVerse;

  /// No description provided for @translationAudioHint.
  ///
  /// In ar, this message translates to:
  /// **'تُسمع ترجمة كل آية بعد تلاوتها، حين تتوالى الآيات بلا تكرار'**
  String get translationAudioHint;

  /// No description provided for @clipTranslationOf.
  ///
  /// In ar, this message translates to:
  /// **'ترجمة الآية {ayah}'**
  String clipTranslationOf(String ayah);

  /// No description provided for @englishTafsirOffer.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل التفسير الإنجليزي: {title}'**
  String englishTafsirOffer(String title);

  /// No description provided for @touchReading.
  ///
  /// In ar, this message translates to:
  /// **'القراءة اللمسية'**
  String get touchReading;

  /// No description provided for @touchReadingOn.
  ///
  /// In ar, this message translates to:
  /// **'القراءة اللمسية: المس الآية التي تقرؤها'**
  String get touchReadingOn;

  /// No description provided for @editionOnDevice.
  ///
  /// In ar, this message translates to:
  /// **'على الجهاز'**
  String get editionOnDevice;

  /// No description provided for @editionNotDownloaded.
  ///
  /// In ar, this message translates to:
  /// **'غير محمّل · {size} ميجا'**
  String editionNotDownloaded(String size);

  /// No description provided for @downloadAllEditions.
  ///
  /// In ar, this message translates to:
  /// **'مركز التحميلات ({size} ميجا متاحة)'**
  String downloadAllEditions(String size);

  /// No description provided for @downloadInBackgroundNote.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك الخروج من التطبيق: التحميل يكمل في الخلفية، ويصلك إشعار عند انتهائه.'**
  String get downloadInBackgroundNote;

  /// No description provided for @notifDownloading.
  ///
  /// In ar, this message translates to:
  /// **'تحميل صفحات المصحف'**
  String get notifDownloading;

  /// No description provided for @notifComplete.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل تحميل المصحف'**
  String get notifComplete;

  /// No description provided for @notifFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل المصحف'**
  String get notifFailed;

  /// No description provided for @notifPaused.
  ///
  /// In ar, this message translates to:
  /// **'التحميل متوقف مؤقتا'**
  String get notifPaused;

  /// No description provided for @readInMadinaWhileDownloading.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ في مصحف المدينة (الطبعة الحديثة) حتى يكتمل التحميل'**
  String get readInMadinaWhileDownloading;

  /// No description provided for @downloadingBanner.
  ///
  /// In ar, this message translates to:
  /// **'يُحمَّل {name}: {percent}٪. تقرأ الآن في مصحف المدينة (الطبعة الحديثة)'**
  String downloadingBanner(String name, String percent);

  /// No description provided for @versePauseLabel.
  ///
  /// In ar, this message translates to:
  /// **'السكتة بين الآيات'**
  String get versePauseLabel;

  /// No description provided for @versePauseAsRecorded.
  ///
  /// In ar, this message translates to:
  /// **'كما سُجّلت'**
  String get versePauseAsRecorded;

  /// No description provided for @versePauseSecond.
  ///
  /// In ar, this message translates to:
  /// **'ثانية'**
  String get versePauseSecond;

  /// No description provided for @versePauseHalf.
  ///
  /// In ar, this message translates to:
  /// **'نصف ثانية'**
  String get versePauseHalf;

  /// No description provided for @versePauseHint.
  ///
  /// In ar, this message translates to:
  /// **'يقصّر السكتات الطويلة بين الآيات دون المساس بالتلاوة نفسها'**
  String get versePauseHint;

  /// No description provided for @listenFromPage.
  ///
  /// In ar, this message translates to:
  /// **'استمع من أول الصفحة'**
  String get listenFromPage;

  /// No description provided for @repeatHint.
  ///
  /// In ar, this message translates to:
  /// **'إن لم تحدد مقطعًا تتكرر كل آية بهذا العدد ثم تليها التالية'**
  String get repeatHint;

  /// No description provided for @homeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get homeTitle;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في القرآن، أو اكتب «البقرة ٢٥٥»'**
  String get searchHint;

  /// No description provided for @searchIntro.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة أو أكثر من القرآن، بتشكيل أو دونه، أو اكتب موضعا مثل «٢:٢٥٥» أو «البقرة ٢٥٥».'**
  String get searchIntro;

  /// No description provided for @searchGoTo.
  ///
  /// In ar, this message translates to:
  /// **'اذهب إلى الموضع'**
  String get searchGoTo;

  /// No description provided for @searchNothing.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج'**
  String get searchNothing;

  /// No description provided for @searchCount.
  ///
  /// In ar, this message translates to:
  /// **'{total, plural, =0{لا مواضع} =1{موضع واحد} =2{موضعان} few{{count} مواضع} many{{count} موضعًا} other{{count} موضع}} {verseTotal, plural, =0{في لا آيات} =1{في آية واحدة} =2{في آيتين} few{في {verses} آيات} many{في {verses} آية} other{في {verses} آية}}'**
  String searchCount(int total, String count, int verseTotal, String verses);

  /// No description provided for @searchMore.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{} =1{وآية أخرى} =2{وآيتان أخريان} few{و{count} آيات أخرى} many{و{count} آية أخرى} other{و{count} آية أخرى}}، ضيّق البحث لرؤيتها'**
  String searchMore(int n, String count);

  /// No description provided for @searchHistory.
  ///
  /// In ar, this message translates to:
  /// **'عمليات البحث السابقة'**
  String get searchHistory;

  /// No description provided for @searchClearHistory.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get searchClearHistory;

  /// No description provided for @continueReading.
  ///
  /// In ar, this message translates to:
  /// **'متابعة القراءة'**
  String get continueReading;

  /// No description provided for @continueReadingAt.
  ///
  /// In ar, this message translates to:
  /// **'{surah} | الآية {ayah} · صفحة {page}'**
  String continueReadingAt(String surah, String ayah, String page);

  /// No description provided for @openLabel.
  ///
  /// In ar, this message translates to:
  /// **'افتح'**
  String get openLabel;

  /// No description provided for @wordStudy.
  ///
  /// In ar, this message translates to:
  /// **'دراسة الكلمة'**
  String get wordStudy;

  /// No description provided for @wordMeanings.
  ///
  /// In ar, this message translates to:
  /// **'معاني الكلمات'**
  String get wordMeanings;

  /// No description provided for @wordPickHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الكلمة التي تريد دراستها'**
  String get wordPickHint;

  /// No description provided for @wordStudyChoose.
  ///
  /// In ar, this message translates to:
  /// **'اختر كلمة من كلمات الآية'**
  String get wordStudyChoose;

  /// No description provided for @wordMeaningTitle.
  ///
  /// In ar, this message translates to:
  /// **'المعنى'**
  String get wordMeaningTitle;

  /// No description provided for @wordNoMeaning.
  ///
  /// In ar, this message translates to:
  /// **'لا شرح لهذه الكلمة في «الميسر في غريب القرآن».'**
  String get wordNoMeaning;

  /// No description provided for @wordRootTitle.
  ///
  /// In ar, this message translates to:
  /// **'الجذر'**
  String get wordRootTitle;

  /// No description provided for @wordLemma.
  ///
  /// In ar, this message translates to:
  /// **'المدخل المعجمي'**
  String get wordLemma;

  /// No description provided for @wordNoRoot.
  ///
  /// In ar, this message translates to:
  /// **'لا جذر لهذه الكلمة في المدونة القرآنية.'**
  String get wordNoRoot;

  /// No description provided for @wordNoCorpusData.
  ///
  /// In ar, this message translates to:
  /// **'لا بيانات لهذه الكلمة في المدونة القرآنية.'**
  String get wordNoCorpusData;

  /// No description provided for @wordIrabTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعراب'**
  String get wordIrabTitle;

  /// No description provided for @wordSarfTitle.
  ///
  /// In ar, this message translates to:
  /// **'الصرف'**
  String get wordSarfTitle;

  /// No description provided for @wordNoIrab.
  ///
  /// In ar, this message translates to:
  /// **'لا إعراب لهذه الكلمة في المصدر.'**
  String get wordNoIrab;

  /// No description provided for @wordNoSarf.
  ///
  /// In ar, this message translates to:
  /// **'لا صرف لهذه الكلمة في المصدر.'**
  String get wordNoSarf;

  /// No description provided for @wordHafsOnly.
  ///
  /// In ar, this message translates to:
  /// **'معنى الكلمة وجذرها وإعرابها وصرفها في المصادر على رواية حفص عن عاصم، وهذه الكلمة ليست مطابقة لها يقينًا في الرواية التي تقرأ بها، فلا يُعرض منها شيء هنا.'**
  String get wordHafsOnly;

  /// No description provided for @wordMeaningVerseDiffers.
  ///
  /// In ar, this message translates to:
  /// **'تشرح المصادر هذه الكلمة ضمن عبارة على رواية حفص عن عاصم، وليست كلمات العبارة كلها مطابقة لها يقينًا في الرواية التي تقرأ بها، فلا يُعرض شرحها هنا.'**
  String get wordMeaningVerseDiffers;

  /// No description provided for @wordVerseInHafs.
  ///
  /// In ar, this message translates to:
  /// **'كلمات الآية هنا على رواية حفص عن عاصم، لا على الرواية التي تقرأ بها.'**
  String get wordVerseInHafs;

  /// No description provided for @rootVersesInHafs.
  ///
  /// In ar, this message translates to:
  /// **'الآيات الآتية بنصها وعدّها على رواية حفص عن عاصم.'**
  String get rootVersesInHafs;

  /// No description provided for @wordGrammarFromHafs.
  ///
  /// In ar, this message translates to:
  /// **'المصدر على رواية حفص عن عاصم، وهذه الكلمة مطابقة لها في الرواية التي تقرأ بها.'**
  String get wordGrammarFromHafs;

  /// No description provided for @wordIrabVerseDiffers.
  ///
  /// In ar, this message translates to:
  /// **'الإعراب في المصدر لرواية حفص عن عاصم، وليست كلمات هذه الآية وما يتصل بها كلها مطابقة لها يقينًا في الرواية التي تقرأ بها، وقد يتغير الإعراب تبعًا لذلك، فلا يُعرض هنا.'**
  String get wordIrabVerseDiffers;

  /// No description provided for @rootOccurrencesTitle.
  ///
  /// In ar, this message translates to:
  /// **'مواضع الجذر'**
  String get rootOccurrencesTitle;

  /// No description provided for @rootOccurrencesCount.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات: {words}، الآيات: {verses}'**
  String rootOccurrencesCount(String words, String verses);

  /// No description provided for @verseNoMeanings.
  ///
  /// In ar, this message translates to:
  /// **'لا شرح لكلمات هذه الآية في «الميسر في غريب القرآن».'**
  String get verseNoMeanings;

  /// No description provided for @verseMeaningsWithheld.
  ///
  /// In ar, this message translates to:
  /// **'بعض شروح هذه الآية في المصدر على رواية حفص عن عاصم، وليست كلماتها مطابقة لها يقينًا في الرواية التي تقرأ بها، فلا يُعرض هنا.'**
  String get verseMeaningsWithheld;

  /// No description provided for @wordStudyVerse.
  ///
  /// In ar, this message translates to:
  /// **'{surah}، الآية {ayah}'**
  String wordStudyVerse(String surah, String ayah);

  /// No description provided for @downloadAllTitle.
  ///
  /// In ar, this message translates to:
  /// **'مركز التحميلات'**
  String get downloadAllTitle;

  /// No description provided for @downloadAllCount.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل {done} من {total}'**
  String downloadAllCount(String done, String total);

  /// No description provided for @themeArtCredit.
  ///
  /// In ar, this message translates to:
  /// **'الزخارف: مشروع quran-assets من Quran.ws، تطوير Abdullah Ibeid (github.com/quran-ws/quran-assets). المنقول منها من المصاحف برخصة المشاع الإبداعي غير التجارية CC BY-NC-SA 4.0، وتصميمه لمجمع الملك فهد وناشرين آخرين.'**
  String get themeArtCredit;

  /// No description provided for @khatmaTitle.
  ///
  /// In ar, this message translates to:
  /// **'الختمة'**
  String get khatmaTitle;

  /// No description provided for @khatmaPrimaryLabel.
  ///
  /// In ar, this message translates to:
  /// **'الختمة الأساسية'**
  String get khatmaPrimaryLabel;

  /// No description provided for @khatmaOtherPlans.
  ///
  /// In ar, this message translates to:
  /// **'ختمات أخرى'**
  String get khatmaOtherPlans;

  /// No description provided for @khatmaSetPrimary.
  ///
  /// In ar, this message translates to:
  /// **'تعيين كأساسية'**
  String get khatmaSetPrimary;

  /// No description provided for @khatmaPause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get khatmaPause;

  /// No description provided for @khatmaResume.
  ///
  /// In ar, this message translates to:
  /// **'استئناف'**
  String get khatmaResume;

  /// No description provided for @khatmaPaused.
  ///
  /// In ar, this message translates to:
  /// **'متوقفة مؤقتا'**
  String get khatmaPaused;

  /// No description provided for @khatmaStepPlan.
  ///
  /// In ar, this message translates to:
  /// **'الخطة'**
  String get khatmaStepPlan;

  /// No description provided for @khatmaStepSchedule.
  ///
  /// In ar, this message translates to:
  /// **'الجدول'**
  String get khatmaStepSchedule;

  /// No description provided for @khatmaStepReview.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة'**
  String get khatmaStepReview;

  /// No description provided for @khatmaLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل بيانات إعداد الختمة: {error}'**
  String khatmaLoadFailed(String error);

  /// No description provided for @khatmaCreateFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إنشاء الختمة: {error}'**
  String khatmaCreateFailed(String error);

  /// No description provided for @khatmaKindLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع الخطة'**
  String get khatmaKindLabel;

  /// No description provided for @khatmaSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الختمة'**
  String get khatmaSettings;

  /// No description provided for @khatmaTabPlan.
  ///
  /// In ar, this message translates to:
  /// **'الخطة'**
  String get khatmaTabPlan;

  /// No description provided for @khatmaTabStats.
  ///
  /// In ar, this message translates to:
  /// **'الإحصاءات'**
  String get khatmaTabStats;

  /// No description provided for @khatmaStatsPageEquivalents.
  ///
  /// In ar, this message translates to:
  /// **'مكافئ الصفحات'**
  String get khatmaStatsPageEquivalents;

  /// No description provided for @khatmaStatsSessions.
  ///
  /// In ar, this message translates to:
  /// **'جلسات القراءة'**
  String get khatmaStatsSessions;

  /// No description provided for @khatmaStatsMinutes.
  ///
  /// In ar, this message translates to:
  /// **'دقائق القراءة'**
  String get khatmaStatsMinutes;

  /// No description provided for @khatmaStatsNoActivity.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قراءة مسجلة لهذه الختمة في هذه الفترة.'**
  String get khatmaStatsNoActivity;

  /// No description provided for @khatmaStatsWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع'**
  String get khatmaStatsWeek;

  /// No description provided for @khatmaStatsMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر'**
  String get khatmaStatsMonth;

  /// No description provided for @khatmaStatsYear.
  ///
  /// In ar, this message translates to:
  /// **'السنة'**
  String get khatmaStatsYear;

  /// No description provided for @khatmaStatsPreviousPeriod.
  ///
  /// In ar, this message translates to:
  /// **'الفترة السابقة'**
  String get khatmaStatsPreviousPeriod;

  /// No description provided for @khatmaStatsNextPeriod.
  ///
  /// In ar, this message translates to:
  /// **'الفترة التالية'**
  String get khatmaStatsNextPeriod;

  /// No description provided for @khatmaReminderForPlan.
  ///
  /// In ar, this message translates to:
  /// **'الختمة: {plan}'**
  String khatmaReminderForPlan(String plan);

  /// No description provided for @khatmaReminderMissedTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما زال هناك وقت لورد {plan}'**
  String khatmaReminderMissedTitle(String plan);

  /// No description provided for @khatmaReminderMissedBody.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم: من صفحة {from} إلى صفحة {to}'**
  String khatmaReminderMissedBody(String from, String to);

  /// No description provided for @khatmaReminderRecoveryTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطة تعويض لطيفة لختمة {plan}'**
  String khatmaReminderRecoveryTitle(String plan);

  /// No description provided for @khatmaReminderRecoveryBody.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم من صفحة {from} إلى صفحة {to}. افتح الخطة للاطلاع على خيارات التعويض.'**
  String khatmaReminderRecoveryBody(String from, String to);

  /// No description provided for @khatmaReminderTargetTitle.
  ///
  /// In ar, this message translates to:
  /// **'بقي يوم على موعد ختمة {plan}'**
  String khatmaReminderTargetTitle(String plan);

  /// No description provided for @khatmaReminderTargetBody.
  ///
  /// In ar, this message translates to:
  /// **'راجع تقدمك وخطتك قبل الموعد.'**
  String get khatmaReminderTargetBody;

  /// No description provided for @khatmaReminderCompletedTitle.
  ///
  /// In ar, this message translates to:
  /// **'أتممت ختمة {plan}'**
  String khatmaReminderCompletedTitle(String plan);

  /// No description provided for @khatmaReminderCompletedBody.
  ///
  /// In ar, this message translates to:
  /// **'أتممت الختمة. تقبّل الله منك.'**
  String get khatmaReminderCompletedBody;

  /// No description provided for @khatmaReminderPlanLimit.
  ///
  /// In ar, this message translates to:
  /// **'يمكن تفعيل التذكيرات لعشرين ختمة مفتوحة كحد أقصى.'**
  String get khatmaReminderPlanLimit;

  /// No description provided for @khatmaSaveSettings.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الإعدادات'**
  String get khatmaSaveSettings;

  /// No description provided for @khatmaSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ إعدادات الختمة: {error}'**
  String khatmaSaveFailed(String error);

  /// No description provided for @khatmaAutoRestart.
  ///
  /// In ar, this message translates to:
  /// **'بدء الخطة من جديد عند إكمالها'**
  String get khatmaAutoRestart;

  /// No description provided for @khatmaReplan.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الخطة'**
  String get khatmaReplan;

  /// No description provided for @khatmaCatchUpToday.
  ///
  /// In ar, this message translates to:
  /// **'إنجاز الورد الفائت اليوم'**
  String get khatmaCatchUpToday;

  /// No description provided for @khatmaCatchUpGradually.
  ///
  /// In ar, this message translates to:
  /// **'تعويض الورد تدريجيا'**
  String get khatmaCatchUpGradually;

  /// No description provided for @khatmaCompletionBody.
  ///
  /// In ar, this message translates to:
  /// **'أتممت هذه الختمة. تقبّل الله منك.'**
  String get khatmaCompletionBody;

  /// No description provided for @khatmaReusePlan.
  ///
  /// In ar, this message translates to:
  /// **'استخدام هذه الخطة مرة أخرى'**
  String get khatmaReusePlan;

  /// No description provided for @khatmaKindFull.
  ///
  /// In ar, this message translates to:
  /// **'القرآن كاملا'**
  String get khatmaKindFull;

  /// No description provided for @khatmaKindPartial.
  ///
  /// In ar, this message translates to:
  /// **'نطاق محدد'**
  String get khatmaKindPartial;

  /// No description provided for @khatmaKindDaily.
  ///
  /// In ar, this message translates to:
  /// **'ورد يومي'**
  String get khatmaKindDaily;

  /// No description provided for @khatmaKindCustom.
  ///
  /// In ar, this message translates to:
  /// **'نطاق مخصص'**
  String get khatmaKindCustom;

  /// No description provided for @khatmaPresetLabel.
  ///
  /// In ar, this message translates to:
  /// **'قالب جاهز'**
  String get khatmaPresetLabel;

  /// No description provided for @khatmaPresetCustom.
  ///
  /// In ar, this message translates to:
  /// **'خطة مخصصة'**
  String get khatmaPresetCustom;

  /// No description provided for @khatmaPresetMonth.
  ///
  /// In ar, this message translates to:
  /// **'ختمة في شهر'**
  String get khatmaPresetMonth;

  /// No description provided for @khatmaPresetRamadan30.
  ///
  /// In ar, this message translates to:
  /// **'رمضان: {n, plural, =0{لا أيام} =1{يوم واحد} =2{يومان} few{{days} أيام} many{{days} يومًا} other{{days} يوم}}'**
  String khatmaPresetRamadan30(int n, String days);

  /// No description provided for @khatmaPresetRamadanTwice.
  ///
  /// In ar, this message translates to:
  /// **'ختمتان في رمضان'**
  String get khatmaPresetRamadanTwice;

  /// No description provided for @khatmaPresetBeforeLastTen.
  ///
  /// In ar, this message translates to:
  /// **'قبل العشر الأواخر'**
  String get khatmaPresetBeforeLastTen;

  /// No description provided for @khatmaPresetWeekly.
  ///
  /// In ar, this message translates to:
  /// **'ختمة في أسبوع'**
  String get khatmaPresetWeekly;

  /// No description provided for @khatmaPresetDailyJuz.
  ///
  /// In ar, this message translates to:
  /// **'جزء يوميا'**
  String get khatmaPresetDailyJuz;

  /// No description provided for @khatmaFromSurah.
  ///
  /// In ar, this message translates to:
  /// **'من سورة'**
  String get khatmaFromSurah;

  /// No description provided for @khatmaToSurah.
  ///
  /// In ar, this message translates to:
  /// **'إلى سورة'**
  String get khatmaToSurah;

  /// No description provided for @khatmaFromAyah.
  ///
  /// In ar, this message translates to:
  /// **'من آية'**
  String get khatmaFromAyah;

  /// No description provided for @khatmaToAyah.
  ///
  /// In ar, this message translates to:
  /// **'إلى آية'**
  String get khatmaToAyah;

  /// No description provided for @khatmaRangeError.
  ///
  /// In ar, this message translates to:
  /// **'اختر آية بداية تسبق آية النهاية.'**
  String get khatmaRangeError;

  /// No description provided for @khatmaScheduleMode.
  ///
  /// In ar, this message translates to:
  /// **'طريقة توزيع الورد'**
  String get khatmaScheduleMode;

  /// No description provided for @khatmaScheduleAdaptive.
  ///
  /// In ar, this message translates to:
  /// **'متغير حسب التقدم'**
  String get khatmaScheduleAdaptive;

  /// No description provided for @khatmaScheduleFixed.
  ///
  /// In ar, this message translates to:
  /// **'جدول ثابت'**
  String get khatmaScheduleFixed;

  /// No description provided for @khatmaRestDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام راحة (اختياري)'**
  String get khatmaRestDays;

  /// No description provided for @khatmaAtLeastOneReadingDay.
  ///
  /// In ar, this message translates to:
  /// **'اترك يوما واحدا على الأقل للقراءة كل أسبوع.'**
  String get khatmaAtLeastOneReadingDay;

  /// No description provided for @khatmaCountingMode.
  ///
  /// In ar, this message translates to:
  /// **'طريقة احتساب القراءة'**
  String get khatmaCountingMode;

  /// No description provided for @khatmaCountWirdConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد إتمام الورد (الموصى به)'**
  String get khatmaCountWirdConfirm;

  /// No description provided for @khatmaCountWirdConfirmSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يُحتسب ورد اليوم إلا بعد أن تؤكد إتمامه بنفسك'**
  String get khatmaCountWirdConfirmSubtitle;

  /// No description provided for @wirdConfirmDone.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد إتمام الورد'**
  String get wirdConfirmDone;

  /// No description provided for @wirdCompletedCelebration.
  ///
  /// In ar, this message translates to:
  /// **'مبارك! سُجِّل إتمام ورد اليوم'**
  String get wirdCompletedCelebration;

  /// No description provided for @wirdEndOfPortion.
  ///
  /// In ar, this message translates to:
  /// **'وصلت لنهاية ورد اليوم'**
  String get wirdEndOfPortion;

  /// No description provided for @wirdEndOfPortionQuestion.
  ///
  /// In ar, this message translates to:
  /// **'هل أتممت قراءة ورد اليوم؟'**
  String get wirdEndOfPortionQuestion;

  /// No description provided for @wirdCompletedToday.
  ///
  /// In ar, this message translates to:
  /// **'تم إتمام ورد اليوم'**
  String get wirdCompletedToday;

  /// No description provided for @wirdLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get wirdLater;

  /// No description provided for @khatmaCountAuto.
  ///
  /// In ar, this message translates to:
  /// **'احتساب تلقائي'**
  String get khatmaCountAuto;

  /// No description provided for @khatmaCountAsk.
  ///
  /// In ar, this message translates to:
  /// **'السؤال في كل مرة'**
  String get khatmaCountAsk;

  /// No description provided for @khatmaCountManual.
  ///
  /// In ar, this message translates to:
  /// **'عند تحديدها كمقروءة فقط'**
  String get khatmaCountManual;

  /// No description provided for @khatmaMakePrimary.
  ///
  /// In ar, this message translates to:
  /// **'جعلها الختمة الأساسية'**
  String get khatmaMakePrimary;

  /// No description provided for @khatmaUnitRub.
  ///
  /// In ar, this message translates to:
  /// **'ربع حزب'**
  String get khatmaUnitRub;

  /// No description provided for @khatmaReviewRange.
  ///
  /// In ar, this message translates to:
  /// **'النطاق: {from}–{to}'**
  String khatmaReviewRange(String from, String to);

  /// No description provided for @khatmaNew.
  ///
  /// In ar, this message translates to:
  /// **'ختمة جديدة'**
  String get khatmaNew;

  /// No description provided for @khatmaEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا ختمة الآن'**
  String get khatmaEmptyTitle;

  /// No description provided for @khatmaEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ضع خطة لختم المصحف: حدد موعد الختم أو مقدار الورد اليومي. والصفحات التي تقرؤها في المصحف تُحسب تلقائيا.'**
  String get khatmaEmptyBody;

  /// No description provided for @khatmaDefaultName.
  ///
  /// In ar, this message translates to:
  /// **'ختمتي'**
  String get khatmaDefaultName;

  /// No description provided for @khatmaNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get khatmaNameLabel;

  /// No description provided for @khatmaByDate.
  ///
  /// In ar, this message translates to:
  /// **'حسب موعد الختم'**
  String get khatmaByDate;

  /// No description provided for @khatmaByAmount.
  ///
  /// In ar, this message translates to:
  /// **'حسب الورد اليومي'**
  String get khatmaByAmount;

  /// No description provided for @khatmaEndDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'موعد الختم'**
  String get khatmaEndDateLabel;

  /// No description provided for @khatmaAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'المقدار في اليوم'**
  String get khatmaAmountLabel;

  /// No description provided for @khatmaUnitPage.
  ///
  /// In ar, this message translates to:
  /// **'صفحة'**
  String get khatmaUnitPage;

  /// No description provided for @khatmaUnitJuz.
  ///
  /// In ar, this message translates to:
  /// **'جزء'**
  String get khatmaUnitJuz;

  /// No description provided for @khatmaUnitHizb.
  ///
  /// In ar, this message translates to:
  /// **'حزب'**
  String get khatmaUnitHizb;

  /// No description provided for @khatmaAboutPerDay.
  ///
  /// In ar, this message translates to:
  /// **'نحو {n, plural, =0{لا صفحات} =1{صفحة واحدة} =2{صفحتين} few{{count} صفحات} many{{count} صفحة} other{{count} صفحة}} في اليوم'**
  String khatmaAboutPerDay(int n, String count);

  /// No description provided for @khatmaDuration.
  ///
  /// In ar, this message translates to:
  /// **'المدة: {n, plural, =0{لا أيام} =1{يوم واحد} =2{يومان} few{{count} أيام} many{{count} يومًا} other{{count} يوم}}، والختم يوم {date}'**
  String khatmaDuration(int n, String count, String date);

  /// No description provided for @khatmaEditionNote.
  ///
  /// In ar, this message translates to:
  /// **'بصفحات {edition}'**
  String khatmaEditionNote(String edition);

  /// No description provided for @khatmaReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير يومي'**
  String get khatmaReminder;

  /// No description provided for @khatmaReminderOff.
  ///
  /// In ar, this message translates to:
  /// **'بلا تذكير'**
  String get khatmaReminderOff;

  /// No description provided for @khatmaStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الختمة'**
  String get khatmaStart;

  /// No description provided for @khatmaPrimaryHint.
  ///
  /// In ar, this message translates to:
  /// **'تتبع الصفحة الرئيسية والودجات ومؤشر الورد في المصحف ختمتك الأساسية. ومتابعة ختمة أخرى تجعلها الأساسية، وتبقى كل ختمة بخطتها وتقدمها.'**
  String get khatmaPrimaryHint;

  /// No description provided for @khatmaSwitch.
  ///
  /// In ar, this message translates to:
  /// **'تبديل الختمة'**
  String get khatmaSwitch;

  /// No description provided for @khatmaCardOf.
  ///
  /// In ar, this message translates to:
  /// **'الختمة {n} من {total}'**
  String khatmaCardOf(String n, String total);

  /// No description provided for @khatmaCardNext.
  ///
  /// In ar, this message translates to:
  /// **'الختمة التالية'**
  String get khatmaCardNext;

  /// No description provided for @khatmaCardPrevious.
  ///
  /// In ar, this message translates to:
  /// **'الختمة السابقة'**
  String get khatmaCardPrevious;

  /// No description provided for @khatmaSwitched.
  ///
  /// In ar, this message translates to:
  /// **'صارت «{name}» ختمتك الأساسية'**
  String khatmaSwitched(String name);

  /// No description provided for @khatmaMushafLabel.
  ///
  /// In ar, this message translates to:
  /// **'مصحف الختمة'**
  String get khatmaMushafLabel;

  /// No description provided for @khatmaMushafOpen.
  ///
  /// In ar, this message translates to:
  /// **'المصحف المفتوح'**
  String get khatmaMushafOpen;

  /// No description provided for @khatmaMushafHint.
  ///
  /// In ar, this message translates to:
  /// **'تظهر صفحات الختمة بهذا المصحف، ومتابعتها تفتحه. وما قرأته محفوظ بالآيات، فلا يتغير بتغيير المصحف.'**
  String get khatmaMushafHint;

  /// No description provided for @khatmaDeleteNamed.
  ///
  /// In ar, this message translates to:
  /// **'تُحذف «{name}» وسجل قراءتها، ولا تتأثر ختماتك الأخرى.'**
  String khatmaDeleteNamed(String name);

  /// No description provided for @khatmaNumberedName.
  ///
  /// In ar, this message translates to:
  /// **'ختمتي {number}'**
  String khatmaNumberedName(String number);

  /// No description provided for @repeatPattern.
  ///
  /// In ar, this message translates to:
  /// **'طريقة التكرار'**
  String get repeatPattern;

  /// No description provided for @repeatPatternUsual.
  ///
  /// In ar, this message translates to:
  /// **'معتاد'**
  String get repeatPatternUsual;

  /// No description provided for @repeatPatternCumulative.
  ///
  /// In ar, this message translates to:
  /// **'تراكمي'**
  String get repeatPatternCumulative;

  /// No description provided for @repeatCumulativeHint.
  ///
  /// In ar, this message translates to:
  /// **'الآية الأولى، ثم الثانية وحدها، ثم الأولى والثانية معًا، ثم الثالثة وحدها، ثم من الأولى إلى الثالثة، وهكذا إلى آخر المقطع.'**
  String get repeatCumulativeHint;

  /// No description provided for @repeatToSurah.
  ///
  /// In ar, this message translates to:
  /// **'إلى سورة'**
  String get repeatToSurah;

  /// No description provided for @repeatNewVerse.
  ///
  /// In ar, this message translates to:
  /// **'تكرار الآية الجديدة وحدها'**
  String get repeatNewVerse;

  /// No description provided for @repeatGathered.
  ///
  /// In ar, this message translates to:
  /// **'تكرار ما سبق مجموعًا معها'**
  String get repeatGathered;

  /// No description provided for @repeatGatheredForeverHint.
  ///
  /// In ar, this message translates to:
  /// **'«بلا توقف» للمقطع كاملًا في آخره، وما قبله يُقرأ مرة واحدة.'**
  String get repeatGatheredForeverHint;

  /// No description provided for @repeatProgressCumulative.
  ///
  /// In ar, this message translates to:
  /// **'تراكمي {step} من {steps} · التكرار {done}/{total}'**
  String repeatProgressCumulative(
    String step,
    String steps,
    String done,
    String total,
  );

  /// No description provided for @repeatProgressCumulativeShort.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {step}/{steps} · المرة {done}/{total}'**
  String repeatProgressCumulativeShort(
    String step,
    String steps,
    String done,
    String total,
  );

  /// No description provided for @khatmaToday.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم'**
  String get khatmaToday;

  /// No description provided for @khatmaPagesRange.
  ///
  /// In ar, this message translates to:
  /// **'من صفحة {from} إلى صفحة {to}'**
  String khatmaPagesRange(String from, String to);

  /// No description provided for @khatmaPagesCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الصفحات: {count}'**
  String khatmaPagesCount(String count);

  /// No description provided for @khatmaReadNow.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الآن'**
  String get khatmaReadNow;

  /// No description provided for @khatmaMarkRead.
  ///
  /// In ar, this message translates to:
  /// **'قرأته في مصحف آخر'**
  String get khatmaMarkRead;

  /// No description provided for @khatmaTodayDone.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم مقروء'**
  String get khatmaTodayDone;

  /// No description provided for @khatmaContinue.
  ///
  /// In ar, this message translates to:
  /// **'تابع القراءة'**
  String get khatmaContinue;

  /// No description provided for @khatmaProgress.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {n, plural, =0{لا صفحات} =1{صفحة واحدة} =2{صفحتين} few{{total} صفحات} many{{total} صفحة} other{{total} صفحة}}'**
  String khatmaProgress(String done, int n, String total);

  /// No description provided for @khatmaDaysLeft.
  ///
  /// In ar, this message translates to:
  /// **'الأيام الباقية: {count}'**
  String khatmaDaysLeft(String count);

  /// No description provided for @khatmaEnds.
  ///
  /// In ar, this message translates to:
  /// **'الختم يوم {date}'**
  String khatmaEnds(String date);

  /// No description provided for @khatmaBehindTitle.
  ///
  /// In ar, this message translates to:
  /// **'صفحات من الأيام الماضية: {count}'**
  String khatmaBehindTitle(String count);

  /// No description provided for @khatmaBehindBody.
  ///
  /// In ar, this message translates to:
  /// **'ينضم ما فات إلى ورد اليوم. اختر إنجازه اليوم، أو تعويضه تدريجيا، أو توزيع الباقي، أو مد موعد الختم.'**
  String get khatmaBehindBody;

  /// No description provided for @khatmaSpread.
  ///
  /// In ar, this message translates to:
  /// **'وزّعها على الأيام الباقية'**
  String get khatmaSpread;

  /// No description provided for @khatmaExtend.
  ///
  /// In ar, this message translates to:
  /// **'أخّر موعد الختم'**
  String get khatmaExtend;

  /// No description provided for @khatmaComplete.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت الختمة'**
  String get khatmaComplete;

  /// No description provided for @khatmaCompletedOn.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت يوم {date}'**
  String khatmaCompletedOn(String date);

  /// No description provided for @khatmaPast.
  ///
  /// In ar, this message translates to:
  /// **'ختمات سابقة'**
  String get khatmaPast;

  /// No description provided for @khatmaDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الختمة'**
  String get khatmaDelete;

  /// No description provided for @khatmaDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'يُحذف سجل هذه الختمة.'**
  String get khatmaDeleteBody;

  /// No description provided for @khatmaTileStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get khatmaTileStart;

  /// No description provided for @khatmaTilePages.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم: {count}'**
  String khatmaTilePages(String count);

  /// No description provided for @khatmaReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'ورد الختمة'**
  String get khatmaReminderTitle;

  /// No description provided for @khatmaReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم: من صفحة {from} إلى صفحة {to}'**
  String khatmaReminderBody(String from, String to);

  /// No description provided for @khatmaReminderChannel.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الختمة'**
  String get khatmaReminderChannel;

  /// No description provided for @homeTodayTitle.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get homeTodayTitle;

  /// No description provided for @widgetNoKhatma.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ ختمة في تبيان'**
  String get widgetNoKhatma;

  /// No description provided for @reportsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقارير القراءة'**
  String get reportsTitle;

  /// No description provided for @reportsWeek.
  ///
  /// In ar, this message translates to:
  /// **'آخر ٧ أيام'**
  String get reportsWeek;

  /// No description provided for @reportsMonth.
  ///
  /// In ar, this message translates to:
  /// **'آخر ٣٠ يوما'**
  String get reportsMonth;

  /// No description provided for @reportsDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام القراءة'**
  String get reportsDays;

  /// No description provided for @reportsPages.
  ///
  /// In ar, this message translates to:
  /// **'الصفحات'**
  String get reportsPages;

  /// No description provided for @reportsReadingMinutes.
  ///
  /// In ar, this message translates to:
  /// **'دقائق القراءة'**
  String get reportsReadingMinutes;

  /// No description provided for @reportsListeningMinutes.
  ///
  /// In ar, this message translates to:
  /// **'دقائق الاستماع'**
  String get reportsListeningMinutes;

  /// No description provided for @reportsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'تظهر هنا قراءتك واستماعك تلقائيا.'**
  String get reportsEmpty;

  /// No description provided for @reportsDayRead.
  ///
  /// In ar, this message translates to:
  /// **'يوم فيه قراءة أو استماع'**
  String get reportsDayRead;

  /// No description provided for @streakReadToday.
  ///
  /// In ar, this message translates to:
  /// **'قرأت اليوم.'**
  String get streakReadToday;

  /// No description provided for @streakWelcome.
  ///
  /// In ar, this message translates to:
  /// **'مرحبا بعودتك. تابع من حيث وقفت.'**
  String get streakWelcome;

  /// No description provided for @readDaysOfLast.
  ///
  /// In ar, this message translates to:
  /// **'قرأت {read} من {n, plural, =0{لا أيام} =1{آخر يوم} =2{آخر يومين} few{آخر {days} أيام} many{آخر {days} يومًا} other{آخر {days} يوم}}'**
  String readDaysOfLast(String read, int n, String days);

  /// No description provided for @streakNotesToggle.
  ///
  /// In ar, this message translates to:
  /// **'رسائل الاستمرار'**
  String get streakNotesToggle;

  /// No description provided for @streakNotesHint.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات هادئة عن قراءتك، لا تعدّ الأيام المتتالية ولا تعرض الأيام الفائتة.'**
  String get streakNotesHint;

  /// No description provided for @journalTitle.
  ///
  /// In ar, this message translates to:
  /// **'دفتر التدبر'**
  String get journalTitle;

  /// No description provided for @journalSearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في ملاحظاتك'**
  String get journalSearch;

  /// No description provided for @journalEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا ملاحظات بعد. اضغط مطولا على آية في المصحف واختر «ملاحظة تدبر».'**
  String get journalEmpty;

  /// No description provided for @journalNoMatch.
  ///
  /// In ar, this message translates to:
  /// **'لا ملاحظات فيها هذه الكلمات.'**
  String get journalNoMatch;

  /// No description provided for @journalAdd.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة تدبر'**
  String get journalAdd;

  /// No description provided for @journalHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ملاحظتك على الآية'**
  String get journalHint;

  /// No description provided for @journalEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get journalEdit;

  /// No description provided for @journalOpenVerse.
  ///
  /// In ar, this message translates to:
  /// **'افتح الآية'**
  String get journalOpenVerse;

  /// No description provided for @journalVersesRef.
  ///
  /// In ar, this message translates to:
  /// **'سورة {surah} | الآيات {from}–{to}'**
  String journalVersesRef(String surah, String from, String to);

  /// No description provided for @journalVerseRef.
  ///
  /// In ar, this message translates to:
  /// **'سورة {surah} | آية {ayah}'**
  String journalVerseRef(String surah, String ayah);

  /// No description provided for @journalSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت الملاحظة'**
  String get journalSaved;

  /// No description provided for @journalEarlier.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظاتك على هذه الآية'**
  String get journalEarlier;

  /// No description provided for @elderlyMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع كبار السن'**
  String get elderlyMode;

  /// No description provided for @elderlyModeHint.
  ///
  /// In ar, this message translates to:
  /// **'خط أكبر، وأزرار أكبر بأسمائها، وألوان أوضح، وصفحة رئيسية فيها المهم فقط، وصفحة المصحف بأكبر حجم، وانتقالات أهدأ'**
  String get elderlyModeHint;

  /// No description provided for @searchModeWords.
  ///
  /// In ar, this message translates to:
  /// **'بالكلمات'**
  String get searchModeWords;

  /// No description provided for @searchModeMeaning.
  ///
  /// In ar, this message translates to:
  /// **'بالمعنى'**
  String get searchModeMeaning;

  /// No description provided for @searchMeaningHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب فكرة أو سؤالا بكلماتك'**
  String get searchMeaningHint;

  /// No description provided for @searchMeaningIntro.
  ///
  /// In ar, this message translates to:
  /// **'اكتب فكرة بكلماتك، بالعربية أو بالإنجليزية، مثل «الصبر على البلاء» أو «بر الوالدين»، فتظهر الآيات التي يتناولها معناها في التفسير الميسر والترجمتين. تظهر كل آية بنصها، ومعها النص الذي طابق كما هو من مصدره.'**
  String get searchMeaningIntro;

  /// No description provided for @searchMatchedIn.
  ///
  /// In ar, this message translates to:
  /// **'طابق في: {source}'**
  String searchMatchedIn(String source);

  /// No description provided for @searchMeaningCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا آيات} =1{آية واحدة} =2{آيتان} few{{count} آيات} many{{count} آية} other{{count} آية}}'**
  String searchMeaningCount(int n, String count);

  /// No description provided for @semanticPackName.
  ///
  /// In ar, this message translates to:
  /// **'حزمة البحث بالمعنى'**
  String get semanticPackName;

  /// No description provided for @semanticPackOffer.
  ///
  /// In ar, this message translates to:
  /// **'البحث الآن بالكلمات داخل نصوص المعاني. نزّل حزمة البحث بالمعنى (نحو {size} ميجا) ليجد البحث الآيات بمعناها وإن اختلفت الكلمات، دون اتصال.'**
  String semanticPackOffer(String size);

  /// No description provided for @semanticPackDownload.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل الحزمة'**
  String get semanticPackDownload;

  /// No description provided for @semanticPackDownloading.
  ///
  /// In ar, this message translates to:
  /// **'يُنزَّل: {percent}٪'**
  String semanticPackDownloading(String percent);

  /// No description provided for @semanticPackVerifying.
  ///
  /// In ar, this message translates to:
  /// **'يُتحقَّق من الحزمة ويُثبَّت…'**
  String get semanticPackVerifying;

  /// No description provided for @semanticPackFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التنزيل. حاول مرة أخرى.'**
  String get semanticPackFailed;

  /// No description provided for @semanticPackLoading.
  ///
  /// In ar, this message translates to:
  /// **'يُجهَّز البحث بالمعنى…'**
  String get semanticPackLoading;

  /// No description provided for @semanticPackError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح حزمة البحث بالمعنى، فالبحث الآن بالكلمات.'**
  String get semanticPackError;

  /// No description provided for @semanticResultsNote.
  ///
  /// In ar, this message translates to:
  /// **'نتائج تقريبية مرتبة بقرب المعنى. راجع الآية في موضعها وفي تفسيرها.'**
  String get semanticResultsNote;

  /// No description provided for @verseLabel.
  ///
  /// In ar, this message translates to:
  /// **'سورة {surah}، الآية {ayah}'**
  String verseLabel(String surah, String ayah);

  /// No description provided for @pageLabelFull.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة {page}، {surah}'**
  String pageLabelFull(String page, String surah);

  /// No description provided for @markThisVerse.
  ///
  /// In ar, this message translates to:
  /// **'ضع علامة القراءة عند هذه الآية أو أزلها'**
  String get markThisVerse;

  /// No description provided for @loadingPage.
  ///
  /// In ar, this message translates to:
  /// **'تُحمَّل الصفحة {page}'**
  String loadingPage(String page);

  /// No description provided for @clearSearch.
  ///
  /// In ar, this message translates to:
  /// **'مسح البحث'**
  String get clearSearch;

  /// No description provided for @previousPageNumber.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة السابقة'**
  String get previousPageNumber;

  /// No description provided for @nextPageNumber.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة التالية'**
  String get nextPageNumber;

  /// No description provided for @showMenus.
  ///
  /// In ar, this message translates to:
  /// **'إظهار القوائم'**
  String get showMenus;

  /// No description provided for @hideMenus.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء القوائم'**
  String get hideMenus;

  /// No description provided for @downloadSurah.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل سورة {surah}'**
  String downloadSurah(String surah);

  /// No description provided for @retryDownloadSurah.
  ///
  /// In ar, this message translates to:
  /// **'أعد تنزيل سورة {surah}'**
  String retryDownloadSurah(String surah);

  /// No description provided for @deleteSurahDownload.
  ///
  /// In ar, this message translates to:
  /// **'سورة {surah} منزّلة. احذفها'**
  String deleteSurahDownload(String surah);

  /// No description provided for @deleteSurahDownloadTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف تنزيل سورة {surah}؟'**
  String deleteSurahDownloadTitle(String surah);

  /// No description provided for @deleteSurahDownloadBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُحذف تلاوة هذه السورة المنزّلة من الجهاز، ويمكنك تنزيلها مرة أخرى متى شئت.'**
  String get deleteSurahDownloadBody;

  /// No description provided for @downloadingSurah.
  ///
  /// In ar, this message translates to:
  /// **'تُنزَّل سورة {surah}'**
  String downloadingSurah(String surah);

  /// No description provided for @verseCounter.
  ///
  /// In ar, this message translates to:
  /// **'الآية {current} من {total}'**
  String verseCounter(String current, String total);

  /// No description provided for @downloadPercentSpoken.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل {percent}٪ من التحميل'**
  String downloadPercentSpoken(String percent);

  /// No description provided for @hifzTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ'**
  String get hifzTitle;

  /// No description provided for @hifzTileNote.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة والتسميع'**
  String get hifzTileNote;

  /// No description provided for @hifzToday.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة اليوم'**
  String get hifzToday;

  /// No description provided for @hifzNothingDue.
  ///
  /// In ar, this message translates to:
  /// **'لا مراجعة مستحقة اليوم.'**
  String get hifzNothingDue;

  /// No description provided for @hifzNothingDueHint.
  ///
  /// In ar, this message translates to:
  /// **'سمّع صفحة أو ربعا أو سورة ثم قيّم تسميعك، فتدخل المراجعة المتباعدة.'**
  String get hifzNothingDueHint;

  /// No description provided for @hifzStartTest.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ تسميعا'**
  String get hifzStartTest;

  /// No description provided for @hifzClear.
  ///
  /// In ar, this message translates to:
  /// **'امسح حفظ هذه الآيات'**
  String get hifzClear;

  /// No description provided for @hifzClearBody.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{تعود آية واحدة في {where} إلى «لم يُحفظ».} =2{تعود آيتان في {where} إلى «لم يُحفظ».} few{تعود {count} آيات في {where} إلى «لم يُحفظ».} other{تعود {count} آية في {where} إلى «لم يُحفظ».}} ويُمسح ذلك من أجهزتك الأخرى عند المزامنة.'**
  String hifzClearBody(int n, String count, String where);

  /// No description provided for @hifzClearDone.
  ///
  /// In ar, this message translates to:
  /// **'مُسح الحفظ'**
  String get hifzClearDone;

  /// No description provided for @hifzClearNone.
  ///
  /// In ar, this message translates to:
  /// **'لا آيات محفوظة هنا'**
  String get hifzClearNone;

  /// No description provided for @hifzMap.
  ///
  /// In ar, this message translates to:
  /// **'خريطة الحفظ'**
  String get hifzMap;

  /// No description provided for @hifzMapHint.
  ///
  /// In ar, this message translates to:
  /// **'كل صفحة ملوّنة بقوة حفظها، ومعها علامة تقرأ دون ألوان.'**
  String get hifzMapHint;

  /// No description provided for @hifzAllUnits.
  ///
  /// In ar, this message translates to:
  /// **'كل وحدات المراجعة'**
  String get hifzAllUnits;

  /// No description provided for @hifzDueToday.
  ///
  /// In ar, this message translates to:
  /// **'مستحقة اليوم'**
  String get hifzDueToday;

  /// No description provided for @hifzDueOn.
  ///
  /// In ar, this message translates to:
  /// **'موعدها {date}'**
  String hifzDueOn(String date);

  /// No description provided for @hifzQuarter.
  ///
  /// In ar, this message translates to:
  /// **'الربع {number}'**
  String hifzQuarter(String number);

  /// No description provided for @hifzUnitPage.
  ///
  /// In ar, this message translates to:
  /// **'صفحة'**
  String get hifzUnitPage;

  /// No description provided for @hifzUnitQuarter.
  ///
  /// In ar, this message translates to:
  /// **'ربع'**
  String get hifzUnitQuarter;

  /// No description provided for @hifzUnitSurah.
  ///
  /// In ar, this message translates to:
  /// **'سورة'**
  String get hifzUnitSurah;

  /// No description provided for @hifzChooseUnit.
  ///
  /// In ar, this message translates to:
  /// **'ماذا تسمّع؟'**
  String get hifzChooseUnit;

  /// No description provided for @hifzNumberRange.
  ///
  /// In ar, this message translates to:
  /// **'الرقم، من ١ إلى {max}'**
  String hifzNumberRange(String max);

  /// No description provided for @hifzBegin.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get hifzBegin;

  /// No description provided for @hifzRemove.
  ///
  /// In ar, this message translates to:
  /// **'احذف من المراجعة'**
  String get hifzRemove;

  /// No description provided for @revealNextWord.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة التالية'**
  String get revealNextWord;

  /// No description provided for @revealNextVerse.
  ///
  /// In ar, this message translates to:
  /// **'الآية التالية'**
  String get revealNextVerse;

  /// No description provided for @revealAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get revealAll;

  /// No description provided for @endRecite.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء التسميع'**
  String get endRecite;

  /// No description provided for @verseRemembered.
  ///
  /// In ar, this message translates to:
  /// **'حفظت'**
  String get verseRemembered;

  /// No description provided for @verseMissed.
  ///
  /// In ar, this message translates to:
  /// **'أخطأت'**
  String get verseMissed;

  /// No description provided for @testCounts.
  ///
  /// In ar, this message translates to:
  /// **'حفظت {remembered} · أخطأت {missed}'**
  String testCounts(String remembered, String missed);

  /// No description provided for @revealByLine.
  ///
  /// In ar, this message translates to:
  /// **'لا مواضع لكلمات هذه الآية في هذه الطبعة، فتُكشف سطرا سطرا.'**
  String get revealByLine;

  /// No description provided for @gradeUnit.
  ///
  /// In ar, this message translates to:
  /// **'قيّم'**
  String get gradeUnit;

  /// No description provided for @gradeTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف كان تسميعك؟'**
  String get gradeTitle;

  /// No description provided for @gradeSuggested.
  ///
  /// In ar, this message translates to:
  /// **'الاختيار المقترح من نتائج الآيات'**
  String get gradeSuggested;

  /// No description provided for @gradeAgain.
  ///
  /// In ar, this message translates to:
  /// **'أعِدها'**
  String get gradeAgain;

  /// No description provided for @gradeHard.
  ///
  /// In ar, this message translates to:
  /// **'صعبة'**
  String get gradeHard;

  /// No description provided for @gradeGood.
  ///
  /// In ar, this message translates to:
  /// **'جيدة'**
  String get gradeGood;

  /// No description provided for @gradeEasy.
  ///
  /// In ar, this message translates to:
  /// **'سهلة'**
  String get gradeEasy;

  /// No description provided for @gradeSaved.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة القادمة: {date}'**
  String gradeSaved(String date);

  /// No description provided for @similarVerses.
  ///
  /// In ar, this message translates to:
  /// **'المتشابهات'**
  String get similarVerses;

  /// No description provided for @similarCount.
  ///
  /// In ar, this message translates to:
  /// **'متشابهات ({count})'**
  String similarCount(String count);

  /// No description provided for @similarThisVerse.
  ///
  /// In ar, this message translates to:
  /// **'الآية'**
  String get similarThisVerse;

  /// No description provided for @similarFollowing.
  ///
  /// In ar, this message translates to:
  /// **'والآية بعدها'**
  String get similarFollowing;

  /// No description provided for @strengthNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحفظ'**
  String get strengthNone;

  /// No description provided for @strengthWeak.
  ///
  /// In ar, this message translates to:
  /// **'ضعيف'**
  String get strengthWeak;

  /// No description provided for @strengthFair.
  ///
  /// In ar, this message translates to:
  /// **'متوسط'**
  String get strengthFair;

  /// No description provided for @strengthGood.
  ///
  /// In ar, this message translates to:
  /// **'جيد'**
  String get strengthGood;

  /// No description provided for @strengthStrong.
  ///
  /// In ar, this message translates to:
  /// **'متقن'**
  String get strengthStrong;

  /// No description provided for @mapPages.
  ///
  /// In ar, this message translates to:
  /// **'الصفحات'**
  String get mapPages;

  /// No description provided for @mapSurahs.
  ///
  /// In ar, this message translates to:
  /// **'السور'**
  String get mapSurahs;

  /// No description provided for @mapZoomIn.
  ///
  /// In ar, this message translates to:
  /// **'تكبير'**
  String get mapZoomIn;

  /// No description provided for @mushafResetZoom.
  ///
  /// In ar, this message translates to:
  /// **'إرجاع الصفحة إلى حجمها الأصلي'**
  String get mushafResetZoom;

  /// No description provided for @mapZoomOut.
  ///
  /// In ar, this message translates to:
  /// **'تصغير'**
  String get mapZoomOut;

  /// No description provided for @mapCell.
  ///
  /// In ar, this message translates to:
  /// **'{name}: {strength}'**
  String mapCell(String name, String strength);

  /// No description provided for @tajweedColors.
  ///
  /// In ar, this message translates to:
  /// **'تلوين أحكام التجويد'**
  String get tajweedColors;

  /// No description provided for @tajweedColorsHint.
  ///
  /// In ar, this message translates to:
  /// **'تلوين الحروف التي يقع عليها الحكم فقط، بالألوان التي تختارها'**
  String get tajweedColorsHint;

  /// No description provided for @tajweedLegend.
  ///
  /// In ar, this message translates to:
  /// **'مفتاح ألوان التجويد'**
  String get tajweedLegend;

  /// No description provided for @tajweedRuleColors.
  ///
  /// In ar, this message translates to:
  /// **'لون كل حكم'**
  String get tajweedRuleColors;

  /// No description provided for @tajweedNoColor.
  ///
  /// In ar, this message translates to:
  /// **'بلا لون'**
  String get tajweedNoColor;

  /// No description provided for @tajweedReset.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الألوان الافتراضية'**
  String get tajweedReset;

  /// No description provided for @tajweedPickColor.
  ///
  /// In ar, this message translates to:
  /// **'لون «{rule}»'**
  String tajweedPickColor(String rule);

  /// No description provided for @tajweedSourceNote.
  ///
  /// In ar, this message translates to:
  /// **'مواضع الأحكام من بيانات quran-tajweed (Collin Fair، رخصة CC BY 4.0)، وهي مولّدة آليا ولم يراجعها متخصص بعد. وموضع الحرف داخل الكلمة تقديري، وفي الشمرلي حدود بعض الكلمات تقديرية أيضا.'**
  String get tajweedSourceNote;

  /// No description provided for @tajweedLegendHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطولا على زر التلوين في الصفحة لعرض هذا المفتاح.'**
  String get tajweedLegendHint;

  /// No description provided for @tajweedHueCrimson.
  ///
  /// In ar, this message translates to:
  /// **'أحمر داكن'**
  String get tajweedHueCrimson;

  /// No description provided for @tajweedHueRed.
  ///
  /// In ar, this message translates to:
  /// **'أحمر'**
  String get tajweedHueRed;

  /// No description provided for @tajweedHueOrange.
  ///
  /// In ar, this message translates to:
  /// **'برتقالي'**
  String get tajweedHueOrange;

  /// No description provided for @tajweedHueGold.
  ///
  /// In ar, this message translates to:
  /// **'ذهبي'**
  String get tajweedHueGold;

  /// No description provided for @tajweedHueGreen.
  ///
  /// In ar, this message translates to:
  /// **'أخضر'**
  String get tajweedHueGreen;

  /// No description provided for @tajweedHueLightGreen.
  ///
  /// In ar, this message translates to:
  /// **'أخضر فاتح'**
  String get tajweedHueLightGreen;

  /// No description provided for @tajweedHueTeal.
  ///
  /// In ar, this message translates to:
  /// **'فيروزي'**
  String get tajweedHueTeal;

  /// No description provided for @tajweedHueBlue.
  ///
  /// In ar, this message translates to:
  /// **'أزرق'**
  String get tajweedHueBlue;

  /// No description provided for @tajweedHuePurple.
  ///
  /// In ar, this message translates to:
  /// **'بنفسجي'**
  String get tajweedHuePurple;

  /// No description provided for @tajweedHuePink.
  ///
  /// In ar, this message translates to:
  /// **'وردي'**
  String get tajweedHuePink;

  /// No description provided for @tajweedHueGrey.
  ///
  /// In ar, this message translates to:
  /// **'رمادي'**
  String get tajweedHueGrey;

  /// No description provided for @tajweedHueViolet.
  ///
  /// In ar, this message translates to:
  /// **'ليلكي'**
  String get tajweedHueViolet;

  /// No description provided for @tajweedHueAmber.
  ///
  /// In ar, this message translates to:
  /// **'كهرماني'**
  String get tajweedHueAmber;

  /// No description provided for @tajweedNoDataRiwaya.
  ///
  /// In ar, this message translates to:
  /// **'لا تلوين للتجويد في مصاحف الروايات (ورش وقالون والدوري والسوسي وشعبة): لا توجد بعد بيانات أحكام موثوقة لهذه الروايات، ولا نضع أحكاما بلا مصدر. التلوين يعمل في مصاحف حفص.'**
  String get tajweedNoDataRiwaya;

  /// No description provided for @tajweedHamzatWasl.
  ///
  /// In ar, this message translates to:
  /// **'همزة الوصل'**
  String get tajweedHamzatWasl;

  /// No description provided for @tajweedLamShamsiyyah.
  ///
  /// In ar, this message translates to:
  /// **'اللام الشمسية'**
  String get tajweedLamShamsiyyah;

  /// No description provided for @tajweedSilent.
  ///
  /// In ar, this message translates to:
  /// **'الحروف التي لا تُنطق'**
  String get tajweedSilent;

  /// No description provided for @tajweedMadd2.
  ///
  /// In ar, this message translates to:
  /// **'المد الطبيعي (حركتان)'**
  String get tajweedMadd2;

  /// No description provided for @tajweedMadd246.
  ///
  /// In ar, this message translates to:
  /// **'المد العارض واللين (٢ أو ٤ أو ٦ حركات)'**
  String get tajweedMadd246;

  /// No description provided for @tajweedMaddMuttasil.
  ///
  /// In ar, this message translates to:
  /// **'المد المتصل (٤ أو ٥ حركات)'**
  String get tajweedMaddMuttasil;

  /// No description provided for @tajweedMaddMunfasil.
  ///
  /// In ar, this message translates to:
  /// **'المد المنفصل (٤ أو ٥ حركات)'**
  String get tajweedMaddMunfasil;

  /// No description provided for @tajweedMadd6.
  ///
  /// In ar, this message translates to:
  /// **'المد اللازم (٦ حركات)'**
  String get tajweedMadd6;

  /// No description provided for @tajweedGhunnah.
  ///
  /// In ar, this message translates to:
  /// **'الغنة'**
  String get tajweedGhunnah;

  /// No description provided for @tajweedIkhfa.
  ///
  /// In ar, this message translates to:
  /// **'الإخفاء'**
  String get tajweedIkhfa;

  /// No description provided for @tajweedIkhfaShafawi.
  ///
  /// In ar, this message translates to:
  /// **'الإخفاء الشفوي'**
  String get tajweedIkhfaShafawi;

  /// No description provided for @tajweedIqlab.
  ///
  /// In ar, this message translates to:
  /// **'الإقلاب'**
  String get tajweedIqlab;

  /// No description provided for @tajweedIdghaamGhunnah.
  ///
  /// In ar, this message translates to:
  /// **'الإدغام بغنة'**
  String get tajweedIdghaamGhunnah;

  /// No description provided for @tajweedIdghaamNoGhunnah.
  ///
  /// In ar, this message translates to:
  /// **'الإدغام بلا غنة'**
  String get tajweedIdghaamNoGhunnah;

  /// No description provided for @tajweedIdghaamShafawi.
  ///
  /// In ar, this message translates to:
  /// **'الإدغام الشفوي'**
  String get tajweedIdghaamShafawi;

  /// No description provided for @tajweedIdghaamMutajanisayn.
  ///
  /// In ar, this message translates to:
  /// **'إدغام المتجانسين'**
  String get tajweedIdghaamMutajanisayn;

  /// No description provided for @tajweedIdghaamMutaqaribayn.
  ///
  /// In ar, this message translates to:
  /// **'إدغام المتقاربين'**
  String get tajweedIdghaamMutaqaribayn;

  /// No description provided for @tajweedQalqalah.
  ///
  /// In ar, this message translates to:
  /// **'القلقلة'**
  String get tajweedQalqalah;

  /// No description provided for @editionWarsh.
  ///
  /// In ar, this message translates to:
  /// **'مصحف المدينة برواية ورش عن نافع'**
  String get editionWarsh;

  /// No description provided for @editionQalun.
  ///
  /// In ar, this message translates to:
  /// **'مصحف المدينة برواية قالون عن نافع'**
  String get editionQalun;

  /// No description provided for @editionDouri.
  ///
  /// In ar, this message translates to:
  /// **'مصحف المدينة برواية الدوري عن أبي عمرو'**
  String get editionDouri;

  /// No description provided for @editionSousi.
  ///
  /// In ar, this message translates to:
  /// **'مصحف المدينة برواية السوسي عن أبي عمرو'**
  String get editionSousi;

  /// No description provided for @editionShubah.
  ///
  /// In ar, this message translates to:
  /// **'مصحف المدينة برواية شعبة عن عاصم'**
  String get editionShubah;

  /// No description provided for @editionBazzi.
  ///
  /// In ar, this message translates to:
  /// **'مصحف المدينة برواية البزي عن ابن كثير'**
  String get editionBazzi;

  /// No description provided for @editionQunbul.
  ///
  /// In ar, this message translates to:
  /// **'مصحف المدينة برواية قنبل عن ابن كثير'**
  String get editionQunbul;

  /// No description provided for @editionKhalaf.
  ///
  /// In ar, this message translates to:
  /// **'المصحف برواية خلف عن حمزة'**
  String get editionKhalaf;

  /// No description provided for @editionHisham.
  ///
  /// In ar, this message translates to:
  /// **'المصحف برواية هشام عن ابن عامر'**
  String get editionHisham;

  /// No description provided for @riwayaWarsh.
  ///
  /// In ar, this message translates to:
  /// **'رواية ورش عن نافع'**
  String get riwayaWarsh;

  /// No description provided for @riwayaQalun.
  ///
  /// In ar, this message translates to:
  /// **'رواية قالون عن نافع'**
  String get riwayaQalun;

  /// No description provided for @riwayaDouri.
  ///
  /// In ar, this message translates to:
  /// **'رواية الدوري عن أبي عمرو'**
  String get riwayaDouri;

  /// No description provided for @riwayaSousi.
  ///
  /// In ar, this message translates to:
  /// **'رواية السوسي عن أبي عمرو'**
  String get riwayaSousi;

  /// No description provided for @riwayaShubah.
  ///
  /// In ar, this message translates to:
  /// **'رواية شعبة عن عاصم'**
  String get riwayaShubah;

  /// No description provided for @riwayaBazzi.
  ///
  /// In ar, this message translates to:
  /// **'رواية البزي عن ابن كثير'**
  String get riwayaBazzi;

  /// No description provided for @riwayaQunbul.
  ///
  /// In ar, this message translates to:
  /// **'رواية قنبل عن ابن كثير'**
  String get riwayaQunbul;

  /// No description provided for @riwayaKhalaf.
  ///
  /// In ar, this message translates to:
  /// **'رواية خلف عن حمزة'**
  String get riwayaKhalaf;

  /// No description provided for @riwayaHisham.
  ///
  /// In ar, this message translates to:
  /// **'رواية هشام عن ابن عامر'**
  String get riwayaHisham;

  /// No description provided for @newBadge.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get newBadge;

  /// No description provided for @riwayatTitle.
  ///
  /// In ar, this message translates to:
  /// **'مصاحف الروايات'**
  String get riwayatTitle;

  /// No description provided for @riwayaEditionDesc.
  ///
  /// In ar, this message translates to:
  /// **'صفحات مصحف المدينة لهذه الرواية من مجمع الملك فهد، بعدّ آياتها وترقيمها. التفسير والترجمة والفواصل تُربط بالآيات المقابلة في عدّ حفص.'**
  String get riwayaEditionDesc;

  /// No description provided for @riwayaGaps.
  ///
  /// In ar, this message translates to:
  /// **'في مصاحف الروايات: لا تظليل للكلمة أثناء التلاوة (تلاواتها موقّتة بالآيات وحدها). والأجزاء والأحزاب والأرباع بتقسيم المصحف المطبوع لكل رواية.'**
  String get riwayaGaps;

  /// No description provided for @riwayaNoWordBoxes.
  ///
  /// In ar, this message translates to:
  /// **'صفحات هذه الرواية المنزّلة لا تحمل مربعات الكلمات، فلا تلوين فيها للفظ الجلالة ولا اختيار للكلمة. تحملها حزمة الصفحات الأحدث.'**
  String get riwayaNoWordBoxes;

  /// No description provided for @riwayaWordNoStudy.
  ///
  /// In ar, this message translates to:
  /// **'لا دراسة لهذه الكلمة هنا: دراسة الكلمة مبنية على كلمات رواية حفص، وتُفتح لكلمة الرواية حين تكون هي كلمة حفص نفسها في الآية نفسها، بحروفها.'**
  String get riwayaWordNoStudy;

  /// No description provided for @riwayaTafsirNote.
  ///
  /// In ar, this message translates to:
  /// **'الآية {ayah} من سورة {surah} في {riwaya} يقابلها في عدّ حفص: {hafs}. التفسير والترجمة ونص الآية أدناه بعدّ حفص وروايته.'**
  String riwayaTafsirNote(
    String ayah,
    String surah,
    String riwaya,
    String hafs,
  );

  /// No description provided for @riwayaNoHafs.
  ///
  /// In ar, this message translates to:
  /// **'لا تقابلها آية في عدّ حفص'**
  String get riwayaNoHafs;

  /// No description provided for @hafsVerseOne.
  ///
  /// In ar, this message translates to:
  /// **'الآية {number}'**
  String hafsVerseOne(String number);

  /// No description provided for @hafsVerseRange.
  ///
  /// In ar, this message translates to:
  /// **'الآيات {from} إلى {to}'**
  String hafsVerseRange(String from, String to);

  /// No description provided for @riwayaVerseText.
  ///
  /// In ar, this message translates to:
  /// **'نص الآية في {riwaya}'**
  String riwayaVerseText(String riwaya);

  /// No description provided for @riwayaNoRecitation.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد في التطبيق بعد تلاوة لهذه الرواية: {riwaya}.'**
  String riwayaNoRecitation(String riwaya);

  /// No description provided for @riwayaRecitersNote.
  ///
  /// In ar, this message translates to:
  /// **'تلاوات {riwaya}'**
  String riwayaRecitersNote(String riwaya);

  /// No description provided for @reciterPhotosTitle.
  ///
  /// In ar, this message translates to:
  /// **'صور القرّاء'**
  String get reciterPhotosTitle;

  /// No description provided for @reciterPhotosNote.
  ///
  /// In ar, this message translates to:
  /// **'من ويكيميديا كومنز، مصغّرة ومقصوصة في تبيان.'**
  String get reciterPhotosNote;

  /// No description provided for @reciterPhotoCredit.
  ///
  /// In ar, this message translates to:
  /// **'{author}، {license}'**
  String reciterPhotoCredit(String author, String license);

  /// No description provided for @unknownAuthor.
  ///
  /// In ar, this message translates to:
  /// **'مصوّر غير معروف'**
  String get unknownAuthor;

  /// No description provided for @reciterPhotoWithPermission.
  ///
  /// In ar, this message translates to:
  /// **'صور بترخيص المشاع الإبداعي'**
  String get reciterPhotoWithPermission;

  /// No description provided for @otherRiwayaReciters.
  ///
  /// In ar, this message translates to:
  /// **'قرّاء الروايات الأخرى'**
  String get otherRiwayaReciters;

  /// No description provided for @otherRiwayaHint.
  ///
  /// In ar, this message translates to:
  /// **'تُختار تلاواتهم من مصحف روايتهم، لأن ترقيم آياتها يختلف.'**
  String get otherRiwayaHint;

  /// No description provided for @reciterOfRiwaya.
  ///
  /// In ar, this message translates to:
  /// **'رواية {riwaya}'**
  String reciterOfRiwaya(String riwaya);

  /// No description provided for @copyVerses.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get copyVerses;

  /// No description provided for @shareVerseText.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة نصًا'**
  String get shareVerseText;

  /// No description provided for @shareVerseImage.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة كصورة'**
  String get shareVerseImage;

  /// No description provided for @sharePreparing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تجهيز الصورة…'**
  String get sharePreparing;

  /// No description provided for @shareImageFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تجهيز الصورة'**
  String get shareImageFailed;

  /// No description provided for @shareSurahImage.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة السورة كصورة'**
  String get shareSurahImage;

  /// No description provided for @shareImageTitle.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة كصورة'**
  String get shareImageTitle;

  /// No description provided for @shareImageOf.
  ///
  /// In ar, this message translates to:
  /// **'{n} من {total}'**
  String shareImageOf(String n, String total);

  /// No description provided for @sharePreviousImage.
  ///
  /// In ar, this message translates to:
  /// **'الصورة السابقة'**
  String get sharePreviousImage;

  /// No description provided for @shareNextImage.
  ///
  /// In ar, this message translates to:
  /// **'الصورة التالية'**
  String get shareNextImage;

  /// No description provided for @shareButton.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get shareButton;

  /// No description provided for @saveToPhotos.
  ///
  /// In ar, this message translates to:
  /// **'حفظ في الصور'**
  String get saveToPhotos;

  /// No description provided for @savedToPhotos.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت الصور'**
  String get savedToPhotos;

  /// No description provided for @savedToFolder.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت الصور في {folder}'**
  String savedToFolder(String folder);

  /// No description provided for @saveToPhotosFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الحفظ في الصور'**
  String get saveToPhotosFailed;

  /// No description provided for @shareImageRiwayaUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'نص هذه الرواية وخطها غير متاحين على هذا الجهاز بعد، فلا تُشارك آياتها صورةً. نزّل صفحات الرواية أولا.'**
  String get shareImageRiwayaUnavailable;

  /// No description provided for @backupTitle.
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطي'**
  String get backupTitle;

  /// No description provided for @backupExport.
  ///
  /// In ar, this message translates to:
  /// **'حفظ نسخة احتياطية'**
  String get backupExport;

  /// No description provided for @backupExportHint.
  ///
  /// In ar, this message translates to:
  /// **'ملف واحد فيه فواصلك وعلاماتك وموضع القراءة والختمة والتقارير وملاحظات التدبر وتقدم الحفظ، وإعداداتك. احتفظ به أو أرسله لنفسك.'**
  String get backupExportHint;

  /// No description provided for @backupImport.
  ///
  /// In ar, this message translates to:
  /// **'استعادة من نسخة'**
  String get backupImport;

  /// No description provided for @backupImportHint.
  ///
  /// In ar, this message translates to:
  /// **'يدمج النسخة مع ما على جهازك: لا يحذف شيئا، ويأخذ الأحدث عند التعارض، ويعيد الإعدادات كما كانت في النسخة.'**
  String get backupImportHint;

  /// No description provided for @backupDone.
  ///
  /// In ar, this message translates to:
  /// **'تمت الاستعادة: {added} جديد، {updated} محدَّث'**
  String backupDone(String added, String updated);

  /// No description provided for @backupInvalid.
  ///
  /// In ar, this message translates to:
  /// **'هذا الملف ليس نسخة احتياطية من تبيان'**
  String get backupInvalid;

  /// No description provided for @backupFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت العملية'**
  String get backupFailed;

  /// No description provided for @playbackSpeedLabel.
  ///
  /// In ar, this message translates to:
  /// **'سرعة التلاوة'**
  String get playbackSpeedLabel;

  /// No description provided for @playbackSpeedValue.
  ///
  /// In ar, this message translates to:
  /// **'×{value}'**
  String playbackSpeedValue(String value);

  /// No description provided for @storageTitle.
  ///
  /// In ar, this message translates to:
  /// **'التخزين والتنزيلات'**
  String get storageTitle;

  /// No description provided for @storageOpen.
  ///
  /// In ar, this message translates to:
  /// **'التخزين والتنزيلات'**
  String get storageOpen;

  /// No description provided for @storageOpenHint.
  ///
  /// In ar, this message translates to:
  /// **'ما نُزِّل على الجهاز وأحجامه، وحذف ما لا تحتاجه'**
  String get storageOpenHint;

  /// No description provided for @storageIntro.
  ///
  /// In ar, this message translates to:
  /// **'كل ما نزّله التطبيق على جهازك. يمكنك حذف أي منها وتنزيله لاحقا. بياناتك (الفواصل، الختمة، الملاحظات) لا تظهر هنا ولا تُمس.'**
  String get storageIntro;

  /// No description provided for @storageTotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع: {size}'**
  String storageTotal(String size);

  /// No description provided for @storageBundled.
  ///
  /// In ar, this message translates to:
  /// **'مضمّن مع التطبيق'**
  String get storageBundled;

  /// No description provided for @storageSize.
  ///
  /// In ar, this message translates to:
  /// **'{mb} ميجا'**
  String storageSize(String mb);

  /// No description provided for @storageAudioOf.
  ///
  /// In ar, this message translates to:
  /// **'تلاوات {name}'**
  String storageAudioOf(String name);

  /// No description provided for @storageSemantic.
  ///
  /// In ar, this message translates to:
  /// **'حزمة البحث بالمعنى'**
  String get storageSemantic;

  /// No description provided for @storageTiming.
  ///
  /// In ar, this message translates to:
  /// **'تحديثات توقيت التلاوة'**
  String get storageTiming;

  /// No description provided for @storagePartial.
  ///
  /// In ar, this message translates to:
  /// **'تنزيلات غير مكتملة'**
  String get storagePartial;

  /// No description provided for @storagePartialHint.
  ///
  /// In ar, this message translates to:
  /// **'بقايا تنزيلات توقفت؛ حذفها آمن'**
  String get storagePartialHint;

  /// No description provided for @storageClean.
  ///
  /// In ar, this message translates to:
  /// **'تنظيف'**
  String get storageClean;

  /// No description provided for @storageDeleteAsk.
  ///
  /// In ar, this message translates to:
  /// **'حذف {name} ({size})؟'**
  String storageDeleteAsk(String name, String size);

  /// No description provided for @storageFreed.
  ///
  /// In ar, this message translates to:
  /// **'تم تحرير {size}'**
  String storageFreed(String size);

  /// No description provided for @storageEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء منزَّل غير ما يأتي مع التطبيق'**
  String get storageEmpty;

  /// No description provided for @storageUnknown.
  ///
  /// In ar, this message translates to:
  /// **'ملفات أخرى'**
  String get storageUnknown;

  /// No description provided for @asbabTitle.
  ///
  /// In ar, this message translates to:
  /// **'أسباب النزول'**
  String get asbabTitle;

  /// No description provided for @asbabCount.
  ///
  /// In ar, this message translates to:
  /// **'أسباب النزول ({count})'**
  String asbabCount(String count);

  /// No description provided for @bookCitationTahqiq.
  ///
  /// In ar, this message translates to:
  /// **'تحقيق {name}'**
  String bookCitationTahqiq(String name);

  /// No description provided for @bookCitationVolume.
  ///
  /// In ar, this message translates to:
  /// **'ج {volume}'**
  String bookCitationVolume(String volume);

  /// No description provided for @bookCitationPage.
  ///
  /// In ar, this message translates to:
  /// **'ص {page}'**
  String bookCitationPage(String page);

  /// No description provided for @bookCitationPages.
  ///
  /// In ar, this message translates to:
  /// **'ص {from}–{to}'**
  String bookCitationPages(String from, String to);

  /// No description provided for @storageBook.
  ///
  /// In ar, this message translates to:
  /// **'كتاب «{title}»'**
  String storageBook(String title);

  /// No description provided for @storageBooksAvailable.
  ///
  /// In ar, this message translates to:
  /// **'كتب يمكن تنزيلها'**
  String get storageBooksAvailable;

  /// No description provided for @bookPackDownload.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل'**
  String get bookPackDownload;

  /// No description provided for @munasabatTitle.
  ///
  /// In ar, this message translates to:
  /// **'المناسبات'**
  String get munasabatTitle;

  /// No description provided for @munasabatCount.
  ///
  /// In ar, this message translates to:
  /// **'المناسبات ({count})'**
  String munasabatCount(String count);

  /// No description provided for @wujuhTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوجوه والنظائر'**
  String get wujuhTitle;

  /// No description provided for @bookKindTafsir.
  ///
  /// In ar, this message translates to:
  /// **'تفسير'**
  String get bookKindTafsir;

  /// No description provided for @bookEntryVerses.
  ///
  /// In ar, this message translates to:
  /// **'الآيات {from}–{to}'**
  String bookEntryVerses(String from, String to);

  /// No description provided for @continuousView.
  ///
  /// In ar, this message translates to:
  /// **'عرض متتالي'**
  String get continuousView;

  /// No description provided for @underVerseTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما يظهر تحت الآية'**
  String get underVerseTitle;

  /// No description provided for @underArabicOnly.
  ///
  /// In ar, this message translates to:
  /// **'عربي فقط'**
  String get underArabicOnly;

  /// No description provided for @underTranslation.
  ///
  /// In ar, this message translates to:
  /// **'عربي مع ترجمة'**
  String get underTranslation;

  /// No description provided for @underTranslationHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر ترجمة أو اثنتين'**
  String get underTranslationHint;

  /// No description provided for @underMuyassar.
  ///
  /// In ar, this message translates to:
  /// **'عربي مع التفسير الميسر'**
  String get underMuyassar;

  /// No description provided for @splitTranslationLabel.
  ///
  /// In ar, this message translates to:
  /// **'بجانب الصفحة على الشاشات العريضة'**
  String get splitTranslationLabel;

  /// No description provided for @splitTranslationHint.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة كما هي، وبجانبها ما اخترته لآياتها'**
  String get splitTranslationHint;

  /// No description provided for @nextSurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة التالية'**
  String get nextSurah;

  /// No description provided for @previousSurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة السابقة'**
  String get previousSurah;

  /// No description provided for @hafsTextNote.
  ///
  /// In ar, this message translates to:
  /// **'النص هنا برواية حفص'**
  String get hafsTextNote;

  /// No description provided for @zoomControlsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أزرار تكبير الصفحة وتصغيرها'**
  String get zoomControlsTitle;

  /// No description provided for @zoomControlsHint.
  ///
  /// In ar, this message translates to:
  /// **'على الأجهزة اللوحية والكمبيوتر. والتكبير بإصبعين يعمل دائمًا'**
  String get zoomControlsHint;

  /// No description provided for @zoomControlsHintMac.
  ///
  /// In ar, this message translates to:
  /// **'والاختصارات تعمل دائمًا: ⌘ مع + للتكبير، و⌘ مع − للتصغير، و⌘ مع 0 للحجم الأصلي'**
  String get zoomControlsHintMac;

  /// No description provided for @zoomControlsHintDesktop.
  ///
  /// In ar, this message translates to:
  /// **'والاختصارات تعمل دائمًا: Ctrl مع + للتكبير، وCtrl مع − للتصغير، وCtrl مع 0 للحجم الأصلي'**
  String get zoomControlsHintDesktop;

  /// No description provided for @menuCloseWindow.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق النافذة'**
  String get menuCloseWindow;

  /// No description provided for @twoPageSpread.
  ///
  /// In ar, this message translates to:
  /// **'صفحتان متقابلتان'**
  String get twoPageSpread;

  /// No description provided for @twoPageSpreadHint.
  ///
  /// In ar, this message translates to:
  /// **'على الشاشات العريضة في الوضع الأفقي، كالمصحف المفتوح'**
  String get twoPageSpreadHint;

  /// No description provided for @landscapeFitLabel.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة في الوضع الأفقي'**
  String get landscapeFitLabel;

  /// No description provided for @landscapeFitWidth.
  ///
  /// In ar, this message translates to:
  /// **'بعرض الشاشة'**
  String get landscapeFitWidth;

  /// No description provided for @landscapeFitWidthHint.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة بعرض الشاشة، وتُقرأ بالتمرير لأسفل'**
  String get landscapeFitWidthHint;

  /// No description provided for @landscapeFitPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة كاملة'**
  String get landscapeFitPage;

  /// No description provided for @landscapeFitPageHint.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة كلها على ارتفاع الشاشة'**
  String get landscapeFitPageHint;

  /// No description provided for @oneVerse.
  ///
  /// In ar, this message translates to:
  /// **'آية آية'**
  String get oneVerse;

  /// No description provided for @oneVerseHint.
  ///
  /// In ar, this message translates to:
  /// **'آية واحدة في كل شاشة بخط كبير، والجهاز بالعرض'**
  String get oneVerseHint;

  /// No description provided for @oneVerseAutoOff.
  ///
  /// In ar, this message translates to:
  /// **'الانتقال التلقائي متوقف. اضغط لتشغيله'**
  String get oneVerseAutoOff;

  /// No description provided for @oneVerseAutoOn.
  ///
  /// In ar, this message translates to:
  /// **'ينتقل للآية التالية {n, plural, =0{فورًا} =1{كل ثانية} =2{كل ثانيتين} few{كل {seconds} ثوانٍ} many{كل {seconds} ثانية} other{كل {seconds} ثانية}}. اضغط للتغيير'**
  String oneVerseAutoOn(int n, String seconds);

  /// No description provided for @oneVerseAutoShort.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get oneVerseAutoShort;

  /// No description provided for @secondsShort.
  ///
  /// In ar, this message translates to:
  /// **'{n} ث'**
  String secondsShort(String n);

  /// No description provided for @searchScopeAll.
  ///
  /// In ar, this message translates to:
  /// **'كل المصحف'**
  String get searchScopeAll;

  /// No description provided for @searchScopeJuz.
  ///
  /// In ar, this message translates to:
  /// **'في جزء'**
  String get searchScopeJuz;

  /// No description provided for @searchScopeSurah.
  ///
  /// In ar, this message translates to:
  /// **'في سورة'**
  String get searchScopeSurah;

  /// No description provided for @whatsNewTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما الجديد'**
  String get whatsNewTitle;

  /// No description provided for @whatsNewDone.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا'**
  String get whatsNewDone;

  /// No description provided for @newOneVerse.
  ///
  /// In ar, this message translates to:
  /// **'آية آية'**
  String get newOneVerse;

  /// No description provided for @newOneVerseBody.
  ///
  /// In ar, this message translates to:
  /// **'زر تحت الصفحة يقلب الجهاز بالعرض ويعرض آية واحدة بخط كبير، مع انتقال تلقائي اختياري.'**
  String get newOneVerseBody;

  /// No description provided for @newUnderVerse.
  ///
  /// In ar, this message translates to:
  /// **'الترجمة تحت الآية'**
  String get newUnderVerse;

  /// No description provided for @newUnderVerseBody.
  ///
  /// In ar, this message translates to:
  /// **'العرض المتتالي من أدوات الصفحة: ترجمة أو اثنتان أو التفسير الميسر تحت كل آية.'**
  String get newUnderVerseBody;

  /// No description provided for @newShare.
  ///
  /// In ar, this message translates to:
  /// **'النسخ والمشاركة'**
  String get newShare;

  /// No description provided for @newShareBody.
  ///
  /// In ar, this message translates to:
  /// **'انسخ الآية أو شاركها نصا أو صورة بتصميم تبيان، ولو امتدت على صفحات. واضغط مطولا على اسم السورة أعلى الصفحة لمشاركة السورة كلها صورا.'**
  String get newShareBody;

  /// No description provided for @newSpread.
  ///
  /// In ar, this message translates to:
  /// **'صفحتان متقابلتان'**
  String get newSpread;

  /// No description provided for @newSpreadBody.
  ///
  /// In ar, this message translates to:
  /// **'على التابلت والشاشات العريضة بالعرض يظهر المصحف مفتوحا.'**
  String get newSpreadBody;

  /// No description provided for @newWidgets.
  ///
  /// In ar, this message translates to:
  /// **'أدوات الشاشة'**
  String get newWidgets;

  /// No description provided for @newWidgetsBody.
  ///
  /// In ar, this message translates to:
  /// **'ورد الختمة واختصارات القراءة والاستماع على الشاشة الرئيسية، وزر استماع في الإعدادات السريعة.'**
  String get newWidgetsBody;

  /// No description provided for @newBackup.
  ///
  /// In ar, this message translates to:
  /// **'النسخة الاحتياطية'**
  String get newBackup;

  /// No description provided for @newBackupBody.
  ///
  /// In ar, this message translates to:
  /// **'احفظ فواصلك وختمتك وملاحظاتك وإعداداتك في ملف واحد، واستعدها على أي جهاز.'**
  String get newBackupBody;

  /// No description provided for @carContinue.
  ///
  /// In ar, this message translates to:
  /// **'تابع من موضع القراءة'**
  String get carContinue;

  /// No description provided for @carReciters.
  ///
  /// In ar, this message translates to:
  /// **'القراء'**
  String get carReciters;

  /// No description provided for @pagesMapCurrent.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة الحالية'**
  String get pagesMapCurrent;

  /// No description provided for @pagesMapRead.
  ///
  /// In ar, this message translates to:
  /// **'مقروءة في الختمة'**
  String get pagesMapRead;

  /// No description provided for @pagesMapMarked.
  ///
  /// In ar, this message translates to:
  /// **'فيها فاصل'**
  String get pagesMapMarked;

  /// No description provided for @pagesRange.
  ///
  /// In ar, this message translates to:
  /// **'ص {first}–{last}'**
  String pagesRange(String first, String last);

  /// No description provided for @pagesMapJuzRead.
  ///
  /// In ar, this message translates to:
  /// **'قُرئ {read} من {total}'**
  String pagesMapJuzRead(String read, String total);

  /// No description provided for @focusModeTitle.
  ///
  /// In ar, this message translates to:
  /// **'وضع التركيز'**
  String get focusModeTitle;

  /// No description provided for @focusModeHint.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة وحدها بلا إطار ولا شيء تحتها، وشريط رفيع في الأعلى'**
  String get focusModeHint;

  /// No description provided for @focusSystemBarsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إظهار شريط التنقل دائمًا'**
  String get focusSystemBarsTitle;

  /// No description provided for @focusSystemBarsHint.
  ///
  /// In ar, this message translates to:
  /// **'شريط أندرويد السفلي (الرئيسية والرجوع والتطبيقات) يظل ظاهرًا في وضع التركيز بدل أن يختفي حتى تلمس الصفحة'**
  String get focusSystemBarsHint;

  /// No description provided for @focusToolsLabel.
  ///
  /// In ar, this message translates to:
  /// **'إظهار الأدوات'**
  String get focusToolsLabel;

  /// No description provided for @focusToolsButton.
  ///
  /// In ar, this message translates to:
  /// **'الزرار البسيط'**
  String get focusToolsButton;

  /// No description provided for @focusToolsButtonHint.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثة أزرار صغيرة في الشريط العلوي'**
  String get focusToolsButtonHint;

  /// No description provided for @focusToolsMenu.
  ///
  /// In ar, this message translates to:
  /// **'القائمة'**
  String get focusToolsMenu;

  /// No description provided for @focusToolsMenuHint.
  ///
  /// In ar, this message translates to:
  /// **'ضغطة مطولة على الصفحة تفتح نافذة فيها كل الأدوات'**
  String get focusToolsMenuHint;

  /// No description provided for @pageTurnLabel.
  ///
  /// In ar, this message translates to:
  /// **'تأثير قلب الصفحة'**
  String get pageTurnLabel;

  /// No description provided for @pageTurnNormal.
  ///
  /// In ar, this message translates to:
  /// **'طبيعي'**
  String get pageTurnNormal;

  /// No description provided for @pageTurnNormalHint.
  ///
  /// In ar, this message translates to:
  /// **'تنزلق الصفحة جانبًا'**
  String get pageTurnNormalHint;

  /// No description provided for @pageTurnCurl.
  ///
  /// In ar, this message translates to:
  /// **'قلب ثلاثي الأبعاد'**
  String get pageTurnCurl;

  /// No description provided for @pageTurnCurlHint.
  ///
  /// In ar, this message translates to:
  /// **'تنقلب الصفحة كورق المصحف'**
  String get pageTurnCurlHint;

  /// No description provided for @pageTurnBend.
  ///
  /// In ar, this message translates to:
  /// **'انحناء الورقة'**
  String get pageTurnBend;

  /// No description provided for @pageTurnBendHint.
  ///
  /// In ar, this message translates to:
  /// **'تلتف الصفحة مع إصبعك كالورق ويظهر ظهرها'**
  String get pageTurnBendHint;

  /// No description provided for @pageTurnFold.
  ///
  /// In ar, this message translates to:
  /// **'انحناء خفيف'**
  String get pageTurnFold;

  /// No description provided for @pageTurnFoldHint.
  ///
  /// In ar, this message translates to:
  /// **'ينثني طرف الصفحة مع إصبعك، أخف على الجهاز'**
  String get pageTurnFoldHint;

  /// No description provided for @pageTurnFade.
  ///
  /// In ar, this message translates to:
  /// **'تلاشي'**
  String get pageTurnFade;

  /// No description provided for @pageTurnFadeHint.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الصفحة التالية فوق السابقة بهدوء'**
  String get pageTurnFadeHint;

  /// No description provided for @pageFillLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملء الشاشة'**
  String get pageFillLabel;

  /// No description provided for @pageFillLines.
  ///
  /// In ar, this message translates to:
  /// **'توزيع السطور'**
  String get pageFillLines;

  /// No description provided for @pageFillLinesHint.
  ///
  /// In ar, this message translates to:
  /// **'كل سطر بعرض الشاشة، والسطور موزعة على طولها'**
  String get pageFillLinesHint;

  /// No description provided for @pageFillStretch.
  ///
  /// In ar, this message translates to:
  /// **'توزيع + مط خفيف'**
  String get pageFillStretch;

  /// No description provided for @pageFillStretchHint.
  ///
  /// In ar, this message translates to:
  /// **'ومط أفقي حتى ١٢٪ حيث تملأ الصفحة الطول'**
  String get pageFillStretchHint;

  /// No description provided for @pageFillFull.
  ///
  /// In ar, this message translates to:
  /// **'مط كامل'**
  String get pageFillFull;

  /// No description provided for @pageFillFullHint.
  ///
  /// In ar, this message translates to:
  /// **'تملأ الصفحة الشاشة طولا وعرضا، ويتغير بذلك شكل الحروف'**
  String get pageFillFullHint;

  /// No description provided for @playerStyleLabel.
  ///
  /// In ar, this message translates to:
  /// **'شكل المشغل'**
  String get playerStyleLabel;

  /// No description provided for @playerStyleAuto.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get playerStyleAuto;

  /// No description provided for @playerStyleAutoHint.
  ///
  /// In ar, this message translates to:
  /// **'العادي في القراءة، وشكل وضع التركيز مع وضع التركيز'**
  String get playerStyleAutoHint;

  /// No description provided for @playerStyleNormal.
  ///
  /// In ar, this message translates to:
  /// **'العادي'**
  String get playerStyleNormal;

  /// No description provided for @playerStylePill.
  ///
  /// In ar, this message translates to:
  /// **'وضع التركيز'**
  String get playerStylePill;

  /// No description provided for @playerStylePillHint.
  ///
  /// In ar, this message translates to:
  /// **'صغير وشفاف، فيه تشغيل وإعدادات وإغلاق'**
  String get playerStylePillHint;

  /// No description provided for @playerStyleButton.
  ///
  /// In ar, this message translates to:
  /// **'الزر الواحد'**
  String get playerStyleButton;

  /// No description provided for @playerStyleButtonHint.
  ///
  /// In ar, this message translates to:
  /// **'زر صغير: ضغطة للتشغيل والإيقاف، وضغطة مطولة للقائمة'**
  String get playerStyleButtonHint;

  /// No description provided for @playerOpacityLabel.
  ///
  /// In ar, this message translates to:
  /// **'وضوح المشغل العائم'**
  String get playerOpacityLabel;

  /// No description provided for @playerOpacityHint.
  ///
  /// In ar, this message translates to:
  /// **'في وضع التركيز والزر الواحد، وهو بعيد عن اللمس. يظهر كاملًا عند لمسه.'**
  String get playerOpacityHint;

  /// No description provided for @playerOpacityValue.
  ///
  /// In ar, this message translates to:
  /// **'{percent}٪'**
  String playerOpacityValue(String percent);

  /// No description provided for @focusExit.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء التركيز'**
  String get focusExit;

  /// No description provided for @focusTools.
  ///
  /// In ar, this message translates to:
  /// **'الأدوات'**
  String get focusTools;

  /// No description provided for @focusShowTools.
  ///
  /// In ar, this message translates to:
  /// **'إظهار الأدوات'**
  String get focusShowTools;

  /// No description provided for @focusHideTools.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء الأدوات'**
  String get focusHideTools;

  /// No description provided for @focusMenus.
  ///
  /// In ar, this message translates to:
  /// **'القوائم'**
  String get focusMenus;

  /// No description provided for @focusPageTools.
  ///
  /// In ar, this message translates to:
  /// **'أدوات الصفحة'**
  String get focusPageTools;

  /// No description provided for @playerFull.
  ///
  /// In ar, this message translates to:
  /// **'المشغل كاملًا'**
  String get playerFull;

  /// No description provided for @tajweedMarksSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أحكام التجويد: ألوانها ومواضعها'**
  String get tajweedMarksSubtitle;

  /// No description provided for @tajweedMarksHint.
  ///
  /// In ar, this message translates to:
  /// **'كل حكم بلونه في صفحات المصحف، ومواضعه في المصحف كله. اضغط الحكم لتعرض مواضعه، واضغط الموضع لتفتح صفحته.'**
  String get tajweedMarksHint;

  /// No description provided for @tajweedRuleCount.
  ///
  /// In ar, this message translates to:
  /// **'الآيات: {verses} · الحروف الملونة: {letters}'**
  String tajweedRuleCount(String verses, String letters);

  /// No description provided for @tajweedPlaceAt.
  ///
  /// In ar, this message translates to:
  /// **'{surah} {ayah} · الصفحة {page}'**
  String tajweedPlaceAt(String surah, String ayah, String page);

  /// No description provided for @tajweedIndexColorNote.
  ///
  /// In ar, this message translates to:
  /// **'الألوان كما تُرسم في الصفحات الآن: اختيارك، أو اللون الافتراضي. وتُغيَّر من «شكل المصحف».'**
  String get tajweedIndexColorNote;

  /// No description provided for @tajweedIndexLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت قراءة مواضع هذا الحكم.'**
  String get tajweedIndexLoadError;

  /// No description provided for @tajweedMarksInkNote.
  ///
  /// In ar, this message translates to:
  /// **'حين يقع الحكم على علامة وحدها (مثل الميم الصغيرة) تبقى العلامة هنا بلون النص: الخط لا يلوّن العلامة دون جزء من حرفها. وتظهر ملونة في صفحة المصحف.'**
  String get tajweedMarksInkNote;

  /// No description provided for @assistantTitle.
  ///
  /// In ar, this message translates to:
  /// **'المساعد'**
  String get assistantTitle;

  /// No description provided for @assistantIntro.
  ///
  /// In ar, this message translates to:
  /// **'المساعدة في استخدام التطبيق والمصحف'**
  String get assistantIntro;

  /// No description provided for @tajweedMarksTitle.
  ///
  /// In ar, this message translates to:
  /// **'علامات التجويد'**
  String get tajweedMarksTitle;

  /// No description provided for @moreLabel.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get moreLabel;

  /// No description provided for @wirdIndicator.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم: {read} من {total}'**
  String wirdIndicator(String read, String total);

  /// No description provided for @khatmaContinueMine.
  ///
  /// In ar, this message translates to:
  /// **'متابعة ختمتي'**
  String get khatmaContinueMine;

  /// No description provided for @askCreditLine.
  ///
  /// In ar, this message translates to:
  /// **'قراءة سابقة لك تدخل في «{plan}». أتُحتسب لها؟'**
  String askCreditLine(String plan);

  /// No description provided for @askCreditCount.
  ///
  /// In ar, this message translates to:
  /// **'احتسب'**
  String get askCreditCount;

  /// No description provided for @askCreditNo.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get askCreditNo;

  /// No description provided for @khatmaPendingTitle.
  ///
  /// In ar, this message translates to:
  /// **'قراءات تنتظر الاحتساب'**
  String get khatmaPendingTitle;

  /// No description provided for @khatmaPendingOn.
  ///
  /// In ar, this message translates to:
  /// **'قراءة {date}'**
  String khatmaPendingOn(String date);

  /// Short home-tile label for the recitation check.
  ///
  /// In ar, this message translates to:
  /// **'التسميع'**
  String get tasmeeTileLabel;

  /// No description provided for @tasmeeTitle.
  ///
  /// In ar, this message translates to:
  /// **'التسميع'**
  String get tasmeeTitle;

  /// No description provided for @tasmeeDescription.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ من حفظك؛ يسمعك تبيان على جهازك ويُظهر الكلمات ويعلّم مواضع الخطأ. لا يُرسل الصوت ولا يُقيَّم التجويد.'**
  String get tasmeeDescription;

  /// No description provided for @tasmeeSelectRange.
  ///
  /// In ar, this message translates to:
  /// **'اختر نطاق التسميع'**
  String get tasmeeSelectRange;

  /// No description provided for @tasmeeSurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get tasmeeSurah;

  /// No description provided for @tasmeeJuz.
  ///
  /// In ar, this message translates to:
  /// **'الجزء'**
  String get tasmeeJuz;

  /// No description provided for @tasmeeHizb.
  ///
  /// In ar, this message translates to:
  /// **'الحزب'**
  String get tasmeeHizb;

  /// No description provided for @tasmeeFirstHalf.
  ///
  /// In ar, this message translates to:
  /// **'الأول'**
  String get tasmeeFirstHalf;

  /// No description provided for @tasmeeSecondHalf.
  ///
  /// In ar, this message translates to:
  /// **'الثاني'**
  String get tasmeeSecondHalf;

  /// No description provided for @tasmeeFromSecondQuarter.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من الربع الثاني'**
  String get tasmeeFromSecondQuarter;

  /// No description provided for @tasmeeMode.
  ///
  /// In ar, this message translates to:
  /// **'طريقة التسميع'**
  String get tasmeeMode;

  /// No description provided for @tasmeeContinuous.
  ///
  /// In ar, this message translates to:
  /// **'متصل'**
  String get tasmeeContinuous;

  /// No description provided for @tasmeeVerseByVerse.
  ///
  /// In ar, this message translates to:
  /// **'آية بآية'**
  String get tasmeeVerseByVerse;

  /// No description provided for @tasmeeInvalidRange.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من أرقام النطاق.'**
  String get tasmeeInvalidRange;

  /// No description provided for @tasmeeDownloadModel.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل نموذج التسميع'**
  String get tasmeeDownloadModel;

  /// No description provided for @tasmeeListening.
  ///
  /// In ar, this message translates to:
  /// **'أستمع إليك'**
  String get tasmeeListening;

  /// No description provided for @tasmeeNotListening.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للبدء واقرأ من حفظك'**
  String get tasmeeNotListening;

  /// No description provided for @tasmeeModelLoad.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تجهيز النموذج'**
  String get tasmeeModelLoad;

  /// No description provided for @tasmeeWordWrong.
  ///
  /// In ar, this message translates to:
  /// **'خطأ'**
  String get tasmeeWordWrong;

  /// No description provided for @tasmeeWordSkipped.
  ///
  /// In ar, this message translates to:
  /// **'متجاوزة'**
  String get tasmeeWordSkipped;

  /// No description provided for @tasmeeSessionComplete.
  ///
  /// In ar, this message translates to:
  /// **'انتهى التسميع'**
  String get tasmeeSessionComplete;

  /// No description provided for @tasmeeSessionDoubtful.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا كلمات مشكوك فيها} =1{كلمة واحدة مشكوك فيها، لم تُحسب في الدقة} =2{كلمتان مشكوك فيهما، لم تُحسبا في الدقة} few{{count} كلمات مشكوك فيها، لم تُحسب في الدقة} many{{count} كلمة مشكوك فيها، لم تُحسب في الدقة} other{{count} كلمة مشكوك فيها، لم تُحسب في الدقة}}'**
  String tasmeeSessionDoubtful(int n, String count);

  /// No description provided for @tasmeeAccuracy.
  ///
  /// In ar, this message translates to:
  /// **'الدقة'**
  String get tasmeeAccuracy;

  /// No description provided for @tasmeeAccuracyShort.
  ///
  /// In ar, this message translates to:
  /// **'الدقة'**
  String get tasmeeAccuracyShort;

  /// No description provided for @tasmeeAcrossSurahs.
  ///
  /// In ar, this message translates to:
  /// **'{fromSurah} {fromAyah} – {toSurah} {toAyah} · {mode}'**
  String tasmeeAcrossSurahs(
    String fromSurah,
    String fromAyah,
    String toSurah,
    String toAyah,
    String mode,
  );

  /// No description provided for @tasmeeAyah.
  ///
  /// In ar, this message translates to:
  /// **'آية'**
  String get tasmeeAyah;

  /// No description provided for @tasmeeCancelDownload.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التنزيل'**
  String get tasmeeCancelDownload;

  /// No description provided for @tasmeeClearHistory.
  ///
  /// In ar, this message translates to:
  /// **'مسح سجل التسميع'**
  String get tasmeeClearHistory;

  /// No description provided for @tasmeeClearHistoryBody.
  ///
  /// In ar, this message translates to:
  /// **'يُمسح ما يحفظه التطبيق عن جلساتك السابقة (آخر تسميع). لا يوجد صوت محفوظ أصلا.'**
  String get tasmeeClearHistoryBody;

  /// No description provided for @tasmeeClearHistoryHint.
  ///
  /// In ar, this message translates to:
  /// **'آخر تسميع ونتيجته'**
  String get tasmeeClearHistoryHint;

  /// No description provided for @tasmeeTrainTitle.
  ///
  /// In ar, this message translates to:
  /// **'ساعدنا في تحسين النموذج وتدريبه بتسجيلاتك'**
  String get tasmeeTrainTitle;

  /// No description provided for @tasmeeTrainBody.
  ///
  /// In ar, this message translates to:
  /// **'على منصة «تدريب التسميع» تقرأ آيات من حفظك وتتبرّع بتسجيلك، ليتعلّم نموذج التسميع ويصبح أدق. المشاركة اختيارية بالكامل.'**
  String get tasmeeTrainBody;

  /// No description provided for @tasmeeTrainHowTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف تشارك؟'**
  String get tasmeeTrainHowTitle;

  /// No description provided for @tasmeeTrainStep1.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حسابًا ببريدك الإلكتروني ووافق على شروط المشاركة.'**
  String get tasmeeTrainStep1;

  /// No description provided for @tasmeeTrainStep2.
  ///
  /// In ar, this message translates to:
  /// **'اختر سورة ونطاق آيات، واقرأها من حفظك في الميكروفون. التسجيل الواحد حتى دقيقتين.'**
  String get tasmeeTrainStep2;

  /// No description provided for @tasmeeTrainStep3.
  ///
  /// In ar, this message translates to:
  /// **'سجّل في مكان هادئ وقريبًا من الميكروفون، بوضوح وبسرعة مريحة. القراءة الصحيحة والخطأ المتعمّد كلاهما مطلوب للتدريب.'**
  String get tasmeeTrainStep3;

  /// No description provided for @tasmeeTrainStep4.
  ///
  /// In ar, this message translates to:
  /// **'يراجع متطوعون تسجيلك قبل دخوله بيانات التدريب.'**
  String get tasmeeTrainStep4;

  /// No description provided for @tasmeeTrainPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية: نطلب بريدك الإلكتروني وسنة ميلادك فقط، ومن هم دون ١٨ يحتاجون موافقة ولي الأمر. التسجيلات المقبولة تُشارك برخصة CC BY 4.0، والملفات الخام لا تُعرض للعامة، ويمكنك حذف تسجيلاتك في أي وقت.'**
  String get tasmeeTrainPrivacy;

  /// No description provided for @tasmeeTrainOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح منصة التدريب'**
  String get tasmeeTrainOpen;

  /// No description provided for @tasmeeTrainOpenFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح المتصفح. افتح train.altibyan.app يدويًا.'**
  String get tasmeeTrainOpenFailed;

  /// No description provided for @tasmeeClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get tasmeeClose;

  /// No description provided for @tasmeeConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get tasmeeConfirm;

  /// No description provided for @tasmeeContinueLast.
  ///
  /// In ar, this message translates to:
  /// **'أكمل'**
  String get tasmeeContinueLast;

  /// No description provided for @tasmeeContinuousHint.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ متصلا؛ تظهر كل كلمة في موضعها لحظة قراءتها'**
  String get tasmeeContinuousHint;

  /// No description provided for @tasmeeDefaultsNote.
  ///
  /// In ar, this message translates to:
  /// **'القيم الافتراضية من الإعدادات › التسميع'**
  String get tasmeeDefaultsNote;

  /// No description provided for @tasmeeDeleteModel.
  ///
  /// In ar, this message translates to:
  /// **'حذف النموذج'**
  String get tasmeeDeleteModel;

  /// No description provided for @tasmeeDeleteModelBody.
  ///
  /// In ar, this message translates to:
  /// **'يُحذف نموذج التسميع من الجهاز. تحتاج إلى تنزيله ثانية قبل التسميع القادم.'**
  String get tasmeeDeleteModelBody;

  /// No description provided for @tasmeeDone.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get tasmeeDone;

  /// No description provided for @tasmeeDownloadShort.
  ///
  /// In ar, this message translates to:
  /// **'نزّل النموذج'**
  String get tasmeeDownloadShort;

  /// No description provided for @tasmeeDownloadSize.
  ///
  /// In ar, this message translates to:
  /// **'نزّل ({size} م.ب)'**
  String tasmeeDownloadSize(String size);

  /// No description provided for @tasmeeDurationWords.
  ///
  /// In ar, this message translates to:
  /// **'المدة {minutes} د {seconds} ث · {n, plural, =0{لا كلمات} =1{كلمة واحدة} =2{كلمتان} few{{words} كلمات} many{{words} كلمة} other{{words} كلمة}}'**
  String tasmeeDurationWords(
    String minutes,
    String seconds,
    int n,
    String words,
  );

  /// No description provided for @tasmeeElapsed.
  ///
  /// In ar, this message translates to:
  /// **'المدة'**
  String get tasmeeElapsed;

  /// No description provided for @tasmeeEnd.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء'**
  String get tasmeeEnd;

  /// No description provided for @tasmeeFeedback.
  ///
  /// In ar, this message translates to:
  /// **'أثناء التسميع'**
  String get tasmeeFeedback;

  /// No description provided for @tasmeeFinishing.
  ///
  /// In ar, this message translates to:
  /// **'أنهي التسميع…'**
  String get tasmeeFinishing;

  /// No description provided for @tasmeeFromPage.
  ///
  /// In ar, this message translates to:
  /// **'من صفحة'**
  String get tasmeeFromPage;

  /// No description provided for @tasmeeFromSurah.
  ///
  /// In ar, this message translates to:
  /// **'من سورة'**
  String get tasmeeFromSurah;

  /// No description provided for @tasmeeHelp.
  ///
  /// In ar, this message translates to:
  /// **'المساعدة'**
  String get tasmeeHelp;

  /// No description provided for @tasmeeHint.
  ///
  /// In ar, this message translates to:
  /// **'تلميح'**
  String get tasmeeHint;

  /// No description provided for @tasmeeHistory.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get tasmeeHistory;

  /// No description provided for @tasmeeKindHalfHizb.
  ///
  /// In ar, this message translates to:
  /// **'نصف حزب'**
  String get tasmeeKindHalfHizb;

  /// No description provided for @tasmeeKindHizb.
  ///
  /// In ar, this message translates to:
  /// **'حزب'**
  String get tasmeeKindHizb;

  /// No description provided for @tasmeeKindJuz.
  ///
  /// In ar, this message translates to:
  /// **'جزء'**
  String get tasmeeKindJuz;

  /// No description provided for @tasmeeKindPages.
  ///
  /// In ar, this message translates to:
  /// **'صفحات'**
  String get tasmeeKindPages;

  /// No description provided for @tasmeeKindQuarter.
  ///
  /// In ar, this message translates to:
  /// **'ربع حزب'**
  String get tasmeeKindQuarter;

  /// No description provided for @tasmeeKindSurah.
  ///
  /// In ar, this message translates to:
  /// **'سورة'**
  String get tasmeeKindSurah;

  /// No description provided for @tasmeeKindThreeQuarters.
  ///
  /// In ar, this message translates to:
  /// **'٣ أرباع حزب'**
  String get tasmeeKindThreeQuarters;

  /// No description provided for @tasmeeKindVerses.
  ///
  /// In ar, this message translates to:
  /// **'آيات'**
  String get tasmeeKindVerses;

  /// No description provided for @tasmeeLastSession.
  ///
  /// In ar, this message translates to:
  /// **'آخر تسميع: {range} · {accuracy}'**
  String tasmeeLastSession(String range, String accuracy);

  /// No description provided for @tasmeeLenient.
  ///
  /// In ar, this message translates to:
  /// **'متسامح'**
  String get tasmeeLenient;

  /// No description provided for @tasmeeLenientHint.
  ///
  /// In ar, this message translates to:
  /// **'يقبل فرقا أكبر في نطق الكلمة'**
  String get tasmeeLenientHint;

  /// No description provided for @tasmeeLess.
  ///
  /// In ar, this message translates to:
  /// **'أقل'**
  String get tasmeeLess;

  /// No description provided for @tasmeeListeningVerse.
  ///
  /// In ar, this message translates to:
  /// **'الآية {ayah}: أستمع إليك'**
  String tasmeeListeningVerse(String ayah);

  /// No description provided for @tasmeeMarkAndGoOn.
  ///
  /// In ar, this message translates to:
  /// **'تابع وعلّمه'**
  String get tasmeeMarkAndGoOn;

  /// No description provided for @tasmeeMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسط'**
  String get tasmeeMedium;

  /// No description provided for @tasmeeMediumHint.
  ///
  /// In ar, this message translates to:
  /// **'يتجاوز عن حرف واحد في الكلمة الطويلة'**
  String get tasmeeMediumHint;

  /// No description provided for @tasmeeMicOff.
  ///
  /// In ar, this message translates to:
  /// **'الميكروفون غير مسموح'**
  String get tasmeeMicOff;

  /// No description provided for @tasmeeMicPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'التسميع يسمع قراءتك على جهازك فقط. لا يُرسل الصوت ولا يُحفظ.'**
  String get tasmeeMicPrivacy;

  /// No description provided for @tasmeeMistakes.
  ///
  /// In ar, this message translates to:
  /// **'{count} أخطاء'**
  String tasmeeMistakes(String count);

  /// No description provided for @tasmeeModelChecking.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ معرفة الحجم…'**
  String get tasmeeModelChecking;

  /// No description provided for @tasmeeModelDetails.
  ///
  /// In ar, this message translates to:
  /// **'المصدر والرخصة في «عن المصحف» › المصادر'**
  String get tasmeeModelDetails;

  /// No description provided for @tasmeeModelFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال. تحقق من الإنترنت وحاول ثانية.'**
  String get tasmeeModelFailed;

  /// No description provided for @tasmeeModelInstalled.
  ///
  /// In ar, this message translates to:
  /// **'النموذج منزّل (الإصدار {version})'**
  String tasmeeModelInstalled(String version);

  /// No description provided for @tasmeeModelMissing.
  ///
  /// In ar, this message translates to:
  /// **'نموذج التسميع غير منزّل'**
  String get tasmeeModelMissing;

  /// No description provided for @tasmeeModelOffline.
  ///
  /// In ar, this message translates to:
  /// **'يعمل بعدها بلا إنترنت'**
  String get tasmeeModelOffline;

  /// No description provided for @tasmeeModelProgress.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} م.ب'**
  String tasmeeModelProgress(String done, String total);

  /// No description provided for @tasmeeModelRemove.
  ///
  /// In ar, this message translates to:
  /// **'تحذفه متى شئت من الإعدادات › التسميع'**
  String get tasmeeModelRemove;

  /// No description provided for @tasmeeModelSize.
  ///
  /// In ar, this message translates to:
  /// **'{size} م.ب · مرة واحدة'**
  String tasmeeModelSize(String size);

  /// No description provided for @tasmeeModelSizeUnknown.
  ///
  /// In ar, this message translates to:
  /// **'مرة واحدة'**
  String get tasmeeModelSizeUnknown;

  /// No description provided for @tasmeeModelSpace.
  ///
  /// In ar, this message translates to:
  /// **'المساحة المستخدمة: {size} م.ب'**
  String tasmeeModelSpace(String size);

  /// No description provided for @tasmeeModelTitle.
  ///
  /// In ar, this message translates to:
  /// **'نموذج التسميع'**
  String get tasmeeModelTitle;

  /// No description provided for @tasmeeModelUpdate.
  ///
  /// In ar, this message translates to:
  /// **'تحديث النموذج'**
  String get tasmeeModelUpdate;

  /// No description provided for @tasmeeModelUpdateAvailable.
  ///
  /// In ar, this message translates to:
  /// **'تحديث لنموذج التسميع متاح ({size} م.ب)'**
  String tasmeeModelUpdateAvailable(String size);

  /// No description provided for @tasmeeModelUpdateKeeps.
  ///
  /// In ar, this message translates to:
  /// **'يبقى النموذج الحالي يعمل حتى يكتمل تنزيل الجديد، ثم يُحذف'**
  String get tasmeeModelUpdateKeeps;

  /// No description provided for @tasmeeModelUpdateTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديث نموذج التسميع'**
  String get tasmeeModelUpdateTitle;

  /// No description provided for @tasmeeModelVoiceStays.
  ///
  /// In ar, this message translates to:
  /// **'صوتك يبقى على جهازك، لا يُرسل ولا يُحفظ'**
  String get tasmeeModelVoiceStays;

  /// No description provided for @tasmeeModelWifiNote.
  ///
  /// In ar, this message translates to:
  /// **'يُفضَّل التنزيل عبر Wi‑Fi؛ قد تُحسب بيانات الهاتف'**
  String get tasmeeModelWifiNote;

  /// No description provided for @tasmeeMore.
  ///
  /// In ar, this message translates to:
  /// **'أكثر'**
  String get tasmeeMore;

  /// No description provided for @tasmeeNew.
  ///
  /// In ar, this message translates to:
  /// **'تسميع جديد'**
  String get tasmeeNew;

  /// No description provided for @tasmeeNoAudioKept.
  ///
  /// In ar, this message translates to:
  /// **'يُحفظ آخر تسميع لتكمل منه. لا يُحفظ أي صوت.'**
  String get tasmeeNoAudioKept;

  /// No description provided for @tasmeeNoMistakes.
  ///
  /// In ar, this message translates to:
  /// **'بلا أخطاء'**
  String get tasmeeNoMistakes;

  /// No description provided for @tasmeeNotNow.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get tasmeeNotNow;

  /// No description provided for @tasmeeNothingToReview.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت، لا آيات تحتاج مراجعة.'**
  String get tasmeeNothingToReview;

  /// No description provided for @tasmeeNoticeDeviceBody.
  ///
  /// In ar, this message translates to:
  /// **'صوتك لا يُرسل إلى أي خادم ولا يُحفظ.'**
  String get tasmeeNoticeDeviceBody;

  /// No description provided for @tasmeeNoticeDeviceTitle.
  ///
  /// In ar, this message translates to:
  /// **'يعمل على جهازك'**
  String get tasmeeNoticeDeviceTitle;

  /// No description provided for @tasmeeNoticeMishearBody.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة التي يشك فيها تُعلَّم بنقاط خفيفة ولا تُحسب عليك.'**
  String get tasmeeNoticeMishearBody;

  /// No description provided for @tasmeeNoticeMishearTitle.
  ///
  /// In ar, this message translates to:
  /// **'قد يخطئ في السماع'**
  String get tasmeeNoticeMishearTitle;

  /// No description provided for @tasmeeNoticeOk.
  ///
  /// In ar, this message translates to:
  /// **'فهمت'**
  String get tasmeeNoticeOk;

  /// No description provided for @tasmeeNoticeStart.
  ///
  /// In ar, this message translates to:
  /// **'فهمت، ابدأ'**
  String get tasmeeNoticeStart;

  /// No description provided for @tasmeeNoticeTajweedBody.
  ///
  /// In ar, this message translates to:
  /// **'ولا المخارج ولا المدود ولا الوقف والابتداء.'**
  String get tasmeeNoticeTajweedBody;

  /// No description provided for @tasmeeNoticeTajweedTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يقيّم التجويد ولا أحكام الأداء'**
  String get tasmeeNoticeTajweedTitle;

  /// No description provided for @tasmeeNoticeTitle.
  ///
  /// In ar, this message translates to:
  /// **'التسميع يختبر حفظك، لا تجويدك'**
  String get tasmeeNoticeTitle;

  /// No description provided for @tasmeeNoticeWordsBody.
  ///
  /// In ar, this message translates to:
  /// **'هل قرأت ما في المصحف كلمة كلمة؟'**
  String get tasmeeNoticeWordsBody;

  /// No description provided for @tasmeeNoticeWordsTitle.
  ///
  /// In ar, this message translates to:
  /// **'يتحقق من الكلمات وترتيبها'**
  String get tasmeeNoticeWordsTitle;

  /// No description provided for @tasmeeOnError.
  ///
  /// In ar, this message translates to:
  /// **'عند الخطأ'**
  String get tasmeeOnError;

  /// No description provided for @tasmeeOneMistake.
  ///
  /// In ar, this message translates to:
  /// **'خطأ واحد'**
  String get tasmeeOneMistake;

  /// No description provided for @tasmeeOneTo.
  ///
  /// In ar, this message translates to:
  /// **'من ١ إلى {max}'**
  String tasmeeOneTo(String max);

  /// No description provided for @tasmeeOpenDeviceSettings.
  ///
  /// In ar, this message translates to:
  /// **'افتح إعدادات الجهاز'**
  String get tasmeeOpenDeviceSettings;

  /// No description provided for @tasmeeOtherEdition.
  ///
  /// In ar, this message translates to:
  /// **'التسميع يتبع صفحات مصحف المدينة الجديد (١٤٤١)؛ في طبعتك تظهر الكلمات هنا متتابعة.'**
  String get tasmeeOtherEdition;

  /// No description provided for @tasmeePause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get tasmeePause;

  /// No description provided for @tasmeePaused.
  ///
  /// In ar, this message translates to:
  /// **'متوقف مؤقتا'**
  String get tasmeePaused;

  /// No description provided for @tasmeeProgress.
  ///
  /// In ar, this message translates to:
  /// **'ما سُمّع من النطاق'**
  String get tasmeeProgress;

  /// No description provided for @tasmeeQuarterOfHizb.
  ///
  /// In ar, this message translates to:
  /// **'الربع'**
  String get tasmeeQuarterOfHizb;

  /// No description provided for @tasmeeRange.
  ///
  /// In ar, this message translates to:
  /// **'النطاق'**
  String get tasmeeRange;

  /// No description provided for @tasmeeRangeSummary.
  ///
  /// In ar, this message translates to:
  /// **'من {from} إلى {to} · {verseTotal, plural, =0{لا آيات} =1{آية واحدة} =2{آيتان} few{{verses} آيات} many{{verses} آية} other{{verses} آية}} · {wordTotal, plural, =0{لا كلمات} =1{كلمة واحدة} =2{كلمتان} few{{words} كلمات} many{{words} كلمة} other{{words} كلمة}} · ص {pages}'**
  String tasmeeRangeSummary(
    String from,
    String to,
    int verseTotal,
    String verses,
    int wordTotal,
    String words,
    String pages,
  );

  /// No description provided for @tasmeeReReadWord.
  ///
  /// In ar, this message translates to:
  /// **'أعد قراءة الكلمة المعلّمة بالأحمر'**
  String get tasmeeReReadWord;

  /// No description provided for @tasmeeReciteAgain.
  ///
  /// In ar, this message translates to:
  /// **'سمّع هذه الآيات ثانية'**
  String get tasmeeReciteAgain;

  /// No description provided for @tasmeeReciteVerse.
  ///
  /// In ar, this message translates to:
  /// **'سمّع الآية'**
  String get tasmeeReciteVerse;

  /// No description provided for @tasmeeRedownload.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تنزيل النموذج'**
  String get tasmeeRedownload;

  /// No description provided for @tasmeeRedownloadBody.
  ///
  /// In ar, this message translates to:
  /// **'يُحذف النموذج الحالي ثم يُنزّل من جديد.'**
  String get tasmeeRedownloadBody;

  /// No description provided for @tasmeeRepeat.
  ///
  /// In ar, this message translates to:
  /// **'أعد'**
  String get tasmeeRepeat;

  /// No description provided for @tasmeeResume.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get tasmeeResume;

  /// No description provided for @tasmeeRetry.
  ///
  /// In ar, this message translates to:
  /// **'حاول ثانية'**
  String get tasmeeRetry;

  /// No description provided for @tasmeeReviewRow.
  ///
  /// In ar, this message translates to:
  /// **'الآية {ayah}، الدقة {accuracy}'**
  String tasmeeReviewRow(String ayah, String accuracy);

  /// No description provided for @tasmeeRingSemantics.
  ///
  /// In ar, this message translates to:
  /// **'{title}، {note}: {value}'**
  String tasmeeRingSemantics(String title, String note, String value);

  /// No description provided for @tasmeeSeconds.
  ///
  /// In ar, this message translates to:
  /// **'{count} ث'**
  String tasmeeSeconds(String count);

  /// No description provided for @tasmeeSessionTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسميع · {surah}'**
  String tasmeeSessionTitle(String surah);

  /// No description provided for @tasmeeSettingsNote.
  ///
  /// In ar, this message translates to:
  /// **'الطريقة، السلوك عند الخطأ، النموذج'**
  String get tasmeeSettingsNote;

  /// No description provided for @tasmeeSkipWord.
  ///
  /// In ar, this message translates to:
  /// **'تجاوزها'**
  String get tasmeeSkipWord;

  /// No description provided for @tasmeeStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get tasmeeStart;

  /// No description provided for @tasmeeStartReciting.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التسميع'**
  String get tasmeeStartReciting;

  /// No description provided for @tasmeeStopToCorrect.
  ///
  /// In ar, this message translates to:
  /// **'توقّف للتصحيح'**
  String get tasmeeStopToCorrect;

  /// No description provided for @tasmeeStopToCorrectHint.
  ///
  /// In ar, this message translates to:
  /// **'لا يتقدم حتى تقرأ الكلمة الصحيحة'**
  String get tasmeeStopToCorrectHint;

  /// No description provided for @tasmeeStrict.
  ///
  /// In ar, this message translates to:
  /// **'صارم'**
  String get tasmeeStrict;

  /// No description provided for @tasmeeStrictHint.
  ///
  /// In ar, this message translates to:
  /// **'الكلمة كما هي حرفا حرفا'**
  String get tasmeeStrictHint;

  /// No description provided for @tasmeeStrictness.
  ///
  /// In ar, this message translates to:
  /// **'حساسية المطابقة'**
  String get tasmeeStrictness;

  /// No description provided for @tasmeeSummary.
  ///
  /// In ar, this message translates to:
  /// **'الملخص'**
  String get tasmeeSummary;

  /// No description provided for @tasmeeTestByTouch.
  ///
  /// In ar, this message translates to:
  /// **'اختبر حفظك باللمس بدلا من ذلك'**
  String get tasmeeTestByTouch;

  /// No description provided for @tasmeeThisVerse.
  ///
  /// In ar, this message translates to:
  /// **'دقة الآية'**
  String get tasmeeThisVerse;

  /// No description provided for @tasmeeToPage.
  ///
  /// In ar, this message translates to:
  /// **'إلى صفحة'**
  String get tasmeeToPage;

  /// No description provided for @tasmeeToReview.
  ///
  /// In ar, this message translates to:
  /// **'آيات تحتاج مراجعة'**
  String get tasmeeToReview;

  /// No description provided for @tasmeeToSurah.
  ///
  /// In ar, this message translates to:
  /// **'إلى سورة'**
  String get tasmeeToSurah;

  /// No description provided for @tasmeeToastDuration.
  ///
  /// In ar, this message translates to:
  /// **'مدة ظهور نتيجة الآية'**
  String get tasmeeToastDuration;

  /// No description provided for @tasmeeVerseByVerseHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط، اقرأ آية، ثم تظهر كاملة بنتيجتها'**
  String get tasmeeVerseByVerseHint;

  /// No description provided for @tasmeeVerseDone.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الآية'**
  String get tasmeeVerseDone;

  /// No description provided for @tasmeeVerseNumber.
  ///
  /// In ar, this message translates to:
  /// **'الآية {ayah}'**
  String tasmeeVerseNumber(String ayah);

  /// No description provided for @tasmeeVerseOf.
  ///
  /// In ar, this message translates to:
  /// **'الآية {n} من {count}: اضغط وسمّعها'**
  String tasmeeVerseOf(String n, String count);

  /// No description provided for @tasmeeVerseResult.
  ///
  /// In ar, this message translates to:
  /// **'الآية {ayah} · {accuracy} · {detail}'**
  String tasmeeVerseResult(String ayah, String accuracy, String detail);

  /// No description provided for @tasmeeVersesHeading.
  ///
  /// In ar, this message translates to:
  /// **'الآيات'**
  String get tasmeeVersesHeading;

  /// No description provided for @tasmeeVersesLine.
  ///
  /// In ar, this message translates to:
  /// **'الآيات {from}–{to} · {mode}'**
  String tasmeeVersesLine(String from, String to, String mode);

  /// No description provided for @tasmeeVibration.
  ///
  /// In ar, this message translates to:
  /// **'الاهتزاز عند الخطأ'**
  String get tasmeeVibration;

  /// No description provided for @tasmeeVibrationHint.
  ///
  /// In ar, this message translates to:
  /// **'اهتزاز خفيف حين تُعلَّم كلمة خطأ أو متجاوزة'**
  String get tasmeeVibrationHint;

  /// No description provided for @tasmeeWholeSession.
  ///
  /// In ar, this message translates to:
  /// **'للتسميع كله'**
  String get tasmeeWholeSession;

  /// No description provided for @tasmeeWordCorrectedShort.
  ///
  /// In ar, this message translates to:
  /// **'صُحّحت'**
  String get tasmeeWordCorrectedShort;

  /// No description provided for @tasmeeWordHinted.
  ///
  /// In ar, this message translates to:
  /// **'بتلميح'**
  String get tasmeeWordHinted;

  /// No description provided for @tasmeeAllowMicHint.
  ///
  /// In ar, this message translates to:
  /// **'افتح إعدادات الجهاز، ثم اسمح لتبيان باستخدام الميكروفون.'**
  String get tasmeeAllowMicHint;

  /// No description provided for @tasmeeAutoUpdateModel.
  ///
  /// In ar, this message translates to:
  /// **'تحديث النموذج تلقائيًا على الواي فاي'**
  String get tasmeeAutoUpdateModel;

  /// No description provided for @tasmeeAutoUpdateModelHint.
  ///
  /// In ar, this message translates to:
  /// **'يُنزَّل الإصدار الأحدث في الخلفية ويبقى الحالي يعمل حتى يكتمل'**
  String get tasmeeAutoUpdateModelHint;

  /// No description provided for @tasmeeModelUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث نموذج التسميع إلى الإصدار {version}'**
  String tasmeeModelUpdated(String version);

  /// No description provided for @sourceInstalledVersion.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار المثبّت: {version}'**
  String sourceInstalledVersion(String version);

  /// No description provided for @sourceAlsoCredited.
  ///
  /// In ar, this message translates to:
  /// **'ويُنسب أيضًا إلى: {names}'**
  String sourceAlsoCredited(String names);

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @navGroupReading.
  ///
  /// In ar, this message translates to:
  /// **'القراءة'**
  String get navGroupReading;

  /// No description provided for @navGroupListening.
  ///
  /// In ar, this message translates to:
  /// **'الاستماع'**
  String get navGroupListening;

  /// No description provided for @navGroupWird.
  ///
  /// In ar, this message translates to:
  /// **'الورد والحفظ'**
  String get navGroupWird;

  /// No description provided for @navGroupPrayer.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة'**
  String get navGroupPrayer;

  /// No description provided for @navCollapse.
  ///
  /// In ar, this message translates to:
  /// **'طيّ الشريط الجانبي'**
  String get navCollapse;

  /// No description provided for @navExpand.
  ///
  /// In ar, this message translates to:
  /// **'توسيع الشريط الجانبي'**
  String get navExpand;

  /// No description provided for @homeContinueHint.
  ///
  /// In ar, this message translates to:
  /// **'تابع من حيث توقفت'**
  String get homeContinueHint;

  /// No description provided for @interfaceStyleTitle.
  ///
  /// In ar, this message translates to:
  /// **'شكل الواجهة'**
  String get interfaceStyleTitle;

  /// No description provided for @interfaceStyleHint.
  ///
  /// In ar, this message translates to:
  /// **'شكل الرئيسية والفهرس والإعدادات والنوافذ، ولا يغيّر شكل صفحة المصحف'**
  String get interfaceStyleHint;

  /// No description provided for @interfaceStyleMakhtuta.
  ///
  /// In ar, this message translates to:
  /// **'مخطوطة'**
  String get interfaceStyleMakhtuta;

  /// No description provided for @homeCardsTitle.
  ///
  /// In ar, this message translates to:
  /// **'كروت الرئيسية'**
  String get homeCardsTitle;

  /// No description provided for @homeCardsHint.
  ///
  /// In ar, this message translates to:
  /// **'لإخفاء الكرت من الرئيسية فقط، ولا يؤثر في التنبيهات ولا الإشعارات'**
  String get homeCardsHint;

  /// No description provided for @homeCardSuggestions.
  ///
  /// In ar, this message translates to:
  /// **'الاقتراحات'**
  String get homeCardSuggestions;

  /// No description provided for @homeCardPlans.
  ///
  /// In ar, this message translates to:
  /// **'الخطة والخريطة والرحلة'**
  String get homeCardPlans;

  /// No description provided for @homeCardWird.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم'**
  String get homeCardWird;

  /// No description provided for @homeCardHifz.
  ///
  /// In ar, this message translates to:
  /// **'مسيرة الحفظ'**
  String get homeCardHifz;

  /// No description provided for @homeCardNextPrayer.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة القادمة'**
  String get homeCardNextPrayer;

  /// No description provided for @homeCardPrayed.
  ///
  /// In ar, this message translates to:
  /// **'سؤال هل صليت؟'**
  String get homeCardPrayed;

  /// No description provided for @interfaceStyleHandasi.
  ///
  /// In ar, this message translates to:
  /// **'هندسي'**
  String get interfaceStyleHandasi;

  /// No description provided for @interfaceStyleLayli.
  ///
  /// In ar, this message translates to:
  /// **'ليلي ذهبي'**
  String get interfaceStyleLayli;

  /// No description provided for @settingsGroupAppearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get settingsGroupAppearance;

  /// No description provided for @settingsGroupListening.
  ///
  /// In ar, this message translates to:
  /// **'الاستماع والتسميع'**
  String get settingsGroupListening;

  /// No description provided for @settingsGroupData.
  ///
  /// In ar, this message translates to:
  /// **'البيانات والخصوصية'**
  String get settingsGroupData;

  /// No description provided for @progressSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت النتيجة'**
  String get progressSaved;

  /// No description provided for @progressNewlyMastered.
  ///
  /// In ar, this message translates to:
  /// **'أُتقنت آيات جديدة: {count}'**
  String progressNewlyMastered(String count);

  /// No description provided for @progressStillMastered.
  ///
  /// In ar, this message translates to:
  /// **'متقن: {count}'**
  String progressStillMastered(String count);

  /// No description provided for @progressToReview.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج مراجعة: {count}'**
  String progressToReview(String count);

  /// No description provided for @hifzTabToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get hifzTabToday;

  /// No description provided for @hifzTabProgress.
  ///
  /// In ar, this message translates to:
  /// **'التقدّم'**
  String get hifzTabProgress;

  /// No description provided for @hifzTabHistory.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get hifzTabHistory;

  /// No description provided for @hifzTabHardWords.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات الصعبة'**
  String get hifzTabHardWords;

  /// No description provided for @hifzTabGoals.
  ///
  /// In ar, this message translates to:
  /// **'الأهداف'**
  String get hifzTabGoals;

  /// No description provided for @hifzJourney.
  ///
  /// In ar, this message translates to:
  /// **'مسيرة الحفظ'**
  String get hifzJourney;

  /// No description provided for @hifzJourneyLine.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ {n, plural, =0{لا آيات} =1{آية واحدة} =2{آيتان} few{{memorized} آيات} many{{memorized} آية} other{{memorized} آية}}، منها {mastered} متقنة'**
  String hifzJourneyLine(int n, String memorized, String mastered);

  /// No description provided for @hifzJourneyEmpty.
  ///
  /// In ar, this message translates to:
  /// **'سمّع ما تحفظ فيُحفظ هنا تقدّمك.'**
  String get hifzJourneyEmpty;

  /// No description provided for @progressOverall.
  ///
  /// In ar, this message translates to:
  /// **'في المجمل'**
  String get progressOverall;

  /// No description provided for @progressJuzCount.
  ///
  /// In ar, this message translates to:
  /// **'أجزاء'**
  String get progressJuzCount;

  /// No description provided for @progressPagesCount.
  ///
  /// In ar, this message translates to:
  /// **'صفحات'**
  String get progressPagesCount;

  /// No description provided for @progressVersesCount.
  ///
  /// In ar, this message translates to:
  /// **'آيات'**
  String get progressVersesCount;

  /// No description provided for @progressMemorized.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ'**
  String get progressMemorized;

  /// No description provided for @progressMastered.
  ///
  /// In ar, this message translates to:
  /// **'متقن'**
  String get progressMastered;

  /// No description provided for @progressNeedsReview.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج مراجعة'**
  String get progressNeedsReview;

  /// No description provided for @progressAccuracy30.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الدقة في آخر ٣٠ يوما'**
  String get progressAccuracy30;

  /// No description provided for @progressBySurah.
  ///
  /// In ar, this message translates to:
  /// **'حسب السورة'**
  String get progressBySurah;

  /// No description provided for @progressByJuz.
  ///
  /// In ar, this message translates to:
  /// **'حسب الجزء'**
  String get progressByJuz;

  /// No description provided for @progressLastRecited.
  ///
  /// In ar, this message translates to:
  /// **'آخر تسميع {date}'**
  String progressLastRecited(String date);

  /// No description provided for @progressNotRecited.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمَّع بعد'**
  String get progressNotRecited;

  /// No description provided for @progressShares.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ {memorized} · متقن {mastered}'**
  String progressShares(String memorized, String mastered);

  /// No description provided for @progressAccuracy.
  ///
  /// In ar, this message translates to:
  /// **'الدقة {value}'**
  String progressAccuracy(String value);

  /// No description provided for @progressSuggestRecite.
  ///
  /// In ar, this message translates to:
  /// **'آيات محفوظة لم تُسمَّع بعد: {count}. سمّعها لتصير متقنة.'**
  String progressSuggestRecite(String count);

  /// No description provided for @progressMasteryRule.
  ///
  /// In ar, this message translates to:
  /// **'الآية تصير «متقنة» إذا سمّعتها بدقة ٩٠٪ أو أكثر.'**
  String get progressMasteryRule;

  /// No description provided for @progressEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تعلّم حفظ شيء بعد. علّم ما تحفظ في الخريطة، أو سمّع.'**
  String get progressEmpty;

  /// No description provided for @progressOpenMap.
  ///
  /// In ar, this message translates to:
  /// **'افتح الخريطة'**
  String get progressOpenMap;

  /// No description provided for @historyEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا تسميع محفوظ بعد. كل جلسة تسميع تُحفظ هنا وحدها، نتيجتها فقط دون صوت.'**
  String get historyEmpty;

  /// No description provided for @recitationVoice.
  ///
  /// In ar, this message translates to:
  /// **'بالصوت'**
  String get recitationVoice;

  /// No description provided for @recitationTouch.
  ///
  /// In ar, this message translates to:
  /// **'باللمس'**
  String get recitationTouch;

  /// No description provided for @recitationTest.
  ///
  /// In ar, this message translates to:
  /// **'اختبار الحفظ'**
  String get recitationTest;

  /// No description provided for @historyVerses.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا آيات} =1{آية واحدة} =2{آيتان} few{{count} آيات} many{{count} آية} other{{count} آية}}'**
  String historyVerses(int n, String count);

  /// No description provided for @sessionSummary.
  ///
  /// In ar, this message translates to:
  /// **'ملخّص الجلسة'**
  String get sessionSummary;

  /// No description provided for @sessionDelete.
  ///
  /// In ar, this message translates to:
  /// **'احذف من السجل'**
  String get sessionDelete;

  /// No description provided for @sessionSensitivity.
  ///
  /// In ar, this message translates to:
  /// **'حساسية المطابقة: {level}'**
  String sessionSensitivity(String level);

  /// No description provided for @sessionSlips.
  ///
  /// In ar, this message translates to:
  /// **'مواضع الخطأ'**
  String get sessionSlips;

  /// No description provided for @hardWordsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا كلمات صعبة بعد. الكلمة التي تخطئ فيها أو تتخطاها أكثر من مرة تظهر هنا.'**
  String get hardWordsEmpty;

  /// No description provided for @hardWordsCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا مرات} =1{مرة واحدة} =2{مرتان} few{{count} مرات} many{{count} مرة} other{{count} مرة}} · آخرها {date}'**
  String hardWordsCount(int n, String count, String date);

  /// No description provided for @hardWordsHint.
  ///
  /// In ar, this message translates to:
  /// **'آيات هذه الكلمات تأتي أولا في المراجعة.'**
  String get hardWordsHint;

  /// No description provided for @goalsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا أهداف بعد. اختر هدفا جاهزا أو اصنع هدفك.'**
  String get goalsEmpty;

  /// No description provided for @goalNew.
  ///
  /// In ar, this message translates to:
  /// **'هدف جديد'**
  String get goalNew;

  /// No description provided for @goalTemplateAmma.
  ///
  /// In ar, this message translates to:
  /// **'جزء عمّ في شهرين'**
  String get goalTemplateAmma;

  /// No description provided for @goalTemplatePageDaily.
  ///
  /// In ar, this message translates to:
  /// **'صفحة يوميا'**
  String get goalTemplatePageDaily;

  /// No description provided for @goalTemplateHizbWeekly.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة حزب كل أسبوع'**
  String get goalTemplateHizbWeekly;

  /// No description provided for @goalTemplateFixSurah.
  ///
  /// In ar, this message translates to:
  /// **'تثبيت سورة'**
  String get goalTemplateFixSurah;

  /// No description provided for @goalOpen.
  ///
  /// In ar, this message translates to:
  /// **'هدف مفتوح'**
  String get goalOpen;

  /// No description provided for @goalOpenHint.
  ///
  /// In ar, this message translates to:
  /// **'تختار النطاق والمدة والوحدة'**
  String get goalOpenHint;

  /// No description provided for @goalFromSurah.
  ///
  /// In ar, this message translates to:
  /// **'من سورة'**
  String get goalFromSurah;

  /// No description provided for @goalToSurah.
  ///
  /// In ar, this message translates to:
  /// **'إلى سورة'**
  String get goalToSurah;

  /// No description provided for @goalSurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get goalSurah;

  /// No description provided for @goalHizb.
  ///
  /// In ar, this message translates to:
  /// **'الحزب'**
  String get goalHizb;

  /// No description provided for @goalDays.
  ///
  /// In ar, this message translates to:
  /// **'المدة: {n, plural, =0{لا أيام} =1{يوم واحد} =2{يومان} few{{days} أيام} many{{days} يومًا} other{{days} يوم}}'**
  String goalDays(int n, String days);

  /// No description provided for @goalUnit.
  ///
  /// In ar, this message translates to:
  /// **'الوحدة'**
  String get goalUnit;

  /// No description provided for @goalCreate.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ الهدف'**
  String get goalCreate;

  /// No description provided for @goalTodayWird.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم'**
  String get goalTodayWird;

  /// No description provided for @goalMemorize.
  ///
  /// In ar, this message translates to:
  /// **'احفظ'**
  String get goalMemorize;

  /// No description provided for @goalReview.
  ///
  /// In ar, this message translates to:
  /// **'راجع'**
  String get goalReview;

  /// No description provided for @goalReviewDue.
  ///
  /// In ar, this message translates to:
  /// **'وحدات مستحقة للمراجعة: {count}'**
  String goalReviewDue(String count);

  /// No description provided for @goalReviewHard.
  ///
  /// In ar, this message translates to:
  /// **'آيات فيها كلمات صعبة: {count}'**
  String goalReviewHard(String count);

  /// No description provided for @goalNothingToday.
  ///
  /// In ar, this message translates to:
  /// **'لا ورد اليوم.'**
  String get goalNothingToday;

  /// No description provided for @goalMasteredShare.
  ///
  /// In ar, this message translates to:
  /// **'متقن {value}'**
  String goalMasteredShare(String value);

  /// No description provided for @goalLeft.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لم تبقَ صفحات} =1{تبقّت صفحة واحدة} =2{تبقّت صفحتان} few{تبقّت {pages} صفحات} many{تبقّى {pages} صفحة} other{تبقّى {pages} صفحة}}'**
  String goalLeft(int n, String pages);

  /// No description provided for @goalUntil.
  ///
  /// In ar, this message translates to:
  /// **'حتى {date}'**
  String goalUntil(String date);

  /// No description provided for @goalBehind.
  ///
  /// In ar, this message translates to:
  /// **'تبقّى من الأيام الماضية {n, plural, =0{لا شيء} =1{صفحة واحدة} =2{صفحتان} few{{pages} صفحات} many{{pages} صفحة} other{{pages} صفحة}}'**
  String goalBehind(int n, String pages);

  /// No description provided for @goalCatchUp.
  ///
  /// In ar, this message translates to:
  /// **'عوّض على أيام'**
  String get goalCatchUp;

  /// No description provided for @goalExtend.
  ///
  /// In ar, this message translates to:
  /// **'مد الموعد'**
  String get goalExtend;

  /// No description provided for @goalPause.
  ///
  /// In ar, this message translates to:
  /// **'أوقف مؤقتا'**
  String get goalPause;

  /// No description provided for @goalResume.
  ///
  /// In ar, this message translates to:
  /// **'استأنف'**
  String get goalResume;

  /// No description provided for @goalDelete.
  ///
  /// In ar, this message translates to:
  /// **'احذف الهدف'**
  String get goalDelete;

  /// No description provided for @goalReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير يومي'**
  String get goalReminder;

  /// No description provided for @goalReminderAt.
  ///
  /// In ar, this message translates to:
  /// **'تذكير {time}'**
  String goalReminderAt(String time);

  /// No description provided for @goalReminderOff.
  ///
  /// In ar, this message translates to:
  /// **'أوقف التذكير'**
  String get goalReminderOff;

  /// No description provided for @goalPaused.
  ///
  /// In ar, this message translates to:
  /// **'متوقف'**
  String get goalPaused;

  /// No description provided for @goalComplete.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل الهدف، بارك الله فيك.'**
  String get goalComplete;

  /// No description provided for @goalCountedByMastery.
  ///
  /// In ar, this message translates to:
  /// **'يُحسب التقدّم بالتسميع المتقن، لا بالتعليم باليد.'**
  String get goalCountedByMastery;

  /// No description provided for @goalReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'ورد الحفظ'**
  String get goalReminderTitle;

  /// No description provided for @goalReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'احفظ: الصفحات {from}–{to}'**
  String goalReminderBody(String from, String to);

  /// No description provided for @goalRecite.
  ///
  /// In ar, this message translates to:
  /// **'سمّع'**
  String get goalRecite;

  /// No description provided for @hifzMapShowMastery.
  ///
  /// In ar, this message translates to:
  /// **'الإتقان'**
  String get hifzMapShowMastery;

  /// No description provided for @hifzMapShowStrength.
  ///
  /// In ar, this message translates to:
  /// **'القوة'**
  String get hifzMapShowStrength;

  /// No description provided for @whatsNewHifzProgress.
  ///
  /// In ar, this message translates to:
  /// **'مسيرة الحفظ'**
  String get whatsNewHifzProgress;

  /// No description provided for @onbStepOf.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {step} من {total}'**
  String onbStepOf(String step, String total);

  /// No description provided for @onbSkipAll.
  ///
  /// In ar, this message translates to:
  /// **'تخطَّ الكل'**
  String get onbSkipAll;

  /// No description provided for @onbSkip.
  ///
  /// In ar, this message translates to:
  /// **'تخطَّ'**
  String get onbSkip;

  /// No description provided for @onbInterfaceTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر شكل الواجهة وإضاءتها'**
  String get onbInterfaceTitle;

  /// No description provided for @onbPageTurnTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر كيف تُقلب صفحات المصحف'**
  String get onbPageTurnTitle;

  /// No description provided for @onbPageTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر شكل صفحة المصحف'**
  String get onbPageTitle;

  /// No description provided for @onbReciterTitle.
  ///
  /// In ar, this message translates to:
  /// **'اسمع المصحف بصوت من تحب'**
  String get onbReciterTitle;

  /// No description provided for @onbReciterSuggest.
  ///
  /// In ar, this message translates to:
  /// **'نزّل المصحف كاملًا بصوت الشيخ {name}'**
  String onbReciterSuggest(String name);

  /// No description provided for @onbReciterSize.
  ///
  /// In ar, this message translates to:
  /// **'نحو {size} ميجا · يكمل في الخلفية وأنت تتابع'**
  String onbReciterSize(String size);

  /// No description provided for @onbReciterOther.
  ///
  /// In ar, this message translates to:
  /// **'اختر شيخًا آخر'**
  String get onbReciterOther;

  /// No description provided for @onbReciterOnline.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك الاستماع إلى أي قارئ عبر الإنترنت دون تحميل'**
  String get onbReciterOnline;

  /// No description provided for @onbDownloadingBg.
  ///
  /// In ar, this message translates to:
  /// **'يُنزَّل في الخلفية: {done} من {total}'**
  String onbDownloadingBg(String done, String total);

  /// No description provided for @onbPrayerTitle.
  ///
  /// In ar, this message translates to:
  /// **'مواقيت الصلاة والأذان'**
  String get onbPrayerTitle;

  /// No description provided for @onbPrayerOn.
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات الصلاة مفعّلة'**
  String get onbPrayerOn;

  /// No description provided for @onbAdhkarTitle.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصباح والمساء'**
  String get onbAdhkarTitle;

  /// No description provided for @onbAdhkarBody.
  ///
  /// In ar, this message translates to:
  /// **'ذكِّرك تبيان بأذكار الصباح والمساء في وقتهما، وبتكرار «الصلاة على النبي» بصوت الشيخ الذي تختاره.'**
  String get onbAdhkarBody;

  /// No description provided for @onbAdhkarMorning.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بأذكار الصباح'**
  String get onbAdhkarMorning;

  /// No description provided for @onbAdhkarEvening.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بأذكار المساء'**
  String get onbAdhkarEvening;

  /// No description provided for @onbAdhkarSalawat.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بتكرار «الصلاة على النبي»'**
  String get onbAdhkarSalawat;

  /// No description provided for @onbAdhkarEnable.
  ///
  /// In ar, this message translates to:
  /// **'فعّل التذكيرات'**
  String get onbAdhkarEnable;

  /// No description provided for @onbAdhkarOn.
  ///
  /// In ar, this message translates to:
  /// **'تذكيرات الأذكار مفعّلة'**
  String get onbAdhkarOn;

  /// No description provided for @onbAdhkarSettings.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المواعيد من الإعدادات'**
  String get onbAdhkarSettings;

  /// No description provided for @onbTasmeeTitle.
  ///
  /// In ar, this message translates to:
  /// **'التسميع بصوتك'**
  String get onbTasmeeTitle;

  /// No description provided for @onbTasmeeBody.
  ///
  /// In ar, this message translates to:
  /// **'يستمع تبيان لتلاوتك وينبّهك عند الخطأ، على جهازك ومن غير إنترنت. يحتاج نموذج تعرّف على الصوت يُنزَّل مرة واحدة.'**
  String get onbTasmeeBody;

  /// No description provided for @onbTasmeeDownload.
  ///
  /// In ar, this message translates to:
  /// **'نزّل النموذج'**
  String get onbTasmeeDownload;

  /// No description provided for @onbTasmeeDownloading.
  ///
  /// In ar, this message translates to:
  /// **'يُنزَّل النموذج في الخلفية: {percent}٪'**
  String onbTasmeeDownloading(String percent);

  /// No description provided for @onbTasmeeReady.
  ///
  /// In ar, this message translates to:
  /// **'نموذج التسميع جاهز'**
  String get onbTasmeeReady;

  /// No description provided for @onbTasmeeFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التنزيل. يمكنك تنزيله لاحقًا من الإعدادات › الحفظ والتسميع.'**
  String get onbTasmeeFailed;

  /// No description provided for @onbStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ القراءة'**
  String get onbStart;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsSectionAppearanceHint.
  ///
  /// In ar, this message translates to:
  /// **'الواجهة، الإضاءة، اللغة، الخط'**
  String get settingsSectionAppearanceHint;

  /// No description provided for @settingsSectionMushaf.
  ///
  /// In ar, this message translates to:
  /// **'المصحف'**
  String get settingsSectionMushaf;

  /// No description provided for @settingsSectionMushafHint.
  ///
  /// In ar, this message translates to:
  /// **'الطبعة، شكل الصفحة، التجويد، التركيز'**
  String get settingsSectionMushafHint;

  /// No description provided for @settingsSectionListening.
  ///
  /// In ar, this message translates to:
  /// **'الاستماع'**
  String get settingsSectionListening;

  /// No description provided for @settingsSectionListeningHint.
  ///
  /// In ar, this message translates to:
  /// **'القرّاء، المشغّل، مؤقت السجدة'**
  String get settingsSectionListeningHint;

  /// No description provided for @settingsSectionHifz.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ والتسميع'**
  String get settingsSectionHifz;

  /// No description provided for @settingsSectionHifzHint.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ، التسميع، نموذج الصوت'**
  String get settingsSectionHifzHint;

  /// No description provided for @settingsSectionKhatma.
  ///
  /// In ar, this message translates to:
  /// **'الختمة والتذكيرات'**
  String get settingsSectionKhatma;

  /// No description provided for @settingsSectionKhatmaHint.
  ///
  /// In ar, this message translates to:
  /// **'الخطط، التذكيرات، الورد'**
  String get settingsSectionKhatmaHint;

  /// No description provided for @settingsSectionStorage.
  ///
  /// In ar, this message translates to:
  /// **'التخزين والنسخ الاحتياطي'**
  String get settingsSectionStorage;

  /// No description provided for @settingsSectionStorageHint.
  ///
  /// In ar, this message translates to:
  /// **'المساحة، النسخ، الاستعادة'**
  String get settingsSectionStorageHint;

  /// No description provided for @settingsSectionAssistant.
  ///
  /// In ar, this message translates to:
  /// **'المساعد'**
  String get settingsSectionAssistant;

  /// No description provided for @settingsSectionAssistantHint.
  ///
  /// In ar, this message translates to:
  /// **'المساعدة في استخدام التطبيق والمصحف'**
  String get settingsSectionAssistantHint;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن تبيان'**
  String get settingsSectionAbout;

  /// No description provided for @settingsSectionAboutHint.
  ///
  /// In ar, this message translates to:
  /// **'الجديد، المصادر، الإصدار'**
  String get settingsSectionAboutHint;

  /// No description provided for @settingsSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في الإعدادات'**
  String get settingsSearchHint;

  /// No description provided for @settingsSearchEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا إعداد بهذا الاسم. جرّب كلمة أخرى.'**
  String get settingsSearchEmpty;

  /// No description provided for @settingsKhatmaPlans.
  ///
  /// In ar, this message translates to:
  /// **'خطط الختمة وتذكيراتها'**
  String get settingsKhatmaPlans;

  /// No description provided for @settingsWirdIndicator.
  ///
  /// In ar, this message translates to:
  /// **'مؤشر الورد فوق المصحف'**
  String get settingsWirdIndicator;

  /// No description provided for @settingsCountListening.
  ///
  /// In ar, this message translates to:
  /// **'احتساب الاستماع من الورد'**
  String get settingsCountListening;

  /// No description provided for @emptyOpenMushaf.
  ///
  /// In ar, this message translates to:
  /// **'افتح المصحف حيث توقفت'**
  String get emptyOpenMushaf;

  /// No description provided for @journalAddNote.
  ///
  /// In ar, this message translates to:
  /// **'أضف ملاحظة'**
  String get journalAddNote;

  /// No description provided for @tasbihStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التسبيح'**
  String get tasbihStart;

  /// No description provided for @zeroLabel.
  ///
  /// In ar, this message translates to:
  /// **'صفر'**
  String get zeroLabel;

  /// No description provided for @settingsHifzOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح الحفظ'**
  String get settingsHifzOpen;

  /// No description provided for @tasmeeSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات التسميع'**
  String get tasmeeSettingsTitle;

  /// No description provided for @settingsHifzGoals.
  ///
  /// In ar, this message translates to:
  /// **'أهداف الحفظ وتذكيراتها'**
  String get settingsHifzGoals;

  /// No description provided for @digitsFontTitle.
  ///
  /// In ar, this message translates to:
  /// **'خط الأرقام في الواجهة (Tibyan Digits)'**
  String get digitsFontTitle;

  /// No description provided for @digitsFontNote.
  ///
  /// In ar, this message translates to:
  /// **'أرقام الواجهة كلها بخط واحد واضح: مقتطع من IBM Plex Sans Arabic (حقوقه لشركة IBM، 2017) يضم الأرقام وحدها، وسُمّي باسم جديد لأن «Plex» اسم محجوز. الرخصة: رخصة الخطوط المفتوحة SIL OFL 1.1، وهي تبيح الاقتطاع والتعديل بشرط تغيير الاسم وبقاء الرخصة نفسها.'**
  String get digitsFontNote;

  /// No description provided for @reportProblemTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإبلاغ عن مشكلة'**
  String get reportProblemTitle;

  /// No description provided for @reportProblemHint.
  ///
  /// In ar, this message translates to:
  /// **'أرسل لنا عطلا أو مشكلة أو اقتراحا'**
  String get reportProblemHint;

  /// No description provided for @reportType.
  ///
  /// In ar, this message translates to:
  /// **'نوع البلاغ'**
  String get reportType;

  /// No description provided for @reportTypeBug.
  ///
  /// In ar, this message translates to:
  /// **'عطل'**
  String get reportTypeBug;

  /// No description provided for @reportTypeProblem.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة'**
  String get reportTypeProblem;

  /// No description provided for @reportTypeSuggestion.
  ///
  /// In ar, this message translates to:
  /// **'تحسين مقترح'**
  String get reportTypeSuggestion;

  /// No description provided for @reportTypeOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get reportTypeOther;

  /// No description provided for @reportDescription.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get reportDescription;

  /// No description provided for @reportDescriptionHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ما حدث، وأين، وما توقعت أن يحدث'**
  String get reportDescriptionHint;

  /// No description provided for @reportDescriptionShort.
  ///
  /// In ar, this message translates to:
  /// **'اكتب خمسة أحرف على الأقل'**
  String get reportDescriptionShort;

  /// No description provided for @reportPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف (اختياري)'**
  String get reportPhone;

  /// No description provided for @reportPhoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف غير صحيح'**
  String get reportPhoneInvalid;

  /// No description provided for @reportEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني (اختياري)'**
  String get reportEmail;

  /// No description provided for @reportEmailInvalid.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني غير صحيح'**
  String get reportEmailInvalid;

  /// No description provided for @reportContactNote.
  ///
  /// In ar, this message translates to:
  /// **'الهاتف والبريد اختياريان، نستخدمهما للرد عليك فقط، ويُحذفان من جهازك بعد إرسال البلاغ.'**
  String get reportContactNote;

  /// No description provided for @reportDeviceTitle.
  ///
  /// In ar, this message translates to:
  /// **'يُرفق مع البلاغ'**
  String get reportDeviceTitle;

  /// No description provided for @reportDeviceVersion.
  ///
  /// In ar, this message translates to:
  /// **'إصدار التطبيق: {version}'**
  String reportDeviceVersion(String version);

  /// No description provided for @reportDeviceSystem.
  ///
  /// In ar, this message translates to:
  /// **'النظام: {platform} {os}'**
  String reportDeviceSystem(String platform, String os);

  /// No description provided for @reportSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال البلاغ'**
  String get reportSend;

  /// No description provided for @reportSent.
  ///
  /// In ar, this message translates to:
  /// **'وصل بلاغك، شكرا لك.'**
  String get reportSent;

  /// No description provided for @reportQueued.
  ///
  /// In ar, this message translates to:
  /// **'لا اتصال الآن. حُفظ البلاغ وسيُرسل وحده حين يعود الاتصال.'**
  String get reportQueued;

  /// No description provided for @reportFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إرسال البلاغ. راجع ما كتبت وحاول مرة أخرى.'**
  String get reportFailed;

  /// No description provided for @reportRateLimited.
  ///
  /// In ar, this message translates to:
  /// **'أرسلت بلاغات كثيرة للتو. حاول بعد قليل.'**
  String get reportRateLimited;

  /// No description provided for @reportPendingCount.
  ///
  /// In ar, this message translates to:
  /// **'بلاغات تنتظر الإرسال: {n}'**
  String reportPendingCount(int n);

  /// No description provided for @helpGroupUsage.
  ///
  /// In ar, this message translates to:
  /// **'استخدام التطبيق'**
  String get helpGroupUsage;

  /// No description provided for @helpGroupMarks.
  ///
  /// In ar, this message translates to:
  /// **'التجويد والضبط'**
  String get helpGroupMarks;

  /// No description provided for @helpGroupFaq.
  ///
  /// In ar, this message translates to:
  /// **'أسئلة شائعة وحلول'**
  String get helpGroupFaq;

  /// No description provided for @onbTasmeeChecking.
  ///
  /// In ar, this message translates to:
  /// **'نتحقق من حجم النموذج…'**
  String get onbTasmeeChecking;

  /// No description provided for @onbTasmeeManifestFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر جلب معلومات النموذج. تأكد من اتصالك بالإنترنت ثم أعد المحاولة.'**
  String get onbTasmeeManifestFailed;

  /// No description provided for @onbTasmeeUnsupported.
  ///
  /// In ar, this message translates to:
  /// **'التسميع بالصوت غير متاح على هذا الجهاز بعد. يمكنك المتابعة واستخدام بقية التطبيق.'**
  String get onbTasmeeUnsupported;

  /// No description provided for @menuGo.
  ///
  /// In ar, this message translates to:
  /// **'انتقال'**
  String get menuGo;

  /// No description provided for @menuPlayback.
  ///
  /// In ar, this message translates to:
  /// **'التلاوة'**
  String get menuPlayback;

  /// No description provided for @menuView.
  ///
  /// In ar, this message translates to:
  /// **'عرض'**
  String get menuView;

  /// No description provided for @menuWindow.
  ///
  /// In ar, this message translates to:
  /// **'نافذة'**
  String get menuWindow;

  /// No description provided for @menuHelp.
  ///
  /// In ar, this message translates to:
  /// **'مساعدة'**
  String get menuHelp;

  /// No description provided for @aboutApp.
  ///
  /// In ar, this message translates to:
  /// **'عن تبيان'**
  String get aboutApp;

  /// No description provided for @playPause.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل أو إيقاف مؤقت'**
  String get playPause;

  /// No description provided for @verseOfDayTitle.
  ///
  /// In ar, this message translates to:
  /// **'آية اليوم'**
  String get verseOfDayTitle;

  /// No description provided for @widgetsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الودجات'**
  String get widgetsTitle;

  /// No description provided for @widgetVerseHint.
  ///
  /// In ar, this message translates to:
  /// **'آية من القرآن كل يوم، تفتحها في المصحف بلمسة'**
  String get widgetVerseHint;

  /// No description provided for @widgetKhatmaHint.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم من الختمة وأول آية فيه'**
  String get widgetKhatmaHint;

  /// No description provided for @widgetActionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تبيان: اختصارات'**
  String get widgetActionsTitle;

  /// No description provided for @widgetActionsHint.
  ///
  /// In ar, this message translates to:
  /// **'متابعة القراءة، الاستماع، البحث، وتسجيل ورد اليوم'**
  String get widgetActionsHint;

  /// No description provided for @widgetPrayerHint.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة القادمة ووقتها والعدّ التنازلي لها، تفتح مواقيت الصلاة بلمسة'**
  String get widgetPrayerHint;

  /// No description provided for @widgetTasbihHint.
  ///
  /// In ar, this message translates to:
  /// **'عدّاد التسبيح، وتفتح المسبحة بلمسة'**
  String get widgetTasbihHint;

  /// No description provided for @widgetAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get widgetAdd;

  /// No description provided for @widgetHowToIos.
  ///
  /// In ar, this message translates to:
  /// **'للإضافة: اضغط مطولًا على الشاشة الرئيسية، ثم «+»، وابحث عن «تبيان».'**
  String get widgetHowToIos;

  /// No description provided for @widgetHowToMac.
  ///
  /// In ar, this message translates to:
  /// **'للإضافة: انقر بزر الفأرة الأيمن على سطح المكتب، ثم «تعديل الأدوات»، وابحث عن «تبيان».'**
  String get widgetHowToMac;

  /// No description provided for @widgetHowToAndroid.
  ///
  /// In ar, this message translates to:
  /// **'للإضافة: اضغط مطولًا على الشاشة الرئيسية، ثم «الأدوات»، واختر «تبيان».'**
  String get widgetHowToAndroid;

  /// No description provided for @widgetRefresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث الودجات الآن'**
  String get widgetRefresh;

  /// No description provided for @widgetRefreshed.
  ///
  /// In ar, this message translates to:
  /// **'حُدّثت الودجات'**
  String get widgetRefreshed;

  /// No description provided for @playSurahNamed.
  ///
  /// In ar, this message translates to:
  /// **'استمع إلى سورة {surah}'**
  String playSurahNamed(String surah);

  /// No description provided for @listenNowPlaying.
  ///
  /// In ar, this message translates to:
  /// **'تُتلى الآن'**
  String get listenNowPlaying;

  /// No description provided for @listenChooseReciter.
  ///
  /// In ar, this message translates to:
  /// **'اختر القارئ'**
  String get listenChooseReciter;

  /// No description provided for @listenSurahs.
  ///
  /// In ar, this message translates to:
  /// **'السور'**
  String get listenSurahs;

  /// No description provided for @listenOtherRiwayaNote.
  ///
  /// In ar, this message translates to:
  /// **'لا يتابعها المصحف المفتوح لاختلاف ترقيم الآيات، ولا تُحتسب في الختمة.'**
  String get listenOtherRiwayaNote;

  /// No description provided for @sectionTasbih.
  ///
  /// In ar, this message translates to:
  /// **'المسبحة'**
  String get sectionTasbih;

  /// Title of the Tasbih counter screen.
  ///
  /// In ar, this message translates to:
  /// **'المسبحة'**
  String get tasbihTitle;

  /// Daily count shown on the Tasbih home tile.
  ///
  /// In ar, this message translates to:
  /// **'اليوم {count}'**
  String tasbihTileToday(String count);

  /// Prompt on the Tasbih home tile before any counts today.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ العدّ'**
  String get tasbihTileStart;

  /// Count button label and accessibility label for the counting area.
  ///
  /// In ar, this message translates to:
  /// **'عد'**
  String get tasbihCountAction;

  /// Current count and target displayed or announced by the counter.
  ///
  /// In ar, this message translates to:
  /// **'{count} من {target}'**
  String tasbihCountOf(String count, String target);

  /// Completed round total on the counter and in the daily log.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =0{لا دورات} =1{دورة واحدة} =2{دورتان} few{{count} دورات} many{{count} دورة} other{{count} دورة}}'**
  String tasbihRounds(int n, String count);

  /// Label for a round number in the Tasbih counter.
  ///
  /// In ar, this message translates to:
  /// **'الدورة {count}'**
  String tasbihRoundLabel(String count);

  /// Accessibility announcement when a counter round is completed.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت الدورة {count}'**
  String tasbihRoundClosed(String count);

  /// Accessibility label for an entry count in the daily log.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{مرة واحدة} =2{مرتان} few{{count} مرات} many{{count} مرة} other{{count} مرة}}'**
  String tasbihTimes(int n, String count);

  /// Target label beside the counter and in the entry editor.
  ///
  /// In ar, this message translates to:
  /// **'الهدف'**
  String get tasbihTarget;

  /// Label for the unlimited counting option in target controls.
  ///
  /// In ar, this message translates to:
  /// **'بلا هدف'**
  String get tasbihNoTarget;

  /// Tooltip for the button that increases the counting target.
  ///
  /// In ar, this message translates to:
  /// **'زيادة الهدف'**
  String get tasbihTargetMore;

  /// Tooltip for the button that decreases the counting target.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص الهدف'**
  String get tasbihTargetLess;

  /// Tooltip and accessibility label for restarting the current round.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الدورة من جديد'**
  String get tasbihReset;

  /// Selection sheet title and accessibility hint for the entry selector.
  ///
  /// In ar, this message translates to:
  /// **'اختر الذكر'**
  String get tasbihChooseDhikr;

  /// Heading for bundled entries in the selection sheet.
  ///
  /// In ar, this message translates to:
  /// **'من المصدر'**
  String get tasbihAppAdhkar;

  /// Heading for user-created entries in the selection sheet.
  ///
  /// In ar, this message translates to:
  /// **'أذكاري'**
  String get tasbihMyAdhkar;

  /// Badge identifying user-created entries on the counter and selection sheet.
  ///
  /// In ar, this message translates to:
  /// **'من إضافتك'**
  String get tasbihMine;

  /// Add-entry action and title of the new-entry editor.
  ///
  /// In ar, this message translates to:
  /// **'أضف ذكرًا خاصًا بك'**
  String get tasbihAddDhikr;

  /// Edit action in the entry menu and title of the entry editor.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الذكر'**
  String get tasbihEditDhikr;

  /// Delete action in the menu for a user-created entry.
  ///
  /// In ar, this message translates to:
  /// **'حذف الذكر'**
  String get tasbihDeleteDhikr;

  /// Label for the text field in the entry editor.
  ///
  /// In ar, this message translates to:
  /// **'النص'**
  String get tasbihDhikrText;

  /// Placeholder in the text field of the entry editor.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الذكر كما تحب أن تراه'**
  String get tasbihDhikrTextHint;

  /// Label for the optional reference field in the entry editor.
  ///
  /// In ar, this message translates to:
  /// **'المرجع (اختياري)'**
  String get tasbihDhikrReference;

  /// Helper text below the text field in the entry editor.
  ///
  /// In ar, this message translates to:
  /// **'يظهر بعلامة «من إضافتك» ولا يُنسب لأي مصدر.'**
  String get tasbihMineNote;

  /// Save button in the entry editor.
  ///
  /// In ar, this message translates to:
  /// **'احفظ الذكر'**
  String get tasbihSave;

  /// Source and license attribution at the bottom of the selection sheet.
  ///
  /// In ar, this message translates to:
  /// **'المصدر: {source}، برخصة {license}'**
  String tasbihSourceLine(String source, String license);

  /// Empty-state message in the counter entry selector.
  ///
  /// In ar, this message translates to:
  /// **'لا أذكار بعد. أضف ذكرًا خاصًا بك لتبدأ.'**
  String get tasbihEmpty;

  /// Daily log screen title and tooltip for opening it from the counter.
  ///
  /// In ar, this message translates to:
  /// **'سجل الأيام'**
  String get tasbihLog;

  /// Introductory helper text at the top of the daily log.
  ///
  /// In ar, this message translates to:
  /// **'مجموع كل ذكر في يومه، لآخر ثلاثين يومًا.'**
  String get tasbihLogHint;

  /// Empty-state message in the daily log.
  ///
  /// In ar, this message translates to:
  /// **'لم تعدّ شيئًا بعد.'**
  String get tasbihLogEmpty;

  /// Heading for the current day in the daily log.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get tasbihToday;

  /// Heading for the previous day in the daily log.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get tasbihYesterday;

  /// Fallback entry title in the daily log after an entry is deleted.
  ///
  /// In ar, this message translates to:
  /// **'ذكر محذوف'**
  String get tasbihDeletedDhikr;

  /// Gesture hint beneath the bead counter.
  ///
  /// In ar, this message translates to:
  /// **'اسحب الحبة لأسفل، أو اضغط'**
  String get tasbihDragHint;

  /// Gesture hint beneath the true 3D bead counter.
  ///
  /// In ar, this message translates to:
  /// **'اضغط أو اسحب للعدّ'**
  String get tasbihDragHintReal;

  /// Gesture hint at the bottom of the full-screen counter.
  ///
  /// In ar, this message translates to:
  /// **'اضغط في أي مكان للعدّ، واسحب لأسفل للخروج'**
  String get tasbihScreenHint;

  /// Tooltip on the electronic counter reset control.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطولًا على R لتصفير الدورة'**
  String get tasbihLcdHint;

  /// No description provided for @settingsSectionTasbih.
  ///
  /// In ar, this message translates to:
  /// **'المسبحة'**
  String get settingsSectionTasbih;

  /// No description provided for @settingsSectionTasbihHint.
  ///
  /// In ar, this message translates to:
  /// **'الشكل والخامة والاهتزاز والصوت'**
  String get settingsSectionTasbihHint;

  /// Heading and setting label for the counter style options.
  ///
  /// In ar, this message translates to:
  /// **'شكل المسبحة'**
  String get tasbihStyle;

  /// Bead counter option in the style picker.
  ///
  /// In ar, this message translates to:
  /// **'مسبحة ثلاثية الأبعاد'**
  String get tasbihStyleMisbaha;

  /// Large button counter option in the style picker.
  ///
  /// In ar, this message translates to:
  /// **'زر كبير'**
  String get tasbihStyleButton;

  /// Electronic counter option in the style picker.
  ///
  /// In ar, this message translates to:
  /// **'عداد إلكتروني'**
  String get tasbihStyleLcd;

  /// Full-screen counter option in the style picker.
  ///
  /// In ar, this message translates to:
  /// **'الشاشة كلها'**
  String get tasbihStyleScreen;

  /// Subtitle on the large button option when elderly mode is enabled.
  ///
  /// In ar, this message translates to:
  /// **'مقترح لوضع كبار السن'**
  String get tasbihSuggestedElderly;

  /// Heading for bead rendering options in Tasbih settings.
  ///
  /// In ar, this message translates to:
  /// **'طريقة رسم الحبات'**
  String get tasbihRender;

  /// Shaded bead rendering option in Tasbih settings.
  ///
  /// In ar, this message translates to:
  /// **'إيحاء ثلاثي الأبعاد'**
  String get tasbihRenderSuggested;

  /// Subtitle for the shaded bead rendering option.
  ///
  /// In ar, this message translates to:
  /// **'حبات مظللة، خفيفة على كل الأجهزة'**
  String get tasbihRenderSuggestedHint;

  /// True 3D bead rendering option in Tasbih settings.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثي الأبعاد حقيقي'**
  String get tasbihRenderReal;

  /// Subtitle for the true 3D bead rendering option.
  ///
  /// In ar, this message translates to:
  /// **'كرات في فراغ ثلاثي بمنظور وإضاءة'**
  String get tasbihRenderRealHint;

  /// Label for the bead material picker in Tasbih settings.
  ///
  /// In ar, this message translates to:
  /// **'خامة الحبات'**
  String get tasbihMaterial;

  /// Amber option in the bead material picker.
  ///
  /// In ar, this message translates to:
  /// **'كهرمان'**
  String get tasbihMaterialAmber;

  /// Wood option in the bead material picker.
  ///
  /// In ar, this message translates to:
  /// **'خشب'**
  String get tasbihMaterialWood;

  /// Pearl option in the bead material picker.
  ///
  /// In ar, this message translates to:
  /// **'لؤلؤ'**
  String get tasbihMaterialPearl;

  /// Rosewood option in the bead material picker.
  ///
  /// In ar, this message translates to:
  /// **'خشب الورد'**
  String get tasbihMaterialRosewood;

  /// Turquoise option in the bead material picker.
  ///
  /// In ar, this message translates to:
  /// **'فيروز'**
  String get tasbihMaterialTurquoise;

  /// Yusr (black coral) option in the bead material picker.
  ///
  /// In ar, this message translates to:
  /// **'يُسر'**
  String get tasbihMaterialYusr;

  /// Label for the counter vibration switch in Tasbih settings.
  ///
  /// In ar, this message translates to:
  /// **'اهتزاز خفيف مع كل عدّة'**
  String get tasbihHaptics;

  /// Subtitle for the counter vibration switch.
  ///
  /// In ar, this message translates to:
  /// **'واهتزازة أقوى عند تمام الدورة'**
  String get tasbihHapticsHint;

  /// Label for the bead click sound switch in Tasbih settings.
  ///
  /// In ar, this message translates to:
  /// **'صوت نقرة الحبة'**
  String get tasbihSound;

  /// Label for the switch to keep the screen awake while counting.
  ///
  /// In ar, this message translates to:
  /// **'إبقاء الشاشة مضاءة في المسبحة'**
  String get tasbihKeepScreenOn;

  /// Label for the volume-button counting switch in Tasbih settings.
  ///
  /// In ar, this message translates to:
  /// **'العدّ بأزرار الصوت'**
  String get tasbihVolumeKeys;

  /// Subtitle for the volume-button counting switch.
  ///
  /// In ar, this message translates to:
  /// **'والمسبحة مفتوحة، كل ضغطة تعدّ ولا يتغير الصوت'**
  String get tasbihVolumeKeysHint;

  /// Heading of the Tasbih source credits section on the About screen.
  ///
  /// In ar, this message translates to:
  /// **'مصدر أذكار المسبحة'**
  String get tasbihSourcesTitle;

  /// Navigation action that opens the counter from Tasbih settings.
  ///
  /// In ar, this message translates to:
  /// **'فتح المسبحة'**
  String get tasbihOpen;

  /// Bead click sound credit in the About screen source section.
  ///
  /// In ar, this message translates to:
  /// **'صوت نقرة الحبة مُولَّد برمجيًا داخل المشروع، وهو برخصة CC0.'**
  String get tasbihClickNote;

  /// Compact stage and count progress line beneath the selected entry.
  ///
  /// In ar, this message translates to:
  /// **'{stage}/{stages} · {count}/{of}'**
  String tasbihStageLine(String stage, String stages, String count, String of);

  /// Accessibility announcement and label for the current counter stage.
  ///
  /// In ar, this message translates to:
  /// **'المرحلة {stage} من {stages}'**
  String tasbihStageAnnounce(String stage, String stages);

  /// Message in the target controls when an entry uses fixed stages.
  ///
  /// In ar, this message translates to:
  /// **'الهدف من مراحل الذكر'**
  String get tasbihStagesFixed;

  /// No description provided for @fasilStyleLabel.
  ///
  /// In ar, this message translates to:
  /// **'شكل الفاصلة'**
  String get fasilStyleLabel;

  /// No description provided for @fasilStyleHint.
  ///
  /// In ar, this message translates to:
  /// **'كيف تظهر فواصلك المسمّاة على الصفحة'**
  String get fasilStyleHint;

  /// No description provided for @fasilStyleTint.
  ///
  /// In ar, this message translates to:
  /// **'صفحة ملوّنة'**
  String get fasilStyleTint;

  /// No description provided for @fasilStyleTintHint.
  ///
  /// In ar, this message translates to:
  /// **'تتلوّن الآية بلون الفاصلة، أخفّ الأشكال'**
  String get fasilStyleTintHint;

  /// No description provided for @fasilStyleRibbon.
  ///
  /// In ar, this message translates to:
  /// **'شريطة قماش'**
  String get fasilStyleRibbon;

  /// No description provided for @fasilStyleRibbonHint.
  ///
  /// In ar, this message translates to:
  /// **'شريطة تتدلّى على الصفحة كالمصحف المطبوع'**
  String get fasilStyleRibbonHint;

  /// No description provided for @fasilStyleTab.
  ///
  /// In ar, this message translates to:
  /// **'لسان مقوّى'**
  String get fasilStyleTab;

  /// No description provided for @fasilStyleTabHint.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة بقبّة مزخرفة تطلّ من أعلى الصفحة'**
  String get fasilStyleTabHint;

  /// No description provided for @fasilChooserTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر شكل فواصلك'**
  String get fasilChooserTitle;

  /// No description provided for @fasilChooserHint.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك تغييره في أي وقت من الإعدادات › المصحف'**
  String get fasilChooserHint;

  /// No description provided for @fasilPlaceLabel.
  ///
  /// In ar, this message translates to:
  /// **'مكانها على الصفحة'**
  String get fasilPlaceLabel;

  /// No description provided for @fasilPlaceTop.
  ///
  /// In ar, this message translates to:
  /// **'الحافة العليا'**
  String get fasilPlaceTop;

  /// No description provided for @fasilPlaceSide.
  ///
  /// In ar, this message translates to:
  /// **'الحافة الجانبية'**
  String get fasilPlaceSide;

  /// No description provided for @fasilMaterialLabel.
  ///
  /// In ar, this message translates to:
  /// **'الخامة'**
  String get fasilMaterialLabel;

  /// No description provided for @fasilSilk.
  ///
  /// In ar, this message translates to:
  /// **'حرير'**
  String get fasilSilk;

  /// No description provided for @fasilLinen.
  ///
  /// In ar, this message translates to:
  /// **'كتّان'**
  String get fasilLinen;

  /// No description provided for @fasilVelvet.
  ///
  /// In ar, this message translates to:
  /// **'قطيفة'**
  String get fasilVelvet;

  /// No description provided for @fasilTassel.
  ///
  /// In ar, this message translates to:
  /// **'شُرّابة في طرف الشريطة'**
  String get fasilTassel;

  /// No description provided for @fasilSuggestHifz.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get fasilSuggestHifz;

  /// No description provided for @fasilSuggestTilawa.
  ///
  /// In ar, this message translates to:
  /// **'تلاوة'**
  String get fasilSuggestTilawa;

  /// No description provided for @fasilSuggestReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get fasilSuggestReview;

  /// No description provided for @fasilRename.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تسمية'**
  String get fasilRename;

  /// No description provided for @fasilColor.
  ///
  /// In ar, this message translates to:
  /// **'اللون'**
  String get fasilColor;

  /// No description provided for @fasilMoveHere.
  ///
  /// In ar, this message translates to:
  /// **'نقل إلى الصفحة الحالية'**
  String get fasilMoveHere;

  /// No description provided for @fasilDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذفت الفاصلة'**
  String get fasilDeleted;

  /// No description provided for @fasilUndo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get fasilUndo;

  /// No description provided for @fasilPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة'**
  String get fasilPreview;

  /// No description provided for @fasilDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف الفاصلة «{name}»؟'**
  String fasilDeleteConfirm(String name);

  /// No description provided for @fasilOnPage.
  ///
  /// In ar, this message translates to:
  /// **'فاصلة {name}، الصفحة {page}'**
  String fasilOnPage(String name, String page);

  /// No description provided for @memorizeMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع الحفظ'**
  String get memorizeMode;

  /// No description provided for @memorizeVerses.
  ///
  /// In ar, this message translates to:
  /// **'احفظ هذه الآيات'**
  String get memorizeVerses;

  /// No description provided for @memorizeStart.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ بإخفاء الكلمات'**
  String get memorizeStart;

  /// No description provided for @memorizeStyleTitle.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الإخفاء'**
  String get memorizeStyleTitle;

  /// No description provided for @memorizeStyleAll.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كل الكلمات'**
  String get memorizeStyleAll;

  /// No description provided for @memorizeStyleFirstLetter.
  ///
  /// In ar, this message translates to:
  /// **'إظهار أول حرف من كل آية'**
  String get memorizeStyleFirstLetter;

  /// No description provided for @memorizeStyleFirstWord.
  ///
  /// In ar, this message translates to:
  /// **'إظهار أول كلمة من كل آية'**
  String get memorizeStyleFirstWord;

  /// No description provided for @memorizeStyleAlternate.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة وإظهار كلمة'**
  String get memorizeStyleAlternate;

  /// No description provided for @memorizeStyleProgressive.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء متدرج مع كل تكرار'**
  String get memorizeStyleProgressive;

  /// No description provided for @memorizeRevealVerse.
  ///
  /// In ar, this message translates to:
  /// **'اكشف الآية'**
  String get memorizeRevealVerse;

  /// No description provided for @memorizeRevealAll.
  ///
  /// In ar, this message translates to:
  /// **'اكشف الكل'**
  String get memorizeRevealAll;

  /// No description provided for @memorizeHideAll.
  ///
  /// In ar, this message translates to:
  /// **'أخفِ الكل'**
  String get memorizeHideAll;

  /// No description provided for @memorizeRepeat.
  ///
  /// In ar, this message translates to:
  /// **'كرّر'**
  String get memorizeRepeat;

  /// No description provided for @memorizeMastered.
  ///
  /// In ar, this message translates to:
  /// **'أتقنتها'**
  String get memorizeMastered;

  /// No description provided for @memorizeMissed.
  ///
  /// In ar, this message translates to:
  /// **'أخطأت'**
  String get memorizeMissed;

  /// No description provided for @memorizeClose.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء الحفظ'**
  String get memorizeClose;

  /// No description provided for @memorizeHint.
  ///
  /// In ar, this message translates to:
  /// **'المس كلمة لكشفها، أو اضغط مطولًا واسحب لكشف عدة كلمات.'**
  String get memorizeHint;

  /// No description provided for @memorizeProgressiveHint.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الصفحة، ثم اضغط «كرّر» ليُخفى المزيد.'**
  String get memorizeProgressiveHint;

  /// No description provided for @memorizeLevel.
  ///
  /// In ar, this message translates to:
  /// **'المرحلة {level} من {total}'**
  String memorizeLevel(String level, String total);

  /// No description provided for @memorizeByVoice.
  ///
  /// In ar, this message translates to:
  /// **'الكشف بالتسميع'**
  String get memorizeByVoice;

  /// No description provided for @memorizeByVoiceHint.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الكلمات كلما قرأتها بصوتك.'**
  String get memorizeByVoiceHint;

  /// No description provided for @memorizeVoiceNeedsModel.
  ///
  /// In ar, this message translates to:
  /// **'حمّل نموذج التسميع من إعدادات التسميع لتكشف الكلمات بصوتك.'**
  String get memorizeVoiceNeedsModel;

  /// No description provided for @memorizeVoiceEdition.
  ///
  /// In ar, this message translates to:
  /// **'الكشف بالتسميع متاح في طبعات رواية حفص.'**
  String get memorizeVoiceEdition;

  /// No description provided for @memorizeListening.
  ///
  /// In ar, this message translates to:
  /// **'يستمع…'**
  String get memorizeListening;

  /// No description provided for @memorizeNoWords.
  ///
  /// In ar, this message translates to:
  /// **'لا تتوفر مواضع الكلمات في هذه الصفحة من هذه الطبعة، فتُخفى الآيات كاملة وتُكشف آيةً آية.'**
  String get memorizeNoWords;

  /// No description provided for @memorizeSomeVerses.
  ///
  /// In ar, this message translates to:
  /// **'بعض الآيات بلا مواضع للكلمات في هذه الطبعة، فتُخفى كاملة.'**
  String get memorizeSomeVerses;

  /// No description provided for @memorizeOutOfScope.
  ///
  /// In ar, this message translates to:
  /// **'الآيات المختارة ليست في هذه الصفحة.'**
  String get memorizeOutOfScope;

  /// No description provided for @gkTitle.
  ///
  /// In ar, this message translates to:
  /// **'ختمة جماعية'**
  String get gkTitle;

  /// No description provided for @gkSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'وزّع الأجزاء على أهلك وأصحابك برابط، بلا حساب.'**
  String get gkSubtitle;

  /// No description provided for @gkCreate.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء ختمة جماعية'**
  String get gkCreate;

  /// No description provided for @gkJoin.
  ///
  /// In ar, this message translates to:
  /// **'الانضمام برابط'**
  String get gkJoin;

  /// No description provided for @gkMine.
  ///
  /// In ar, this message translates to:
  /// **'ختماتي الجماعية'**
  String get gkMine;

  /// No description provided for @gkNone.
  ///
  /// In ar, this message translates to:
  /// **'لم تنضمّ إلى ختمة جماعية بعد.'**
  String get gkNone;

  /// No description provided for @gkKhatmaName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الختمة (اختياري)'**
  String get gkKhatmaName;

  /// No description provided for @gkOrganizerName.
  ///
  /// In ar, this message translates to:
  /// **'اسمك منظّمًا (اختياري)'**
  String get gkOrganizerName;

  /// No description provided for @gkUnitJuz.
  ///
  /// In ar, this message translates to:
  /// **'٣٠ جزءًا'**
  String get gkUnitJuz;

  /// No description provided for @gkUnitHizb.
  ///
  /// In ar, this message translates to:
  /// **'٦٠ حزبًا'**
  String get gkUnitHizb;

  /// No description provided for @gkTargetDate.
  ///
  /// In ar, this message translates to:
  /// **'موعد الختم (اختياري)'**
  String get gkTargetDate;

  /// No description provided for @gkNoDate.
  ///
  /// In ar, this message translates to:
  /// **'بلا موعد'**
  String get gkNoDate;

  /// No description provided for @gkCreateAction.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء'**
  String get gkCreateAction;

  /// No description provided for @gkLinkHint.
  ///
  /// In ar, this message translates to:
  /// **'الصق رابط الختمة'**
  String get gkLinkHint;

  /// No description provided for @gkLinkInvalid.
  ///
  /// In ar, this message translates to:
  /// **'هذا ليس رابط ختمة جماعية.'**
  String get gkLinkInvalid;

  /// No description provided for @gkOpen.
  ///
  /// In ar, this message translates to:
  /// **'فتح'**
  String get gkOpen;

  /// No description provided for @gkProgress.
  ///
  /// In ar, this message translates to:
  /// **'محجوز {taken} من {total} · تمّ {done}'**
  String gkProgress(int taken, int done, int total);

  /// No description provided for @gkJuzN.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {n}'**
  String gkJuzN(int n);

  /// No description provided for @gkHizbN.
  ///
  /// In ar, this message translates to:
  /// **'الحزب {n}'**
  String gkHizbN(int n);

  /// No description provided for @gkOpenPart.
  ///
  /// In ar, this message translates to:
  /// **'متاح'**
  String get gkOpenPart;

  /// No description provided for @gkTakenPart.
  ///
  /// In ar, this message translates to:
  /// **'محجوز'**
  String get gkTakenPart;

  /// No description provided for @gkDonePart.
  ///
  /// In ar, this message translates to:
  /// **'تمّ'**
  String get gkDonePart;

  /// No description provided for @gkClaim.
  ///
  /// In ar, this message translates to:
  /// **'احجز'**
  String get gkClaim;

  /// No description provided for @gkYourName.
  ///
  /// In ar, this message translates to:
  /// **'اسمك كما سيظهر للمشاركين'**
  String get gkYourName;

  /// No description provided for @gkMarkDone.
  ///
  /// In ar, this message translates to:
  /// **'تمّت قراءته'**
  String get gkMarkDone;

  /// No description provided for @gkUndoDone.
  ///
  /// In ar, this message translates to:
  /// **'لم أُتمّه بعد'**
  String get gkUndoDone;

  /// No description provided for @gkRelease.
  ///
  /// In ar, this message translates to:
  /// **'تراجع عن الحجز'**
  String get gkRelease;

  /// No description provided for @gkReleaseOther.
  ///
  /// In ar, this message translates to:
  /// **'تحرير الجزء'**
  String get gkReleaseOther;

  /// No description provided for @gkShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة الرابط'**
  String get gkShare;

  /// No description provided for @gkShareText.
  ///
  /// In ar, this message translates to:
  /// **'شارك معنا في «{title}»: اختر جزءًا واكتب اسمك.\n{link}'**
  String gkShareText(String title, String link);

  /// No description provided for @gkRename.
  ///
  /// In ar, this message translates to:
  /// **'إعادة التسمية'**
  String get gkRename;

  /// No description provided for @gkDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الختمة'**
  String get gkDelete;

  /// No description provided for @gkDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'ستُحذف الختمة عند جميع المشاركين.'**
  String get gkDeleteConfirm;

  /// No description provided for @gkForget.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من قائمتي'**
  String get gkForget;

  /// No description provided for @gkCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get gkCancel;

  /// No description provided for @gkSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get gkSave;

  /// No description provided for @gkOfflineCached.
  ///
  /// In ar, this message translates to:
  /// **'لا اتصال بالإنترنت. هذه آخر حالة محفوظة.'**
  String get gkOfflineCached;

  /// No description provided for @gkErrOffline.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال. حاول مرة أخرى.'**
  String get gkErrOffline;

  /// No description provided for @gkErrNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذه الختمة غير موجودة؛ ربما حُذفت.'**
  String get gkErrNotFound;

  /// No description provided for @gkErrTaken.
  ///
  /// In ar, this message translates to:
  /// **'سبقك أحد إلى هذا الجزء.'**
  String get gkErrTaken;

  /// No description provided for @gkErrForbidden.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك تعديل هذا الجزء من هذا الجهاز.'**
  String get gkErrForbidden;

  /// No description provided for @gkErrBusy.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة، حاول بعد قليل.'**
  String get gkErrBusy;

  /// No description provided for @gkErrInvalid.
  ///
  /// In ar, this message translates to:
  /// **'تحقّق ممّا كتبت.'**
  String get gkErrInvalid;

  /// No description provided for @gkOrganizer.
  ///
  /// In ar, this message translates to:
  /// **'ينظّمها {name}'**
  String gkOrganizer(String name);

  /// No description provided for @gkTarget.
  ///
  /// In ar, this message translates to:
  /// **'الموعد {date}'**
  String gkTarget(String date);

  /// No description provided for @gkYou.
  ///
  /// In ar, this message translates to:
  /// **'أنت'**
  String get gkYou;

  /// No description provided for @gkCompleted.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت الختمة.'**
  String get gkCompleted;

  /// No description provided for @gkRemind.
  ///
  /// In ar, this message translates to:
  /// **'ذكّرني بجزئي'**
  String get gkRemind;

  /// No description provided for @gkReminderSet.
  ///
  /// In ar, this message translates to:
  /// **'تذكير: {date}'**
  String gkReminderSet(String date);

  /// No description provided for @gkReminderCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التذكير'**
  String get gkReminderCancel;

  /// No description provided for @gkReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'حان وقت قراءة {part} في الختمة الجماعية.'**
  String gkReminderBody(String part);

  /// No description provided for @gkPrivacyNote.
  ///
  /// In ar, this message translates to:
  /// **'يحفظ خادم تبيان اسم الختمة والأسماء المكتوبة وحالة الأجزاء فقط، ويحذفها تلقائيًا بعد انتهاء الختمة.'**
  String get gkPrivacyNote;

  /// No description provided for @settingsSectionAccessibility.
  ///
  /// In ar, this message translates to:
  /// **'إمكانية الوصول'**
  String get settingsSectionAccessibility;

  /// No description provided for @settingsSectionAccessibilityHint.
  ///
  /// In ar, this message translates to:
  /// **'تقليل الحركة، قارئ الشاشة'**
  String get settingsSectionAccessibilityHint;

  /// No description provided for @reduceMotionLabel.
  ///
  /// In ar, this message translates to:
  /// **'تقليل الحركة'**
  String get reduceMotionLabel;

  /// No description provided for @reduceMotionHint.
  ///
  /// In ar, this message translates to:
  /// **'يتبع إعداد الجهاز تلقائيًا، ويمكنك تفعيله هنا دائمًا: انتقالات بلا انزلاق وحركات أقل'**
  String get reduceMotionHint;

  /// No description provided for @announceVerseNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'قراءة رقم الآية مع نصها'**
  String get announceVerseNumberLabel;

  /// No description provided for @announceVerseNumberHint.
  ///
  /// In ar, this message translates to:
  /// **'في قارئ الشاشة: اسم السورة ورقم الآية قبل نص الآية'**
  String get announceVerseNumberHint;

  /// No description provided for @systemAccessibilitySettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات إمكانية الوصول في الجهاز'**
  String get systemAccessibilitySettings;

  /// No description provided for @systemAccessibilitySettingsHint.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط، قارئ الشاشة، تقليل الحركة على مستوى الجهاز'**
  String get systemAccessibilitySettingsHint;

  /// No description provided for @systemSettingsUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح إعدادات الجهاز'**
  String get systemSettingsUnavailable;

  /// No description provided for @weeklyReportTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقرير الأسبوعي'**
  String get weeklyReportTitle;

  /// No description provided for @weeklyReportHint.
  ///
  /// In ar, this message translates to:
  /// **'ملخص هادئ لقراءتك وحفظك في سبعة أيام'**
  String get weeklyReportHint;

  /// No description provided for @weeklyRange.
  ///
  /// In ar, this message translates to:
  /// **'{from} – {to}'**
  String weeklyRange(String from, String to);

  /// No description provided for @weeklyThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'آخر سبعة أيام'**
  String get weeklyThisWeek;

  /// No description provided for @weeklyPrevious.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع السابق'**
  String get weeklyPrevious;

  /// No description provided for @weeklyNext.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع التالي'**
  String get weeklyNext;

  /// No description provided for @weeklyNoteFresh.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع جديد وبداية جديدة. صفحة واحدة تكفي لتبدأ.'**
  String get weeklyNoteFresh;

  /// No description provided for @weeklyNoteSome.
  ///
  /// In ar, this message translates to:
  /// **'بارك الله في وقتك. كل صفحة تقرؤها خير.'**
  String get weeklyNoteSome;

  /// No description provided for @weeklyMissedDays.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{يوم واحد بلا ورد هذا الأسبوع} =2{يومان بلا ورد هذا الأسبوع} few{{count} أيام بلا ورد هذا الأسبوع} many{{count} يومًا بلا ورد هذا الأسبوع} other{{count} يوم بلا ورد هذا الأسبوع}}'**
  String weeklyMissedDays(int n, String count);

  /// No description provided for @weeklyNoteMost.
  ///
  /// In ar, this message translates to:
  /// **'ما شاء الله، كان القرآن رفيقك في أكثر أيام هذا الأسبوع.'**
  String get weeklyNoteMost;

  /// No description provided for @weeklyDailyChart.
  ///
  /// In ar, this message translates to:
  /// **'دقائق القراءة والاستماع في كل يوم'**
  String get weeklyDailyChart;

  /// No description provided for @weeklyDayMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{day}: {minutes} دقيقة'**
  String weeklyDayMinutes(String day, String minutes);

  /// No description provided for @weeklyActiveDays.
  ///
  /// In ar, this message translates to:
  /// **'أيام فيها قراءة أو ذكر'**
  String get weeklyActiveDays;

  /// No description provided for @weeklyRecitations.
  ///
  /// In ar, this message translates to:
  /// **'جلسات التسميع'**
  String get weeklyRecitations;

  /// No description provided for @weeklyVersesRecited.
  ///
  /// In ar, this message translates to:
  /// **'آيات سمّعتها'**
  String get weeklyVersesRecited;

  /// No description provided for @weeklyTasbih.
  ///
  /// In ar, this message translates to:
  /// **'التسبيحات'**
  String get weeklyTasbih;

  /// No description provided for @weeklyKhatmas.
  ///
  /// In ar, this message translates to:
  /// **'الختمات'**
  String get weeklyKhatmas;

  /// No description provided for @weeklyKhatmaProgress.
  ///
  /// In ar, this message translates to:
  /// **'{percent}٪ من الختمة'**
  String weeklyKhatmaProgress(String percent);

  /// No description provided for @weeklyKhatmaGained.
  ///
  /// In ar, this message translates to:
  /// **'قرأت {percent}٪ منها هذا الأسبوع'**
  String weeklyKhatmaGained(String percent);

  /// No description provided for @weeklyEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسجَّل شيء في هذه الأيام، ولا بأس. ستظهر هنا قراءتك واستماعك وتسميعك تلقائيًا.'**
  String get weeklyEmptyBody;

  /// No description provided for @weeklyReminderToggle.
  ///
  /// In ar, this message translates to:
  /// **'تذكير أسبوعي بالتقرير'**
  String get weeklyReminderToggle;

  /// No description provided for @weeklyReminderHint.
  ///
  /// In ar, this message translates to:
  /// **'إشعار على هذا الجهاز في اليوم والوقت اللذين تختارهما'**
  String get weeklyReminderHint;

  /// No description provided for @weeklyReminderWhen.
  ///
  /// In ar, this message translates to:
  /// **'يوم التذكير ووقته'**
  String get weeklyReminderWhen;

  /// No description provided for @weeklyReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقريرك الأسبوعي جاهز'**
  String get weeklyReminderTitle;

  /// No description provided for @weeklyReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'ألقِ نظرة هادئة على أسبوعك مع القرآن.'**
  String get weeklyReminderBody;

  /// No description provided for @weeklyReminderChannel.
  ///
  /// In ar, this message translates to:
  /// **'التقرير الأسبوعي'**
  String get weeklyReminderChannel;

  /// No description provided for @kahfReminderToggle.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الجمعة بسورة الكهف'**
  String get kahfReminderToggle;

  /// No description provided for @kahfReminderHint.
  ///
  /// In ar, this message translates to:
  /// **'إشعار على هذا الجهاز صباح كل جمعة يفتح سورة الكهف'**
  String get kahfReminderHint;

  /// No description provided for @kahfReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'تذكير: سورة الكهف'**
  String get kahfReminderTitle;

  /// No description provided for @kahfReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لفتح السورة.'**
  String get kahfReminderBody;

  /// No description provided for @kahfReminderChannel.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الجمعة'**
  String get kahfReminderChannel;

  /// No description provided for @liveActivityVerse.
  ///
  /// In ar, this message translates to:
  /// **'الآية {number}'**
  String liveActivityVerse(String number);

  /// No description provided for @liveActivityPlay.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل'**
  String get liveActivityPlay;

  /// No description provided for @liveActivityPreviousVerse.
  ///
  /// In ar, this message translates to:
  /// **'الآية السابقة'**
  String get liveActivityPreviousVerse;

  /// No description provided for @liveActivityNextVerse.
  ///
  /// In ar, this message translates to:
  /// **'الآية التالية'**
  String get liveActivityNextVerse;

  /// No description provided for @syncTitle.
  ///
  /// In ar, this message translates to:
  /// **'المزامنة'**
  String get syncTitle;

  /// No description provided for @syncHint.
  ///
  /// In ar, this message translates to:
  /// **'بين أجهزتك عبر iCloud أو Google Drive، دون حساب في تبيان'**
  String get syncHint;

  /// No description provided for @syncSwitch.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة بين أجهزتي'**
  String get syncSwitch;

  /// No description provided for @syncViaICloud.
  ///
  /// In ar, this message translates to:
  /// **'عبر حسابك في iCloud'**
  String get syncViaICloud;

  /// No description provided for @syncViaDrive.
  ///
  /// In ar, this message translates to:
  /// **'عبر حسابك في Google Drive، في مجلد خاص بالتطبيق لا يظهر بين ملفاتك'**
  String get syncViaDrive;

  /// No description provided for @syncWhat.
  ///
  /// In ar, this message translates to:
  /// **'يُزامَن: الفواصل والعلامات، والختمات وتقدمها، والمسبحة، وسجل الحفظ، والمواقيت والأذان والقبلة، والأذكار وتقدمها، والاقتراحات، وسجل البحث، وإعدادات المظهر والقراءة والتلاوة والتفسير والرئيسية، وأسماء ما نزّلته على أجهزتك. لا تُزامَن ملفات التنزيل نفسها ولا إعدادات الجهاز الخاصة (اللغة والنافذة وتقارير الأعطال).'**
  String get syncWhat;

  /// No description provided for @syncPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'تبقى البيانات في حسابك أنت، ولا يصل إليها تبيان. وتعمل دون اتصال، وتُزامَن عند عودة الاتصال.'**
  String get syncPrivacy;

  /// No description provided for @syncNow.
  ///
  /// In ar, this message translates to:
  /// **'زامن الآن'**
  String get syncNow;

  /// No description provided for @syncLast.
  ///
  /// In ar, this message translates to:
  /// **'آخر مزامنة: {time}'**
  String syncLast(String time);

  /// No description provided for @syncNever.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم المزامنة بعد'**
  String get syncNever;

  /// No description provided for @syncRunning.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ المزامنة…'**
  String get syncRunning;

  /// No description provided for @syncFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت المزامنة، وستُعاد المحاولة تلقائيًا.'**
  String get syncFailed;

  /// No description provided for @syncNotInBuild.
  ///
  /// In ar, this message translates to:
  /// **'غير متاحة في هذه النسخة'**
  String get syncNotInBuild;

  /// No description provided for @syncNoAccountICloud.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول إلى iCloud في إعدادات الجهاز وفعّل iCloud Drive لهذا التطبيق.'**
  String get syncNoAccountICloud;

  /// No description provided for @syncNoAccountDrive.
  ///
  /// In ar, this message translates to:
  /// **'اختر حساب Google لتفعيل المزامنة.'**
  String get syncNoAccountDrive;

  /// No description provided for @syncUnsupported.
  ///
  /// In ar, this message translates to:
  /// **'المزامنة غير متاحة على هذا الجهاز.'**
  String get syncUnsupported;

  /// No description provided for @syncNoGoogleServices.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج مزامنة Google Drive إلى خدمات Google Play، وهي غير متوفرة على هذا الجهاز. لنقل بياناتك استخدم «النسخ الاحتياطي» في الإعدادات.'**
  String get syncNoGoogleServices;

  /// No description provided for @syncDeleteCloud.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف المزامنة وحذف بيانات السحابة'**
  String get syncDeleteCloud;

  /// No description provided for @syncDeleteConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف بيانات المزامنة من السحابة؟'**
  String get syncDeleteConfirmTitle;

  /// No description provided for @syncDeleteConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'تتوقف المزامنة ويُحذف ما رفعته أجهزتك إلى السحابة. تبقى بياناتك على هذا الجهاز كما هي. وإن بقيت المزامنة مفعّلة على جهاز آخر رفع بياناته من جديد.'**
  String get syncDeleteConfirmBody;

  /// No description provided for @syncDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذفت بيانات المزامنة من السحابة.'**
  String get syncDeleted;

  /// No description provided for @syncDeleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الوصول إلى السحابة، فلم يُحذف شيء.'**
  String get syncDeleteFailed;

  /// No description provided for @syncSignInCancelled.
  ///
  /// In ar, this message translates to:
  /// **'لم يكتمل تسجيل الدخول إلى Google، فبقيت المزامنة متوقفة.'**
  String get syncSignInCancelled;

  /// No description provided for @syncSignInFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تسجيل الدخول إلى Google، فبقيت المزامنة متوقفة. السبب: {reason}'**
  String syncSignInFailed(String reason);

  /// No description provided for @syncUseDrive.
  ///
  /// In ar, this message translates to:
  /// **'استخدام Google Drive بدلًا من iCloud'**
  String get syncUseDrive;

  /// No description provided for @syncUseICloud.
  ///
  /// In ar, this message translates to:
  /// **'استخدام iCloud بدلًا من Google Drive'**
  String get syncUseICloud;

  /// No description provided for @syncConnectFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بـ{name}، فلم يتغيّر المزوّد.'**
  String syncConnectFailed(String name);

  /// No description provided for @syncSwitchTitle.
  ///
  /// In ar, this message translates to:
  /// **'تبديل المزوّد إلى {name}؟'**
  String syncSwitchTitle(String name);

  /// No description provided for @syncSwitchBody.
  ///
  /// In ar, this message translates to:
  /// **'{from} فيه {fromDevices} من ملفات الأجهزة، و{to} فيه {toDevices}. لن يُحذف شيء من أي منهما: تبقى نسخة كل سحابة كما هي، وهذا الجهاز يرفع بياناته إلى {to} من جديد.'**
  String syncSwitchBody(String from, int fromDevices, String to, int toDevices);

  /// No description provided for @syncSwitchConfirm.
  ///
  /// In ar, this message translates to:
  /// **'بدّل المزوّد'**
  String get syncSwitchConfirm;

  /// No description provided for @syncSwitched.
  ///
  /// In ar, this message translates to:
  /// **'تم التبديل إلى {name} ومزامنة بياناتك معه.'**
  String syncSwitched(String name);

  /// No description provided for @downloadsFromDevicesTitle.
  ///
  /// In ar, this message translates to:
  /// **'منزَّل على أجهزتك الأخرى'**
  String get downloadsFromDevicesTitle;

  /// No description provided for @downloadsFromDevicesHint.
  ///
  /// In ar, this message translates to:
  /// **'عناصر نزّلتها على جهاز آخر بـ «المزامنة». نزّلها هنا لتعمل بلا إنترنت.'**
  String get downloadsFromDevicesHint;

  /// No description provided for @downloadsFromDevicesDownload.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل'**
  String get downloadsFromDevicesDownload;

  /// No description provided for @downloadsReciterHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على اسم القارئ لعرض سورِه وتحميلها منفردة بدلًا من تحميل المصحف كاملًا.'**
  String get downloadsReciterHint;

  /// No description provided for @downloadsFromDevicesNotice.
  ///
  /// In ar, this message translates to:
  /// **'عندك عناصر منزّلة على أجهزتك الأخرى؛ تجدها في مركز التنزيلات لتنزيلها هنا.'**
  String get downloadsFromDevicesNotice;

  /// No description provided for @shareVerseVideo.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة كمقطع فيديو'**
  String get shareVerseVideo;

  /// No description provided for @shareVideoTitle.
  ///
  /// In ar, this message translates to:
  /// **'مقطع فيديو للتلاوة'**
  String get shareVideoTitle;

  /// No description provided for @shareVideoFrom.
  ///
  /// In ar, this message translates to:
  /// **'من الآية'**
  String get shareVideoFrom;

  /// No description provided for @shareVideoTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى الآية'**
  String get shareVideoTo;

  /// No description provided for @shareVideoReciter.
  ///
  /// In ar, this message translates to:
  /// **'القارئ'**
  String get shareVideoReciter;

  /// No description provided for @shareVideoLength.
  ///
  /// In ar, this message translates to:
  /// **'مدة المقطع نحو {seconds} ثانية'**
  String shareVideoLength(String seconds);

  /// No description provided for @shareVideoTooLong.
  ///
  /// In ar, this message translates to:
  /// **'المقطع أطول من {max} ثانية، اختر آيات أقل.'**
  String shareVideoTooLong(String max);

  /// No description provided for @shareVideoWordsNote.
  ///
  /// In ar, this message translates to:
  /// **'تُضاء الكلمة المتلوة كلمةً كلمة.'**
  String get shareVideoWordsNote;

  /// No description provided for @shareVideoAyahNote.
  ///
  /// In ar, this message translates to:
  /// **'لا توقيت كلمات لهذا القارئ، فتُضاء الآية كلها.'**
  String get shareVideoAyahNote;

  /// No description provided for @shareVideoNoTimings.
  ///
  /// In ar, this message translates to:
  /// **'لا توقيت آيات لهذا القارئ في هذه السورة، فلا يمكن صنع مقطع بتلاوته.'**
  String get shareVideoNoTimings;

  /// No description provided for @shareVideoRiwaya.
  ///
  /// In ar, this message translates to:
  /// **'مقاطع الفيديو متاحة الآن لرواية حفص فقط.'**
  String get shareVideoRiwaya;

  /// No description provided for @shareVideoMake.
  ///
  /// In ar, this message translates to:
  /// **'اصنع المقطع'**
  String get shareVideoMake;

  /// No description provided for @shareVideoAudio.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحميل التلاوة…'**
  String get shareVideoAudio;

  /// No description provided for @shareVideoRendering.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ صنع المقطع… {percent}٪'**
  String shareVideoRendering(String percent);

  /// No description provided for @shareVideoSaving.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ حفظ المقطع…'**
  String get shareVideoSaving;

  /// No description provided for @shareVideoReady.
  ///
  /// In ar, this message translates to:
  /// **'المقطع جاهز'**
  String get shareVideoReady;

  /// No description provided for @shareVideoShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة المقطع'**
  String get shareVideoShare;

  /// No description provided for @shareVideoFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر صنع المقطع'**
  String get shareVideoFailed;

  /// No description provided for @shareVideoOffline.
  ///
  /// In ar, this message translates to:
  /// **'التلاوة غير محمّلة على الجهاز ولا اتصال بالإنترنت.'**
  String get shareVideoOffline;

  /// No description provided for @shareVideoUnsupported.
  ///
  /// In ar, this message translates to:
  /// **'صنع مقاطع الفيديو غير متاح على هذا الجهاز.'**
  String get shareVideoUnsupported;

  /// No description provided for @reelHeading.
  ///
  /// In ar, this message translates to:
  /// **'من القرآن الكريم'**
  String get reelHeading;

  /// No description provided for @reelVoice.
  ///
  /// In ar, this message translates to:
  /// **'بصوت الشيخ {name}'**
  String reelVoice(String name);

  /// No description provided for @reelCredit.
  ///
  /// In ar, this message translates to:
  /// **'تلاوة الشيخ {name} · {source}'**
  String reelCredit(String name, String source);

  /// No description provided for @reelJoin.
  ///
  /// In ar, this message translates to:
  /// **'حمّل التطبيق الآن'**
  String get reelJoin;

  /// No description provided for @reelVerse.
  ///
  /// In ar, this message translates to:
  /// **'الآية {n}'**
  String reelVerse(String n);

  /// No description provided for @reelVerses.
  ///
  /// In ar, this message translates to:
  /// **'الآيات {from} إلى {to}'**
  String reelVerses(String from, String to);

  /// No description provided for @tabFawasil.
  ///
  /// In ar, this message translates to:
  /// **'الفواصل'**
  String get tabFawasil;

  /// No description provided for @fasilMoveTo.
  ///
  /// In ar, this message translates to:
  /// **'انقل إلى…'**
  String get fasilMoveTo;

  /// No description provided for @fasilMoveTitle.
  ///
  /// In ar, this message translates to:
  /// **'انقل «{name}» إلى'**
  String fasilMoveTitle(String name);

  /// No description provided for @fasilMoveBySurah.
  ///
  /// In ar, this message translates to:
  /// **'سورة وآية'**
  String get fasilMoveBySurah;

  /// No description provided for @fasilMoveByPage.
  ///
  /// In ar, this message translates to:
  /// **'رقم الصفحة'**
  String get fasilMoveByPage;

  /// No description provided for @fasilMoveCurrent.
  ///
  /// In ar, this message translates to:
  /// **'موضع القراءة الحالي'**
  String get fasilMoveCurrent;

  /// No description provided for @fasilSurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get fasilSurah;

  /// No description provided for @fasilAyah.
  ///
  /// In ar, this message translates to:
  /// **'الآية'**
  String get fasilAyah;

  /// No description provided for @fasilPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة'**
  String get fasilPage;

  /// No description provided for @fasilMove.
  ///
  /// In ar, this message translates to:
  /// **'انقل'**
  String get fasilMove;

  /// No description provided for @fasilMoved.
  ///
  /// In ar, this message translates to:
  /// **'نُقلت الفاصلة'**
  String get fasilMoved;

  /// No description provided for @fasilRenameAction.
  ///
  /// In ar, this message translates to:
  /// **'أعد التسمية'**
  String get fasilRenameAction;

  /// No description provided for @fasilChangeStyle.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الشكل والخامة واللون'**
  String get fasilChangeStyle;

  /// No description provided for @fasilStyleTitle.
  ///
  /// In ar, this message translates to:
  /// **'مظهر «{name}»'**
  String fasilStyleTitle(String name);

  /// No description provided for @fasilFollowDefault.
  ///
  /// In ar, this message translates to:
  /// **'اتبع الإعداد الافتراضي'**
  String get fasilFollowDefault;

  /// No description provided for @fasilDefaultOption.
  ///
  /// In ar, this message translates to:
  /// **'الافتراضي'**
  String get fasilDefaultOption;

  /// No description provided for @fasilLimitTitle.
  ///
  /// In ar, this message translates to:
  /// **'بلغت الحدّ الأقصى: {max} فواصل، منها العلامات الثابتة'**
  String fasilLimitTitle(int max);

  /// No description provided for @fasilLimitHint.
  ///
  /// In ar, this message translates to:
  /// **'تُحسب العلامات الثابتة التي وضعتها (قراءة، مراجعة، حفظ، تدبر) ضمن الحدّ. انقل إحدى فواصلك إلى هذا الموضع، أو احذف واحدة لتضيف فاصلة جديدة.'**
  String get fasilLimitHint;

  /// No description provided for @fasilLimitOver.
  ///
  /// In ar, this message translates to:
  /// **'لديك {count} فواصل وُضعت قبل تحديد الحدّ، وهي محفوظة كلها. لتضيف فاصلة جديدة احذف حتى يبقى {keep} أو أقل.'**
  String fasilLimitOver(int count, int keep);

  /// No description provided for @fasilMoveHereShort.
  ///
  /// In ar, this message translates to:
  /// **'انقلها إلى هنا'**
  String get fasilMoveHereShort;

  /// No description provided for @fasilReorderHint.
  ///
  /// In ar, this message translates to:
  /// **'اسحب الفاصلة لترتيبها كما تظهر على حافة الصفحة.'**
  String get fasilReorderHint;

  /// No description provided for @fasilItemLabel.
  ///
  /// In ar, this message translates to:
  /// **'فاصلة {name}، {surah} الآية {ayah}، الصفحة {page}'**
  String fasilItemLabel(String name, String surah, String ayah, String page);

  /// No description provided for @fasilInvalidPlace.
  ///
  /// In ar, this message translates to:
  /// **'موضع غير صحيح'**
  String get fasilInvalidPlace;

  /// No description provided for @fasilCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} من {max}'**
  String fasilCount(int count, int max);

  /// No description provided for @fasilMoveUp.
  ///
  /// In ar, this message translates to:
  /// **'قدّمها'**
  String get fasilMoveUp;

  /// No description provided for @fasilMoveDown.
  ///
  /// In ar, this message translates to:
  /// **'أخّرها'**
  String get fasilMoveDown;

  /// No description provided for @whatsNewIntro.
  ///
  /// In ar, this message translates to:
  /// **'ما أضفناه وحسّنّاه في التحديثات الأخيرة.'**
  String get whatsNewIntro;

  /// No description provided for @whatsNewTry.
  ///
  /// In ar, this message translates to:
  /// **'جرّبها'**
  String get whatsNewTry;

  /// No description provided for @wn220RecitePrint.
  ///
  /// In ar, this message translates to:
  /// **'طباعة صفحة التسميع'**
  String get wn220RecitePrint;

  /// No description provided for @wn220RecitePrintBody.
  ///
  /// In ar, this message translates to:
  /// **'اطبع الصفحة المفتوحة مباشرةً من وضع التسميع، مع أسطر للكتابة أو من دونها حسب اختيارك.'**
  String get wn220RecitePrintBody;

  /// No description provided for @wn220WritingLines.
  ///
  /// In ar, this message translates to:
  /// **'أسطر كتابة أوضح'**
  String get wn220WritingLines;

  /// No description provided for @wn220WritingLinesBody.
  ///
  /// In ar, this message translates to:
  /// **'تحسّن انتظام الأسطر حول فواصل الآيات، وطباعة الحروف في الصفحات ذات النص الباهت.'**
  String get wn220WritingLinesBody;

  /// No description provided for @wn220ReciterPortraits.
  ///
  /// In ar, this message translates to:
  /// **'صور القرّاء'**
  String get wn220ReciterPortraits;

  /// No description provided for @wn220ReciterPortraitsBody.
  ///
  /// In ar, this message translates to:
  /// **'تظهر صورتا الشيخ أحمد نعينع والشيخ محمود عبد الحكم في قوائم القرّاء.'**
  String get wn220ReciterPortraitsBody;

  /// No description provided for @wn210RiwayatTitle.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{رواية جديدة} two{روايتان جديدتان} other{روايات جديدة}}'**
  String wn210RiwayatTitle(int count);

  /// No description provided for @wn210RiwayatBody.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{مصحف رواية {names} متاح الآن في التطبيق. نزّله واختره من قائمة المصاحف.} two{مصحفا روايتي {names} متاحان الآن في التطبيق. نزّلهما واخترهما من قائمة المصاحف.} other{مصاحف روايات {names} متاحة الآن في التطبيق. نزّل ما تريده منها واختره من قائمة المصاحف.}}'**
  String wn210RiwayatBody(int count, String names);

  /// No description provided for @wn210RiwayaSusi.
  ///
  /// In ar, this message translates to:
  /// **'السوسي عن أبي عمرو'**
  String get wn210RiwayaSusi;

  /// No description provided for @wn210RiwayaBazzi.
  ///
  /// In ar, this message translates to:
  /// **'البزي عن ابن كثير'**
  String get wn210RiwayaBazzi;

  /// No description provided for @wn210RiwayaQunbul.
  ///
  /// In ar, this message translates to:
  /// **'قنبل عن ابن كثير'**
  String get wn210RiwayaQunbul;

  /// No description provided for @wn210RiwayaBazziQunbul.
  ///
  /// In ar, this message translates to:
  /// **'البزي وقنبل عن ابن كثير'**
  String get wn210RiwayaBazziQunbul;

  /// No description provided for @wn210RiwayaKhalaf.
  ///
  /// In ar, this message translates to:
  /// **'خلف عن حمزة'**
  String get wn210RiwayaKhalaf;

  /// No description provided for @wn210RiwayaHisham.
  ///
  /// In ar, this message translates to:
  /// **'هشام عن ابن عامر'**
  String get wn210RiwayaHisham;

  /// No description provided for @wn210RecitersTitle.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{قارئ جديد} two{قارئان جديدان} other{قرّاء جدد}}'**
  String wn210RecitersTitle(int count);

  /// No description provided for @wn210RecitersBody.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{تلاوة مرتلة جديدة برواية حفص عن عاصم.} two{تلاوتان مرتلتان جديدتان برواية حفص عن عاصم.} other{تلاوات مرتلة جديدة برواية حفص عن عاصم.}}'**
  String wn210RecitersBody(int count);

  /// No description provided for @wn210RecitersSheikh.
  ///
  /// In ar, this message translates to:
  /// **'الشيخ {name}'**
  String wn210RecitersSheikh(String name);

  /// No description provided for @wn210RecitersListen.
  ///
  /// In ar, this message translates to:
  /// **'استمع الآن'**
  String get wn210RecitersListen;

  /// No description provided for @wn210Hidden.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كامل عند الحفظ'**
  String get wn210Hidden;

  /// No description provided for @wn210HiddenBody.
  ///
  /// In ar, this message translates to:
  /// **'عند الحفظ بإخفاء الكلمات لا يبقى من الكلمة المخفية أي أثر على الصفحة، في كل المصاحف.'**
  String get wn210HiddenBody;

  /// No description provided for @wn210Writing.
  ///
  /// In ar, this message translates to:
  /// **'أسطر للكتابة ونص باهت'**
  String get wn210Writing;

  /// No description provided for @wn210WritingBody.
  ///
  /// In ar, this message translates to:
  /// **'في أوضاع الإخفاء: أسطر مكان الكلمات المخفية، أو نص باهت جدًا تكتب فوقه.'**
  String get wn210WritingBody;

  /// No description provided for @wn210Print.
  ///
  /// In ar, this message translates to:
  /// **'الطباعة وملفات PDF'**
  String get wn210Print;

  /// No description provided for @wn210PrintBody.
  ///
  /// In ar, this message translates to:
  /// **'اطبع صفحة أو سورة أو جزءًا أو حزبًا، أو احفظها في ملف PDF.'**
  String get wn210PrintBody;

  /// No description provided for @wn210Hold.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة السورة والجزء والحزب'**
  String get wn210Hold;

  /// No description provided for @wn210Tajweed.
  ///
  /// In ar, this message translates to:
  /// **'أحكام التجويد في خدمات الآية'**
  String get wn210Tajweed;

  /// No description provided for @wn210TajweedBody.
  ///
  /// In ar, this message translates to:
  /// **'حدّد آية في مصاحف حفص لترى أحكامها بألوانها، واضغط عليها لتعرف كلمات كل حكم.'**
  String get wn210TajweedBody;

  /// No description provided for @verseTajweedCard.
  ///
  /// In ar, this message translates to:
  /// **'أحكام التجويد في الآية'**
  String get verseTajweedCard;

  /// No description provided for @verseTajweedTitle.
  ///
  /// In ar, this message translates to:
  /// **'أحكام التجويد'**
  String get verseTajweedTitle;

  /// No description provided for @verseTajweedError.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت قراءة أحكام هذه الآية.'**
  String get verseTajweedError;

  /// No description provided for @wn210SearchServices.
  ///
  /// In ar, this message translates to:
  /// **'خدمات الآية من نتائج البحث'**
  String get wn210SearchServices;

  /// No description provided for @wn210SearchServicesBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطولًا على أي نتيجة لتفتح خدمات الآية دون أن تغادر البحث.'**
  String get wn210SearchServicesBody;

  /// No description provided for @searchOpenVerseServices.
  ///
  /// In ar, this message translates to:
  /// **'فتح خدمات الآية'**
  String get searchOpenVerseServices;

  /// No description provided for @searchServicesUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحديد الآية في المصحف الحالي.'**
  String get searchServicesUnavailable;

  /// No description provided for @wn210HoldBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مطولًا على اسم السورة أو الجزء أو الحزب لمشاركته أو طباعته.'**
  String get wn210HoldBody;

  /// No description provided for @wn210Irab.
  ///
  /// In ar, this message translates to:
  /// **'الإعراب والصرف'**
  String get wn210Irab;

  /// No description provided for @wn210IrabBody.
  ///
  /// In ar, this message translates to:
  /// **'تعرض شاشة الكلمة الآن إعرابها وصرفها.'**
  String get wn210IrabBody;

  /// No description provided for @wn210Khatmas.
  ///
  /// In ar, this message translates to:
  /// **'أكثر من ختمة معًا'**
  String get wn210Khatmas;

  /// No description provided for @wn210KhatmasBody.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ أكثر من ختمة، وتابعها كلها في وقت واحد.'**
  String get wn210KhatmasBody;

  /// No description provided for @wn210Cumulative.
  ///
  /// In ar, this message translates to:
  /// **'تكرار تراكمي للحفظ'**
  String get wn210Cumulative;

  /// No description provided for @wn210CumulativeBody.
  ///
  /// In ar, this message translates to:
  /// **'تُضاف إلى التكرار آية بعد آية، ويُعاد معها ما سبقها.'**
  String get wn210CumulativeBody;

  /// No description provided for @wn210AutoScroll.
  ///
  /// In ar, this message translates to:
  /// **'التمرير التلقائي والهاتف بالعرض'**
  String get wn210AutoScroll;

  /// No description provided for @wn210AutoScrollBody.
  ///
  /// In ar, this message translates to:
  /// **'صارت الصفحة بعرض الشاشة وبخط واضح، بعد أن كان الخط يصغر جدًا. وإن أدرت الهاتف أثناء التمرير بقيت في موضعك.'**
  String get wn210AutoScrollBody;

  /// No description provided for @wn205Quarter.
  ///
  /// In ar, this message translates to:
  /// **'ربع الحزب أعلى الصفحة'**
  String get wn205Quarter;

  /// No description provided for @wn205QuarterBody.
  ///
  /// In ar, this message translates to:
  /// **'يظهر أعلى صفحة المصحف رقم الحزب والربع الذي تقرأ فيه، في كل المصاحف.'**
  String get wn205QuarterBody;

  /// No description provided for @wn205Place.
  ///
  /// In ar, this message translates to:
  /// **'موضع قراءتك محفوظ'**
  String get wn205Place;

  /// No description provided for @wn205PlaceBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يغيّره البحث ولا الفهرس ولا الروابط. وبعد أي انتقال يظهر شريط فيه «ارجع لموضعي» و«تابع من هنا».'**
  String get wn205PlaceBody;

  /// No description provided for @wn205Services.
  ///
  /// In ar, this message translates to:
  /// **'خدمات الآية أقصر وأوضح'**
  String get wn205Services;

  /// No description provided for @wn205ServicesBody.
  ///
  /// In ar, this message translates to:
  /// **'الأهم أولًا في أزرار متجاورة، ثم الفواصل، والباقي في «المزيد» و«مشاركة».'**
  String get wn205ServicesBody;

  /// No description provided for @wn205Glow.
  ///
  /// In ar, this message translates to:
  /// **'إطار ذهبي حول الآية'**
  String get wn205Glow;

  /// No description provided for @wn205GlowBody.
  ///
  /// In ar, this message translates to:
  /// **'الآية التي تصل إليها من البحث أو من رابط أو فاصل يحيط بها إطار ذهبي، ويزول بأول لمسة.'**
  String get wn205GlowBody;

  /// No description provided for @wn205Zoom.
  ///
  /// In ar, this message translates to:
  /// **'أزرار تكبير الصفحة'**
  String get wn205Zoom;

  /// No description provided for @wn205ZoomBody.
  ///
  /// In ar, this message translates to:
  /// **'صارت زجاجية شفافة، ويمكن إخفاؤها من «القراءة» في الإعدادات.'**
  String get wn205ZoomBody;

  /// No description provided for @wn205ZoomBodyMac.
  ///
  /// In ar, this message translates to:
  /// **'صارت زجاجية شفافة، ويمكن إخفاؤها من «القراءة» في الإعدادات. والاختصارات: ⌘ مع + أو − أو 0، و⌘ مع W لإغلاق النافذة.'**
  String get wn205ZoomBodyMac;

  /// No description provided for @wn205ZoomBodyCtrl.
  ///
  /// In ar, this message translates to:
  /// **'صارت زجاجية شفافة، ويمكن إخفاؤها من «القراءة» في الإعدادات. والاختصارات: Ctrl مع + أو − أو 0.'**
  String get wn205ZoomBodyCtrl;

  /// No description provided for @wn205Fixes.
  ///
  /// In ar, this message translates to:
  /// **'إصلاحات وتحسينات'**
  String get wn205Fixes;

  /// No description provided for @wn205FixesBody.
  ///
  /// In ar, this message translates to:
  /// **'يكتمل تحميل السور كلها بعد مغادرة الشاشة، وصار الانتقال إلى صفحة أكثر ثباتًا، والرجوع من نتيجة البحث يعيدك إلى النتائج.'**
  String get wn205FixesBody;

  /// No description provided for @wn222Salawat.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الصلاة على النبي بتصميم جديد'**
  String get wn222Salawat;

  /// No description provided for @wn222SalawatBody.
  ///
  /// In ar, this message translates to:
  /// **'شاشة جديدة لتذكير الصلاة على النبي: مشهد المسجد، وصورة الشيخ المختار، وشريط تقدّم للمقطع، وتكرار لا يقل عن ١٥ دقيقة، وإغلاق تلقائي عند انتهاء المقطع، وإشعار هادئ لا يظهر فوق الشاشة.'**
  String get wn222SalawatBody;

  /// No description provided for @wn222WordTiming.
  ///
  /// In ar, this message translates to:
  /// **'توقيت الكلمات لثلاثة قرّاء'**
  String get wn222WordTiming;

  /// No description provided for @wn222WordTimingBody.
  ///
  /// In ar, this message translates to:
  /// **'توقيت الكلمات للشيخ عبد الباسط عبد الصمد برواية ورش عن نافع، والشيخ نورين محمد صديق برواية الدوري عن أبي عمرو، والشيخ علي الحذيفي برواية شعبة عن عاصم، مع تظليل الكلمات المتزامن في الآيات التي يتوفر توقيتها.'**
  String get wn222WordTimingBody;

  /// No description provided for @wn222Fixes.
  ///
  /// In ar, this message translates to:
  /// **'إصلاحات وتحسينات'**
  String get wn222Fixes;

  /// No description provided for @wn222FixesBody.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل «نعم، صليت» من الإشعار يُسجَّل فورًا ويلغي سؤاله، وتسجيل الصلاة من التطبيق يُخفي الإشعار فورًا. وفي شاشة الأذان: إشعار هادئ لا يظهر فوق الشاشة، ومفتاح الكتم في الشاشة يتبع أزرار الصوت.'**
  String get wn222FixesBody;

  /// No description provided for @wn220WordTiming.
  ///
  /// In ar, this message translates to:
  /// **'تظليل الكلمات في ورش والدوري'**
  String get wn220WordTiming;

  /// No description provided for @wn220WordTimingBody.
  ///
  /// In ar, this message translates to:
  /// **'تابع تلاوة الشيخ محمود خليل الحصري بروايتَي الدوري عن أبي عمرو وورش عن نافع، وتلاوة الشيخ ياسين الجزائري برواية ورش عن نافع، مع تظليل الكلمات المتزامن في الآيات التي يتوفر توقيتها.'**
  String get wn220WordTimingBody;

  /// No description provided for @wn220Prayer.
  ///
  /// In ar, this message translates to:
  /// **'تغطية أطول للأذان ومواقيت الصلاة'**
  String get wn220Prayer;

  /// No description provided for @wn220PrayerBody.
  ///
  /// In ar, this message translates to:
  /// **'يُجدول التطبيق تنبيهات الصلاة لمدة تصل إلى ١٢ يومًا، ويجهّز مواقيت ويدجت الصلاة القادمة لمدة ١٤ يومًا، مع مراعاة تغيّر التوقيت الصيفي. ويعرض إشعار الصلاة على النبي اسم القارئ المختار.'**
  String get wn220PrayerBody;

  /// No description provided for @wn220Widgets.
  ///
  /// In ar, this message translates to:
  /// **'معاينات الويدجت'**
  String get wn220Widgets;

  /// No description provided for @wn220WidgetsBody.
  ///
  /// In ar, this message translates to:
  /// **'معاينات مصوّرة لكل ويدجت ولكل مقاس متاح في معرض الويدجت.'**
  String get wn220WidgetsBody;

  /// No description provided for @wn220Sync.
  ///
  /// In ar, this message translates to:
  /// **'المزامنة بين أجهزتك'**
  String get wn220Sync;

  /// No description provided for @wn220SyncBody.
  ///
  /// In ar, this message translates to:
  /// **'إعداداتك ومصحفك وأذكارك ووِردك وسجل تحميلاتك تنتقل بين هاتفك وحاسوبك. تتعدد مزوّدات المزامنة، ولكل مزوّد معاينة قبل تبديلك إليه.'**
  String get wn220SyncBody;

  /// No description provided for @wn220Downloads.
  ///
  /// In ar, this message translates to:
  /// **'مركز تحميلات مطوّر'**
  String get wn220Downloads;

  /// No description provided for @wn220DownloadsBody.
  ///
  /// In ar, this message translates to:
  /// **'كل ما نزّلته أجهزتك الأخرى في بطاقة واحدة، مع زر «تحميل الكل» وتنزيل لكل عنصر، وتتحدث البطاقة وحدها عند انتهاء أي تحميل، ويأخذك الإشعار إلى المركز بضغطة.'**
  String get wn220DownloadsBody;

  /// No description provided for @wn220Names.
  ///
  /// In ar, this message translates to:
  /// **'اسم الملف في كل رسالة'**
  String get wn220Names;

  /// No description provided for @wn220NamesBody.
  ///
  /// In ar, this message translates to:
  /// **'رسالة اكتمال التحميل وقائمة التحميلات ورسائل المزامنة تعرض اسم الملف الحقيقي: السورة والقارئ، والأذان مع نسخة الفجر، والمصاحف والتفاسير والأذكار والأدوات.'**
  String get wn220NamesBody;

  /// No description provided for @wn220Surahs.
  ///
  /// In ar, this message translates to:
  /// **'نزّل السور التي تريدها وحدها'**
  String get wn220Surahs;

  /// No description provided for @wn220SurahsBody.
  ///
  /// In ar, this message translates to:
  /// **'في القراءات الصوتية اضغط على اسم القارئ ليعرض سوره وحده، ثم نزّل ما شئت منها بدلًا من تحميل المصحف كاملًا.'**
  String get wn220SurahsBody;

  /// No description provided for @wn220Percent.
  ///
  /// In ar, this message translates to:
  /// **'نسبة التحميل داخل الدائرة'**
  String get wn220Percent;

  /// No description provided for @wn220PercentBody.
  ///
  /// In ar, this message translates to:
  /// **'تظهر النسبة المئوية داخل دائرة التقدم لكل ملف أثناء تنزيله، حتى أثناء تشغيل السورة من شاشة الاستماع.'**
  String get wn220PercentBody;

  /// No description provided for @wn220Fixes.
  ///
  /// In ar, this message translates to:
  /// **'إصلاحات وتحسينات'**
  String get wn220Fixes;

  /// No description provided for @wn220FixesBody.
  ///
  /// In ar, this message translates to:
  /// **'صور الشيخين أحمد نعينع ومحمود عبد الحكم ظاهرة في مركز التحميلات وشاشة الاستماع، ورسالة انتهاء التحميل لا تتكرر عند كل تشغيل، وما هو موجود على جهازك لا يُعرض عليك مرة أخرى كأنه من جهاز آخر.'**
  String get wn220FixesBody;

  /// No description provided for @khatmaPlansLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الختمات. أعد المحاولة بعد قليل.'**
  String get khatmaPlansLoadFailed;

  /// No description provided for @fasilColorOption.
  ///
  /// In ar, this message translates to:
  /// **'اللون {n} من {count}'**
  String fasilColorOption(int n, int count);

  /// No description provided for @widgetListen.
  ///
  /// In ar, this message translates to:
  /// **'استمع'**
  String get widgetListen;

  /// No description provided for @widgetAyahWord.
  ///
  /// In ar, this message translates to:
  /// **'آية'**
  String get widgetAyahWord;

  /// No description provided for @widgetTimeLeft.
  ///
  /// In ar, this message translates to:
  /// **'حتى الأذان'**
  String get widgetTimeLeft;

  /// No description provided for @widgetPrayerIn.
  ///
  /// In ar, this message translates to:
  /// **'بعد'**
  String get widgetPrayerIn;

  /// No description provided for @widgetPrayerDescription.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة القادمة وعدّ تنازلي لأذانها'**
  String get widgetPrayerDescription;

  /// No description provided for @widgetTodayWird.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم'**
  String get widgetTodayWird;

  /// No description provided for @widgetStartWird.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الورد'**
  String get widgetStartWird;

  /// The khatma widget's day of the plan.
  ///
  /// In ar, this message translates to:
  /// **'اليوم {n} من {m}'**
  String widgetDayOf(String n, String m);

  /// No description provided for @widgetTileContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get widgetTileContinue;

  /// No description provided for @widgetTileListen.
  ///
  /// In ar, this message translates to:
  /// **'استماع'**
  String get widgetTileListen;

  /// No description provided for @widgetTileSearch.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get widgetTileSearch;

  /// No description provided for @widgetTileRead.
  ///
  /// In ar, this message translates to:
  /// **'قرأت الورد'**
  String get widgetTileRead;

  /// No description provided for @widgetTileDone.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get widgetTileDone;

  /// No description provided for @updateCheckTitle.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن تحديثات'**
  String get updateCheckTitle;

  /// No description provided for @updateChecking.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ البحث عن تحديث…'**
  String get updateChecking;

  /// No description provided for @updateUpToDate.
  ///
  /// In ar, this message translates to:
  /// **'لديك أحدث إصدار.'**
  String get updateUpToDate;

  /// No description provided for @updateDownloading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تنزيل الإصدار {version} {percent}'**
  String updateDownloading(String version, String percent);

  /// No description provided for @updateReady.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {version} جاهز للتثبيت.'**
  String updateReady(String version);

  /// No description provided for @updateRestart.
  ///
  /// In ar, this message translates to:
  /// **'أعد التشغيل للتحديث'**
  String get updateRestart;

  /// No description provided for @updateFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر البحث عن تحديث. حاول لاحقًا.'**
  String get updateFailed;

  /// No description provided for @storePrivacyTitle.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get storePrivacyTitle;

  /// No description provided for @storePrivacyBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يحتاج تبيان إلى حساب، ولا يجمع أي بيانات شخصية، وتبقى بياناتك على جهازك. يُرجى قراءة سياسة الخصوصية قبل المتابعة.'**
  String get storePrivacyBody;

  /// No description provided for @storePrivacyRead.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ سياسة الخصوصية'**
  String get storePrivacyRead;

  /// No description provided for @storePrivacyAccept.
  ///
  /// In ar, this message translates to:
  /// **'موافق'**
  String get storePrivacyAccept;

  /// No description provided for @storePrivacyExit.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get storePrivacyExit;

  /// No description provided for @tafsirCompare.
  ///
  /// In ar, this message translates to:
  /// **'قارن'**
  String get tafsirCompare;

  /// No description provided for @tafsirCompareHint.
  ///
  /// In ar, this message translates to:
  /// **'عرض كل النصوص المختارة معا'**
  String get tafsirCompareHint;

  /// No description provided for @tafsirChoices.
  ///
  /// In ar, this message translates to:
  /// **'التفاسير والترجمات'**
  String get tafsirChoices;

  /// No description provided for @tafsirReadMore.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ المزيد'**
  String get tafsirReadMore;

  /// No description provided for @tafsirShowLess.
  ///
  /// In ar, this message translates to:
  /// **'عرض أقل'**
  String get tafsirShowLess;

  /// No description provided for @tafsirGoToVerse.
  ///
  /// In ar, this message translates to:
  /// **'اذهب لآية'**
  String get tafsirGoToVerse;

  /// No description provided for @tafsirChooseTexts.
  ///
  /// In ar, this message translates to:
  /// **'اختار التفاسير'**
  String get tafsirChooseTexts;

  /// No description provided for @tafsirShareText.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة النص'**
  String get tafsirShareText;

  /// No description provided for @tafsirPlayVerse.
  ///
  /// In ar, this message translates to:
  /// **'استمع للآية'**
  String get tafsirPlayVerse;

  /// No description provided for @khatmaActGroup.
  ///
  /// In ar, this message translates to:
  /// **'جماعية'**
  String get khatmaActGroup;

  /// No description provided for @khatmaActReports.
  ///
  /// In ar, this message translates to:
  /// **'التقارير'**
  String get khatmaActReports;

  /// No description provided for @khatmaActJournal.
  ///
  /// In ar, this message translates to:
  /// **'التدبر'**
  String get khatmaActJournal;

  /// No description provided for @cellularDownloadsToggle.
  ///
  /// In ar, this message translates to:
  /// **'التحميل عبر بيانات الجوال'**
  String get cellularDownloadsToggle;

  /// No description provided for @cellularDownloadsHint.
  ///
  /// In ar, this message translates to:
  /// **'عند الإيقاف تنتظر التحميلات شبكة Wi‑Fi، ويسألك التطبيق قبل استخدام بيانات الجوال'**
  String get cellularDownloadsHint;

  /// No description provided for @cellularPausedTitle.
  ///
  /// In ar, this message translates to:
  /// **'التحميلات متوقفة: أنت على بيانات الجوال'**
  String get cellularPausedTitle;

  /// No description provided for @cellularPausedBody.
  ///
  /// In ar, this message translates to:
  /// **'تبقّى نحو {size} ميجا، وتكمل تلقائيًا عند الاتصال بشبكة Wi‑Fi.'**
  String cellularPausedBody(String size);

  /// No description provided for @cellularPausedBodyNoSize.
  ///
  /// In ar, this message translates to:
  /// **'تكمل تلقائيًا عند الاتصال بشبكة Wi‑Fi.'**
  String get cellularPausedBodyNoSize;

  /// No description provided for @offlinePausedTitle.
  ///
  /// In ar, this message translates to:
  /// **'التحميلات متوقفة: لا اتصال بالإنترنت'**
  String get offlinePausedTitle;

  /// No description provided for @offlinePausedBody.
  ///
  /// In ar, this message translates to:
  /// **'تكمل تلقائيًا عند عودة الاتصال.'**
  String get offlinePausedBody;

  /// No description provided for @cellularContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة عبر البيانات'**
  String get cellularContinue;

  /// No description provided for @cellularWait.
  ///
  /// In ar, this message translates to:
  /// **'انتظار Wi‑Fi'**
  String get cellularWait;

  /// No description provided for @prayerTimesTitle.
  ///
  /// In ar, this message translates to:
  /// **'مواقيت الصلاة'**
  String get prayerTimesTitle;

  /// No description provided for @prayerTileNote.
  ///
  /// In ar, this message translates to:
  /// **'المواقيت والأذان'**
  String get prayerTileNote;

  /// No description provided for @prayerFajr.
  ///
  /// In ar, this message translates to:
  /// **'الفجر'**
  String get prayerFajr;

  /// No description provided for @prayerShuruq.
  ///
  /// In ar, this message translates to:
  /// **'الشروق'**
  String get prayerShuruq;

  /// No description provided for @prayerDuha.
  ///
  /// In ar, this message translates to:
  /// **'الضحى'**
  String get prayerDuha;

  /// No description provided for @prayerDhuhr.
  ///
  /// In ar, this message translates to:
  /// **'الظهر'**
  String get prayerDhuhr;

  /// No description provided for @prayerJumuah.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get prayerJumuah;

  /// No description provided for @prayerAsr.
  ///
  /// In ar, this message translates to:
  /// **'العصر'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In ar, this message translates to:
  /// **'المغرب'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In ar, this message translates to:
  /// **'العشاء'**
  String get prayerIsha;

  /// No description provided for @timeAm.
  ///
  /// In ar, this message translates to:
  /// **'ص'**
  String get timeAm;

  /// No description provided for @timePm.
  ///
  /// In ar, this message translates to:
  /// **'م'**
  String get timePm;

  /// No description provided for @prayerAdhanNow.
  ///
  /// In ar, this message translates to:
  /// **'حان الآن موعد أذان {prayer}'**
  String prayerAdhanNow(String prayer);

  /// No description provided for @prayerTimeOf.
  ///
  /// In ar, this message translates to:
  /// **'حان وقت {prayer}'**
  String prayerTimeOf(String prayer);

  /// No description provided for @prayerIftarNow.
  ///
  /// In ar, this message translates to:
  /// **'حان موعد الإفطار: أذان المغرب'**
  String get prayerIftarNow;

  /// No description provided for @prayerBefore.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{بقيت دقيقة على أذان {prayer}} =2{بقيت دقيقتان على أذان {prayer}} few{بقي {n} دقائق على أذان {prayer}} other{بقي {n} دقيقة على أذان {prayer}}}'**
  String prayerBefore(int count, String n, String prayer);

  /// No description provided for @prayerBeforeImsak.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{بقيت دقيقة على الإمساك} =2{بقيت دقيقتان على الإمساك} few{بقي {n} دقائق على الإمساك} other{بقي {n} دقيقة على الإمساك}}'**
  String prayerBeforeImsak(int count, String n);

  /// No description provided for @prayerBeforeIftar.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{بقيت دقيقة على الإفطار} =2{بقيت دقيقتان على الإفطار} few{بقي {n} دقائق على الإفطار} other{بقي {n} دقيقة على الإفطار}}'**
  String prayerBeforeIftar(int count, String n);

  /// No description provided for @prayerChannel.
  ///
  /// In ar, this message translates to:
  /// **'الأذان ومواقيت الصلاة'**
  String get prayerChannel;

  /// No description provided for @prayerReminderChannel.
  ///
  /// In ar, this message translates to:
  /// **'التذكير قبل الصلاة'**
  String get prayerReminderChannel;

  /// No description provided for @prayerIn.
  ///
  /// In ar, this message translates to:
  /// **'بعد {time}'**
  String prayerIn(String time);

  /// No description provided for @prayerHoursMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{hc, plural, =1{ساعة} =2{ساعتين} few{{h} ساعات} many{{h} ساعة} other{{h} ساعة}}{mc, plural, =0{} =1{ ودقيقة} =2{ ودقيقتين} few{ و{m} دقائق} many{ و{m} دقيقة} other{ و{m} دقيقة}}'**
  String prayerHoursMinutes(int hc, String h, int mc, String m);

  /// No description provided for @prayerMinutesOnly.
  ///
  /// In ar, this message translates to:
  /// **'{mc, plural, =1{دقيقة} =2{دقيقتين} few{{m} دقائق} many{{m} دقيقة} other{{m} دقيقة}}'**
  String prayerMinutesOnly(int mc, String m);

  /// No description provided for @prayerChangePlace.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get prayerChangePlace;

  /// No description provided for @prayerEnableTitle.
  ///
  /// In ar, this message translates to:
  /// **'فعّل مواقيت الصلاة'**
  String get prayerEnableTitle;

  /// No description provided for @prayerEnableBody.
  ///
  /// In ar, this message translates to:
  /// **'تُحسب المواقيت على جهازك دون اتصال، ويصلك تنبيه عند كل صلاة.'**
  String get prayerEnableBody;

  /// No description provided for @prayerEnable.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل'**
  String get prayerEnable;

  /// No description provided for @prayerEnabledSwitch.
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات الصلاة'**
  String get prayerEnabledSwitch;

  /// No description provided for @prayerLocateMe.
  ///
  /// In ar, this message translates to:
  /// **'حدّد موقعي'**
  String get prayerLocateMe;

  /// No description provided for @prayerLocateNote.
  ///
  /// In ar, this message translates to:
  /// **'مرة واحدة، بدقة تقريبية، ولا يُتتبَّع موقعك.'**
  String get prayerLocateNote;

  /// No description provided for @prayerLocateFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحديد الموقع. اختر مدينتك من القائمة.'**
  String get prayerLocateFailed;

  /// No description provided for @prayerChooseCity.
  ///
  /// In ar, this message translates to:
  /// **'اختر المدينة'**
  String get prayerChooseCity;

  /// No description provided for @prayerSearchCity.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن مدينة'**
  String get prayerSearchCity;

  /// No description provided for @prayerNoCity.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مدينة بهذا الاسم'**
  String get prayerNoCity;

  /// No description provided for @prayerMethodLine.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الحساب: {method} · العصر: {asr}'**
  String prayerMethodLine(String method, String asr);

  /// No description provided for @prayerSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المواقيت'**
  String get prayerSettingsTitle;

  /// No description provided for @prayerSectionPlace.
  ///
  /// In ar, this message translates to:
  /// **'الموقع'**
  String get prayerSectionPlace;

  /// No description provided for @prayerSectionCalc.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get prayerSectionCalc;

  /// No description provided for @prayerSectionAdhan.
  ///
  /// In ar, this message translates to:
  /// **'الأذان'**
  String get prayerSectionAdhan;

  /// No description provided for @prayerSectionExtra.
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات إضافية'**
  String get prayerSectionExtra;

  /// No description provided for @prayerSectionRamadan.
  ///
  /// In ar, this message translates to:
  /// **'رمضان'**
  String get prayerSectionRamadan;

  /// No description provided for @prayerSectionDesktop.
  ///
  /// In ar, this message translates to:
  /// **'سطح المكتب'**
  String get prayerSectionDesktop;

  /// No description provided for @prayerMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الحساب'**
  String get prayerMethod;

  /// No description provided for @prayerMethodAuto.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي حسب البلد ({method})'**
  String prayerMethodAuto(String method);

  /// No description provided for @methodEgyptian.
  ///
  /// In ar, this message translates to:
  /// **'الهيئة المصرية العامة للمساحة'**
  String get methodEgyptian;

  /// No description provided for @methodUmmAlQura.
  ///
  /// In ar, this message translates to:
  /// **'أم القرى، مكة المكرمة'**
  String get methodUmmAlQura;

  /// No description provided for @methodMwl.
  ///
  /// In ar, this message translates to:
  /// **'رابطة العالم الإسلامي'**
  String get methodMwl;

  /// No description provided for @methodKarachi.
  ///
  /// In ar, this message translates to:
  /// **'جامعة العلوم الإسلامية، كراتشي'**
  String get methodKarachi;

  /// No description provided for @methodNorthAmerica.
  ///
  /// In ar, this message translates to:
  /// **'الجمعية الإسلامية لأمريكا الشمالية'**
  String get methodNorthAmerica;

  /// No description provided for @methodDubai.
  ///
  /// In ar, this message translates to:
  /// **'دبي'**
  String get methodDubai;

  /// No description provided for @methodKuwait.
  ///
  /// In ar, this message translates to:
  /// **'الكويت'**
  String get methodKuwait;

  /// No description provided for @methodQatar.
  ///
  /// In ar, this message translates to:
  /// **'قطر'**
  String get methodQatar;

  /// No description provided for @methodSingapore.
  ///
  /// In ar, this message translates to:
  /// **'سنغافورة'**
  String get methodSingapore;

  /// No description provided for @methodTurkey.
  ///
  /// In ar, this message translates to:
  /// **'رئاسة الشؤون الدينية التركية'**
  String get methodTurkey;

  /// No description provided for @methodMoonsighting.
  ///
  /// In ar, this message translates to:
  /// **'لجنة رؤية الهلال'**
  String get methodMoonsighting;

  /// No description provided for @prayerAsrRule.
  ///
  /// In ar, this message translates to:
  /// **'حساب العصر'**
  String get prayerAsrRule;

  /// No description provided for @asrShafii.
  ///
  /// In ar, this message translates to:
  /// **'الجمهور (شافعي)'**
  String get asrShafii;

  /// No description provided for @asrHanafi.
  ///
  /// In ar, this message translates to:
  /// **'حنفي'**
  String get asrHanafi;

  /// No description provided for @prayerHijriOffset.
  ///
  /// In ar, this message translates to:
  /// **'تعديل التاريخ الهجري'**
  String get prayerHijriOffset;

  /// No description provided for @prayerHijriOffsetNote.
  ///
  /// In ar, this message translates to:
  /// **'تقويم أم القرى، مع تعديل يوم أو يومين لمطابقة بلدك'**
  String get prayerHijriOffsetNote;

  /// No description provided for @prayerDays.
  ///
  /// In ar, this message translates to:
  /// **'{n} يوم'**
  String prayerDays(String n);

  /// No description provided for @prayerSoundAtTime.
  ///
  /// In ar, this message translates to:
  /// **'الصوت عند دخول الوقت'**
  String get prayerSoundAtTime;

  /// No description provided for @soundSilent.
  ///
  /// In ar, this message translates to:
  /// **'إشعار صامت'**
  String get soundSilent;

  /// No description provided for @soundTone.
  ///
  /// In ar, this message translates to:
  /// **'نغمة هادئة'**
  String get soundTone;

  /// No description provided for @soundAdhan.
  ///
  /// In ar, this message translates to:
  /// **'أذان'**
  String get soundAdhan;

  /// No description provided for @prayerMuezzin.
  ///
  /// In ar, this message translates to:
  /// **'المؤذن'**
  String get prayerMuezzin;

  /// No description provided for @prayerMuezzinState.
  ///
  /// In ar, this message translates to:
  /// **'{name} · {state}'**
  String prayerMuezzinState(String name, String state);

  /// No description provided for @adhanDownloaded.
  ///
  /// In ar, this message translates to:
  /// **'محمّل'**
  String get adhanDownloaded;

  /// No description provided for @adhanNotDownloaded.
  ///
  /// In ar, this message translates to:
  /// **'غير محمّل'**
  String get adhanNotDownloaded;

  /// No description provided for @adhanDownloading.
  ///
  /// In ar, this message translates to:
  /// **'جاري التحميل… {percent}'**
  String adhanDownloading(String percent);

  /// No description provided for @adhanPausedState.
  ///
  /// In ar, this message translates to:
  /// **'متوقف مؤقتًا'**
  String get adhanPausedState;

  /// No description provided for @adhanFailedState.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحميل'**
  String get adhanFailedState;

  /// No description provided for @adhanUntilDownloaded.
  ///
  /// In ar, this message translates to:
  /// **'حتى يكتمل تحميل الأذان تُستعمل النغمة الهادئة.'**
  String get adhanUntilDownloaded;

  /// No description provided for @prayerReminderBefore.
  ///
  /// In ar, this message translates to:
  /// **'تذكير قبل الأذان'**
  String get prayerReminderBefore;

  /// No description provided for @reminderNone.
  ///
  /// In ar, this message translates to:
  /// **'بدون'**
  String get reminderNone;

  /// No description provided for @reminderMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{n} د'**
  String reminderMinutes(String n);

  /// No description provided for @prayerOffset.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الوقت يدويًا'**
  String get prayerOffset;

  /// No description provided for @prayerOffsetNote.
  ///
  /// In ar, this message translates to:
  /// **'لمطابقة مسجد الحي'**
  String get prayerOffsetNote;

  /// No description provided for @prayerOffsetValue.
  ///
  /// In ar, this message translates to:
  /// **'{value} د'**
  String prayerOffsetValue(String value);

  /// No description provided for @minuteLess.
  ///
  /// In ar, this message translates to:
  /// **'دقيقة أقل'**
  String get minuteLess;

  /// No description provided for @minuteMore.
  ///
  /// In ar, this message translates to:
  /// **'دقيقة أكثر'**
  String get minuteMore;

  /// No description provided for @prayerApplyAll.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق على كل الصلوات'**
  String get prayerApplyAll;

  /// No description provided for @prayerApplied.
  ///
  /// In ar, this message translates to:
  /// **'طُبّق على كل الصلوات'**
  String get prayerApplied;

  /// No description provided for @adhanLength.
  ///
  /// In ar, this message translates to:
  /// **'طول الأذان'**
  String get adhanLength;

  /// No description provided for @adhanFull.
  ///
  /// In ar, this message translates to:
  /// **'الأذان كاملًا'**
  String get adhanFull;

  /// No description provided for @adhanShort.
  ///
  /// In ar, this message translates to:
  /// **'أذان مختصر (أقل من 30 ثانية)'**
  String get adhanShort;

  /// No description provided for @adhanAppleNote.
  ///
  /// In ar, this message translates to:
  /// **'في آيفون وماك يُسمع في الإشعار مطلع الأذان فقط (٣٠ ثانية بحد أقصى)، والضغط على الإشعار يكمل الأذان في التطبيق.'**
  String get adhanAppleNote;

  /// No description provided for @salawatAdhanTitle.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة على النبي مع الأذان'**
  String get salawatAdhanTitle;

  /// No description provided for @salawatAdhanNote.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل الذي تختاره من المكتبة، ولا يتأخر الأذان عن وقته أبدًا'**
  String get salawatAdhanNote;

  /// No description provided for @salawatBeforeAdhan.
  ///
  /// In ar, this message translates to:
  /// **'قبل الأذان'**
  String get salawatBeforeAdhan;

  /// No description provided for @salawatAfterAdhan.
  ///
  /// In ar, this message translates to:
  /// **'بعد الأذان'**
  String get salawatAfterAdhan;

  /// No description provided for @salawatBeforeNote.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ التسجيل قبل موعد الأذان بقدر مدته مع مهلة قصيرة للتشغيل. إذا فات وقته، يُشغَّل كاملًا بعد الأذان.'**
  String get salawatBeforeNote;

  /// No description provided for @salawatAfterNote.
  ///
  /// In ar, this message translates to:
  /// **'تُشغَّل الصلاة على النبي بعد اكتمال الأذان. لو فعّلت الدعاء أيضًا، اختر ترتيب المقطعين بعد الأذان.'**
  String get salawatAfterNote;

  /// No description provided for @salawatBeforeAdhanOf.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة على النبي قبل الأذان'**
  String get salawatBeforeAdhanOf;

  /// No description provided for @salawatAfterAdhanOf.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة على النبي بعد الأذان'**
  String get salawatAfterAdhanOf;

  /// No description provided for @salawatOrderTitle.
  ///
  /// In ar, this message translates to:
  /// **'الترتيب بعد الأذان'**
  String get salawatOrderTitle;

  /// No description provided for @salawatOrderDuaFirst.
  ///
  /// In ar, this message translates to:
  /// **'الدعاء أولًا'**
  String get salawatOrderDuaFirst;

  /// No description provided for @salawatOrderSalawatFirst.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة على النبي أولًا'**
  String get salawatOrderSalawatFirst;

  /// No description provided for @prayerDuaAfter.
  ///
  /// In ar, this message translates to:
  /// **'الدعاء بعد الأذان'**
  String get prayerDuaAfter;

  /// No description provided for @prayerDuaAfterNote.
  ///
  /// In ar, this message translates to:
  /// **'دعاء الشيخ الشعراوي. يُشغَّل بعد اكتمال الأذان فقط.'**
  String get prayerDuaAfterNote;

  /// No description provided for @prayerShuruqAlert.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه الشروق'**
  String get prayerShuruqAlert;

  /// No description provided for @prayerDuhaAlert.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه الضحى'**
  String get prayerDuhaAlert;

  /// No description provided for @prayerDuhaNote.
  ///
  /// In ar, this message translates to:
  /// **'بعد الشروق بعشرين دقيقة'**
  String get prayerDuhaNote;

  /// No description provided for @prayerSuhoorAlert.
  ///
  /// In ar, this message translates to:
  /// **'تذكير قبل الإمساك'**
  String get prayerSuhoorAlert;

  /// No description provided for @prayerIftarAlert.
  ///
  /// In ar, this message translates to:
  /// **'تذكير قبل الإفطار'**
  String get prayerIftarAlert;

  /// No description provided for @prayerRamadanNote.
  ///
  /// In ar, this message translates to:
  /// **'تعمل هذه التنبيهات تلقائيًا في رمضان فقط'**
  String get prayerRamadanNote;

  /// No description provided for @prayerTray.
  ///
  /// In ar, this message translates to:
  /// **'البقاء في شريط النظام'**
  String get prayerTray;

  /// No description provided for @prayerTrayNote.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق النافذة يبقي التطبيق ليشغّل الأذان كاملًا'**
  String get prayerTrayNote;

  /// No description provided for @prayerLaunchAtLogin.
  ///
  /// In ar, this message translates to:
  /// **'التشغيل عند بدء الجهاز'**
  String get prayerLaunchAtLogin;

  /// No description provided for @prayerDesktopAskTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأذان على الكمبيوتر'**
  String get prayerDesktopAskTitle;

  /// No description provided for @prayerDesktopAskBody.
  ///
  /// In ar, this message translates to:
  /// **'ليُسمع الأذان كاملًا يلزم أن يبقى التطبيق يعمل في شريط النظام. هل تريد إبقاءه هناك وتشغيله عند بدء الجهاز؟'**
  String get prayerDesktopAskBody;

  /// No description provided for @prayerDesktopYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get prayerDesktopYes;

  /// No description provided for @prayerDesktopNo.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get prayerDesktopNo;

  /// No description provided for @prayerTrayShow.
  ///
  /// In ar, this message translates to:
  /// **'فتح تبيان'**
  String get prayerTrayShow;

  /// No description provided for @prayerTrayQuit.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء'**
  String get prayerTrayQuit;

  /// No description provided for @prayerExactTitle.
  ///
  /// In ar, this message translates to:
  /// **'السماح بالتنبيه في الوقت تمامًا'**
  String get prayerExactTitle;

  /// No description provided for @prayerExactBody.
  ///
  /// In ar, this message translates to:
  /// **'ليبدأ الأذان في وقته تمامًا، اسمح لتبيان بضبط المنبّهات من إعدادات النظام. بدونه يصلك إشعار بالنغمة.'**
  String get prayerExactBody;

  /// No description provided for @prayerExactOpen.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get prayerExactOpen;

  /// No description provided for @prayerFullScreenTitle.
  ///
  /// In ar, this message translates to:
  /// **'شاشة الأذان الكاملة'**
  String get prayerFullScreenTitle;

  /// No description provided for @prayerFullScreenBody.
  ///
  /// In ar, this message translates to:
  /// **'ليظهر الأذان بملء الشاشة فوق شاشة القفل عند دخول الوقت، اسمح لتبيان بعرض الإشعارات بملء الشاشة من إعدادات النظام. بدونه يصلك إشعار الأذان المعتاد.'**
  String get prayerFullScreenBody;

  /// No description provided for @prayerFullScreenTile.
  ///
  /// In ar, this message translates to:
  /// **'اسمح بعرض شاشة الأذان فوق شاشة القفل عند دخول الوقت.'**
  String get prayerFullScreenTile;

  /// No description provided for @prayerFullScreenOn.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل'**
  String get prayerFullScreenOn;

  /// No description provided for @prayerNotifDenied.
  ///
  /// In ar, this message translates to:
  /// **'التنبيهات متوقفة لتبيان من إعدادات النظام.'**
  String get prayerNotifDenied;

  /// No description provided for @adhanLibraryTitle.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة الأذان'**
  String get adhanLibraryTitle;

  /// No description provided for @adhanLibraryIntro.
  ///
  /// In ar, this message translates to:
  /// **'اختر المؤذن، واستمع للمعاينة قبل التحميل. يُحمَّل كل أذان مرة واحدة ويعمل بعدها دون اتصال.'**
  String get adhanLibraryIntro;

  /// No description provided for @adhkarLibraryIntro.
  ///
  /// In ar, this message translates to:
  /// **'اختر الشيخ الذي تسمع منه الصلاة على النبي مع الأذان وفي التذكير، واستمع للمعاينة قبل التحميل.'**
  String get adhkarLibraryIntro;

  /// No description provided for @salawatTestMissing.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحمَّل الصلاة على النبي بعد، ويجري تحميلها الآن؛ يعمل هذا الاختبار بدونها.'**
  String get salawatTestMissing;

  /// No description provided for @adhanLicense.
  ///
  /// In ar, this message translates to:
  /// **'تحت رخصة المشاع الإبداعي {license}'**
  String adhanLicense(String license);

  /// No description provided for @adhanSelected.
  ///
  /// In ar, this message translates to:
  /// **'المختار'**
  String get adhanSelected;

  /// No description provided for @adhanSelect.
  ///
  /// In ar, this message translates to:
  /// **'اختيار'**
  String get adhanSelect;

  /// No description provided for @adhanPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة {name}'**
  String adhanPreview(String name);

  /// No description provided for @adhanHasFajr.
  ///
  /// In ar, this message translates to:
  /// **'له أذان فجر'**
  String get adhanHasFajr;

  /// No description provided for @adhanFajrPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة أذان الفجر بصوت {name}'**
  String adhanFajrPreview(String name);

  /// No description provided for @adhanDownload.
  ///
  /// In ar, this message translates to:
  /// **'تحميل {name}'**
  String adhanDownload(String name);

  /// No description provided for @adhanDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف {name}'**
  String adhanDelete(String name);

  /// No description provided for @adhanDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف أذان {name}؟'**
  String adhanDeleteTitle(String name);

  /// No description provided for @adhanDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'يُحذف من جهازك، ويمكنك تحميله مرة أخرى.'**
  String get adhanDeleteBody;

  /// No description provided for @adhanByMuezzin.
  ///
  /// In ar, this message translates to:
  /// **'بصوت الشيخ {name}'**
  String adhanByMuezzin(String name);

  /// No description provided for @adhanStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الأذان'**
  String get adhanStop;

  /// No description provided for @adhanOpenTimes.
  ///
  /// In ar, this message translates to:
  /// **'فتح المواقيت'**
  String get adhanOpenTimes;

  /// No description provided for @adhanNowLabel.
  ///
  /// In ar, this message translates to:
  /// **'حان الآن موعد'**
  String get adhanNowLabel;

  /// Info line on the full-screen adhan naming an earlier adhan that was replaced.
  ///
  /// In ar, this message translates to:
  /// **'فاتك أذان {prayer} ({time})'**
  String adhanMissedEarlier(String prayer, String time);

  /// No description provided for @adhanNowDua.
  ///
  /// In ar, this message translates to:
  /// **'الدعاء بعد الأذان — بصوت الشيخ الشعراوي'**
  String get adhanNowDua;

  /// No description provided for @adhanNowSalawat.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة على النبي — بصوت الشيخ المنشاوي'**
  String get adhanNowSalawat;

  /// No description provided for @adhanOf.
  ///
  /// In ar, this message translates to:
  /// **'أذان {prayer}'**
  String adhanOf(String prayer);

  /// No description provided for @downloadsSectionAdhan.
  ///
  /// In ar, this message translates to:
  /// **'الأذان'**
  String get downloadsSectionAdhan;

  /// No description provided for @adhanSourcesTitle.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة الأذان'**
  String get adhanSourcesTitle;

  /// No description provided for @adhanSourcesBody.
  ///
  /// In ar, this message translates to:
  /// **'تسجيلات الأذان والدعاء من مكتبة تبيان، تحت رخصة المشاع الإبداعي {license}.'**
  String adhanSourcesBody(String license);

  /// No description provided for @iconsSourceTitle.
  ///
  /// In ar, this message translates to:
  /// **'أيقونات المناسبات'**
  String get iconsSourceTitle;

  /// No description provided for @iconsSourceBody.
  ///
  /// In ar, this message translates to:
  /// **'علامات المناسبات مرسومة على نمط Tabler Icons ‏(tabler.io/icons) ومن عناصره، برخصة MIT.'**
  String get iconsSourceBody;

  /// No description provided for @citiesSourceTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة المدن'**
  String get citiesSourceTitle;

  /// No description provided for @citiesSourceBody.
  ///
  /// In ar, this message translates to:
  /// **'GeoNames (geonames.org)، تحت رخصة المشاع الإبداعي CC BY 4.0.'**
  String get citiesSourceBody;

  /// No description provided for @adhanTest.
  ///
  /// In ar, this message translates to:
  /// **'جرّب الأذان'**
  String get adhanTest;

  /// No description provided for @adhanTestBody.
  ///
  /// In ar, this message translates to:
  /// **'تجربة الأذان'**
  String get adhanTestBody;

  /// No description provided for @adhanTestScheduled.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ الأذان بعد ١٠ ثوانٍ. اقفل الشاشة لترى شاشة الأذان كما ستظهر وقت الصلاة.'**
  String get adhanTestScheduled;

  /// No description provided for @adhanVolume.
  ///
  /// In ar, this message translates to:
  /// **'مستوى صوت الأذان'**
  String get adhanVolume;

  /// No description provided for @adhanVolumeNote.
  ///
  /// In ar, this message translates to:
  /// **'يُسمع الأذان بهذا المستوى ولو كان الجرس أو الوسائط صامتة، ثم يعود صوت الجهاز كما كان. أزرار الصوت تخفضه أثناء الأذان.'**
  String get adhanVolumeNote;

  /// No description provided for @adhanVolumeAppleNote.
  ///
  /// In ar, this message translates to:
  /// **'في آيفون وماك يتبع صوت التنبيه مستوى صوت الجهاز؛ هذا المستوى للأذان داخل التطبيق فقط.'**
  String get adhanVolumeAppleNote;

  /// No description provided for @adhanVolumePreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة المستوى'**
  String get adhanVolumePreview;

  /// No description provided for @adhanPlay.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل الأذان'**
  String get adhanPlay;

  /// No description provided for @adhanInUseTitle.
  ///
  /// In ar, this message translates to:
  /// **'عندما يكون الهاتف قيد الاستخدام'**
  String get adhanInUseTitle;

  /// No description provided for @adhanInUseNote.
  ///
  /// In ar, this message translates to:
  /// **'أي عندما تكون الشاشة مفتوحة وغير مقفلة، أو يعمل فيديو أو صوت آخر. أثناء المكالمات يصل إشعار صامت فقط مع زر «تشغيل الأذان».'**
  String get adhanInUseNote;

  /// No description provided for @adhanInUseNotify.
  ///
  /// In ar, this message translates to:
  /// **'إشعار فقط'**
  String get adhanInUseNotify;

  /// No description provided for @adhanInUseShort.
  ///
  /// In ar, this message translates to:
  /// **'الأذان المختصر فقط'**
  String get adhanInUseShort;

  /// No description provided for @adhanInUseFull.
  ///
  /// In ar, this message translates to:
  /// **'الأذان كاملًا'**
  String get adhanInUseFull;

  /// No description provided for @hijriCalendarTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقويم الهجري'**
  String get hijriCalendarTitle;

  /// No description provided for @hijriOpenCalendar.
  ///
  /// In ar, this message translates to:
  /// **'افتح التقويم الهجري'**
  String get hijriOpenCalendar;

  /// No description provided for @hijriPrevMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر السابق'**
  String get hijriPrevMonth;

  /// No description provided for @hijriNextMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر التالي'**
  String get hijriNextMonth;

  /// No description provided for @hijriBackToToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get hijriBackToToday;

  /// No description provided for @hijriTodayLabel.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get hijriTodayLabel;

  /// No description provided for @hijriAdjustment.
  ///
  /// In ar, this message translates to:
  /// **'تعديل التاريخ: {days} يوم'**
  String hijriAdjustment(String days);

  /// No description provided for @occasionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المناسبات'**
  String get occasionsTitle;

  /// No description provided for @occasionNext.
  ///
  /// In ar, this message translates to:
  /// **'المناسبة القادمة'**
  String get occasionNext;

  /// No description provided for @occasionRamadan.
  ///
  /// In ar, this message translates to:
  /// **'رمضان'**
  String get occasionRamadan;

  /// No description provided for @occasionFirstTen.
  ///
  /// In ar, this message translates to:
  /// **'العشر الأوائل من ذي الحجة'**
  String get occasionFirstTen;

  /// No description provided for @occasionIsra.
  ///
  /// In ar, this message translates to:
  /// **'الإسراء والمعراج'**
  String get occasionIsra;

  /// No description provided for @occasionQiblaChange.
  ///
  /// In ar, this message translates to:
  /// **'تحويل القبلة'**
  String get occasionQiblaChange;

  /// No description provided for @occasionShawwalSix.
  ///
  /// In ar, this message translates to:
  /// **'الست من شوال'**
  String get occasionShawwalSix;

  /// No description provided for @occasionTodayLabel.
  ///
  /// In ar, this message translates to:
  /// **'اليوم: {name}'**
  String occasionTodayLabel(String name);

  /// No description provided for @occasionNameIn.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{{name} غدًا} =2{{name} بعد يومين} few{{name} بعد {n} أيام} other{{name} بعد {n} يومًا}}'**
  String occasionNameIn(int count, String name, String n);

  /// No description provided for @occasionNewYear.
  ///
  /// In ar, this message translates to:
  /// **'رأس السنة الهجرية'**
  String get occasionNewYear;

  /// No description provided for @occasionAshura.
  ///
  /// In ar, this message translates to:
  /// **'عاشوراء'**
  String get occasionAshura;

  /// No description provided for @occasionRamadanStart.
  ///
  /// In ar, this message translates to:
  /// **'أول رمضان'**
  String get occasionRamadanStart;

  /// No description provided for @occasionLastTen.
  ///
  /// In ar, this message translates to:
  /// **'العشر الأواخر من رمضان'**
  String get occasionLastTen;

  /// No description provided for @occasionEidFitr.
  ///
  /// In ar, this message translates to:
  /// **'عيد الفطر'**
  String get occasionEidFitr;

  /// No description provided for @occasionArafah.
  ///
  /// In ar, this message translates to:
  /// **'يوم عرفة'**
  String get occasionArafah;

  /// No description provided for @occasionEidAdha.
  ///
  /// In ar, this message translates to:
  /// **'عيد الأضحى'**
  String get occasionEidAdha;

  /// No description provided for @occasionTashreeq.
  ///
  /// In ar, this message translates to:
  /// **'أيام التشريق'**
  String get occasionTashreeq;

  /// No description provided for @occasionIn.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{اليوم} =1{غدًا} =2{بعد يومين} few{بعد {n} أيام} other{بعد {n} يومًا}}'**
  String occasionIn(int count, String n);

  /// No description provided for @occasionOngoing.
  ///
  /// In ar, this message translates to:
  /// **'جارية الآن'**
  String get occasionOngoing;

  /// No description provided for @occasionTomorrow.
  ///
  /// In ar, this message translates to:
  /// **'غدًا: {name}'**
  String occasionTomorrow(String name);

  /// No description provided for @occasionChannel.
  ///
  /// In ar, this message translates to:
  /// **'تذكير المناسبات'**
  String get occasionChannel;

  /// No description provided for @occasionRemindersTitle.
  ///
  /// In ar, this message translates to:
  /// **'تذكير قبل المناسبات بيوم'**
  String get occasionRemindersTitle;

  /// No description provided for @occasionRemindersNote.
  ///
  /// In ar, this message translates to:
  /// **'إشعار في المساء قبل كل مناسبة'**
  String get occasionRemindersNote;

  /// No description provided for @hifzRepeat.
  ///
  /// In ar, this message translates to:
  /// **'كرر للحفظ'**
  String get hifzRepeat;

  /// No description provided for @hifzRepeatTitle.
  ///
  /// In ar, this message translates to:
  /// **'التكرار للحفظ'**
  String get hifzRepeatTitle;

  /// No description provided for @repeatFromVerse.
  ///
  /// In ar, this message translates to:
  /// **'من الآية'**
  String get repeatFromVerse;

  /// No description provided for @repeatToVerse.
  ///
  /// In ar, this message translates to:
  /// **'إلى الآية'**
  String get repeatToVerse;

  /// No description provided for @repeatEachVerse.
  ///
  /// In ar, this message translates to:
  /// **'تكرار كل آية'**
  String get repeatEachVerse;

  /// No description provided for @repeatWholeRange.
  ///
  /// In ar, this message translates to:
  /// **'تكرار المقطع كاملًا'**
  String get repeatWholeRange;

  /// No description provided for @repeatPause.
  ///
  /// In ar, this message translates to:
  /// **'سكوت بين التكرارات'**
  String get repeatPause;

  /// No description provided for @repeatStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التكرار'**
  String get repeatStart;

  /// No description provided for @chooseRepeatRange.
  ///
  /// In ar, this message translates to:
  /// **'اختر آيات للتكرار'**
  String get chooseRepeatRange;

  /// No description provided for @repeatProgressVerse.
  ///
  /// In ar, this message translates to:
  /// **'الآية {done}/{total} · التكرار {rangeDone}/{rangeTotal}'**
  String repeatProgressVerse(
    String done,
    String total,
    String rangeDone,
    String rangeTotal,
  );

  /// No description provided for @qiblaTitle.
  ///
  /// In ar, this message translates to:
  /// **'القبلة'**
  String get qiblaTitle;

  /// No description provided for @qiblaOpen.
  ///
  /// In ar, this message translates to:
  /// **'اتجاه القبلة'**
  String get qiblaOpen;

  /// No description provided for @qiblaFrom.
  ///
  /// In ar, this message translates to:
  /// **'من {place}'**
  String qiblaFrom(String place);

  /// No description provided for @qiblaDegrees.
  ///
  /// In ar, this message translates to:
  /// **'{deg}° من الشمال الحقيقي'**
  String qiblaDegrees(String deg);

  /// No description provided for @qiblaDistance.
  ///
  /// In ar, this message translates to:
  /// **'المسافة إلى الكعبة: {km} كم'**
  String qiblaDistance(String km);

  /// No description provided for @qiblaAligned.
  ///
  /// In ar, this message translates to:
  /// **'أنت في اتجاه القبلة'**
  String get qiblaAligned;

  /// No description provided for @qiblaTurnRight.
  ///
  /// In ar, this message translates to:
  /// **'استدر يمينًا {deg}°'**
  String qiblaTurnRight(String deg);

  /// No description provided for @qiblaTurnLeft.
  ///
  /// In ar, this message translates to:
  /// **'استدر يسارًا {deg}°'**
  String qiblaTurnLeft(String deg);

  /// No description provided for @qiblaCalibrate.
  ///
  /// In ar, this message translates to:
  /// **'حرّك الجهاز على شكل ∞ لتصبح البوصلة دقيقة'**
  String get qiblaCalibrate;

  /// No description provided for @qiblaInterference.
  ///
  /// In ar, this message translates to:
  /// **'دقة البوصلة منخفضة: ابتعد عن المعادن والأجهزة الكهربائية وأغطية الهاتف المغناطيسية.'**
  String get qiblaInterference;

  /// No description provided for @qiblaNoSensor.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بوصلة في هذا الجهاز.'**
  String get qiblaNoSensor;

  /// No description provided for @qiblaStaticSteps.
  ///
  /// In ar, this message translates to:
  /// **'حدّد اتجاه الشمال (بخريطة أو بوصلة)، ثم استدر {deg}° باتجاه عقارب الساعة.'**
  String qiblaStaticSteps(String deg);

  /// No description provided for @qiblaNoPlace.
  ///
  /// In ar, this message translates to:
  /// **'اختر مدينتك أولًا لمعرفة اتجاه القبلة.'**
  String get qiblaNoPlace;

  /// No description provided for @searchModeRoot.
  ///
  /// In ar, this message translates to:
  /// **'بالجذر'**
  String get searchModeRoot;

  /// No description provided for @searchRootHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب جذرًا، مثل «رحم» أو «ر ح م»'**
  String get searchRootHint;

  /// No description provided for @searchRootFound.
  ///
  /// In ar, this message translates to:
  /// **'الجذر «{root}»'**
  String searchRootFound(String root);

  /// No description provided for @searchRootNone.
  ///
  /// In ar, this message translates to:
  /// **'لا جذر بهذه الحروف'**
  String get searchRootNone;

  /// No description provided for @trackerTitle.
  ///
  /// In ar, this message translates to:
  /// **'صلواتي'**
  String get trackerTitle;

  /// No description provided for @trackerOpen.
  ///
  /// In ar, this message translates to:
  /// **'صلواتي: سجل صلواتك'**
  String get trackerOpen;

  /// No description provided for @prayedAction.
  ///
  /// In ar, this message translates to:
  /// **'صليت'**
  String get prayedAction;

  /// No description provided for @prayedQuestion.
  ///
  /// In ar, this message translates to:
  /// **'صليت؟'**
  String get prayedQuestion;

  /// No description provided for @prayedOnTime.
  ///
  /// In ar, this message translates to:
  /// **'في وقتها'**
  String get prayedOnTime;

  /// No description provided for @prayedLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخرة'**
  String get prayedLate;

  /// No description provided for @prayedJamaah.
  ///
  /// In ar, this message translates to:
  /// **'في جماعة'**
  String get prayedJamaah;

  /// No description provided for @prayedMissed.
  ///
  /// In ar, this message translates to:
  /// **'لم أصلِّ'**
  String get prayedMissed;

  /// No description provided for @prayedCardJamaah.
  ///
  /// In ar, this message translates to:
  /// **'جماعة'**
  String get prayedCardJamaah;

  /// No description provided for @prayedCardOnTime.
  ///
  /// In ar, this message translates to:
  /// **'في وقتها'**
  String get prayedCardOnTime;

  /// No description provided for @prayedCardLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخر'**
  String get prayedCardLate;

  /// No description provided for @prayedCardMissed.
  ///
  /// In ar, this message translates to:
  /// **'لم أصلِّ'**
  String get prayedCardMissed;

  /// No description provided for @prayedAfterIqama.
  ///
  /// In ar, this message translates to:
  /// **'بعد إقامة {prayer}'**
  String prayedAfterIqama(String prayer);

  /// No description provided for @prayedClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get prayedClose;

  /// No description provided for @prayedSaved.
  ///
  /// In ar, this message translates to:
  /// **'سُجِّلت {prayer} في «صلواتي»'**
  String prayedSaved(String prayer);

  /// No description provided for @prayedBarDismiss.
  ///
  /// In ar, this message translates to:
  /// **'لاحقًا'**
  String get prayedBarDismiss;

  /// No description provided for @prayedClear.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التسجيل'**
  String get prayedClear;

  /// No description provided for @prayedAsk.
  ///
  /// In ar, this message translates to:
  /// **'كيف صليت {prayer}؟'**
  String prayedAsk(String prayer);

  /// No description provided for @trackerNotMarked.
  ///
  /// In ar, this message translates to:
  /// **'لم تُسجَّل'**
  String get trackerNotMarked;

  /// No description provided for @trackerPrevDay.
  ///
  /// In ar, this message translates to:
  /// **'اليوم السابق'**
  String get trackerPrevDay;

  /// No description provided for @trackerNextDay.
  ///
  /// In ar, this message translates to:
  /// **'اليوم التالي'**
  String get trackerNextDay;

  /// No description provided for @qadaTitle.
  ///
  /// In ar, this message translates to:
  /// **'القضاء'**
  String get qadaTitle;

  /// No description provided for @qadaNote.
  ///
  /// In ar, this message translates to:
  /// **'عدّاد خاص بك: أضف ما فاتك، وسجّل ما قضيته.'**
  String get qadaNote;

  /// No description provided for @qadaAdd.
  ///
  /// In ar, this message translates to:
  /// **'أضف {prayer} فائتة'**
  String qadaAdd(String prayer);

  /// No description provided for @qadaSettle.
  ///
  /// In ar, this message translates to:
  /// **'قضيت {prayer}'**
  String qadaSettle(String prayer);

  /// No description provided for @weekTitle.
  ///
  /// In ar, this message translates to:
  /// **'آخر سبعة أيام'**
  String get weekTitle;

  /// No description provided for @weekSummary.
  ///
  /// In ar, this message translates to:
  /// **'سجّلت {n} من {total} صلاة'**
  String weekSummary(String n, String total);

  /// No description provided for @weekBreakdown.
  ///
  /// In ar, this message translates to:
  /// **'في وقتها {onTime} · متأخرة {late} · في جماعة {jamaah}'**
  String weekBreakdown(String onTime, String late, String jamaah);

  /// No description provided for @weekGentle.
  ///
  /// In ar, this message translates to:
  /// **'كل صلاة تسجّلها تُحسب، ويمكنك البدء من جديد في أي يوم.'**
  String get weekGentle;

  /// No description provided for @adhkarTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأذكار'**
  String get adhkarTitle;

  /// No description provided for @adhkarMorning.
  ///
  /// In ar, this message translates to:
  /// **'الصباح'**
  String get adhkarMorning;

  /// No description provided for @adhkarEvening.
  ///
  /// In ar, this message translates to:
  /// **'المساء'**
  String get adhkarEvening;

  /// No description provided for @adhkarReset.
  ///
  /// In ar, this message translates to:
  /// **'إعادة العد'**
  String get adhkarReset;

  /// No description provided for @adhkarSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الأذكار'**
  String get adhkarSettingsTitle;

  /// No description provided for @adhkarProgress.
  ///
  /// In ar, this message translates to:
  /// **'أتممت {done} من {total}'**
  String adhkarProgress(String done, String total);

  /// No description provided for @adhkarCount.
  ///
  /// In ar, this message translates to:
  /// **'{n} / {count}'**
  String adhkarCount(String n, String count);

  /// No description provided for @adhkarDetails.
  ///
  /// In ar, this message translates to:
  /// **'الفضل والمصدر'**
  String get adhkarDetails;

  /// No description provided for @adhkarFadl.
  ///
  /// In ar, this message translates to:
  /// **'الفضل'**
  String get adhkarFadl;

  /// No description provided for @adhkarSource.
  ///
  /// In ar, this message translates to:
  /// **'المصدر'**
  String get adhkarSource;

  /// No description provided for @adhkarChannel.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الأذكار'**
  String get adhkarChannel;

  /// No description provided for @adhkarMorningNotice.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصباح'**
  String get adhkarMorningNotice;

  /// No description provided for @adhkarEveningNotice.
  ///
  /// In ar, this message translates to:
  /// **'أذكار المساء'**
  String get adhkarEveningNotice;

  /// No description provided for @adhkarMorningReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بأذكار الصباح'**
  String get adhkarMorningReminder;

  /// No description provided for @adhkarEveningReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بأذكار المساء'**
  String get adhkarEveningReminder;

  /// No description provided for @adhkarReminderTime.
  ///
  /// In ar, this message translates to:
  /// **'الوقت: {time}'**
  String adhkarReminderTime(String time);

  /// No description provided for @salawatTitle.
  ///
  /// In ar, this message translates to:
  /// **'تكرار «الصلاة على النبي»'**
  String get salawatTitle;

  /// No description provided for @salawatNote.
  ///
  /// In ar, this message translates to:
  /// **'يشغّل الصلاة على النبي بالمقرئ الذي تختاره، على الفترات التي تحددها'**
  String get salawatNote;

  /// No description provided for @salawatAudioName.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة على النبي — {name}'**
  String salawatAudioName(String name);

  /// No description provided for @salawatPlay.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل الصلاة على النبي'**
  String get salawatPlay;

  /// No description provided for @salawatNoticeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة على النبي'**
  String get salawatNoticeTitle;

  /// No description provided for @salawatReciterTitle.
  ///
  /// In ar, this message translates to:
  /// **'مقرئ الصلاة على النبي'**
  String get salawatReciterTitle;

  /// No description provided for @salawatReciterNote.
  ///
  /// In ar, this message translates to:
  /// **'يُستخدم مع الأذان وتذكير الصلاة على النبي'**
  String get salawatReciterNote;

  /// No description provided for @salawatReminderHeader.
  ///
  /// In ar, this message translates to:
  /// **'تذكير'**
  String get salawatReminderHeader;

  /// No description provided for @salawatReminderStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف التذكير'**
  String get salawatReminderStop;

  /// No description provided for @salawatReminderMute.
  ///
  /// In ar, this message translates to:
  /// **'كتم الصوت'**
  String get salawatReminderMute;

  /// No description provided for @salawatReminderUnmute.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الصوت'**
  String get salawatReminderUnmute;

  /// No description provided for @salawatReminderClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get salawatReminderClose;

  /// No description provided for @salawatReminderEnded.
  ///
  /// In ar, this message translates to:
  /// **'انتهى المقطع. يمكنك تشغيله من جديد.'**
  String get salawatReminderEnded;

  /// No description provided for @salawatReminderNotLoaded.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل ليس على الجهاز بعد، ويجري تحميله الآن.'**
  String get salawatReminderNotLoaded;

  /// No description provided for @salawatTryReminder.
  ///
  /// In ar, this message translates to:
  /// **'جرّب التذكير'**
  String get salawatTryReminder;

  /// No description provided for @adhkarLibrarySection.
  ///
  /// In ar, this message translates to:
  /// **'أذكار وإبتهالات'**
  String get adhkarLibrarySection;

  /// No description provided for @salawatEvery.
  ///
  /// In ar, this message translates to:
  /// **'التكرار كل'**
  String get salawatEvery;

  /// No description provided for @salawatLess.
  ///
  /// In ar, this message translates to:
  /// **'أقل'**
  String get salawatLess;

  /// No description provided for @salawatMore.
  ///
  /// In ar, this message translates to:
  /// **'أكثر'**
  String get salawatMore;

  /// No description provided for @salawatMinutes.
  ///
  /// In ar, this message translates to:
  /// **'دقائق'**
  String get salawatMinutes;

  /// No description provided for @salawatHours.
  ///
  /// In ar, this message translates to:
  /// **'ساعات'**
  String get salawatHours;

  /// No description provided for @salawatMinNote.
  ///
  /// In ar, this message translates to:
  /// **'أقل فترة {n} دقيقة'**
  String salawatMinNote(String n);

  /// No description provided for @salawatWindow.
  ///
  /// In ar, this message translates to:
  /// **'خلال ساعات محددة فقط'**
  String get salawatWindow;

  /// No description provided for @salawatFrom.
  ///
  /// In ar, this message translates to:
  /// **'من: {time}'**
  String salawatFrom(String time);

  /// No description provided for @salawatTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى: {time}'**
  String salawatTo(String time);

  /// No description provided for @salawatRulesNote.
  ///
  /// In ar, this message translates to:
  /// **'لا يُشغَّل الصوت أثناء المكالمات، ويتبع إعداد «عندما يكون الهاتف قيد الاستخدام» في إعدادات الأذان.'**
  String get salawatRulesNote;

  /// No description provided for @salawatUnsupported.
  ///
  /// In ar, this message translates to:
  /// **'تذكير «الصلاة على النبي» متاح على أندرويد وآيفون وماك.'**
  String get salawatUnsupported;

  /// No description provided for @prayerPerPrayerTitle.
  ///
  /// In ar, this message translates to:
  /// **'أذان كل صلاة'**
  String get prayerPerPrayerTitle;

  /// No description provided for @prayerPerPrayerNote.
  ///
  /// In ar, this message translates to:
  /// **'لكل صلاة مؤذنها وطول أذانها إن شئت؛ وإلا فحسب الإعدادات العامة.'**
  String get prayerPerPrayerNote;

  /// No description provided for @prayerFollowGeneral.
  ///
  /// In ar, this message translates to:
  /// **'حسب الإعدادات العامة'**
  String get prayerFollowGeneral;

  /// No description provided for @prayerGeneralShort.
  ///
  /// In ar, this message translates to:
  /// **'حسب العام'**
  String get prayerGeneralShort;

  /// No description provided for @prayerCustomSetup.
  ///
  /// In ar, this message translates to:
  /// **'إعداد خاص'**
  String get prayerCustomSetup;

  /// No description provided for @prayerSameAsGeneral.
  ///
  /// In ar, this message translates to:
  /// **'نفس العام'**
  String get prayerSameAsGeneral;

  /// No description provided for @prayerOwnVolume.
  ///
  /// In ar, this message translates to:
  /// **'مستوى الصوت'**
  String get prayerOwnVolume;

  /// No description provided for @prayerDownloadMuezzin.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل {name}'**
  String prayerDownloadMuezzin(String name);

  /// No description provided for @prayerMuezzinFallback.
  ///
  /// In ar, this message translates to:
  /// **'حتى يكتمل تنزيله يُرفع الأذان بصوت المؤذن العام، ثم بالنغمة الهادئة.'**
  String get prayerMuezzinFallback;

  /// No description provided for @prayerTryOwn.
  ///
  /// In ar, this message translates to:
  /// **'جرّب'**
  String get prayerTryOwn;

  /// No description provided for @prayerAdhanSummaryLabel.
  ///
  /// In ar, this message translates to:
  /// **'{prayer}: {summary}'**
  String prayerAdhanSummaryLabel(String prayer, String summary);

  /// No description provided for @qiblaOpenCamera.
  ///
  /// In ar, this message translates to:
  /// **'افتح الكاميرا'**
  String get qiblaOpenCamera;

  /// No description provided for @qiblaCloseCamera.
  ///
  /// In ar, this message translates to:
  /// **'أغلق الكاميرا'**
  String get qiblaCloseCamera;

  /// No description provided for @qiblaCameraHint.
  ///
  /// In ar, this message translates to:
  /// **'أمسك الهاتف قائمًا واستدر حتى تصير الكعبة في الوسط.'**
  String get qiblaCameraHint;

  /// No description provided for @qiblaPlacesTitle.
  ///
  /// In ar, this message translates to:
  /// **'أماكني'**
  String get qiblaPlacesTitle;

  /// No description provided for @qiblaPlacesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مكان واحد محفوظ} =2{مكانان محفوظان} few{{n} أماكن محفوظة} many{{n} مكانًا محفوظًا} other{{n} مكان محفوظ}}'**
  String qiblaPlacesCount(int count, String n);

  /// No description provided for @qiblaPlacesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'احفظ اتجاه القبلة في بيتك وعملك لتعود إليه بسهولة'**
  String get qiblaPlacesEmpty;

  /// No description provided for @qiblaPlacesNone.
  ///
  /// In ar, this message translates to:
  /// **'لا أماكن محفوظة بعد. حين تتجه إلى القبلة في مكان جديد سيقترح تبيان حفظه.'**
  String get qiblaPlacesNone;

  /// No description provided for @qiblaSaveAsk.
  ///
  /// In ar, this message translates to:
  /// **'احفظ هذا الاتجاه؟'**
  String get qiblaSaveAsk;

  /// No description provided for @qiblaSaveBody.
  ///
  /// In ar, this message translates to:
  /// **'احفظ المكان لتجد القبلة فيه لاحقًا بصورة أو علامة.'**
  String get qiblaSaveBody;

  /// No description provided for @qiblaSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ'**
  String get qiblaSave;

  /// No description provided for @qiblaNotNow.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get qiblaNotNow;

  /// No description provided for @qiblaHere.
  ///
  /// In ar, this message translates to:
  /// **'أنت في: {place}'**
  String qiblaHere(String place);

  /// No description provided for @qiblaAddRoom.
  ///
  /// In ar, this message translates to:
  /// **'أضف غرفة'**
  String get qiblaAddRoom;

  /// No description provided for @qiblaRoomName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الغرفة'**
  String get qiblaRoomName;

  /// No description provided for @qiblaPlaceName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المكان'**
  String get qiblaPlaceName;

  /// No description provided for @qiblaTakePhoto.
  ///
  /// In ar, this message translates to:
  /// **'التقط صورة'**
  String get qiblaTakePhoto;

  /// No description provided for @qiblaRetakePhoto.
  ///
  /// In ar, this message translates to:
  /// **'أعد التقاط الصورة'**
  String get qiblaRetakePhoto;

  /// No description provided for @qiblaShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get qiblaShare;

  /// No description provided for @qiblaShareCaption.
  ///
  /// In ar, this message translates to:
  /// **'اتجاه القبلة في {room} · {place}'**
  String qiblaShareCaption(String room, String place);

  /// No description provided for @qiblaMark.
  ///
  /// In ar, this message translates to:
  /// **'علامة مكتوبة'**
  String get qiblaMark;

  /// No description provided for @qiblaMarkHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: القبلة ناحية الشباك'**
  String get qiblaMarkHint;

  /// No description provided for @qiblaRename.
  ///
  /// In ar, this message translates to:
  /// **'إعادة التسمية'**
  String get qiblaRename;

  /// No description provided for @qiblaChangeKind.
  ///
  /// In ar, this message translates to:
  /// **'تغيير النوع'**
  String get qiblaChangeKind;

  /// No description provided for @qiblaDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get qiblaDelete;

  /// No description provided for @qiblaDeleteAsk.
  ///
  /// In ar, this message translates to:
  /// **'حذف «{name}»؟'**
  String qiblaDeleteAsk(String name);

  /// No description provided for @qiblaSavedAt.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ في {date}'**
  String qiblaSavedAt(String date);

  /// No description provided for @qiblaAccuracy.
  ///
  /// In ar, this message translates to:
  /// **'دقة البوصلة ±{deg}°'**
  String qiblaAccuracy(String deg);

  /// No description provided for @qiblaPhotoMissing.
  ///
  /// In ar, this message translates to:
  /// **'لم تصل الصورة بعد من جهازك الآخر.'**
  String get qiblaPhotoMissing;

  /// No description provided for @qiblaLocating.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحديد موقعك بدقة…'**
  String get qiblaLocating;

  /// No description provided for @qiblaPhotoSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت الصورة'**
  String get qiblaPhotoSaved;

  /// No description provided for @qiblaPhotoInstruction.
  ///
  /// In ar, this message translates to:
  /// **'القبلة في اتجاه السهم'**
  String get qiblaPhotoInstruction;

  /// No description provided for @qiblaRooms.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا غرف بعد} =1{غرفة واحدة} =2{غرفتان} few{{n} غرف} many{{n} غرفة} other{{n} غرفة}}'**
  String qiblaRooms(int count, String n);

  /// No description provided for @qiblaKindHome.
  ///
  /// In ar, this message translates to:
  /// **'المنزل'**
  String get qiblaKindHome;

  /// No description provided for @qiblaKindWork.
  ///
  /// In ar, this message translates to:
  /// **'العمل'**
  String get qiblaKindWork;

  /// No description provided for @qiblaKindMosque.
  ///
  /// In ar, this message translates to:
  /// **'مسجد أو مصلّى'**
  String get qiblaKindMosque;

  /// No description provided for @qiblaKindFamily.
  ///
  /// In ar, this message translates to:
  /// **'بيت العائلة'**
  String get qiblaKindFamily;

  /// No description provided for @qiblaKindStudy.
  ///
  /// In ar, this message translates to:
  /// **'الجامعة أو المدرسة'**
  String get qiblaKindStudy;

  /// No description provided for @qiblaKindTravel.
  ///
  /// In ar, this message translates to:
  /// **'فندق أو سفر'**
  String get qiblaKindTravel;

  /// No description provided for @qiblaKindOther.
  ///
  /// In ar, this message translates to:
  /// **'مكان غير معلوم'**
  String get qiblaKindOther;

  /// No description provided for @qiblaRoomLiving.
  ///
  /// In ar, this message translates to:
  /// **'غرفة المعيشة'**
  String get qiblaRoomLiving;

  /// No description provided for @qiblaRoomKids.
  ///
  /// In ar, this message translates to:
  /// **'غرفة الأطفال'**
  String get qiblaRoomKids;

  /// No description provided for @qiblaRoomBedroom.
  ///
  /// In ar, this message translates to:
  /// **'غرفة النوم'**
  String get qiblaRoomBedroom;

  /// No description provided for @qiblaRoomHall.
  ///
  /// In ar, this message translates to:
  /// **'الصالة'**
  String get qiblaRoomHall;

  /// No description provided for @qiblaRoomOffice.
  ///
  /// In ar, this message translates to:
  /// **'المكتب'**
  String get qiblaRoomOffice;

  /// No description provided for @qiblaRoomOther.
  ///
  /// In ar, this message translates to:
  /// **'غرفة أخرى'**
  String get qiblaRoomOther;

  /// No description provided for @qiblaCameraDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمح باستخدام الكاميرا. يمكنك السماح بها من إعدادات الجهاز، أو متابعة البوصلة.'**
  String get qiblaCameraDenied;

  /// No description provided for @qiblaCameraUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تشغيل الكاميرا على هذا الجهاز.'**
  String get qiblaCameraUnavailable;

  /// No description provided for @qiblaCameraLabel.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكاميرا مع سهم اتجاه القبلة'**
  String get qiblaCameraLabel;

  /// No description provided for @qiblaKaaba.
  ///
  /// In ar, this message translates to:
  /// **'الكعبة'**
  String get qiblaKaaba;

  /// No description provided for @qiblaYou.
  ///
  /// In ar, this message translates to:
  /// **'موقعك'**
  String get qiblaYou;

  /// No description provided for @qiblaDesktopNote.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بوصلة في الحاسوب: اتبع الخط على الخريطة وزاوية الاتجاه من الشمال.'**
  String get qiblaDesktopNote;

  /// No description provided for @qiblaMapOffline.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الخريطة، فرُسم الخط بدونها.'**
  String get qiblaMapOffline;

  /// No description provided for @qiblaMapAttribution.
  ///
  /// In ar, this message translates to:
  /// **'© مساهمو OpenStreetMap'**
  String get qiblaMapAttribution;

  /// No description provided for @qiblaMapLabel.
  ///
  /// In ar, this message translates to:
  /// **'خريطة: خط من {place} إلى الكعبة'**
  String qiblaMapLabel(String place);

  /// No description provided for @qiblaGuideRightSlight.
  ///
  /// In ar, this message translates to:
  /// **'لفّ يميناً قليلاً {deg}°'**
  String qiblaGuideRightSlight(String deg);

  /// No description provided for @qiblaGuideRight.
  ///
  /// In ar, this message translates to:
  /// **'لفّ يميناً {deg}°'**
  String qiblaGuideRight(String deg);

  /// No description provided for @qiblaGuideLeftSlight.
  ///
  /// In ar, this message translates to:
  /// **'لفّ شمالاً قليلاً {deg}°'**
  String qiblaGuideLeftSlight(String deg);

  /// No description provided for @qiblaGuideLeft.
  ///
  /// In ar, this message translates to:
  /// **'لفّ شمالاً {deg}°'**
  String qiblaGuideLeft(String deg);

  /// No description provided for @qiblaToastTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنت الآن في اتجاه القبلة'**
  String get qiblaToastTitle;

  /// No description provided for @qiblaToastSub.
  ///
  /// In ar, this message translates to:
  /// **'ثبّت الجهاز'**
  String get qiblaToastSub;

  /// No description provided for @qiblaBearingRow.
  ///
  /// In ar, this message translates to:
  /// **'الزاوية من الشمال: {deg}°'**
  String qiblaBearingRow(String deg);

  /// No description provided for @qiblaDistanceRow.
  ///
  /// In ar, this message translates to:
  /// **'المسافة: {km} كم'**
  String qiblaDistanceRow(String km);

  /// No description provided for @tafsirSectionTafsirs.
  ///
  /// In ar, this message translates to:
  /// **'التفاسير'**
  String get tafsirSectionTafsirs;

  /// No description provided for @tafsirSectionTranslations.
  ///
  /// In ar, this message translates to:
  /// **'الترجمات'**
  String get tafsirSectionTranslations;

  /// No description provided for @tafsirKeepOne.
  ///
  /// In ar, this message translates to:
  /// **'يبقى نص واحد ظاهرا على الأقل'**
  String get tafsirKeepOne;

  /// No description provided for @tafsirLibrary.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة التفاسير'**
  String get tafsirLibrary;

  /// No description provided for @tafsirLibraryHint.
  ///
  /// In ar, this message translates to:
  /// **'تفاسير أخرى تنزّلها عند الحاجة، تظهر بعد التنزيل في قائمة التفاسير'**
  String get tafsirLibraryHint;

  /// No description provided for @tafsirLibraryAuthor.
  ///
  /// In ar, this message translates to:
  /// **'{author} (ت {year}هـ)'**
  String tafsirLibraryAuthor(String author, String year);

  /// No description provided for @tafsirPackDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get tafsirPackDelete;

  /// No description provided for @tafsirPackDeleteLabel.
  ///
  /// In ar, this message translates to:
  /// **'حذف {title}'**
  String tafsirPackDeleteLabel(String title);

  /// No description provided for @tafsirPackDownloadLabel.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل {title}'**
  String tafsirPackDownloadLabel(String title);

  /// No description provided for @tafsirPackInstalled.
  ///
  /// In ar, this message translates to:
  /// **'منزّل'**
  String get tafsirPackInstalled;

  /// No description provided for @deleteDownloadTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف «{name}»؟'**
  String deleteDownloadTitle(String name);

  /// No description provided for @deleteDownloadBody.
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف من جهازك ويمكنك تنزيله مرة أخرى في أي وقت.'**
  String get deleteDownloadBody;

  /// No description provided for @deleteDownloadSize.
  ///
  /// In ar, this message translates to:
  /// **'تتوفر بحذفه مساحة {size}.'**
  String deleteDownloadSize(String size);

  /// No description provided for @downloadDoneOne.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل تنزيل «{name}»'**
  String downloadDoneOne(String name);

  /// No description provided for @downloadDoneTwo.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل تنزيل «{a}» و«{b}»'**
  String downloadDoneTwo(String a, String b);

  /// No description provided for @downloadDoneMany.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, two{اكتمل تنزيل عنصرين} few{اكتمل تنزيل {n} عناصر} other{اكتمل تنزيل {n} عنصرًا}}'**
  String downloadDoneMany(int count, String n);

  /// No description provided for @downloadFailedOne.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تنزيل «{name}»'**
  String downloadFailedOne(String name);

  /// No description provided for @downloadFailedTwo.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تنزيل «{a}» و«{b}»'**
  String downloadFailedTwo(String a, String b);

  /// No description provided for @downloadFailedMany.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, two{تعذّر تنزيل عنصرين} few{تعذّر تنزيل {n} عناصر} other{تعذّر تنزيل {n} عنصرًا}}'**
  String downloadFailedMany(int count, String n);

  /// No description provided for @tasmeeModelName.
  ///
  /// In ar, this message translates to:
  /// **'نموذج التسميع'**
  String get tasmeeModelName;

  /// No description provided for @tafsirVerseHeader.
  ///
  /// In ar, this message translates to:
  /// **'{surah} · الآية {ayah}'**
  String tafsirVerseHeader(String surah, String ayah);

  /// No description provided for @tafsirPauseVerse.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get tafsirPauseVerse;

  /// No description provided for @tafsirRepeatVerse.
  ///
  /// In ar, this message translates to:
  /// **'كرّر الآية'**
  String get tafsirRepeatVerse;

  /// No description provided for @downloadsSectionTafsir.
  ///
  /// In ar, this message translates to:
  /// **'التفاسير ومعاني القرآن'**
  String get downloadsSectionTafsir;

  /// No description provided for @downloadsGroupTafsir.
  ///
  /// In ar, this message translates to:
  /// **'التفاسير'**
  String get downloadsGroupTafsir;

  /// No description provided for @downloadsGroupSciences.
  ///
  /// In ar, this message translates to:
  /// **'علوم القرآن'**
  String get downloadsGroupSciences;

  /// No description provided for @downloadsGroupTranslations.
  ///
  /// In ar, this message translates to:
  /// **'الترجمات'**
  String get downloadsGroupTranslations;

  /// No description provided for @downloadsSectionTools.
  ///
  /// In ar, this message translates to:
  /// **'أدوات'**
  String get downloadsSectionTools;

  /// No description provided for @downloadsCentury.
  ///
  /// In ar, this message translates to:
  /// **'القرن {n} الهجري'**
  String downloadsCentury(String n);

  /// No description provided for @downloadAllGroup.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل الكل'**
  String get downloadAllGroup;

  /// No description provided for @downloadAllConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل {count} من الكتب؟'**
  String downloadAllConfirmTitle(String count);

  /// No description provided for @downloadAllConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'الحجم الإجمالي: {size}. يُنزَّل في الخلفية، ويمكنك إيقافه في أي وقت.'**
  String downloadAllConfirmBody(String size);

  /// No description provided for @downloadAllConfirmOk.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل'**
  String get downloadAllConfirmOk;

  /// No description provided for @librarySearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو المؤلف'**
  String get librarySearchHint;

  /// No description provided for @libraryFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get libraryFilterAll;

  /// No description provided for @libraryFilterOnDevice.
  ///
  /// In ar, this message translates to:
  /// **'على الجهاز'**
  String get libraryFilterOnDevice;

  /// No description provided for @libraryFilterAvailable.
  ///
  /// In ar, this message translates to:
  /// **'متاح'**
  String get libraryFilterAvailable;

  /// No description provided for @libraryShowInTafsir.
  ///
  /// In ar, this message translates to:
  /// **'إظهار «{title}» في التفسير'**
  String libraryShowInTafsir(String title);

  /// No description provided for @downloadCancelItem.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء تنزيل {title}'**
  String downloadCancelItem(String title);

  /// No description provided for @downloadItem.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل {title}'**
  String downloadItem(String title);

  /// No description provided for @libraryNoMatch.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج'**
  String get libraryNoMatch;

  /// No description provided for @tafsirCoverage.
  ///
  /// In ar, this message translates to:
  /// **'التغطية {percent}٪'**
  String tafsirCoverage(String percent);

  /// No description provided for @tafsirPackNotCovered.
  ///
  /// In ar, this message translates to:
  /// **'لا يذكر «{title}» شيئًا في هذه الآية'**
  String tafsirPackNotCovered(String title);

  /// No description provided for @tafsirPackPreviousCovered.
  ///
  /// In ar, this message translates to:
  /// **'الآية السابقة التي يفسّرها'**
  String get tafsirPackPreviousCovered;

  /// No description provided for @tafsirPackNextCovered.
  ///
  /// In ar, this message translates to:
  /// **'الآية التالية التي يفسّرها'**
  String get tafsirPackNextCovered;

  /// No description provided for @tafsirCoverageFull.
  ///
  /// In ar, this message translates to:
  /// **'القرآن كاملًا'**
  String get tafsirCoverageFull;

  /// No description provided for @tafsirOpenIndex.
  ///
  /// In ar, this message translates to:
  /// **'فتح الفهرس للانتقال إلى سورة أو آية'**
  String get tafsirOpenIndex;

  /// No description provided for @trackerMarkAll.
  ///
  /// In ar, this message translates to:
  /// **'صلّيت الكل'**
  String get trackerMarkAll;

  /// No description provided for @trackerMarkAllHint.
  ///
  /// In ar, this message translates to:
  /// **'يتاح بعد دخول وقت العشاء'**
  String get trackerMarkAllHint;

  /// No description provided for @tasbihPostPrayer.
  ///
  /// In ar, this message translates to:
  /// **'تسبيح ختام الصلاة'**
  String get tasbihPostPrayer;

  /// No description provided for @tasbihPostPrayer99.
  ///
  /// In ar, this message translates to:
  /// **'٩٩: ثلاث وثلاثون لكلٍّ'**
  String get tasbihPostPrayer99;

  /// No description provided for @tasbihPostPrayer100.
  ///
  /// In ar, this message translates to:
  /// **'١٠٠: والتمام بالتهليل'**
  String get tasbihPostPrayer100;

  /// Home next-prayer card
  ///
  /// In ar, this message translates to:
  /// **'الصلاة القادمة'**
  String get nextPrayerLabel;

  /// Home next-prayer card: the adhan time of the next prayer
  ///
  /// In ar, this message translates to:
  /// **'الأذان {time}'**
  String nextPrayerAdhanAt(String time);

  /// Home next-prayer card
  ///
  /// In ar, this message translates to:
  /// **'اختر مدينتك لتظهر الصلاة القادمة والوقت المتبقي على أذانها.'**
  String get nextPrayerSetupBody;

  /// Home next-prayer card
  ///
  /// In ar, this message translates to:
  /// **'يفتح مواقيت الصلاة'**
  String get nextPrayerOpenHint;

  /// Home continue-reading arch: the capsule button's label
  ///
  /// In ar, this message translates to:
  /// **'تابع القراءة'**
  String get homeContinueButton;

  /// Home hifz card: juz ladder
  ///
  /// In ar, this message translates to:
  /// **'محفوظ'**
  String get hifzLadderMemorized;

  /// Home hifz card: juz ladder
  ///
  /// In ar, this message translates to:
  /// **'متقن'**
  String get hifzLadderMastered;

  /// Home hifz card: juz ladder
  ///
  /// In ar, this message translates to:
  /// **'من الجزء ١ إلى ٣٠'**
  String get hifzLadderRange;

  /// Home hifz card: juz ladder
  ///
  /// In ar, this message translates to:
  /// **'الجزء {juz}: محفوظ {memorized}٪، متقن {mastered}٪'**
  String hifzLadderJuz(String juz, String memorized, String mastered);

  /// No description provided for @downloadsStorageTitle.
  ///
  /// In ar, this message translates to:
  /// **'المساحة المستخدمة'**
  String get downloadsStorageTitle;

  /// No description provided for @downloadsStorageTotal.
  ///
  /// In ar, this message translates to:
  /// **'{size} على جهازك'**
  String downloadsStorageTotal(String size);

  /// No description provided for @downloadsStorageOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get downloadsStorageOther;

  /// No description provided for @downloadsSizeGb.
  ///
  /// In ar, this message translates to:
  /// **'{gb} جيجا'**
  String downloadsSizeGb(String gb);

  /// No description provided for @downloadsSearchAll.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في كل التحميلات…'**
  String get downloadsSearchAll;

  /// No description provided for @downloadsSearchSection.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في هذا القسم…'**
  String get downloadsSearchSection;

  /// No description provided for @downloadsActiveBanner.
  ///
  /// In ar, this message translates to:
  /// **'{count} قيد التحميل · {percent}'**
  String downloadsActiveBanner(String count, String percent);

  /// No description provided for @downloadsActiveShow.
  ///
  /// In ar, this message translates to:
  /// **'عرض'**
  String get downloadsActiveShow;

  /// No description provided for @downloadsActiveTitle.
  ///
  /// In ar, this message translates to:
  /// **'التحميلات الجارية'**
  String get downloadsActiveTitle;

  /// No description provided for @downloadsActiveNone.
  ///
  /// In ar, this message translates to:
  /// **'لا تحميلات جارية الآن'**
  String get downloadsActiveNone;

  /// No description provided for @downloadsTileOnDevice.
  ///
  /// In ar, this message translates to:
  /// **'{count} على جهازك · {size}'**
  String downloadsTileOnDevice(String count, String size);

  /// No description provided for @downloadsTileNone.
  ///
  /// In ar, this message translates to:
  /// **'{count} متاح للتنزيل'**
  String downloadsTileNone(String count);

  /// No description provided for @downloadsCountOf.
  ///
  /// In ar, this message translates to:
  /// **'{count} من {total}'**
  String downloadsCountOf(String count, String total);

  /// No description provided for @downloadsHeaderOnDevice.
  ///
  /// In ar, this message translates to:
  /// **'على جهازك'**
  String get downloadsHeaderOnDevice;

  /// No description provided for @downloadsHeaderAvailable.
  ///
  /// In ar, this message translates to:
  /// **'متاح للتنزيل'**
  String get downloadsHeaderAvailable;

  /// No description provided for @downloadsFilterOnDevice.
  ///
  /// In ar, this message translates to:
  /// **'على جهازي'**
  String get downloadsFilterOnDevice;

  /// No description provided for @adhanSettingsCard.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الأذان'**
  String get adhanSettingsCard;

  /// No description provided for @searchScopeTooltip.
  ///
  /// In ar, this message translates to:
  /// **'النطاق: {scope}'**
  String searchScopeTooltip(String scope);

  /// No description provided for @backAgainToExit.
  ///
  /// In ar, this message translates to:
  /// **'اضغط مرة أخرى للخروج'**
  String get backAgainToExit;

  /// Home arch before any reading: the capsule button's label; opens the mushaf at Al-Fatiha
  ///
  /// In ar, this message translates to:
  /// **'ابدأ القراءة'**
  String get homeStartButton;

  /// No description provided for @adhanPreviewMissing.
  ///
  /// In ar, this message translates to:
  /// **'صوت المؤذن المختار غير محمّل على الجهاز. حمّله من مكتبة الأذان أولًا.'**
  String get adhanPreviewMissing;

  /// No description provided for @settingsGroupDesktop.
  ///
  /// In ar, this message translates to:
  /// **'على الكمبيوتر'**
  String get settingsGroupDesktop;

  /// No description provided for @desktopPlaceMac.
  ///
  /// In ar, this message translates to:
  /// **'في شريط القوائم أعلى الشاشة'**
  String get desktopPlaceMac;

  /// No description provided for @desktopPlaceWindows.
  ///
  /// In ar, this message translates to:
  /// **'بجانب الساعة'**
  String get desktopPlaceWindows;

  /// No description provided for @desktopPlaceLinux.
  ///
  /// In ar, this message translates to:
  /// **'في شريط النظام'**
  String get desktopPlaceLinux;

  /// No description provided for @desktopCloseAskTitle.
  ///
  /// In ar, this message translates to:
  /// **'إبقاء تبيان يعمل في الخلفية؟'**
  String get desktopCloseAskTitle;

  /// No description provided for @desktopCloseAskBody.
  ///
  /// In ar, this message translates to:
  /// **'لديك تنبيهات مفعّلة، مثل الأذان أو الأذكار، ولن تصل إذا أُغلق التطبيق تمامًا. يمكن أن يبقى يعمل {place} ويبدأ مع تشغيل الجهاز، ويمكنك تغيير ذلك من الإعدادات.'**
  String desktopCloseAskBody(String place);

  /// No description provided for @desktopCloseKeep.
  ///
  /// In ar, this message translates to:
  /// **'إبقاؤه في الخلفية'**
  String get desktopCloseKeep;

  /// No description provided for @desktopCloseQuit.
  ///
  /// In ar, this message translates to:
  /// **'إغلاقه تمامًا'**
  String get desktopCloseQuit;

  /// No description provided for @desktopOnClose.
  ///
  /// In ar, this message translates to:
  /// **'عند إغلاق النافذة'**
  String get desktopOnClose;

  /// No description provided for @desktopCloseBackground.
  ///
  /// In ar, this message translates to:
  /// **'يبقى يعمل في الخلفية'**
  String get desktopCloseBackground;

  /// No description provided for @desktopCloseBackgroundHint.
  ///
  /// In ar, this message translates to:
  /// **'تبقى أيقونة تبيان {place}، فيصل الأذان والتذكيرات'**
  String desktopCloseBackgroundHint(String place);

  /// No description provided for @desktopCloseQuitOption.
  ///
  /// In ar, this message translates to:
  /// **'يُغلق تمامًا'**
  String get desktopCloseQuitOption;

  /// No description provided for @desktopCloseQuitHint.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي التطبيق مع النافذة، ولا يُسمع الأذان حتى تفتحه'**
  String get desktopCloseQuitHint;

  /// No description provided for @desktopCloseAskOption.
  ///
  /// In ar, this message translates to:
  /// **'يسأل عند الإغلاق'**
  String get desktopCloseAskOption;

  /// No description provided for @desktopCloseAskHint.
  ///
  /// In ar, this message translates to:
  /// **'إذا كان لديك تنبيه مفعّل'**
  String get desktopCloseAskHint;

  /// No description provided for @desktopOnMinimize.
  ///
  /// In ar, this message translates to:
  /// **'عند التصغير'**
  String get desktopOnMinimize;

  /// No description provided for @desktopMinimizeNormal.
  ///
  /// In ar, this message translates to:
  /// **'يُصغَّر إلى {bar}'**
  String desktopMinimizeNormal(String bar);

  /// No description provided for @desktopMinimizeTray.
  ///
  /// In ar, this message translates to:
  /// **'يختفي وتبقى أيقونته {place}'**
  String desktopMinimizeTray(String place);

  /// No description provided for @desktopTaskbar.
  ///
  /// In ar, this message translates to:
  /// **'شريط المهام'**
  String get desktopTaskbar;

  /// No description provided for @desktopTaskbarMac.
  ///
  /// In ar, this message translates to:
  /// **'شريط Dock'**
  String get desktopTaskbarMac;

  /// No description provided for @backgroundExitTitle.
  ///
  /// In ar, this message translates to:
  /// **'إبقاء تبيان في الخلفية؟'**
  String get backgroundExitTitle;

  /// No description provided for @backgroundExitBody.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك الرجوع إلى الشاشة الرئيسية للجهاز وإبقاء تبيان في الخلفية.'**
  String get backgroundExitBody;

  /// No description provided for @backgroundExitRemember.
  ///
  /// In ar, this message translates to:
  /// **'تذكّر اختياري دائمًا'**
  String get backgroundExitRemember;

  /// No description provided for @backgroundExitReset.
  ///
  /// In ar, this message translates to:
  /// **'إعادة ضبط اختيار الإبقاء في الخلفية'**
  String get backgroundExitReset;

  /// No description provided for @desktopRememberChoice.
  ///
  /// In ar, this message translates to:
  /// **'تذكّر اختياري'**
  String get desktopRememberChoice;

  /// No description provided for @desktopShortcutAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة اختصار على سطح المكتب'**
  String get desktopShortcutAdd;

  /// No description provided for @desktopShortcutDone.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف اختصار تبيان إلى سطح المكتب'**
  String get desktopShortcutDone;

  /// No description provided for @desktopShortcutFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت إضافة الاختصار إلى سطح المكتب'**
  String get desktopShortcutFailed;

  /// No description provided for @desktopQuitAskTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء تبيان؟'**
  String get desktopQuitAskTitle;

  /// No description provided for @desktopQuitAskBody.
  ///
  /// In ar, this message translates to:
  /// **'لديك تنبيهات مفعّلة، مثل الأذان أو الأذكار. إذا أُنهي التطبيق فلن يُسمع الأذان حتى تفتحه مرة أخرى. يمكن أن يبقى يعمل {place}.'**
  String desktopQuitAskBody(String place);

  /// No description provided for @homeMushafHint.
  ///
  /// In ar, this message translates to:
  /// **'القراءة في صفحات المصحف'**
  String get homeMushafHint;

  /// No description provided for @homeListenHint.
  ///
  /// In ar, this message translates to:
  /// **'التلاوات والقرّاء'**
  String get homeListenHint;

  /// No description provided for @sgDays.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{يوم واحد} =2{يومان} few{{count} أيام} many{{count} يومًا} other{{count} يوم}}'**
  String sgDays(int n, String count);

  /// No description provided for @sgPages.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{صفحة واحدة} =2{صفحتان} few{{count} صفحات} many{{count} صفحة} other{{count} صفحة}}'**
  String sgPages(int n, String count);

  /// Pages in the accusative/genitive case (object, after a preposition).
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{صفحة واحدة} =2{صفحتين} few{{count} صفحات} many{{count} صفحة} other{{count} صفحة}}'**
  String sgPagesObl(int n, String count);

  /// Days in the accusative/genitive case (after a preposition).
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{يوم واحد} =2{يومين} few{{count} أيام} many{{count} يومًا} other{{count} يوم}}'**
  String sgDaysObl(int n, String count);

  /// «بـ» + days: the margin of a lateness or an advance.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{بيوم واحد} =2{بيومين} few{بـ{count} أيام} many{بـ{count} يومًا} other{بـ{count} يوم}}'**
  String sgDaysBy(int n, String count);

  /// No description provided for @sgWords.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{كلمة واحدة} =2{كلمتان} few{{count} كلمات} many{{count} كلمة} other{{count} كلمة}}'**
  String sgWords(int n, String count);

  /// No description provided for @sgSessions.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{جلسة واحدة} =2{جلستان} few{{count} جلسات} many{{count} جلسة} other{{count} جلسة}}'**
  String sgSessions(int n, String count);

  /// No description provided for @sgNotes.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{ملاحظة واحدة} =2{ملاحظتان} few{{count} ملاحظات} many{{count} ملاحظة} other{{count} ملاحظة}}'**
  String sgNotes(int n, String count);

  /// No description provided for @sgMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{دقيقة واحدة} =2{دقيقتين} few{{count} دقائق} many{{count} دقيقة} other{{count} دقيقة}}'**
  String sgMinutes(int n, String count);

  /// No description provided for @sgTimes.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{مرة واحدة} =2{مرتان} few{{count} مرات} many{{count} مرة} other{{count} مرة}}'**
  String sgTimes(int n, String count);

  /// No description provided for @sgSurahs.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{سورة واحدة} =2{سورتان} few{{count} سور} many{{count} سورة} other{{count} سورة}}'**
  String sgSurahs(int n, String count);

  /// No description provided for @sgKindMemoryReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الحفظ'**
  String get sgKindMemoryReview;

  /// No description provided for @sgKindMutashabihat.
  ///
  /// In ar, this message translates to:
  /// **'المتشابهات'**
  String get sgKindMutashabihat;

  /// No description provided for @sgKindWirdPace.
  ///
  /// In ar, this message translates to:
  /// **'الورد'**
  String get sgKindWirdPace;

  /// No description provided for @sgKindKhatmaSchedule.
  ///
  /// In ar, this message translates to:
  /// **'الختمة في موعدها'**
  String get sgKindKhatmaSchedule;

  /// No description provided for @sgKindAdhanIqama.
  ///
  /// In ar, this message translates to:
  /// **'بين الأذان والإقامة'**
  String get sgKindAdhanIqama;

  /// No description provided for @sgKindReflectVerses.
  ///
  /// In ar, this message translates to:
  /// **'آيات للتدبّر'**
  String get sgKindReflectVerses;

  /// No description provided for @sgKindAfterLapse.
  ///
  /// In ar, this message translates to:
  /// **'بعد الانقطاع'**
  String get sgKindAfterLapse;

  /// No description provided for @sgKindWeeklySummary.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الأسبوع'**
  String get sgKindWeeklySummary;

  /// No description provided for @sgKindReflectionNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات التدبّر'**
  String get sgKindReflectionNotes;

  /// No description provided for @sgKindTafsir.
  ///
  /// In ar, this message translates to:
  /// **'التفسير'**
  String get sgKindTafsir;

  /// No description provided for @sgKindAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'التسبيح والأذكار'**
  String get sgKindAdhkar;

  /// No description provided for @sgKindDiscover.
  ///
  /// In ar, this message translates to:
  /// **'اكتشف تبيان'**
  String get sgKindDiscover;

  /// No description provided for @sgLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقًا'**
  String get sgLater;

  /// No description provided for @sgWhy.
  ///
  /// In ar, this message translates to:
  /// **'لماذا؟'**
  String get sgWhy;

  /// No description provided for @sgWhyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لماذا هذا الاقتراح؟'**
  String get sgWhyTitle;

  /// No description provided for @sgKindOff.
  ///
  /// In ar, this message translates to:
  /// **'لا تقترح هذا النوع مرة أخرى'**
  String get sgKindOff;

  /// No description provided for @sgKindOffDone.
  ///
  /// In ar, this message translates to:
  /// **'لن يُقترح هذا النوع. يمكنك إعادته من الإعدادات.'**
  String get sgKindOffDone;

  /// No description provided for @sgOnDevice.
  ///
  /// In ar, this message translates to:
  /// **'هذه المعلومات محسوبة على جهازك فقط، ولا يخرج منها شيء إلى أي خادم.'**
  String get sgOnDevice;

  /// No description provided for @sgVerse.
  ///
  /// In ar, this message translates to:
  /// **'{surah} {ayah}'**
  String sgVerse(String surah, String ayah);

  /// No description provided for @sgMemoryTitle.
  ///
  /// In ar, this message translates to:
  /// **'سورة {surah} تحتاج مراجعة'**
  String sgMemoryTitle(String surah);

  /// No description provided for @sgMemoryDueBody.
  ///
  /// In ar, this message translates to:
  /// **'حلّ موعد مراجعتها منذ {days}.'**
  String sgMemoryDueBody(String days);

  /// No description provided for @sgMemoryDueToday.
  ///
  /// In ar, this message translates to:
  /// **'حلّ موعد مراجعتها اليوم.'**
  String get sgMemoryDueToday;

  /// No description provided for @sgMemorySlipsBody.
  ///
  /// In ar, this message translates to:
  /// **'{words} في تسميعك الأخير لها.'**
  String sgMemorySlipsBody(String words);

  /// No description provided for @sgTasmeeNow.
  ///
  /// In ar, this message translates to:
  /// **'سمّع الآن'**
  String get sgTasmeeNow;

  /// No description provided for @sgMutTitle.
  ///
  /// In ar, this message translates to:
  /// **'تخلط بين آيتين متشابهتين'**
  String get sgMutTitle;

  /// No description provided for @sgMutBody.
  ///
  /// In ar, this message translates to:
  /// **'{a} و{b}.'**
  String sgMutBody(String a, String b);

  /// No description provided for @sgMutAction.
  ///
  /// In ar, this message translates to:
  /// **'قارن الآيتين'**
  String get sgMutAction;

  /// No description provided for @sgWirdTitle.
  ///
  /// In ar, this message translates to:
  /// **'بقيت {pages} لإتمام الجزء {juz}'**
  String sgWirdTitle(String pages, String juz);

  /// No description provided for @sgWirdTitleNoJuz.
  ///
  /// In ar, this message translates to:
  /// **'بقيت {pages} من ورد اليوم'**
  String sgWirdTitleNoJuz(String pages);

  /// No description provided for @sgWirdBody.
  ///
  /// In ar, this message translates to:
  /// **'نحو {minutes} بسرعتك المعتادة.'**
  String sgWirdBody(String minutes);

  /// No description provided for @sgReadNow.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الآن'**
  String get sgReadNow;

  /// No description provided for @sgLateTitle.
  ///
  /// In ar, this message translates to:
  /// **'على سرعتك ستختم بعد موعدك {days}'**
  String sgLateTitle(String days);

  /// No description provided for @sgLateBody.
  ///
  /// In ar, this message translates to:
  /// **'أنت متأخر {pages}، ويمكنك تعديل الوتيرة.'**
  String sgLateBody(String pages);

  /// No description provided for @sgLateAction.
  ///
  /// In ar, this message translates to:
  /// **'عدّل الوتيرة'**
  String get sgLateAction;

  /// No description provided for @sgIqamaTitle.
  ///
  /// In ar, this message translates to:
  /// **'لديك نحو {minutes}: {pages} من وردك'**
  String sgIqamaTitle(String minutes, String pages);

  /// No description provided for @sgIqamaBody.
  ///
  /// In ar, this message translates to:
  /// **'يظهر هذا بعد الأذان فقط.'**
  String get sgIqamaBody;

  /// No description provided for @sgReflectTitle.
  ///
  /// In ar, this message translates to:
  /// **'آية قريبة في المعنى من ملاحظتك الأخيرة'**
  String get sgReflectTitle;

  /// No description provided for @sgReflectBody.
  ///
  /// In ar, this message translates to:
  /// **'{verse}، وجدها البحث بالمعنى في التطبيق.'**
  String sgReflectBody(String verse);

  /// No description provided for @sgReflectAction.
  ///
  /// In ar, this message translates to:
  /// **'تدبّر الآية'**
  String get sgReflectAction;

  /// No description provided for @sgLapseTitle.
  ///
  /// In ar, this message translates to:
  /// **'ورد أخفّ ليومين حتى تعود لعادتك'**
  String get sgLapseTitle;

  /// No description provided for @sgLapseBody.
  ///
  /// In ar, this message translates to:
  /// **'{pages} بدل {usual}.'**
  String sgLapseBody(String pages, String usual);

  /// No description provided for @sgStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get sgStart;

  /// No description provided for @sgWeekTitle.
  ///
  /// In ar, this message translates to:
  /// **'أسبوعك مع القرآن'**
  String get sgWeekTitle;

  /// No description provided for @sgWeekBody.
  ///
  /// In ar, this message translates to:
  /// **'{pages} في {days}، وسمّعت {surahs}.'**
  String sgWeekBody(String pages, String days, String surahs);

  /// The week with no surah recited.
  ///
  /// In ar, this message translates to:
  /// **'{pages} في {days}.'**
  String sgWeekBodyRead(String pages, String days);

  /// Surahs as an object («سمّعت سورتين»).
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{سورة واحدة} =2{سورتين} few{{count} سور} many{{count} سورة} other{{count} سورة}}'**
  String sgSurahsObl(int n, String count);

  /// No description provided for @sgWeekWeakest.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج سورة {surah} إلى مراجعة هذا الأسبوع.'**
  String sgWeekWeakest(String surah);

  /// No description provided for @sgWeekAction.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بسورة {surah}'**
  String sgWeekAction(String surah);

  /// No description provided for @sgWeekOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح الملخص'**
  String get sgWeekOpen;

  /// No description provided for @sgNotesTitle.
  ///
  /// In ar, this message translates to:
  /// **'لك {notes} على سورة {surah}'**
  String sgNotesTitle(String notes, String surah);

  /// No description provided for @sgNotesBody.
  ///
  /// In ar, this message translates to:
  /// **'اقرأها قبل ورد اليوم.'**
  String get sgNotesBody;

  /// No description provided for @sgNotesAction.
  ///
  /// In ar, this message translates to:
  /// **'افتح الملاحظات'**
  String get sgNotesAction;

  /// No description provided for @sgTafsirTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفسير ورد اليوم جاهز'**
  String get sgTafsirTitle;

  /// No description provided for @sgTafsirBody.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ من {verse}.'**
  String sgTafsirBody(String verse);

  /// No description provided for @sgTafsirAction.
  ///
  /// In ar, this message translates to:
  /// **'افتح التفسير'**
  String get sgTafsirAction;

  /// No description provided for @sgAdhkarMorningTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم تقرأ أذكار الصباح بعد'**
  String get sgAdhkarMorningTitle;

  /// No description provided for @sgAdhkarEveningTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم تقرأ أذكار المساء بعد'**
  String get sgAdhkarEveningTitle;

  /// No description provided for @sgAdhkarBody.
  ///
  /// In ar, this message translates to:
  /// **'مضى وقتك المعتاد لها.'**
  String get sgAdhkarBody;

  /// No description provided for @sgAdhkarAction.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الأذكار'**
  String get sgAdhkarAction;

  /// No description provided for @sgDiscTasmeeTitle.
  ///
  /// In ar, this message translates to:
  /// **'تبيان يسمع تلاوتك ويصحّحها'**
  String get sgDiscTasmeeTitle;

  /// No description provided for @sgDiscTasmeeBody.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ من حفظك، ويُظهر لك التطبيق مواضع الخطأ كلمةً كلمة، على جهازك دون إنترنت.'**
  String get sgDiscTasmeeBody;

  /// No description provided for @sgDiscTasmeeAction.
  ///
  /// In ar, this message translates to:
  /// **'جرّب التسميع'**
  String get sgDiscTasmeeAction;

  /// No description provided for @sgDiscWidgetTitle.
  ///
  /// In ar, this message translates to:
  /// **'ضع آية اليوم على الشاشة الرئيسية لهاتفك'**
  String get sgDiscWidgetTitle;

  /// No description provided for @sgDiscWidgetBody.
  ///
  /// In ar, this message translates to:
  /// **'أدوات تبيان تعرض الآية وورد اليوم دون فتح التطبيق.'**
  String get sgDiscWidgetBody;

  /// No description provided for @sgDiscWidgetAction.
  ///
  /// In ar, this message translates to:
  /// **'اعرف الطريقة'**
  String get sgDiscWidgetAction;

  /// No description provided for @sgDiscNightTitle.
  ///
  /// In ar, this message translates to:
  /// **'جرّب الوضع الليلي للقراءة مساءً'**
  String get sgDiscNightTitle;

  /// No description provided for @sgDiscNightBody.
  ///
  /// In ar, this message translates to:
  /// **'تقرأ ليلًا بالشكل الفاتح.'**
  String get sgDiscNightBody;

  /// No description provided for @sgDiscNightAction.
  ///
  /// In ar, this message translates to:
  /// **'افتح المظهر'**
  String get sgDiscNightAction;

  /// No description provided for @sgDiscTafsirTitle.
  ///
  /// In ar, this message translates to:
  /// **'نزّل التفسير للقراءة دون إنترنت'**
  String get sgDiscTafsirTitle;

  /// No description provided for @sgDiscTafsirBody.
  ///
  /// In ar, this message translates to:
  /// **'تفتح التفسير كثيرًا، ويمكنك تنزيل تفاسير أخرى إلى جهازك.'**
  String get sgDiscTafsirBody;

  /// No description provided for @sgDiscTafsirAction.
  ///
  /// In ar, this message translates to:
  /// **'افتح التنزيلات'**
  String get sgDiscTafsirAction;

  /// No description provided for @sgDiscQiblaTitle.
  ///
  /// In ar, this message translates to:
  /// **'احفظ القبلة في أماكنك'**
  String get sgDiscQiblaTitle;

  /// No description provided for @sgDiscQiblaBody.
  ///
  /// In ar, this message translates to:
  /// **'تفتح القبلة كثيرًا؛ احفظ اتجاهها في «أماكني».'**
  String get sgDiscQiblaBody;

  /// No description provided for @sgDiscQiblaAction.
  ///
  /// In ar, this message translates to:
  /// **'افتح أماكني'**
  String get sgDiscQiblaAction;

  /// No description provided for @syncGroupTitle.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة بين أجهزتك'**
  String get syncGroupTitle;

  /// No description provided for @sgDiscSyncTitle.
  ///
  /// In ar, this message translates to:
  /// **'زامن بين أجهزتك'**
  String get sgDiscSyncTitle;

  /// No description provided for @sgDiscSyncBody.
  ///
  /// In ar, this message translates to:
  /// **'فعّل المزامنة مرة واحدة، وتنتقل الفواصل والعلامات والختمات والمسبحة بين أجهزتك تلقائيًا عبر حسابك أنت، دون حساب في تبيان.'**
  String get sgDiscSyncBody;

  /// No description provided for @sgDiscSyncAction.
  ///
  /// In ar, this message translates to:
  /// **'افتح المزامنة'**
  String get sgDiscSyncAction;

  /// No description provided for @sgRsSrsDue.
  ///
  /// In ar, this message translates to:
  /// **'حلّ موعد مراجعتها في المراجعة المتباعدة منذ {days}.'**
  String sgRsSrsDue(String days);

  /// No description provided for @sgRsSrsToday.
  ///
  /// In ar, this message translates to:
  /// **'حلّ اليوم موعد مراجعتها في المراجعة المتباعدة.'**
  String get sgRsSrsToday;

  /// No description provided for @sgRsMistakes.
  ///
  /// In ar, this message translates to:
  /// **'في تسميعك الأخير لسورة {surah}: {words}.'**
  String sgRsMistakes(String surah, String words);

  /// No description provided for @sgRsConfused.
  ///
  /// In ar, this message translates to:
  /// **'تكرّر الخلط بين الآيتين في {sessions} تسميع.'**
  String sgRsConfused(String sessions);

  /// No description provided for @sgRsWirdLeft.
  ///
  /// In ar, this message translates to:
  /// **'بقي من ورد اليوم {pages}، نحو {minutes}.'**
  String sgRsWirdLeft(String pages, String minutes);

  /// No description provided for @sgRsLate.
  ///
  /// In ar, this message translates to:
  /// **'على سرعتك الحالية تنتهي الختمة بعد موعدها {days}.'**
  String sgRsLate(String days);

  /// No description provided for @sgRsAdhan.
  ///
  /// In ar, this message translates to:
  /// **'أُذِّن للصلاة قبل قليل، وفي وردك صفحات باقية.'**
  String get sgRsAdhan;

  /// No description provided for @sgRsLatestNote.
  ///
  /// In ar, this message translates to:
  /// **'كتبت ملاحظتك الأخيرة على {verse}.'**
  String sgRsLatestNote(String verse);

  /// No description provided for @sgRsMeaning.
  ///
  /// In ar, this message translates to:
  /// **'وُجدت الآية بالبحث بالمعنى في التطبيق، على جهازك.'**
  String get sgRsMeaning;

  /// No description provided for @sgRsNoReading.
  ///
  /// In ar, this message translates to:
  /// **'لم تقرأ منذ {days}.'**
  String sgRsNoReading(String days);

  /// No description provided for @sgRsFriday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم الجمعة، وهذا ملخص أسبوعك.'**
  String get sgRsFriday;

  /// No description provided for @sgRsNotes.
  ///
  /// In ar, this message translates to:
  /// **'كتبت {notes} على سورة {surah}، وفيها ورد اليوم.'**
  String sgRsNotes(String notes, String surah);

  /// No description provided for @sgRsTafsir.
  ///
  /// In ar, this message translates to:
  /// **'فتحت التفسير {uses}.'**
  String sgRsTafsir(String uses);

  /// No description provided for @sgRsAdhkarMorning.
  ///
  /// In ar, this message translates to:
  /// **'مضى وقتك المعتاد لأذكار الصباح ولم تُقرأ بعد.'**
  String get sgRsAdhkarMorning;

  /// No description provided for @sgRsAdhkarEvening.
  ///
  /// In ar, this message translates to:
  /// **'مضى وقتك المعتاد لأذكار المساء ولم تُقرأ بعد.'**
  String get sgRsAdhkarEvening;

  /// No description provided for @sgRsUnused.
  ///
  /// In ar, this message translates to:
  /// **'لم تستخدم هذه الميزة بعد، ولا يُقترح عليك إلا مرة واحدة.'**
  String get sgRsUnused;

  /// No description provided for @sgSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاقتراحات'**
  String get sgSettingsTitle;

  /// No description provided for @sgSettingsHint.
  ///
  /// In ar, this message translates to:
  /// **'كارت واحد في الرئيسية يتعلّم من قراءتك على جهازك'**
  String get sgSettingsHint;

  /// No description provided for @sgSettingsCard.
  ///
  /// In ar, this message translates to:
  /// **'كارت الاقتراحات في الرئيسية'**
  String get sgSettingsCard;

  /// No description provided for @sgSettingsNotify.
  ///
  /// In ar, this message translates to:
  /// **'إشعار الاقتراحات'**
  String get sgSettingsNotify;

  /// No description provided for @sgSettingsNotifyHint.
  ///
  /// In ar, this message translates to:
  /// **'إشعار واحد في اليوم على الأكثر، في وقت قراءتك المعتاد، ويُدمج مع تذكير الورد.'**
  String get sgSettingsNotifyHint;

  /// No description provided for @sgSettingsKinds.
  ///
  /// In ar, this message translates to:
  /// **'الأنواع'**
  String get sgSettingsKinds;

  /// No description provided for @sgSettingsPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'تُحسب الاقتراحات على جهازك من قراءتك وتسميعك، ولا يخرج منها شيء إلى أي خادم. وما تعلّمه التطبيق يُنسخ احتياطيًا ويتزامن مع أجهزتك عبر حسابك فقط.'**
  String get sgSettingsPrivacy;

  /// No description provided for @sgClear.
  ///
  /// In ar, this message translates to:
  /// **'امسح ما تعلّمه التطبيق'**
  String get sgClear;

  /// No description provided for @sgClearConfirm.
  ///
  /// In ar, this message translates to:
  /// **'سيُمسح ما تعلّمه التطبيق على هذا الجهاز، وعلى أجهزتك الأخرى عند المزامنة. لا تتأثر قراءتك ولا حفظك ولا ملاحظاتك.'**
  String get sgClearConfirm;

  /// No description provided for @sgClearDone.
  ///
  /// In ar, this message translates to:
  /// **'مُسح ما تعلّمه التطبيق.'**
  String get sgClearDone;

  /// No description provided for @sgCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get sgCancel;

  /// No description provided for @sgMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get sgMore;

  /// No description provided for @sgRamadanPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة خطة رمضان'**
  String get sgRamadanPreview;

  /// No description provided for @sgNotifyChannel.
  ///
  /// In ar, this message translates to:
  /// **'الاقتراحات'**
  String get sgNotifyChannel;

  /// No description provided for @sgNotifyTitle.
  ///
  /// In ar, this message translates to:
  /// **'تبيان'**
  String get sgNotifyTitle;

  /// No description provided for @sgCompareTitle.
  ///
  /// In ar, this message translates to:
  /// **'آيتان متشابهتان'**
  String get sgCompareTitle;

  /// No description provided for @sgCompareHint.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات المختلفة بين الآيتين مميّزة.'**
  String get sgCompareHint;

  /// No description provided for @sgCompareTasmee.
  ///
  /// In ar, this message translates to:
  /// **'سمّع الآيتين'**
  String get sgCompareTasmee;

  /// No description provided for @hpTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطة الحفظ'**
  String get hpTitle;

  /// No description provided for @hpNewToday.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ الجديد اليوم'**
  String get hpNewToday;

  /// No description provided for @hpNewAmount.
  ///
  /// In ar, this message translates to:
  /// **'{verses} من سورة {surah}'**
  String hpNewAmount(String verses, String surah);

  /// No description provided for @hpLowered.
  ///
  /// In ar, this message translates to:
  /// **'خُفّضت من {base} لأن تثبيت الأسبوع الماضي {retention}. حين يتجاوز ٨٥٪ تعود إلى {base}.'**
  String hpLowered(String base, String retention);

  /// No description provided for @hpRaised.
  ///
  /// In ar, this message translates to:
  /// **'رُفعت من {base} لأن تثبيت الأسبوع الماضي {retention}.'**
  String hpRaised(String base, String retention);

  /// No description provided for @hpKept.
  ///
  /// In ar, this message translates to:
  /// **'تثبيت الأسبوع الماضي {retention}، فبقي المقدار كما هو.'**
  String hpKept(String retention);

  /// No description provided for @hpNoData.
  ///
  /// In ar, this message translates to:
  /// **'لا تسميع في الأسبوع الماضي بعد؛ المقدار المعتاد {base}.'**
  String hpNoData(String base);

  /// No description provided for @hpWeekly.
  ///
  /// In ar, this message translates to:
  /// **'تثبيت كل أسبوع'**
  String get hpWeekly;

  /// No description provided for @hpThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'هذا الأسبوع'**
  String get hpThisWeek;

  /// No description provided for @hpStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الحفظ'**
  String get hpStart;

  /// No description provided for @hpReviewFirst.
  ///
  /// In ar, this message translates to:
  /// **'راجع أولًا'**
  String get hpReviewFirst;

  /// No description provided for @hpReviewToday.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة اليوم'**
  String get hpReviewToday;

  /// No description provided for @hpWeakVerses.
  ///
  /// In ar, this message translates to:
  /// **'آيات ضعيفة'**
  String get hpWeakVerses;

  /// No description provided for @hpPace.
  ///
  /// In ar, this message translates to:
  /// **'الوتيرة المقترحة'**
  String get hpPace;

  /// No description provided for @hpPaceValue.
  ///
  /// In ar, this message translates to:
  /// **'{from}–{to} آيات يوميًا'**
  String hpPaceValue(String from, String to);

  /// No description provided for @hpNothingDue.
  ///
  /// In ar, this message translates to:
  /// **'لا مراجعة مستحقة'**
  String get hpNothingDue;

  /// No description provided for @hpReviewNote.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة تسبق الحفظ الجديد دائمًا.'**
  String get hpReviewNote;

  /// No description provided for @hpDone.
  ///
  /// In ar, this message translates to:
  /// **'أتممت المصحف حفظًا، فالخطة مراجعة فقط.'**
  String get hpDone;

  /// No description provided for @jrTitle.
  ///
  /// In ar, this message translates to:
  /// **'رحلة سورة {surah}'**
  String jrTitle(String surah);

  /// No description provided for @jrRead.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ السورة'**
  String get jrRead;

  /// No description provided for @jrListen.
  ///
  /// In ar, this message translates to:
  /// **'استمع إليها'**
  String get jrListen;

  /// No description provided for @jrTafsir.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ تفسيرها'**
  String get jrTafsir;

  /// No description provided for @jrTadabbur.
  ///
  /// In ar, this message translates to:
  /// **'تدبّر آية'**
  String get jrTadabbur;

  /// No description provided for @jrMemorize.
  ///
  /// In ar, this message translates to:
  /// **'احفظها'**
  String get jrMemorize;

  /// No description provided for @jrTasmee.
  ///
  /// In ar, this message translates to:
  /// **'سمّعها'**
  String get jrTasmee;

  /// No description provided for @jrContinue.
  ///
  /// In ar, this message translates to:
  /// **'تابع: {step}'**
  String jrContinue(String step);

  /// No description provided for @jrDone.
  ///
  /// In ar, this message translates to:
  /// **'أتممت رحلة هذه السورة.'**
  String get jrDone;

  /// No description provided for @jrHint.
  ///
  /// In ar, this message translates to:
  /// **'الخطوات تُسجَّل وحدها من استخدامك، وكل خطوة تفتح مكانها.'**
  String get jrHint;

  /// No description provided for @jrPick.
  ///
  /// In ar, this message translates to:
  /// **'اختر سورة'**
  String get jrPick;

  /// No description provided for @jrNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ملاحظة'**
  String get jrNoteHint;

  /// No description provided for @jrMemorized.
  ///
  /// In ar, this message translates to:
  /// **'{n} آية محفوظة'**
  String jrMemorized(String n);

  /// No description provided for @mapTitle.
  ///
  /// In ar, this message translates to:
  /// **'خريطة المصحف'**
  String get mapTitle;

  /// No description provided for @mapRead.
  ///
  /// In ar, this message translates to:
  /// **'قرأت'**
  String get mapRead;

  /// No description provided for @mapMemorized.
  ///
  /// In ar, this message translates to:
  /// **'حفظت'**
  String get mapMemorized;

  /// No description provided for @mapUnread.
  ///
  /// In ar, this message translates to:
  /// **'لم تُقرأ'**
  String get mapUnread;

  /// No description provided for @mapReadLegend.
  ///
  /// In ar, this message translates to:
  /// **'قُرئت'**
  String get mapReadLegend;

  /// No description provided for @mapMemorizedLegend.
  ///
  /// In ar, this message translates to:
  /// **'محفوظة'**
  String get mapMemorizedLegend;

  /// No description provided for @mapReview.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج مراجعة'**
  String get mapReview;

  /// No description provided for @mapPagesValue.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا صفحات} =1{صفحة واحدة} =2{صفحتان} few{{n} صفحات} many{{n} صفحة} other{{n} صفحة}}'**
  String mapPagesValue(int count, String n);

  /// No description provided for @mapSurahsValue.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا سور} =1{سورة واحدة} =2{سورتان} few{{n} سور} many{{n} سورة} other{{n} سورة}}'**
  String mapSurahsValue(int count, String n);

  /// No description provided for @mapHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط أي مربع يفتح الصفحة في المصحف. المربعات البرتقالية تفتح تسميعها.'**
  String get mapHint;

  /// No description provided for @mapSurahHint.
  ///
  /// In ar, this message translates to:
  /// **'في هذه الرواية تُعرض السور، واضغط أي سورة لتفتحها.'**
  String get mapSurahHint;

  /// No description provided for @mapCellPage.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {n}'**
  String mapCellPage(String n);

  /// No description provided for @rmTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطة رمضان {year}'**
  String rmTitle(String year);

  /// No description provided for @rmBefore.
  ///
  /// In ar, this message translates to:
  /// **'قبل رمضان {days}'**
  String rmBefore(String days);

  /// No description provided for @rmHeadlineTwo.
  ///
  /// In ar, this message translates to:
  /// **'ختمتان في رمضان؟ ممكن على سرعتك'**
  String get rmHeadlineTwo;

  /// No description provided for @rmHeadlineOne.
  ///
  /// In ar, this message translates to:
  /// **'ختمة في رمضان على سرعتك'**
  String get rmHeadlineOne;

  /// No description provided for @rmBody.
  ///
  /// In ar, this message translates to:
  /// **'سرعتك نحو {minutes} للصفحة. تحتاج {pages} يوميًا: {perPrayer} بعد كل صلاة، نحو {each}.'**
  String rmBody(String minutes, String pages, String perPrayer, String each);

  /// No description provided for @rmAfterFajr.
  ///
  /// In ar, this message translates to:
  /// **'بعد الفجر'**
  String get rmAfterFajr;

  /// No description provided for @rmAfterDhuhrAsr.
  ///
  /// In ar, this message translates to:
  /// **'بعد الظهر والعصر'**
  String get rmAfterDhuhrAsr;

  /// No description provided for @rmAfterMaghribIsha.
  ///
  /// In ar, this message translates to:
  /// **'بعد المغرب والعشاء'**
  String get rmAfterMaghribIsha;

  /// No description provided for @rmLastTen.
  ///
  /// In ar, this message translates to:
  /// **'العشر الأواخر'**
  String get rmLastTen;

  /// No description provided for @rmLastTenValue.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة جزء عمّ'**
  String get rmLastTenValue;

  /// No description provided for @rmAdopt.
  ///
  /// In ar, this message translates to:
  /// **'اعتمد الخطة'**
  String get rmAdopt;

  /// No description provided for @rmOne.
  ///
  /// In ar, this message translates to:
  /// **'ختمة واحدة'**
  String get rmOne;

  /// No description provided for @rmTwo.
  ///
  /// In ar, this message translates to:
  /// **'ختمتان'**
  String get rmTwo;

  /// No description provided for @rmAdopted.
  ///
  /// In ar, this message translates to:
  /// **'أُنشئت الختمة وتذكيراتها.'**
  String get rmAdopted;

  /// No description provided for @rmKhatmaTitle.
  ///
  /// In ar, this message translates to:
  /// **'ختمة رمضان {year}'**
  String rmKhatmaTitle(String year);

  /// No description provided for @rmNotYet.
  ///
  /// In ar, this message translates to:
  /// **'تظهر خطة رمضان قبل رمضان بأسبوعين وفي أثنائه.'**
  String get rmNotYet;

  /// No description provided for @rmTimesNote.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد من مواقيت الصلاة في مدينتك.'**
  String get rmTimesNote;

  /// No description provided for @rmPreviewNote.
  ///
  /// In ar, this message translates to:
  /// **'معاينة بتاريخ تجريبي.'**
  String get rmPreviewNote;

  /// No description provided for @rmDaysLeft.
  ///
  /// In ar, this message translates to:
  /// **'باقي {n, plural, =1{يوم واحد} =2{يومان} few{{count} أيام} many{{count} يومًا} other{{count} يوم}} من رمضان'**
  String rmDaysLeft(int n, String count);

  /// No description provided for @rmCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطة رمضان جاهزة'**
  String get rmCardTitle;

  /// No description provided for @sgHomeMore.
  ///
  /// In ar, this message translates to:
  /// **'الخطة والخريطة والرحلة'**
  String get sgHomeMore;

  /// No description provided for @sgKindAdhanHealth.
  ///
  /// In ar, this message translates to:
  /// **'الأذان'**
  String get sgKindAdhanHealth;

  /// No description provided for @sgRsAdhanBlocked.
  ///
  /// In ar, this message translates to:
  /// **'الأذان مفعَّل، وإعداد في الجهاز يمنعه من العمل كما ينبغي.'**
  String get sgRsAdhanBlocked;

  /// No description provided for @sgAdhanFixed.
  ///
  /// In ar, this message translates to:
  /// **'تمّ: الأذان جاهز.'**
  String get sgAdhanFixed;

  /// No description provided for @sgAdhanNotifTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأذان لن يظهر: الإشعارات مقفولة'**
  String get sgAdhanNotifTitle;

  /// No description provided for @sgAdhkarNotifTitle.
  ///
  /// In ar, this message translates to:
  /// **'تذكيرات الأذكار لن تصلك: الإشعارات مقفولة'**
  String get sgAdhkarNotifTitle;

  /// No description provided for @sgAdhkarNotifBody.
  ///
  /// In ar, this message translates to:
  /// **'اسمح لتبيان بالإشعارات لتصلك تذكيرات أذكار الصباح والمساء و«الصلاة على النبي» في وقتها.'**
  String get sgAdhkarNotifBody;

  /// No description provided for @sgAdhkarNotifAction.
  ///
  /// In ar, this message translates to:
  /// **'اسمح بالإشعارات'**
  String get sgAdhkarNotifAction;

  /// No description provided for @sgAdhkarChannelTitle.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات «تذكير الأذكار» مكتومة أو مخفَّضة'**
  String get sgAdhkarChannelTitle;

  /// No description provided for @sgAdhkarChannelBody.
  ///
  /// In ar, this message translates to:
  /// **'فعِّل إشعارات «تذكير الأذكار» واجعلها بارزة لتظهر في وقتها.'**
  String get sgAdhkarChannelBody;

  /// No description provided for @sgAdhkarChannelAction.
  ///
  /// In ar, this message translates to:
  /// **'افتح إعداد إشعارات الأذكار'**
  String get sgAdhkarChannelAction;

  /// No description provided for @sgAdhkarExactTitle.
  ///
  /// In ar, this message translates to:
  /// **'تذكير «الصلاة على النبي» قد يتأخر: إذن المنبّهات مقفول'**
  String get sgAdhkarExactTitle;

  /// No description provided for @sgAdhkarExactBody.
  ///
  /// In ar, this message translates to:
  /// **'فعِّل «المنبّهات والتذكيرات» لتبيان ليأتي التذكير في وقته تمامًا.'**
  String get sgAdhkarExactBody;

  /// No description provided for @sgAdhkarExactAction.
  ///
  /// In ar, this message translates to:
  /// **'فعِّل المنبّهات'**
  String get sgAdhkarExactAction;

  /// No description provided for @sgAdhkarAudioTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الشيخ المختار للصلاة على النبي غير محمَّل'**
  String get sgAdhkarAudioTitle;

  /// No description provided for @sgAdhkarAudioBody.
  ///
  /// In ar, this message translates to:
  /// **'حمِّل تسجيل الشيخ الذي اخترته ليُسمع التذكير بصوته.'**
  String get sgAdhkarAudioBody;

  /// No description provided for @sgAdhkarAudioAction.
  ///
  /// In ar, this message translates to:
  /// **'حمِّل التسجيل'**
  String get sgAdhkarAudioAction;

  /// No description provided for @sgAdhkarBatteryTitle.
  ///
  /// In ar, this message translates to:
  /// **'توفير البطارية قد يؤخّر تذكيرات الأذكار'**
  String get sgAdhkarBatteryTitle;

  /// No description provided for @sgAdhkarBatteryBody.
  ///
  /// In ar, this message translates to:
  /// **'افتح «البطارية» واختر «غير مقيّد» ليصل التذكير في وقته.'**
  String get sgAdhkarBatteryBody;

  /// No description provided for @sgAdhkarBatteryAction.
  ///
  /// In ar, this message translates to:
  /// **'افتح إعداد البطارية'**
  String get sgAdhkarBatteryAction;

  /// No description provided for @sgAdhkarFixed.
  ///
  /// In ar, this message translates to:
  /// **'تمّ: تذكيرات الأذكار جاهزة.'**
  String get sgAdhkarFixed;

  /// No description provided for @sgAdhanNotifBody.
  ///
  /// In ar, this message translates to:
  /// **'اسمح لتبيان بالإشعارات ليصلك الأذان في وقته.'**
  String get sgAdhanNotifBody;

  /// No description provided for @sgAdhanNotifAction.
  ///
  /// In ar, this message translates to:
  /// **'اسمح بالإشعارات'**
  String get sgAdhanNotifAction;

  /// No description provided for @sgAdhanExactTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأذان لن يعمل في وقته: إذن المنبّهات مقفول'**
  String get sgAdhanExactTitle;

  /// No description provided for @sgAdhanExactBody.
  ///
  /// In ar, this message translates to:
  /// **'فعِّل «المنبّهات والتذكيرات» لتبيان ليُرفع الأذان في وقته تمامًا.'**
  String get sgAdhanExactBody;

  /// No description provided for @sgAdhanExactAction.
  ///
  /// In ar, this message translates to:
  /// **'فعِّل المنبّهات'**
  String get sgAdhanExactAction;

  /// No description provided for @sgAdhanChannelTitle.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات الأذان مكتومة أو مخفَّضة'**
  String get sgAdhanChannelTitle;

  /// No description provided for @sgAdhanChannelBody.
  ///
  /// In ar, this message translates to:
  /// **'اجعل أهمية إشعارات الأذان «عاجلة» ليظهر ويُسمع.'**
  String get sgAdhanChannelBody;

  /// No description provided for @sgAdhanChannelAction.
  ///
  /// In ar, this message translates to:
  /// **'افتح إعداد إشعارات الأذان'**
  String get sgAdhanChannelAction;

  /// No description provided for @sgAdhanFullTitle.
  ///
  /// In ar, this message translates to:
  /// **'لن يظهر الأذان بملء الشاشة على شاشة القفل'**
  String get sgAdhanFullTitle;

  /// No description provided for @sgAdhanFullBody.
  ///
  /// In ar, this message translates to:
  /// **'اسمح لتبيان بإشعارات ملء الشاشة ليظهر الأذان والهاتف مقفول.'**
  String get sgAdhanFullBody;

  /// No description provided for @sgAdhanFullAction.
  ///
  /// In ar, this message translates to:
  /// **'اسمح بملء الشاشة'**
  String get sgAdhanFullAction;

  /// No description provided for @sgAdhanBatteryTitle.
  ///
  /// In ar, this message translates to:
  /// **'توفير البطارية قد يؤخّر الأذان'**
  String get sgAdhanBatteryTitle;

  /// No description provided for @sgAdhanBatteryBody.
  ///
  /// In ar, this message translates to:
  /// **'افتح «البطارية» واختر «غير مقيّد» ليُرفع الأذان في وقته.'**
  String get sgAdhanBatteryBody;

  /// No description provided for @sgAdhanBatteryAction.
  ///
  /// In ar, this message translates to:
  /// **'افتح إعداد البطارية'**
  String get sgAdhanBatteryAction;

  /// No description provided for @iqamaSection.
  ///
  /// In ar, this message translates to:
  /// **'الإقامة'**
  String get iqamaSection;

  /// No description provided for @iqamaNote.
  ///
  /// In ar, this message translates to:
  /// **'الدقائق بين الأذان والإقامة لكل صلاة، كما في أغلب مساجد مصر. يأتي سؤال «هل صليت؟» بعد الإقامة بخمس دقائق، ويستعملها اقتراح «بين الأذان والإقامة».'**
  String get iqamaNote;

  /// No description provided for @iqamaReset.
  ///
  /// In ar, this message translates to:
  /// **'استعادة الافتراضي ({minutes})'**
  String iqamaReset(String minutes);

  /// No description provided for @iqamaLess.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص دقائق إقامة {prayer}'**
  String iqamaLess(String prayer);

  /// No description provided for @iqamaMore.
  ///
  /// In ar, this message translates to:
  /// **'زيادة دقائق إقامة {prayer}'**
  String iqamaMore(String prayer);

  /// No description provided for @iqamaValue.
  ///
  /// In ar, this message translates to:
  /// **'إقامة {prayer} بعد الأذان بـ {minutes}'**
  String iqamaValue(String prayer, String minutes);

  /// No description provided for @prayedAskTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل صليت {prayer}؟'**
  String prayedAskTitle(String prayer);

  /// No description provided for @prayedAskBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «نعم، صليت» لتسجيلها في «صلواتي».'**
  String get prayedAskBody;

  /// No description provided for @prayedAskYes.
  ///
  /// In ar, this message translates to:
  /// **'نعم، صليت'**
  String get prayedAskYes;

  /// No description provided for @prayedAskChannel.
  ///
  /// In ar, this message translates to:
  /// **'هل صليت؟'**
  String get prayedAskChannel;

  /// No description provided for @hcHifzDue.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة المستحقة اليوم: {count}'**
  String hcHifzDue(String count);

  /// No description provided for @hcHifzNew.
  ///
  /// In ar, this message translates to:
  /// **'الجديد اليوم: {verses}'**
  String hcHifzNew(String verses);

  /// No description provided for @hcMapRead.
  ///
  /// In ar, this message translates to:
  /// **'{percent} من المصحف مقروء'**
  String hcMapRead(String percent);

  /// No description provided for @hcJourneyStep.
  ///
  /// In ar, this message translates to:
  /// **'{surah}: الخطوة {step} من {total}'**
  String hcJourneyStep(String surah, String step, String total);

  /// No description provided for @hcJourneyDone.
  ///
  /// In ar, this message translates to:
  /// **'{surah}: أتممت الرحلة'**
  String hcJourneyDone(String surah);

  /// No description provided for @sgPreviewGroup.
  ///
  /// In ar, this message translates to:
  /// **'معاينة'**
  String get sgPreviewGroup;

  /// No description provided for @sgRamadanPreviewNote.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الخطة قبل رمضان بأسبوعين وفي أثنائه؛ هذه معاينة لها الآن.'**
  String get sgRamadanPreviewNote;

  /// No description provided for @deleteDownloadOk.
  ///
  /// In ar, this message translates to:
  /// **'احذف'**
  String get deleteDownloadOk;

  /// No description provided for @deleteDownloadButton.
  ///
  /// In ar, this message translates to:
  /// **'حذف {name}'**
  String deleteDownloadButton(String name);

  /// No description provided for @deleteInUseTitle.
  ///
  /// In ar, this message translates to:
  /// **'«{name}» مفتوح للقراءة'**
  String deleteInUseTitle(String name);

  /// No description provided for @deleteInUseBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يُحذف المصحف الذي تقرأ به الآن. انتقل إلى مصحف آخر أولًا.'**
  String get deleteInUseBody;

  /// No description provided for @deleteInUseSwitch.
  ///
  /// In ar, this message translates to:
  /// **'انتقل إلى {name} واحذف'**
  String deleteInUseSwitch(String name);

  /// No description provided for @guideHow.
  ///
  /// In ar, this message translates to:
  /// **'كيف؟'**
  String get guideHow;

  /// No description provided for @guideSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطوات الإعداد'**
  String get guideSheetTitle;

  /// No description provided for @guideStepLabel.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {n}'**
  String guideStepLabel(String n);

  /// No description provided for @guideOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح الإعداد'**
  String get guideOpen;

  /// No description provided for @guideDone.
  ///
  /// In ar, this message translates to:
  /// **'تمّ'**
  String get guideDone;

  /// No description provided for @guideOpens.
  ///
  /// In ar, this message translates to:
  /// **'يفتح الزر صفحة تبيان في إعدادات الجهاز.'**
  String get guideOpens;

  /// No description provided for @guideComeBack.
  ///
  /// In ar, this message translates to:
  /// **'ثم عُد إلى تبيان، وسيتحقق التطبيق تلقائيًا.'**
  String get guideComeBack;

  /// No description provided for @guideTap.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «{item}».'**
  String guideTap(String item);

  /// No description provided for @guideTurnOn.
  ///
  /// In ar, this message translates to:
  /// **'فعِّل «{item}».'**
  String guideTurnOn(String item);

  /// No description provided for @guideChoose.
  ///
  /// In ar, this message translates to:
  /// **'اختر «{item}».'**
  String guideChoose(String item);

  /// No description provided for @gmSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get gmSettings;

  /// No description provided for @gmApps.
  ///
  /// In ar, this message translates to:
  /// **'التطبيقات'**
  String get gmApps;

  /// No description provided for @gmAppInfo.
  ///
  /// In ar, this message translates to:
  /// **'معلومات التطبيق'**
  String get gmAppInfo;

  /// No description provided for @gmNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get gmNotifications;

  /// No description provided for @gmAllowNotifications.
  ///
  /// In ar, this message translates to:
  /// **'السماح بالإشعارات'**
  String get gmAllowNotifications;

  /// No description provided for @gmAdhanChannel.
  ///
  /// In ar, this message translates to:
  /// **'الأذان'**
  String get gmAdhanChannel;

  /// No description provided for @gmAdhkarChannel.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الأذكار'**
  String get gmAdhkarChannel;

  /// No description provided for @gmAlarms.
  ///
  /// In ar, this message translates to:
  /// **'المنبّهات والتذكيرات'**
  String get gmAlarms;

  /// No description provided for @gmAllowAlarms.
  ///
  /// In ar, this message translates to:
  /// **'السماح بضبط المنبّهات والتذكيرات'**
  String get gmAllowAlarms;

  /// No description provided for @gmFullScreen.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات بملء الشاشة'**
  String get gmFullScreen;

  /// No description provided for @gmAllowFullScreen.
  ///
  /// In ar, this message translates to:
  /// **'السماح بالإشعارات بملء الشاشة'**
  String get gmAllowFullScreen;

  /// No description provided for @gmBatteryUsage.
  ///
  /// In ar, this message translates to:
  /// **'استخدام بطارية التطبيق'**
  String get gmBatteryUsage;

  /// No description provided for @gmBackgroundUsage.
  ///
  /// In ar, this message translates to:
  /// **'السماح بالاستخدام في الخلفية'**
  String get gmBackgroundUsage;

  /// No description provided for @gmUnrestricted.
  ///
  /// In ar, this message translates to:
  /// **'غير مقيَّد'**
  String get gmUnrestricted;

  /// No description provided for @gmOptimized.
  ///
  /// In ar, this message translates to:
  /// **'مُحسَّن'**
  String get gmOptimized;

  /// No description provided for @gmRestricted.
  ///
  /// In ar, this message translates to:
  /// **'مقيَّد'**
  String get gmRestricted;

  /// No description provided for @gmBattery.
  ///
  /// In ar, this message translates to:
  /// **'البطارية'**
  String get gmBattery;

  /// No description provided for @gmBatterySaver.
  ///
  /// In ar, this message translates to:
  /// **'توفير البطارية'**
  String get gmBatterySaver;

  /// No description provided for @gmNoRestrictions.
  ///
  /// In ar, this message translates to:
  /// **'لا قيود'**
  String get gmNoRestrictions;

  /// No description provided for @gmAppLaunch.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل التطبيق'**
  String get gmAppLaunch;

  /// No description provided for @gmManageAuto.
  ///
  /// In ar, this message translates to:
  /// **'إدارة تلقائية'**
  String get gmManageAuto;

  /// No description provided for @gmManageManually.
  ///
  /// In ar, this message translates to:
  /// **'إدارة يدوية'**
  String get gmManageManually;

  /// No description provided for @gmPermissions.
  ///
  /// In ar, this message translates to:
  /// **'الأذونات'**
  String get gmPermissions;

  /// No description provided for @gmLocation.
  ///
  /// In ar, this message translates to:
  /// **'الموقع'**
  String get gmLocation;

  /// No description provided for @gmMicrophone.
  ///
  /// In ar, this message translates to:
  /// **'الميكروفون'**
  String get gmMicrophone;

  /// No description provided for @gmCamera.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا'**
  String get gmCamera;

  /// No description provided for @gmStorage.
  ///
  /// In ar, this message translates to:
  /// **'مساحة التخزين'**
  String get gmStorage;

  /// No description provided for @gmAllowWhileUsing.
  ///
  /// In ar, this message translates to:
  /// **'السماح فقط أثناء استخدام التطبيق'**
  String get gmAllowWhileUsing;

  /// No description provided for @gmDontAllow.
  ///
  /// In ar, this message translates to:
  /// **'عدم السماح'**
  String get gmDontAllow;

  /// No description provided for @gmWhileUsing.
  ///
  /// In ar, this message translates to:
  /// **'أثناء استخدام التطبيق'**
  String get gmWhileUsing;

  /// No description provided for @gmNever.
  ///
  /// In ar, this message translates to:
  /// **'أبدًا'**
  String get gmNever;

  /// No description provided for @gmPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية والأمن'**
  String get gmPrivacy;

  /// No description provided for @gmSystem.
  ///
  /// In ar, this message translates to:
  /// **'النظام'**
  String get gmSystem;

  /// No description provided for @sgReflectRead.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الآية'**
  String get sgReflectRead;

  /// No description provided for @reflectionRemove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة التظليل والملاحظة'**
  String get reflectionRemove;

  /// No description provided for @reflectionRemoveTitle.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الملاحظة؟'**
  String get reflectionRemoveTitle;

  /// No description provided for @reflectionRemoveBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُحذف ملاحظة التدبّر ويزول تظليل آياتها.'**
  String get reflectionRemoveBody;

  /// No description provided for @reflectionVerseMenu.
  ///
  /// In ar, this message translates to:
  /// **'خدمات الآية'**
  String get reflectionVerseMenu;

  /// No description provided for @khatmDuaTitle.
  ///
  /// In ar, this message translates to:
  /// **'دعاء ختم القرآن'**
  String get khatmDuaTitle;

  /// No description provided for @khatmDuaSource.
  ///
  /// In ar, this message translates to:
  /// **'دعاء مأثور مما يُطبع في آخر المصاحف المصرية'**
  String get khatmDuaSource;

  /// No description provided for @khatmDuaEndTitle.
  ///
  /// In ar, this message translates to:
  /// **'بلغتَ آخر المصحف'**
  String get khatmDuaEndTitle;

  /// No description provided for @khatmDuaSwipeHint.
  ///
  /// In ar, this message translates to:
  /// **'اسحب بعد الصفحة الأخيرة لدعاء ختم القرآن'**
  String get khatmDuaSwipeHint;

  /// No description provided for @sgSettingsPlansCard.
  ///
  /// In ar, this message translates to:
  /// **'كارت «الخطة والخريطة والرحلة» في الرئيسية'**
  String get sgSettingsPlansCard;

  /// No description provided for @sgAdhanAudioTitle.
  ///
  /// In ar, this message translates to:
  /// **'صوت الأذان غير محمَّل'**
  String get sgAdhanAudioTitle;

  /// No description provided for @sgAdhanAudioBody.
  ///
  /// In ar, this message translates to:
  /// **'ستسمع نغمة قصيرة بدلًا من الأذان حتى يُحمَّل صوت المؤذن.'**
  String get sgAdhanAudioBody;

  /// No description provided for @sgAdhanAudioAction.
  ///
  /// In ar, this message translates to:
  /// **'حمِّل'**
  String get sgAdhanAudioAction;

  /// No description provided for @adhanDuaTitle.
  ///
  /// In ar, this message translates to:
  /// **'دعاء ما بعد صلاة {prayer}'**
  String adhanDuaTitle(String prayer);

  /// No description provided for @adhanSalawatTitle.
  ///
  /// In ar, this message translates to:
  /// **'الصلاة والسلام على رسول الله'**
  String get adhanSalawatTitle;

  /// No description provided for @adhanVoiceShaarawy.
  ///
  /// In ar, this message translates to:
  /// **'بصوت الشيخ الشعراوي'**
  String get adhanVoiceShaarawy;

  /// No description provided for @adhanVoiceMinshawi.
  ///
  /// In ar, this message translates to:
  /// **'بصوت الشيخ المنشاوي'**
  String get adhanVoiceMinshawi;

  /// No description provided for @duaAudioName.
  ///
  /// In ar, this message translates to:
  /// **'دعاء الشيخ الشعراوي'**
  String get duaAudioName;

  /// No description provided for @tilawaSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'محرك تلاوة دون اتصال'**
  String get tilawaSectionTitle;

  /// No description provided for @tilawaTierLite.
  ///
  /// In ar, this message translates to:
  /// **'تلاوة v3 الخفيف (افتراضي)'**
  String get tilawaTierLite;

  /// No description provided for @tilawaTierLiteHint.
  ///
  /// In ar, this message translates to:
  /// **'نحو 25 م.ب + المرجع + مدقق التجويد V5 · الأسرع على معالجات الهواتف'**
  String get tilawaTierLiteHint;

  /// No description provided for @tilawaTierFull.
  ///
  /// In ar, this message translates to:
  /// **'تلاوة v3 الكامل'**
  String get tilawaTierFull;

  /// No description provided for @tilawaTierFullHint.
  ///
  /// In ar, this message translates to:
  /// **'نحو 68 م.ب · دقة أعلى للأجهزة القوية'**
  String get tilawaTierFullHint;

  /// No description provided for @tilawaReadyOffline.
  ///
  /// In ar, this message translates to:
  /// **'جاهز دون اتصال'**
  String get tilawaReadyOffline;

  /// No description provided for @tilawaNotDownloaded.
  ///
  /// In ar, this message translates to:
  /// **'غير محمّل بعد'**
  String get tilawaNotDownloaded;

  /// No description provided for @tilawaDownloadModel.
  ///
  /// In ar, this message translates to:
  /// **'تحميل نموذج تلاوة'**
  String get tilawaDownloadModel;

  /// No description provided for @tilawaDownloading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل: {stage} ({percent}%)'**
  String tilawaDownloading(String stage, String percent);

  /// No description provided for @tilawaDeleteModel.
  ///
  /// In ar, this message translates to:
  /// **'مسح ذاكرة تلاوة'**
  String get tilawaDeleteModel;

  /// No description provided for @tilawaShaVerified.
  ///
  /// In ar, this message translates to:
  /// **'تم التحقق بـ SHA-256'**
  String get tilawaShaVerified;

  /// No description provided for @tilawaHafsOnlyNotice.
  ///
  /// In ar, this message translates to:
  /// **'يدعم محرك تلاوة رواية حفص فقط. الروايات الأخرى تعود تلقائيًا إلى المحرك السابق.'**
  String get tilawaHafsOnlyNotice;

  /// No description provided for @tilawaPronunciationMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع النطق والتجويد (v5)'**
  String get tilawaPronunciationMode;

  /// No description provided for @tilawaPronunciationModeHint.
  ///
  /// In ar, this message translates to:
  /// **'يدقق الحركات والشدة والمد والغنة والتفخيم والقلقلة والمخارج دون اتصال'**
  String get tilawaPronunciationModeHint;

  /// No description provided for @tilawaImmediateConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد فوري للأخطاء'**
  String get tilawaImmediateConfirm;

  /// No description provided for @tilawaImmediateConfirmHint.
  ///
  /// In ar, this message translates to:
  /// **'ينبه للخطأ فور بدء الكلمة التالية (موصى به)'**
  String get tilawaImmediateConfirmHint;

  /// No description provided for @tilawaCountSelfCorrections.
  ///
  /// In ar, this message translates to:
  /// **'احتساب التصحيح الذاتي'**
  String get tilawaCountSelfCorrections;

  /// No description provided for @tilawaCountSelfCorrectionsHint.
  ///
  /// In ar, this message translates to:
  /// **'تضمين الأخطاء التي صححتها فورًا في إجمالي الأخطاء'**
  String get tilawaCountSelfCorrectionsHint;

  /// No description provided for @tilawaAttributionTitle.
  ///
  /// In ar, this message translates to:
  /// **'محرك تلاوة للتعرف الصوتي دون اتصال'**
  String get tilawaAttributionTitle;

  /// No description provided for @tilawaAttributionPublisher.
  ///
  /// In ar, this message translates to:
  /// **'مشروع تلاوة (yazinsai/tilawa)'**
  String get tilawaAttributionPublisher;

  /// No description provided for @tilawaAttributionLicense.
  ///
  /// In ar, this message translates to:
  /// **'الشيفرة: MIT · أوزان النموذج: CC BY 4.0'**
  String get tilawaAttributionLicense;

  /// No description provided for @tilawaAttributionCredit.
  ///
  /// In ar, this message translates to:
  /// **'متابعة التلاوة وتدقيق النطق والتجويد v5 على الجهاز عبر محرك تلاوة (MIT) وأوزان نماذج تلاوة (CC BY 4.0). يبقى الصوت على جهازك بالكامل.'**
  String get tilawaAttributionCredit;

  /// No description provided for @memorizePlaceTitle.
  ///
  /// In ar, this message translates to:
  /// **'مكان الكلمات المخفية'**
  String get memorizePlaceTitle;

  /// No description provided for @placeBlank.
  ///
  /// In ar, this message translates to:
  /// **'فارغ'**
  String get placeBlank;

  /// No description provided for @placeLines.
  ///
  /// In ar, this message translates to:
  /// **'أسطر للكتابة'**
  String get placeLines;

  /// No description provided for @placeFaint.
  ///
  /// In ar, this message translates to:
  /// **'نص باهت'**
  String get placeFaint;

  /// No description provided for @printPdf.
  ///
  /// In ar, this message translates to:
  /// **'طباعة / PDF'**
  String get printPdf;

  /// No description provided for @printTitle.
  ///
  /// In ar, this message translates to:
  /// **'طباعة'**
  String get printTitle;

  /// No description provided for @printWhat.
  ///
  /// In ar, this message translates to:
  /// **'ما يُطبع'**
  String get printWhat;

  /// No description provided for @printScopePage.
  ///
  /// In ar, this message translates to:
  /// **'صفحة'**
  String get printScopePage;

  /// No description provided for @printScopeQuarter.
  ///
  /// In ar, this message translates to:
  /// **'ربع'**
  String get printScopeQuarter;

  /// No description provided for @printScopeHizb.
  ///
  /// In ar, this message translates to:
  /// **'حزب'**
  String get printScopeHizb;

  /// No description provided for @printScopeJuz.
  ///
  /// In ar, this message translates to:
  /// **'جزء'**
  String get printScopeJuz;

  /// No description provided for @printScopeSurah.
  ///
  /// In ar, this message translates to:
  /// **'سورة'**
  String get printScopeSurah;

  /// No description provided for @printScopeRange.
  ///
  /// In ar, this message translates to:
  /// **'من – إلى'**
  String get printScopeRange;

  /// No description provided for @printFrom.
  ///
  /// In ar, this message translates to:
  /// **'من صفحة'**
  String get printFrom;

  /// No description provided for @printTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى صفحة'**
  String get printTo;

  /// No description provided for @printContent.
  ///
  /// In ar, this message translates to:
  /// **'المحتوى'**
  String get printContent;

  /// No description provided for @printHidden.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء بلا أسطر'**
  String get printHidden;

  /// No description provided for @printAsIs.
  ///
  /// In ar, this message translates to:
  /// **'كما في المصحف'**
  String get printAsIs;

  /// No description provided for @printOriginal.
  ///
  /// In ar, this message translates to:
  /// **'صفحة الأصل بعدها للتصحيح'**
  String get printOriginal;

  /// No description provided for @printPaper.
  ///
  /// In ar, this message translates to:
  /// **'الورق'**
  String get printPaper;

  /// No description provided for @printPaperTwo.
  ///
  /// In ar, this message translates to:
  /// **'صفحتان على A4'**
  String get printPaperTwo;

  /// No description provided for @printFrame.
  ///
  /// In ar, this message translates to:
  /// **'الإطار'**
  String get printFrame;

  /// No description provided for @printFrameLine.
  ///
  /// In ar, this message translates to:
  /// **'خط بسيط'**
  String get printFrameLine;

  /// No description provided for @printFrameTheme.
  ///
  /// In ar, this message translates to:
  /// **'إطار المظهر'**
  String get printFrameTheme;

  /// No description provided for @printFrameNone.
  ///
  /// In ar, this message translates to:
  /// **'بلا إطار'**
  String get printFrameNone;

  /// No description provided for @printBlackWhite.
  ///
  /// In ar, this message translates to:
  /// **'أبيض وأسود'**
  String get printBlackWhite;

  /// No description provided for @printPages.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{صفحة واحدة} two{صفحتان} few{{n} صفحات} other{{n} صفحة}}'**
  String printPages(int count, String n);

  /// No description provided for @printSheets.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{ورقة واحدة} two{ورقتان} few{{n} ورقات} other{{n} ورقة}}'**
  String printSheets(int count, String n);

  /// No description provided for @printWithOriginal.
  ///
  /// In ar, this message translates to:
  /// **'{sheets} مع الأصل'**
  String printWithOriginal(String sheets);

  /// No description provided for @printSavePdf.
  ///
  /// In ar, this message translates to:
  /// **'حفظ PDF'**
  String get printSavePdf;

  /// No description provided for @printPreparing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تجهيز الصفحة {n} من {total}'**
  String printPreparing(String n, String total);

  /// No description provided for @printFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تجهيز الصفحات للطباعة'**
  String get printFailed;

  /// No description provided for @printUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'نافذة الطباعة غير متاحة على هذا الجهاز؛ احفظ ملف PDF واطبعه منه.'**
  String get printUnavailable;

  /// No description provided for @printTooLarge.
  ///
  /// In ar, this message translates to:
  /// **'الملف كبير على نافذة الطباعة؛ احفظ ملف PDF واطبعه منه.'**
  String get printTooLarge;

  /// No description provided for @printSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ ملف PDF'**
  String get printSaved;

  /// No description provided for @printOptions.
  ///
  /// In ar, this message translates to:
  /// **'خيارات الطباعة'**
  String get printOptions;

  /// No description provided for @scopeShareImage.
  ///
  /// In ar, this message translates to:
  /// **'صورة'**
  String get scopeShareImage;

  /// No description provided for @scopeShareText.
  ///
  /// In ar, this message translates to:
  /// **'نص'**
  String get scopeShareText;

  /// No description provided for @scopeShareVideo.
  ///
  /// In ar, this message translates to:
  /// **'فيديو'**
  String get scopeShareVideo;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
