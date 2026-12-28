# المزامنة وتطبيق الساعة: خطوات التجهيز في المتصفح

هذا الملف دليل تنفيذ لوكيل يعمل في المتصفح (Claude Cowork في Chrome) تحت إشراف أحمد. يغطي ما لا يُعمل من الكود: إعداد Apple Developer وApp Store Connect وGoogle Cloud وGoogle Play. أما ما يُعمل على الماك (ملفات المشروع وXcode والبناء والرفع) فمكانه قسم «بعد المتصفح» في آخر الملف، ويقوم به Claude Code.

## قواعد للوكيل

1. **توقف واطلب أحمد** في كل مرة: تسجيل دخول، أو كلمة مرور، أو رمز تحقق (2FA)، أو أي دفع، أو قبول اتفاقية أو شروط جديدة، أو أي زر حذف، أو أي شيء غير متوقع في الصفحة.
2. لا تكتب كلمات مرور ولا أسرارًا في أي مكان، ولا تنسخ أي «Client secret». معرّفات العملاء (Client ID) ليست أسرارًا، وهي المطلوبة.
3. لا تحذف ولا تعدّل أي معرّف أو تطبيق موجود. أضف فقط ما في هذا الملف. إن وُجد ما تريد إنشاءه من قبل فاستخدمه ولا تُنشئ نسخة ثانية.
4. بعد كل قسم، اكتب لأحمد سطرًا بما تم وانتقل للتالي. وفي النهاية املأ جدول «ما يُسلَّم» في آخر الملف.

## ثوابت المشروع

| البند | القيمة |
|---|---|
| Team ID في Apple | `T958VWM76Z` |
| معرّف التطبيق (iOS وmacOS وAndroid) | `app.tibyan.tibyan` |
| تطبيق الساعة | `app.tibyan.tibyan.watchkitapp` |
| إضافة واجهة الساعة (complication) | `app.tibyan.tibyan.watchkitapp.widgets` |
| App Group | `group.app.tibyan.tibyan` |
| حاوية iCloud | `iCloud.app.tibyan.tibyan` |
| النطاق | `altibyan.app` |
| سياسة الخصوصية | https://altibyan.app/privacy |
| بريد الدعم | info@altibyan.app |
| اسم التطبيق | تبيان (Tibyan) |

بصمات SHA-1 لتوقيع أندرويد (بصمات عامة، ليست أسرارًا):

| المفتاح | SHA-1 |
|---|---|
| debug (للتجربة من الماك) | `28:CC:02:B4:91:4A:0E:95:1F:DB:FE:4A:E2:47:02:BA:EA:91:29:55` |
| upload (مفتاح الرفع) | `F1:FF:F2:F9:10:A3:F8:56:5D:63:FC:A7:82:02:1B:26:38:C0:72:5F` |
| Play app signing | تُنسخ من Play Console في الخطوة ج-1 |

---

## أ. Apple Developer (developer.apple.com/account)

### أ-1. حاوية iCloud
1. Certificates, Identifiers & Profiles > Identifiers > زر **+** > **iCloud Containers** > Continue.
2. Description: `Tibyan iCloud`، Identifier: `iCloud.app.tibyan.tibyan` > Continue > Register.

### أ-2. تفعيل iCloud على التطبيق
1. Identifiers > اختر `app.tibyan.tibyan`.
2. في Capabilities فعّل **iCloud** واختر **Include CloudKit support** (أو iCloud Documents إن ظهر الخياران؛ المطلوب الوصول لحاوية iCloud).
3. اضغط **Configure** بجوار iCloud واختر الحاوية `iCloud.app.tibyan.tibyan` > Continue > Save.
4. لا تغيّر أي capability أخرى (App Groups وAssociated Domains وPush إن وُجدت تبقى كما هي).
5. إن ظهر تنبيه أن الملفات الشخصية (profiles) ستُبطل: هذا متوقع، وافق.

### أ-3. روابط الختمة الجماعية (Associated Domains)
1. في نفس صفحة `app.tibyan.tibyan`: إن لم تكن **Associated Domains** مفعّلة ففعّلها > Save.

