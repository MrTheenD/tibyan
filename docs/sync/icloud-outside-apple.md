# iCloud خارج أجهزة Apple — تقييم مستقل (٢٨ ديسمبر ٢٠٢٦)

## الخلاصة

**لا يوجد مسار يقرأ بيانات iCloud الحالية لتبيان من Windows أو Linux أو Android أو Huawei.**
الخيار يظل مخفيًّا على هذه المنصات، والمزامنة عليها عبر Google Drive وحده (وهو مفعّل عليها بالفعل).
لو أُريد لاحقًا مسار iCloud مستقل، فهو مشروع آخر يحتاج **ترحيلًا اختياريًّا** للبيانات إلى قاعدة CloudKit، ولا يقرأ ملفات ubiqity الحالية.

## لماذا

### ١. تخزين تبيان الحالي ليس قاعدة CloudKit

على iOS وmacOS تحفظ تبيان ملفات المزامنة `tibyan-sync-<deviceId>.json` (وصور «أماكني» في `qibla/`) داخل مجلد `Sync/` في **حاوية ubiquity** (`iCloud.app.tibyan.tibyan`) عبر `FileManager` في القناة الأصلية `app.tibyan/icloud`
(`ios/Runner/AppDelegate.swift` و`macos/Runner/MainFlutterWindow.swift`).
القدرة المفعّلة في المعرّف هي **iCloud Documents (CloudDocuments)** فقط، لا CloudKit.

### ٢. واجهات Apple المتاحة لمنصات غير Apple

| الواجهة | ماذا تعطي | هل تصل إلى بيانات تبيان الحالية؟ |
|---|---|---|
| iCloud Drive / File Provider | ملفات iCloud Drive | لا — واجهات Apple الأصلية فقط، ولا يوجد عميل رسمي لـ Windows/Linux (iCloud for Windows تطبيق سطح مكتب للمستخدم، لا واجهة للمطوّر) |
| CloudKit Web Services | قراءة وكتابة **سجلات** في قواعد CloudKit (خاصة/عامة/مشتركة) | **لا** — قواعد CloudKit ليست حاوية ملفات ubiquity |
| Sign in with Apple (JS على الويب) | تسجيل دخول بحساب Apple | لا — تسجيل الدخول لا يعطي وصولًا إلى iCloud Drive ولا إلى حاوية التطبيق |

### ٣. ماذا يحتاج مسار CloudKit Web Services لو أُريد تجربته

1. **ترحيل اختياري**: على جهاز Apple تُقرأ ملفات `Sync/` وتُكتب سجلات في قاعدة CloudKit الخاصة (`TibyanSyncFile` مثلًا: الاسم + المحتوى). المستخدم يفعّل «مزامنة iCloud عبر CloudKit» صراحةً، وتبقى ملفات iCloud الأصلية كما هي.
2. **CloudKit Web Services** مفعّلة للحاوية، و**API Token** (أو server-to-server key) — من CloudKit Console ← الحاوية ← Development ← Tokens & Keys. الـ token يقرأ الـ Development environment افتراضيًّا، فهناك بيئة إنتاج منفصلة كذلك.
3. **Services ID + Return URL** (HTTPS) لـ Sign in with Apple JS على Windows/Linux (لا توجد مكتبة أصلية)، والمستخدم يسجّل بحساب Apple داخل المتصفح؛ هذه تجربة مختلفة عن «إعدادات الجهاز» في آبل.
4. صيغة حساب مختلفة: CloudKit لا يعطي «مجموعة ملفات» بل استعلامات بسجلات؛ المحرك الحالي (`CloudSyncEngine`) يعتمد على `readAll()/write()` لكل الملفات، فسيلزم مخزن جديد فوق CloudKit.

### ٤. ما جُرِّب فعليًّا

لم تُجرَ تجربة قراءة/كتابة حقيقية: لا يوجد API token للحاوية، ولا Services ID، ولا ترحيل للسجلات.
وعليه لا يُعرض iCloud خارج Apple إطلاقًا (قائمة المنصات في الكود `lib/core/sync/cloud/sync_providers.dart`: Apple فقط فيها iCloud).

## القيم المتوفرة بلا طلب من أحمد

- Team ID: `T958VWM76Z`
- Bundle ID: `app.tibyan.tibyan`
- حاوية iCloud: `iCloud.app.tibyan.tibyan` (في `docs/SYNC.md` وفي الـ entitlements)

## لو أراد أحمد المتابعة لاحقًا (اختياري)

يلزم من **CloudKit Console → الحاوية `iCloud.app.tibyan.tibyan` → Development → Tokens & Keys**:
API Token للتجربة (يُحفظ محليًّا خارج المستودع)، ومن **Apple Developer → Identifiers** Services ID لنطاق `altibyan.app` مع Return URL:
`https://altibyan.app/icloud/return` (مقترح؛ يجب أن يطابق ما يُسجَّل عندك).
وكل تسجيل دخول تجربه يكون بحساب تجريبي بيد أحمد.