### أ-4. معرّفا تطبيق الساعة
1. Identifiers > **+** > **App IDs** > **App** > Continue.
2. Description: `Tibyan Watch`، Bundle ID (Explicit): `app.tibyan.tibyan.watchkitapp`.
3. Capabilities: فعّل **App Groups** فقط > Continue > Register. ثم افتحه > App Groups > Configure > اختر `group.app.tibyan.tibyan` > Save.
4. كرر للإضافة: Description `Tibyan Watch Widgets`، Bundle ID `app.tibyan.tibyan.watchkitapp.widgets`، مع **App Groups** فقط ونفس المجموعة.

### أ-5. تسجيل الماك كجهاز (لبناء Debug بقدرة iCloud)
هذه الخطوة يحتاج فيها الوكيل إلى رقم الماك:
1. اطلب من أحمد أن يشغّل في التيرمنال: `system_profiler SPHardwareDataType | grep "Provisioning UDID"` ويعطيك الرقم.
2. Devices > **+** > Platform: **macOS**، Name: `Ahmed Mac`، Device ID: الرقم > Continue > Register.

---

## ب. App Store Connect (appstoreconnect.apple.com)

تطبيق الساعة **ليس منصة مستقلة** هنا، ولا يُضاف من قائمة المنصات (التي تعرض tvOS وvisionOS فقط). هو جزء من تطبيق iOS نفسه ويُرفع داخل نفس الـ build. ما يُعمل في المتصفح:

1. Apps > تبيان > تأكد أن صفحة نسخة iOS موجودة. لا تُنشئ تطبيقًا جديدًا للساعة.
2. لا شيء آخر قبل الرفع. بعد أول build فيه الساعة (من قسم «بعد المتصفح») يظهر في صفحة نسخة iOS قسم **Apple Watch** لصور الشاشة، وفي TestFlight يظهر نفس الـ build ومعه الساعة.
3. (بعد الرفع) TestFlight: تأكد أن الـ build الجديد حالته Ready to Test، ثم أبلغ أحمد ليثبّته على الآيفون، ومن تطبيق **Watch** على الآيفون يضغط Install بجوار تبيان.

---

## ج. Google Play Console (play.google.com/console)

### ج-1. بصمة توقيع Play
1. التطبيق تبيان > **Test and release** > **App integrity** (أو Setup > App signing) > **App signing key certificate**.
2. انسخ **SHA-1** (وليس SHA-256) واكتبه في جدول «ما يُسلَّم».

### ج-2. إضافة Wear OS
1. Test and release > **Advanced settings** > **Form factors** > **+ Add form factor** > **Wear OS**.
2. اقرأ لأحمد شروط مراجعة Wear OS، **وتوقف ليقبلها هو**.
3. اختر مسار Wear OS للاختبار الداخلي (Internal testing) إن عُرض اختيار.
4. صور شاشة الساعة: توقف واطلبها من أحمد (يجهّزها Claude Code لاحقًا من المحاكي). لا ترفع صورًا من عندك.
5. لا ترفع أي ملف bundle: الرفع يتم من الماك (قسم «بعد المتصفح»).

---

## د. Google Cloud (console.cloud.google.com)

### د-1. المشروع والـ API
1. توقف إن طُلب إنشاء حساب فوترة أو أي دفع؛ هذا الإعداد مجاني ولا يحتاج فوترة.
2. أنشئ مشروعًا: Project name `Tibyan`. (إن وُجد مشروع لتبيان فاستخدمه.)
3. APIs & Services > Library > ابحث **Google Drive API** > Enable.

### د-2. شاشة الموافقة (Google Auth Platform / OAuth consent screen)
1. User type: **External**.
2. App name: `تبيان`، User support email: `info@altibyan.app` (أو بريد أحمد إن لم يُقبل)، Developer contact: نفسه.
3. App domain: Home page `https://altibyan.app`، Privacy policy `https://altibyan.app/privacy`، Authorized domains: `altibyan.app`.
4. Scopes / Data access: أضف **`https://www.googleapis.com/auth/drive.appdata`** فقط. لا تضف أي نطاق آخر.
5. Audience / Publishing status: **Publish app** (إلى Production). نطاق appdata غير حساس، فلا يحتاج مراجعة Google. إن طُلب تحقق (verification) فتوقف وأخبر أحمد.

### د-3. عملاء OAuth (Clients)
أنشئ هذه العملاء من Clients (أو Credentials) > **Create client**:

| النوع | الاسم | Package name | SHA-1 |
|---|---|---|---|
| Android | `Tibyan Android debug` | `app.tibyan.tibyan` | بصمة debug من الجدول أعلاه |
| Android | `Tibyan Android upload` | `app.tibyan.tibyan` | بصمة upload من الجدول أعلاه |
| Android | `Tibyan Android Play` | `app.tibyan.tibyan` | بصمة Play من ج-1 |
| Web application | `Tibyan Web` | (لا شيء) | (لا شيء) |
| Desktop app | `Tibyan Desktop` | (لا شيء) | (لا شيء) |

- لعميل Web: لا تضف Authorized origins ولا redirect URIs.
- انسخ **Client ID** لعميل Web فقط (ينتهي بـ `.apps.googleusercontent.com`) إلى جدول «ما يُسلَّم». **لا تنسخ Client secret**، ولا تحمّل ملف JSON.
- لعميل Desktop: هو لنسخ الويندوز واللينكس (تسجيل الدخول يفتح المتصفح ويرجع إلى منفذ محلي `http://127.0.0.1`، فلا تحتاج إضافة redirect URI). ضع في `~/.config/tibyan/google.env` سطرين إضافيين:
  ```
  TIBYAN_GOOGLE_DESKTOP_CLIENT_ID=...
  TIBYAN_GOOGLE_DESKTOP_CLIENT_SECRET=...
  ```
  وحدّث سرّ `TIBYAN_GOOGLE_ENV` في GitHub بنفس الملف. مزامنة سطح المكتب في الكود الجاهز (`lib/core/sync/cloud/desktop_google_auth.dart` و`sync_controller.dart`)، وما بقي إلا هذان السطران في البناء.

---

## ما يُسلَّم (يملؤه الوكيل في النهاية ويرسله لأحمد)

| البند | الحالة / القيمة |
|---|---|
| أ-1 حاوية iCloud | تمت: `iCloud.app.tibyan.tibyan` (Tibyan iCloud) |
| أ-2 iCloud على `app.tibyan.tibyan` | تمت: iCloud مع CloudKit ومربوط بالحاوية |
| أ-3 Associated Domains | تمت: مفعّلة |
| أ-4 App IDs الساعة (2) + App Group | تمت: `app.tibyan.tibyan.watchkitapp` و`app.tibyan.tibyan.watchkitapp.widgets`، App Groups فقط مع `group.app.tibyan.tibyan` |
| أ-5 تسجيل الماك | تمت: Ahmed Mac، UDID `00008132-000A61D10E03001C` |
| ب التحقق من صفحة iOS | تمت: تبيان iOS 1.0 وmacOS 1.0 بحالة Prepare for Submission |
| ج-1 SHA-1 لتوقيع Play | `F4:86:80:DD:2A:9C:84:AE:4F:D8:E5:4A:7C:1C:87:67:30:B8:4C:3D` |
| ج-2 Wear OS مضاف | تمت: ظاهر في Form factors، ومستني صور الساعة وbundle ثم الموافقة على سياسة المراجعة |
| د-1 مشروع Google + Drive API | تمت: مشروع Tibyan (`tibyan-512810`) على فوترة My AI BA، وDrive API مفعّل |
| د-2 شاشة الموافقة منشورة | In production، External، نطاق drive.appdata فقط. والـ branding متوثّق |
| د-3 عملاء أندرويد (3) | تمت: Tibyan Android debug وupload وPlay، بالحزمة `app.tibyan.tibyan` |
| د-3 Web Client ID | `529437425213-lma668kqt2ir0gcnb02g4tui3cc14u8m.apps.googleusercontent.com` |
| ملاحظات أو أشياء توقفت عندها | بريد الدعم في Google هو helalrules7@gmail.com لأن info@altibyan.app مش متاح في القايمة. اللوجو المرفوع في Branding خلّى Google يطلب تحقق؛ altibyan.app اتوثّق في Search Console عبر Cloudflare يوم 2026-10-26، والـ branding اتوثّق ومعروض للمستخدمين. اتفاقية Apple المحدثة اتقبلت. |

---

## بعد المتصفح (يقوم به Claude Code على الماك)

1. **iCloud:** تمت (2026-10-26). مفاتيح iCloud (CloudDocuments، الحاوية `iCloud.app.tibyan.tibyan`) في `ios/Runner/Runner.entitlements` و`macos/Runner/DebugProfile.entitlements` و`macos/Runner/Release.entitlements`، ومعها `applinks:altibyan.app` في iOS. بروفايل الآيفون للمتجر الآن «Tibyan AppStore 2026-10». الشاشة تفحص الإتاحة وقت التشغيل كما هي.
2. **Google:** تمت. Web Client ID في `~/.config/tibyan/google.env` (سطر `TIBYAN_GOOGLE_SERVER_CLIENT_ID=...`، خارج المستودع). كل بناء يمرّره بـ `--dart-define-from-file=$HOME/.config/tibyan/google.env` (فلاتر يقبل ملف ‎.env مباشرة)، مثلًا: `flutter build appbundle --release --build-number=N --dart-define-from-file=$HOME/.config/tibyan/google.env`. بدونه يبقى Google Drive «غير متاح في هذه النسخة».
2ب. **Google Drive على Apple** (جديد، ٢٨ ديسمبر ٢٠٢٦): iCloud يبقى الأساسي، وGoogle Drive يظهر تحته كزر نصي ثانوي بشعار Google. يحتاج عميل OAuth من نوع **iOS** للحزمة `app.tibyan.tibyan`:
   - **Google Cloud Console → Google Auth Platform → Clients → Create client → Application type: iOS**، Name: `Tibyan iOS`، Bundle ID: `app.tibyan.tibyan`. لا يحتاج SHA‑1 ولا redirect URI.
   - **تمت (٢٨ ديسمبر ٢٠٢٦):** العميل `529437425213-3l48h08gmpe94kg53drfe1g2ull55b3k.apps.googleusercontent.com` (نوع iOS، حزمة `app.tibyan.tibyan`، والـ reversed scheme `com.googleusercontent.apps.529437425213-3l48h08gmpe94kg53drfe1g2ull55b3k`). مضاف في `~/.config/tibyan/google.env` سطر `TIBYAN_GOOGLE_IOS_CLIENT_ID=...`، وفي `ios/Runner/Info.plist` و`macos/Runner/Info.plist` عبر `tools/apple/set_google_client.sh`. **مطلوب: أضف نفس السطر إلى سرّ `TIBYAN_GOOGLE_ENV` في GitHub**.
   - مرة واحدة عند وجود المعرّف: `tools/apple/set_google_client.sh <CLIENT_ID>` يضيف `GIDClientID` ونظام URL العكسي إلى `ios/Runner/Info.plist` و`macos/Runner/Info.plist` (قابل لإعادة التشغيل، ويستبدل القيمة القديمة). تم تشغيله ٢٨ ديسمبر.
   - بناء Apple يأخذ نفس الملف: `flutter build ios|macos --release --config-only --dart-define-from-file=$HOME/.config/tibyan/google.env ...` قبل `xcodebuild archive`.
   - على macOS أُضيف `keychain-access-groups` (`$(AppIdentifierPrefix)com.google.GIDSignIn`) إلى `DebugProfile.entitlements` و`Release.entitlements` لأنه شرط مكتبة Google؛ يحتاج أول أرشيف macOS تجربة توقيع.
   - بلا هذا المعرّف يبقى الاختيار مخفيًّا على Apple، وiCloud وحده يعمل.
   - التبديل بين المزوّدين يعرض معاينة (عدد ملفات الأجهزة في كل سحابة) ولا يحذف شيئًا من أي منهما؛ وترتيب المنصات في `lib/core/sync/cloud/sync_providers.dart`.
3. **الساعة:** تمت. `ruby tools/apple/add_watch_target.rb --embed` يضبط التوقيع والأيقونة والإصدار (يتبع إصدار فلاتر تلقائيًا). التفاصيل في `docs/WATCH.md`.
4. **Wear OS:** تمت. صور الشاشة لقطات حقيقية من المحاكي في `docs/brand/store/screenshots/wear_os/` (`docs/brand/store/src/templates/capture_wear.py`)، والبناء على مسار Wear OS في Play (الخطوات في `docs/WATCH.md`).
5. **الرفع:** أرشيف iOS وmacOS ورفعهما (طريقة الرفع في الذاكرة وملف handoff)، وحزمة أندرويد إلى Play الداخلي. فقط حين يطلب أحمد.
6. **التحقق:** على الآيفون من TestFlight مع الساعة: المسبحة على الساعة تضيف للهاتف، وورد اليوم يظهر، والمزامنة تعمل بين الآيفون والماك عبر iCloud، وبين جهازي أندرويد عبر Google Drive.

---

## مرجع تقني (للمطورين)

المزوّد: `lib/core/sync/cloud/sync_providers.dart` يحدد ما تعرضه كل منصة: Apple [iCloud ثم Google Drive]، والبقية [Google Drive]. الاختيار المحفوظ `sync.cloud.provider`؛ التبديل لا يمسح شيئًا ويكتب ملف الجهاز من جديد في المزوّد الجديد.

الكود: `lib/core/sync/cloud/` (المحرك والمخازن) و`lib/features/sync/` (المتحكم والشاشة: الإعدادات > البيانات > «المزامنة»). كل جهاز يكتب ملفه فقط `tibyan-sync-<deviceId>.json` ويقرأ ملفات كل الأجهزة؛ الدمج آخر كتابة تغلب لكل سجل مع شواهد حذف، ودفتر `sync_journal` في user.db. بدون الإعداد أعلاه تعرض الشاشة «غير متاحة في هذه النسخة».

يُزامَن: الفواصل، والختمات وتقدمها، وجلسات القراءة والاستماع، والمسبحة، والحفظ وتقييمات وضع الحفظ، وملاحظات التدبر (`reflection`)، وآخر موضع قراءة (`reading_positions`، بالسورة والآية فيصلح لأي طبعة)، و«الاقتراحات» (`suggestion_state` و`feature_usage`)، و«التحميلات» (`download_item`). سجل المسبحة اليومي `tasbih_day` صف لكل جهاز (عمود `device`) والعدد اليومي = مجموع الأجهزة، ومنه عدّات الساعة لأنها تُسجَّل على الهاتف. أي ختم زمني أبعد من يوم في المستقبل يُعامل بوقت وصوله.

الإعدادات (`syncedPrefs` في `sync_records.dart`): كل اختيارات القارئ — المظهر والقراءة والتلاوة والتفاسير والرئيسية والختمة والطبعة والمسبحة (`settings.tasbih.*`)، وسجل البحث (`search.history` و`search.mode`)، و«مواقيت الصلاة» كاملة (`prayer.settings.v1`) والإقامة (`settings.prayerIqama`) و«الأذكار» (`adhkar.settings.v1` وتقدم اليوم `adhkar.progress.v1`). ما يخص الجهاز وحده لا يُزامَن: اللغة، والتعريف وشاشة البداية، وحجم النافذة وسلوك الإغلاق، وموضع المشغل العائم، والتنزيل على بيانات الهاتف، وتقارير الأعطال، وحالة تنبيهات التقييم. من «مواقيت الصلاة» تُستبعد مفاتيح سطح المكتب (`desktopAsked`، `tray`، `login`) عند الرفع وتُحفظ المحلية عند الاستيراد. تقدم أذكار اليوم يُدمج باليوم: الأحدث تاريخًا يفوز، وفي اليوم نفسه يُؤخذ الأكبر لكل عدّاد.

«التحميلات» عبر الأجهزة (`lib/core/downloads/download_registry.dart`): جدول `download_item` (المخطط 15) صف لكل (نوع، معرّف عنصر، جهاز): `pack` و`book` و`tafsir` و`recitation` (المعرّف `rec-<قارئ>-<سورة>`) و`adhan` (slug المؤذن) و`model`. الجهاز يسجّل ما نزّله ويمسح سطره عند الحذف؛ مركز التنزيلات يعرض تحت «منزَّل على أجهزتك الأخرى» ما عند الأجهزة الأخرى وليس هنا بزر تنزيل، وتنبيه مرة واحدة بعد أول مزامنة يجد فيه عناصر (`downloads.fromDevices.noticed`). ملفات التنزيل نفسها لا تُزامَن.

«أماكني» (أماكن القبلة):
- **الأماكن والغرف:** الجدولان `qibla_place` و`qibla_spot` يتزامنان مع باقي السجلات بالمعرّف `uuid`.
- **الصور:** لا تدخل ملف الجهاز. كل صورة ملف مستقل باسم `qibla/<id>.jpg`؛ على iCloud في مجلد `Sync/qibla/` داخل الحاوية، وعلى Google Drive في `appDataFolder`.
- **متى تُرفع وتُحذف:** بعد كل مزامنة للسجلات يرفع الجهاز ما التقطه ولم يصل السحابة، ويحذف منها صور الغرف التي حُذفت أو تغيّرت صورتها عنده فقط. لا يحذف أبدًا صورة لا يعرفها، فقد تكون لغرفة لم يصل سجلها بعد.
- **صورة من جهاز آخر:** تُنزَّل حين تُفتح غرفتها.
- **قراءة Drive:** `readAll` على Google Drive يقرأ ملفات `tibyan-sync-*.json` وحدها.

الكود: `lib/features/prayer/data/qibla_photo_sync.dart`، والتصميم في `docs/superpowers/specs/2026-11-30-qibla-places-design.md`.

«الختمات» (عدة ختمات معًا):
- **الصيغة لم تتغير:** كل ختمة سجل `khatma` بمعرّفها، وقراءتها في `session_attribution` ووقفاتها في `khatma_pause`، كما في كل إصدار من 0.6.0. نسخة قديمة ونسخة جديدة تتزامنان في الاتجاهين.
- **مصحف الختمة:** حين يكون للختمة مصحف خاص بها يُكتب `own-mushaf` في العمود `reminder_kinds` من سجلها. العمود موجود من المخطط 5 ولم يُكتب فيه شيء قط، والنسخ القديمة تحفظه وتنقله ولا تقرؤه، فتظل تعرض الختمة بالمصحف المفتوح. لا يُستعمل هذا العمود لغرض آخر.
- **معرّفات ثابتة:** ما ينشئه كل جهاز وحده (الختمة التي تبدأ بعد اكتمال سابقتها، ونسبة جلسة القراءة إلى ختمة، وسجل الختمات القديم) معرّفه مشتق من أصله (`stableUuid`)، فلا يتكرر إن أنشأه جهازان.
- **بعد كل مزامنة:** تُكمَّل الختمة التي اجتمعت قراءتها كاملة من جهازين، وتبقى ختمة أساسية واحدة: الأقدم إنشاءً.
- **الحد المعروف:** تعديل خطة الختمة نفسها على جهازين بين مزامنتين يبقى منه آخر تعديل، والقراءة لا تضيع لأنها سجلات مستقلة.

الختمة الجماعية لا تستخدم هذه المزامنة: هي بلينك ومن غير حسابات، وخادمها في `training-platform/app/group_khatma.py` (القرار في `docs/plan/post-launch-roadmap.md`).

خطة الحسابات القديمة عبر Supabase أُلغيت بقرار أحمد (2026-10-24: مزامنة عبر iCloud وGoogle Drive، بلا حسابات). نصها في تاريخ git لهذا الملف لمن أراد الرجوع إليه.
