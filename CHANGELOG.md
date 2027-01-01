# Changelog

All notable changes to Tibyan are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/).

## [Unreleased]

## [2.2.2] - 2026-12-30

### Added
- «الأذكار»: خطوة «الأذكار» في شاشة البداية بعد خطوة الصلاة، وصفّ متابعة أذونات تذكير الأذكار في إعداداتها.
- «الاستماع»: توقيت الكلمات للشيخ عبد الباسط عبد الصمد برواية ورش عن نافع، والشيخ نورين محمد صديق برواية الدوري عن أبي عمرو، والشيخ علي الحذيفي برواية شعبة عن عاصم.

### Changed
- «الأذكار»: إعادة تصميم شاملة لتذكير الصلاة على النبي، وأقل مدة للتكرار ١٥ دقيقة (أو ساعة)، بخطوة ٥ دقائق وزرّي زيادة ونقصان، وإشعار هادئ لا يظهر فوق الشاشة، وإغلاق تلقائي عند انتهاء المقطع، وزرّ الإغلاق يوقف الصوت والإشعار.

### Fixed
- «صلواتي» و«الأذان»: تسجيل «نعم، صليت» من الإشعار يُسجَّل فورًا ويلغي سؤاله، وتسجيل الصلاة من التطبيق يُخفي الإشعار فورًا.

## [2.2.0]

### Added
- «مصاحف الروايات»: أربعة مصاحف جديدة للتنزيل بروايات هشام عن ابن عامر، وخلف عن حمزة، والبزي وقنبل عن ابن كثير.
- «المزامنة»: مزامنة الإعدادات وحالة القراءة والأذكار وسجل التحميلات بين الأجهزة، مع إمكانية استخدام Google Drive على iPhone وMac بجانب iCloud.
- «الاستماع»: تظليل الكلمات بالتزامن مع تلاوة الشيخ محمود خليل الحصري بروايتَي الدوري عن أبي عمرو وورش عن نافع، وتلاوة الشيخ ياسين الجزائري برواية ورش عن نافع، في الآيات التي يتوفر توقيتها.
- «مركز التحميلات»: تنزيل ملفات الأجهزة الأخرى، منفردةً أو مجتمعةً، وعرض نسبة التقدّم لكل ملف.
- «التسميع»: طباعة الصفحة المفتوحة من وضع التسميع في المصحف أو شاشة التسميع بالإخفاء، مع اتباع اختيار إظهار أسطر الكتابة.

### Fixed
- «الصلاة والأذكار»: مراعاة التوقيت الصيفي، وجدولة تنبيهات الصلاة حتى ١٢ يومًا، وتزويد ويدجت الصلاة بمواقيت ١٤ يومًا، وإظهار اسم القارئ المختار في إشعار الصلاة على النبي.
- «الويدجت»: معاينات مصوّرة لجميع الودجات ومقاساتها في معرض iPhone وMac.
- «المصحف والطباعة»: انتظام أسطر الكتابة حول فواصل الآيات، واستكمال امتدادها تحت الكلمات عند حدود الصف، والحفاظ على تجاويف الحروف عند طباعة النص الباهت.
- تظهر صورتا الشيخ أحمد نعينع والشيخ محمود عبد الحكم في قوائم القرّاء.

## [2.1.0] - 2026-12-27

### Added
- «خدمات الآية»: أحكام التجويد في الآية المحددة بألوانها، والضغط عليها يعرض الآية ملونة وكلمات كل حكم وعدد مواضعه، ومن الحكم إلى بقية مواضعه. في مصاحف حفص، بالبيانات نفسها التي يُلوَّن بها المصحف، وعليها التنبيه نفسه: مولّدة آليًا ولم يراجعها متخصص بعد.
- النجمة الذهبية بدل النقطة بين أجزاء السطر في كل ما بقي من الشاشات (خدمات الآية ومواقيت الصلاة والتنزيلات وغيرها)، وشرطة في الإشعارات: كانت النقطة تُقرأ صفرا بجوار الأرقام.
- «البحث»: اضغط مطولًا على نتيجة، أو انقر بزر الفأرة الأيمن، لفتح خدمات الآية فوق النتائج.
- «دراسة الكلمة»: قسمان جديدان، «الإعراب» و«الصرف»، لكل كلمة من كلمات المصحف، بنصهما كما نشره مركز تفسير للدراسات القرآنية، ويعملان دون اتصال. وهما على رواية حفص: في مصاحف ورش وقالون والدوري وشعبة لا يظهران إلا للكلمة المطابقة لكلمة حفص بحروفها وحركاتها، ولا يظهر الإعراب إن كان في الآية، أو فيما يتصل به إعرابها من الآيات، كلمة تختلف عنها، وإلا ظهر تنبيه بذلك.
- «الختمة»: عدة ختمات معًا، لكل ختمة اسمها وخطتها ومصحفها وموضعها وتقدمها. تُختار الختمة الأساسية من بطاقتها في الصفحة الرئيسية أو من شاشة الختمة بزر «تبديل الختمة»، ومتابعة أي ختمة تفتح المصحف الخاص بها في موضعها.
- «الختمة»: «مصحف الختمة» عند إنشائها ومن إعداداتها، في كل المصاحف.
- «التكرار للحفظ»: طريقة «تراكمي» بجانب الطريقة المعتادة: الآية الأولى، ثم الثانية وحدها، ثم الأولى والثانية معًا، ثم الثالثة وحدها، ثم من الأولى إلى الثالثة، وهكذا إلى آخر المقطع، ويمكن أن ينتهي المقطع في سورة تالية. ويُختار لها عدد تكرار الآية الجديدة، وعدد تكرار ما سبق مجموعًا معها، والسكوت بين التكرارات، وتعمل في الخلفية ومع زرَّي التالي والسابق، في كل الروايات.
- «المصحف»: زر «أغلق» في شريط «موضعك محفوظ» يخفي الشريط وحده فتعود الصفحة إلى حجمها، ويبقى موضعك محفوظًا مهما قلبت من صفحات.
- الصفحة الرئيسية: مع أكثر من ختمة تُقرأ، بطاقة لكل ختمة بوردها، تتنقل بينها بالسحب، والضغط على بطاقة يتابع ختمتها. والتنقل وحده لا يغيّر الختمة الأساسية.
- «مصاحف الروايات»: مصحف المدينة برواية السوسي عن أبي عمرو من مجمع الملك فهد (٦٠٤ صفحات)، يُنزَّل من الإعدادات كبقية الروايات، بعدّ آياته وأجزائه وأحزابه وأرباعه وسجداته كما في مصحفه المطبوع. ويعمل فيه ما يعمل في مصاحف الروايات: الفهرس والبحث والفواصل والختمة والتفسير ووضع التسميع والمشاركة. ولا تلاوة له في التطبيق بعد.
- قارئان جديدان بالمصحف المرتل برواية حفص كاملًا: أحمد نعينع ومحمود عبد الحكم، بتظليل الآية والكلمة أثناء التلاوة، والاستماع المباشر وتحميل السور وحذفها كبقية القرّاء.

### Changed
- «الختمة»: ما تقرؤه في المصحف يُحسب مباشرة للختمة الأساسية وحدها، والختمات الأخرى تسأل قبل الحساب.
- «الختمة»: الورد في ورش وقالون والدوري وشعبة ينتهي عند أجزاء المصحف المطبوع لكل رواية وأحزابه وأرباعه، لا عند تقسيم حفص.
- حذف ختمة يذكر اسمها قبل التأكيد، ولا يغيّر شيئًا في الختمات الأخرى.
- «طباعة / PDF»: طباعة صفحة أو ربع أو حزب أو جزء أو سورة أو نطاق من الصفحات، من نافذة الطباعة أو ملف PDF يُحفظ أو يُشارَك، في كل المصاحف وبتقسيم كل رواية. الورق A4 أو A4 بصفحتين أو A5، والإطار خط رفيع أو إطار أحد الثيمات أو بلا إطار، بالألوان أو بالأبيض والأسود.
- وضع التسميع (زر العين): أسطر مكان الآيات المخفية لمن أراد، بمفتاح في التنبيه الذي يظهر عند تشغيله، وفي الإعدادات ضمن «الحفظ والتسميع».
- وضع الحفظ: «مكان الكلمات المخفية»: أسطر للكتابة تنقطع عند فواصل الآيات، أو فارغ، أو نص باهت يُكتب فوقه. وتُطبع الصفحات كذلك، ومع كل صفحة أصلها للتصحيح لمن أراد.
- «المصحف»: الضغط المطوّل على اسم السورة أو الجزء أو الحزب أعلى الصفحة يفتح مشاركته وطباعته.

### Fixed
- «ماذا تسمّع؟»: زر «ابدأ» كان معطلًا مع رقم الصفحة المكتوب حتى تلمس خانته؛ صار جاهزًا من أول مرة.
- «التمرير التلقائي» والهاتف بالعرض: كانت الصفحة كلها تُحشر في ارتفاع الشاشة فيصغر الخط جدًا، وصارت بعرض الشاشة كما في القراءة العادية. وتدوير الهاتف أثناء التمرير يبقيك في موضعك.
- يظهر عنوان مكتبة الأذان كاملًا عند تكبير النص، ويصف خيار الأذان المختصر مدته بما يشمل أذان الفجر.
- «دراسة الكلمة»: اللمس بين كلمتين متجاورتين، أو قرب آية أخرى، كان قد يفتح الكلمة المجاورة بدل الملموسة. والآية التي لا تُعرف مواضع كلماتها في الصفحة تُفتح بكلماتها لتختار منها.
- «دراسة الكلمة» في مصاحف ورش وقالون والدوري وشعبة: كلمات الآية والكلمة الكبيرة كانت تظهر على رواية حفص؛ صارت كلمات الرواية نفسها بخط مصحفها ورقم آيتها. ولا يظهر المعنى والجذر إلا للكلمة المطابقة لكلمة حفص بحروفها وحركاتها، مع تنبيه أن مواضع الجذر بنص حفص وعدّه.
- «معاني الكلمات» في مصاحف ورش وقالون والدوري وشعبة: لا يظهر الشرح إلا إن طابقت كلماته كلها كلمات حفص بحروفها وحركاتها، وإلا ظهر تنبيه بذلك، ورقم الآية بعدّ الرواية.
- «الختمة»: مزامنة جهازين كانت قد تترك ختمتين أساسيتين، أو ختمة اكتملت قراءتها على الجهازين دون أن تُحسب مكتملة.
- «الختمة»: إكمال ختمة أو حذفها كان يغيّر طريقة حساب القراءة في الختمة التي تليها.
- «الختمة»: إيقاف ختمة مؤقتًا على جهاز وتعديلها على جهاز آخر قبل المزامنة كان قد يتركها بلا ورد.
- «الختمة»: سؤال احتساب القراءة وبطاقة نهاية الورد كانا يغطيان آخر سطر من صفحة المصحف وأدواتها، وصارت الصفحة ترتفع فوقهما.
- «الاستماع»: اسم السورة ورقم الآية وعدّاد التكرار كانت تُقطع في شريط المشغل على الهاتف، وصارت في سطر مستقل فوق الأزرار.
- الكمبيوتر والتابلت: أزرار تكبير الصفحة كانت قد تغطي كلمة من الآية أو علامتها، وصارت تقف حيث لا نص، بين الصفحتين أو في الهامش.
- مغادرة الشاشة قبل اكتمال حفظ أو تنزيل أو سؤال إذن كانت قد توقف العمل بخطأ، وصار يكتمل: إجابة «هل صليت؟»، وتذكيرات أهداف الحفظ، واستعادة النسخة الاحتياطية، وغيرها.
- الأجزاء في مصحفي الدوري وقالون: كان فهرس الأجزاء وخريطة الصفحات يبدآن أربعة أجزاء قبل موضعها المطبوع بآيات قليلة؛ صارت على علامات المصحف المطبوع: في الدوري الجزء ١١ من التوبة ٩٥ والجزء ٢٦ من أول الأحقاف، وفي قالون الجزء ٢٠ من النمل ٦١ والجزء ٢٢ من الأحزاب ٣٥. ولا يلزم تنزيل المصحف من جديد.
- إخفاء الكلمات (وضع الحفظ، والتسميع، واختبار الحفظ، والتسميع الصوتي): كانت علامات تبقى على الصفحة مع إخفاء كل شيء، كعلامات الوقف والألف الصغيرة والنقاط وأطراف الحروف. صار لا يبقى إلا فواصل الآيات بأرقامها، في كل المصاحف، وكل كلمة تظهر بعلاماتها كاملة.
- مصحف الدوري: فواصل الآيات في الصفحتين الأولى والثانية لم تكن تستجيب للمس في موضعها.
- مصاحف ورش وقالون والدوري وشعبة: الآية الممتدة من الصفحة السابقة كانت تبقى ظاهرة عند إخفاء الآيات.
- الشريط أسفل الصفحة: اسم الربع («ثلاثة أرباع الحزب ٢») كان يدخل تحت الأزرار؛ صار لكل منهما مكانه في كل المقاسات.
- مصاحف ورش وقالون والدوري وشعبة: الأسطر القليلة الحروف كانت تتفرق حروفها على السطرين المجاورين حين تتباعد الأسطر لتملأ الشاشة؛ صار كل حرف وعلامة في سطره في كل الصفحات. ومن نزّل المصحف من قبل يصله تحديث صغير (نحو ٢٫٥ ميجابايت)، ويقرأ من مصحفه كالمعتاد حتى يكتمل.
- «تحميل المصحف كاملًا» في شاشة البداية: صار الحجم المعروض حجم ملفات القارئ المختار نفسه.
- مصحف المدينة ١٤٤١ ومصحف المدينة ١٤٠٥ والشمرلي: علامات ضبط ووقف قليلة بين سطرين كانت تتبع السطر المجاور حين تتباعد الأسطر أو يُخفى أحدها؛ صارت كل علامة مع سطرها في كل الصفحات.
- مصاحف ورش وقالون والدوري وشعبة: موضع بعض الكلمات عند اللمس وإخفاء الكلمات كان ينقصه حرف من الكلمة أو يأخذ حرفًا من جارتها أو علامة من سطر آخر؛ قيست مواضع الكلمات كلها من جديد، وتصل في التحديث الصغير نفسه.
- مصحف المدينة ١٤٤١: موضع بعض الكلمات عند اللمس وتظليل التلاوة ومعاني الكلمات كان ينقصه حرف من الكلمة أو يأخذ حرفًا من جارتها أو علامة من سطر آخر (كما في الآية ١٥٣ من آل عمران)؛ صُحِّح موضع نحو ثمانية آلاف كلمة.

## [2.0.5] - 2026-12-23

### Added
- أعلى صفحة المصحف: ربع الحزب ونصفه وثلاثة أرباعه مع رقمه («١/٤ الحزب ٢»)، ويبقى كما هو حتى يبدأ الربع التالي، في كل المصاحف. ومصاحف ورش وقالون والدوري وشعبة صار فيها الحزب وأرباعه بتقسيم المصحف المطبوع لكل رواية، وفهرس الأحزاب.
- «المصحف»: الآية التي تصل إليها من البحث أو من رابط أو فاصل أو ملاحظة تدبر يحيط بها إطار ذهبي يلمع لحظات ثم يهدأ، ويزول بأول لمسة، في كل المصاحف و«آية آية» والعرض المتصل. ويبقى الإطار ثابتًا مع «تقليل الحركة».
- «المصحف»: شريط «موضعك محفوظ» بعد أي انتقال، وفيه «ارجع لموضعي» و«تابع من هنا».

### Changed
- «خدمات الآية»: ترتيب جديد أقصر بكثير: الأهم أولًا في أزرار متجاورة، وتحته الفواصل، والباقي في «المزيد» و«مشاركة» في المكان نفسه. ولا تغطي النافذة أكثر من ٧٠٪ من الشاشة، وترتفع الصفحة إن كانت الآية تحتها.
- «متابعة القراءة»: لا يغيّر موضعها البحث ولا الفهرس ولا الفواصل ولا الروابط ولا «الانتقال إلى صفحة»؛ لا يتغير إلا بالقراءة المعتادة أو بزر «تابع من هنا».
- البحث: الضغط على نتيجة يفتح صفحتها دون فتح خدمات الآية، والرجوع يعيدك إلى النتائج.
- الكمبيوتر والتابلت: أزرار تكبير الصفحة صارت زجاجية شفافة، ويمكن إخفاؤها من «القراءة» في الإعدادات. واختصارات للتكبير والتصغير والحجم الأصلي: ⌘ على الماك وCtrl على ويندوز ولينكس، مع + و− و0.
- ماك: ⌘W يغلق النافذة كزر الإغلاق الأحمر.

### Fixed
- ويندوز وماك: وقوف مؤشر الفأرة على زر إغلاق بطاقة «هل صليت؟» العائمة كان يُظهر خطأ مكان الزر.
- «المصحف»: «الانتقال إلى صفحة» كان يتعطل إن أُعيد بناء الشاشة أثناءه (كفتح الهاتف القابل للطي).
- «تحميل كل السور»: كان يتوقف عند مغادرة الشاشة؛ صار يكتمل.
- إطار صفحة المصحف: خطأ رسم نادر عند تبديل المقاسات.
- ماك: بطء عند بدء التشغيل بسبب إلغاء تنبيهات «هل صليت؟» واحدًا واحدًا.
- القبلة: خطأ عند إغلاق الكاميرا قبل أن تبدأ.
- ويندوز: تقارير الأعطال (لمن وافق عليها فقط) صارت تشمل أعطال النظام الأصلية، وتذكر الشاشات المفتوحة دون أي نص، ولا ترسل اسم مجلد المستخدم.
- «مخطوطة» و«ليلي ذهبي» (الوضع الفاتح): عنوان التبويب المختار في «الأذكار» و«الحفظ» و«الختمة» كان باهتًا على الخلفية؛ صار واضحًا.

## [2.0.4] - 2026-12-22

### Fixed
- «شاشة الأذان» (أندرويد): كانت تُظهر اسم المؤذن العام وصورته بدل المؤذن المخصَّص لتلك الصلاة؛ صارت تُظهر الشيخ الذي يُسمع فعلًا.

## [2.0.3] - 2026-12-20

### Added
- «مكتبة الأذكار»: أصوات «الصلاة على النبي» بأصوات المشايخ طه الفشني وعبد الباسط عبد الصمد ومحمد عمران وسيد النقشبندي ونصر الدين طوبار البهتيمي وياسر الدوسري، بجانب الشيخ المنشاوي. تُختار من «إعدادات الأذكار» و«إعدادات الأذان» بصورة الشيخ واسمه كما في اختيار المؤذن، وتُحمَّل وتُحذف من «مركز التحميلات».
- «شاشة الأذان» تُظهر صورة الشيخ الذي اختاره المستخدم للصلاة على النبي واسمه.
- «المصحف»: النقر المزدوج يعيد الصفحة إلى حجمها الأصلي.

### Changed
- «مخطوطة» والوضع الفاتح هما المظهر الافتراضي عند أول تشغيل.
- أذان ظهر الجمعة يظهر باسم «أذان الجمعة»، ووقته باسم «الجمعة» في كل مكان.
- تنبيه «الصلاة على النبي» يُظهر زر «إيقاف» بدل «إيقاف الأذان»، وأزرار الصوت توقفه كما توقف الأذان حتى والشاشة مطفأة.
- زر «تجربة الأذان» يحمّل صوت الصلاة على النبي إن لم يكن محمَّلًا، ويُخبر بذلك.

### Fixed
- تحميل أصوات الفشني والنقشبندي والدوسري كان يفشل.
- تقدّم التحميل في مكتبة الأذكار لا يظهر حتى الخروج من الشاشة.
- شاشة تجربة الأذان كانت تظهر مرتين، وشاشة الأذان كانت تعود عند فتح التطبيق بعد إيقافه.
- زر «تم» الزائد في «مركز التحميلات».

## [2.0.2] (build 76)

### Added
- «شاشة الأذان»: صورة الشيخ الذي يقرأ الآن في دائرة فوق الأزرار — صورة المؤذن أثناء الأذان، وصورة الشيخ الشعراوي أثناء دعاء ما بعد الصلاة، وصورة الشيخ المنشاوي أثناء «الصلاة والسلام على رسول الله» — ويتغيّر العنوان ونص «بصوت الشيخ …» معهما.
- زر تشغيل لدعاء الشيخ الشعراوي و«الصلاة على النبي» بصوت الشيخ المنشاوي في «مركز التحميلات» و«إعدادات الأذان» و«إعدادات الأذكار».
- دعاء الشيخ الشعراوي في «مركز التحميلات» › قسم الأذان: تحميل وحذف وتشغيل.
- «تجربة الأذان» تشغّل التسلسل كاملًا: الأذان ثم الدعاء ثم الصلاة على النبي (أو الصلاة على النبي ثم الدعاء حسب الإعداد)، مع تبدّل الصورة والعنوان.
- «المصحف»: يتذكّر زوم الصفحة وموضعها لكل صفحة، فإذا خرجت من التطبيق أو من الشاشة ورجعت فتحها في الموضع نفسه والزوم نفسه.
- عنوان نافذة الديسكتوب (ويندوز وماك ولينكس): الاسم الكامل «تبيان - القرآن الكريم» أو «Tibyan - The Holy Quran» حسب لغة النظام.

### Changed
- صورة الشيخ في شاشة الأذان أصغر بنسبة ٣٠٪.
- صورة الشيخ المنشاوي تظهر في «الصلاة على النبي» وفي قائمة المؤذنين حتى دون اتصال.

## [2.0.1] (build 75)

### Changed
- المزامنة عبر Google Drive في نسختي ويندوز ولينكس: تسجيل الدخول يفتح نافذة مستقلة تُغلق وحدها بعد الموافقة، ويرجع تبيان إلى المقدمة.

## [2.0.0] (build 74) - 2026-12-11

### Added
- «كروت الرئيسية» في الإعدادات › «المظهر»: سويتش لكل كرت على الرئيسية — الاقتراحات، الخطة والخريطة والرحلة، ورد اليوم، مسيرة الحفظ، الصلاة القادمة، وسؤال «هل صليت؟». الإخفاء للرئيسية وحدها، ولا يؤثر في التنبيهات ولا في الإشعارات.
- «إظهار شريط التنقل دائمًا» في وضع التركيز (أندرويد): شريط النظام السفلي يظل ظاهرًا على صفحة المصحف بدل أن يختفي حتى تُلمس الصفحة.
- «الاقتراحات»: one card on home under «متابعة القراءة» that learns from the reader's own records on the device, with twelve kinds: memory review, similar verses (mutashabihat), wird pace, khatma on schedule, between adhan and iqama, verses to reflect on, a lighter wird after a break, the Friday summary, reflection notes, tafsir, tasbih and adhkar, and «اكتشف تبيان». Each has «لاحقًا», a «لماذا؟» sheet and a switch to turn its kind off; every button opens the exact place.
- An optional daily suggestion notification, off by default: at most one a day, at the usual reading time, merged with the wird reminder when they are close; it opens over home with a back button.
- Settings › «الاقتراحات»: the card and the notification, a switch per kind, a privacy note and «امسح ما تعلّمه التطبيق».
- «خطة الحفظ»: the new amount set by last week's tasmee retention (lower under 75%, higher over 85%), review always first.
- «رحلة السورة»: read, listen, tafsir, tadabbur, memorize and tasmee, each step found from the records, with «تابع» to the next.
- «خريطة المصحف»: every page of the edition (every surah in a riwaya) read, memorized or in need of review; a tap opens the page or its tasmee.
- «خطة رمضان»: two weeks before Ramadan, one or two khatmas from the reader's speed and prayer times; «اعتمد الخطة» creates the khatma and its reminders, with the last ten nights for review.
- Two similar verses side by side, their differing words marked, then their tasmee.
- «الأذان» (Android): when the adhan is on but notifications, «Alarms & reminders», the adhan channel or full-screen notifications stop it, a card at the top of home and a row at the top of «إعدادات الأذان» name the exact problem and open its system page; «تمّ» when all pass. After an update or a reboot, a notice «الأذان يحتاج إذنًا» is posted at once, at most once a day. The suggestions card also shows on the elderly home.
- «الإقامة» in «إعدادات الأذان»: minutes from each adhan to its iqama (الفجر 20، الظهر 15، العصر 15، المغرب 10، العشاء 15 by default), each changeable 0–60 with «استعادة الافتراضي»; synced and in the backup. «بين الأذان والإقامة» uses them.
- «هل صليت؟» five minutes after each iqama, for the prayers whose adhan or reminder is on; «نعم، صليت» records it in «صلواتي» without opening the app.
- «الخطة والخريطة والرحلة» is a home card with the hifz plan, the mushaf map (with a strip of what was read) and the surah's journey, each with its state.

### Removed
- «صليت» on the full-screen adhan and in the adhan notification: «هل صليت؟» after the iqama replaces it.

### Changed
- المزامنة عبر Google Drive في نسختي ويندوز ولينكس: تسجيل الدخول يفتح نافذة مستقلة تُغلق وحدها بعد الموافقة ويرجع تبيان إلى المقدمة.
- «هل صليت؟» على الرئيسية: كرت واحد يتنقّل بين الأسئلة غير المجابة بالسحب، أحدثها أولًا، والنقاط داخله؛ شكله وظلّه ونصف قطر زواياه ككرت «الصلاة القادمة».
- «هل صليت؟» خارج الرئيسية: شريط عائم فوق الشاشات الداخلية، لا يحجز مكانًا، ولا يظهر على الرئيسية ولا المصحف ولا شاشات الإعدادات ولا «صلواتي».
- الديسكتوب والشاشات العريضة: «الصلاة القادمة» و«مسيرة الحفظ» تحت شبكة الأقسام، فيتحاذى العمودان على السطر نفسه.
- What the app learns (suggestion state and features used) syncs with the reader's devices through their own account and is in the backup; clearing it clears the other devices too. User database schema 14.
- Links to a verse without its page open on that verse's page in the edition being read; the tasmee setup and the reflection journal open from links on a verse range or a surah.

## [1.0.7] - 2026-12-09

### Added
- Settings: «إعدادات الأذان» and «إعدادات الأذكار» cards with every adhan and adhkar option, found by settings search.
- Adhan: optional «الصلاة والسلام عليك» (al-Minshawi) before or after the adhan, ordered with the Sha'rawi dua; off by default.
- Home: Hijri date chip with a countdown to the next occasion; it opens the Hijri calendar, which marks occasions.
- Home: the phone top bar stays pinned, with a shadow, and shrinks once scrolled.

### Fixed
- Adhan screens no longer stack; only the latest shows.
- The adhan screen names the muezzin actually playing and shows the dua and salawat lines.
- The dua is no longer cut short by the screen's timer.

## [1.0.6] - 2026-12-08

### Fixed
- Khatma: the «أتُحتسب لها؟» line at the foot of the reader answers every reading session the khatma is waiting on, so «احتسب» and «لا» now close it at once instead of showing the same line again for each older session.

## [1.0.5] (build 69) - 2026-12-07

### Fixed
- Android: back never closes the app by surprise. It closes what is open first (the mushaf's menus, a selection, a sheet, a dialog), a screen opened on its own goes back to the home screen, and on the home screen a second back within two seconds exits after «اضغط مرة أخرى للخروج».

### Changed
- Source credits now come from altibyan.app and update without a new release, with the publishers' logos in «عن المصحف › المصادر». QuranEnc lines follow the publisher's format: the source, the translation's name and version, and the Association for Serving Islamic Content in Languages.

## [1.0.4] (build 68) - 2026-12-02

### Added
- Android 14 and later: «شاشة الأذان الكاملة» — while the system keeps full-screen notifications off for Tibyan, the prayer settings show a card whose button opens the page that allows them, and turning prayer times on asks once. The card goes away once allowed, and the adhan then shows full screen over the lock screen.

## [1.0.3] (build 67) - 2026-11-30

### Added
- Qibla: «أماكني» — keep the qibla of your places (home and its rooms, work, the mosque, family, study, travel) with a photo from the camera view marked with a green arrow and the Kaaba. The app knows the place you are in, and places and photos sync across your devices.
- Onboarding: a prayer times step (the city and the alerts) before the recitation model.
- Widgets: «الصلاة القادمة» over the adhan screen's scene before the next prayer, with a live countdown, small and medium.
- Widgets: a large verse of the day.
- macOS: the misbaha widget, which counts without opening the app.
- Windows: a desktop shortcut, offered on the last first-run step of the Store version and in the settings.

### Changed
- Widgets: the «الزليج» design, interlaced eight-point stars in each interface style's colours, the verse number in a star and today's portion as a ring.
- Widgets: the misbaha counts wherever it is touched, with the electronic counter's key.
- Android: every widget has a preview in the widget picker and fills its cell to the edges; the portion and the misbaha start at 4×2, and every widget resizes down to 2×2.

### Fixed
- macOS: a widget opens what was tapped (the verse, the recitation, the portion, the prayer times) and brings the window back from the menu bar.
- iPhone and Mac: the buttons of the small widgets work (the verse's play button, the shortcuts).
- Android: only the drawn play button starts the recitation in the verse widget.

## [1.0.2] (build 63) - 2026-11-29

### Added
- Desktop: the app can keep running in the background after its window closes (next to the clock, or in the Mac's menu bar), so the adhan and reminders still come. It asks on the first close while an alert is on.
- Desktop: «على الكمبيوتر» under «المظهر»: what closing and minimising the window do, and opening at login.
- macOS: ⌘Q asks first while an alert is on (logging out or shutting down never waits).
- Windows: khatma, Friday Surah Al-Kahf, weekly report and occasion reminders.
- Windows and Linux: the salawat reminder plays.

### Changed
- Home: the sections as a mosaic on wide windows (المصحف large, الاستماع wide) and as medallions on phones; no «الأقسام» heading.
- Cards: soft shadows and the interface style's emblem on the home and settings cards.
- Desktop: a one-colour tray icon without a background (a template image in the Mac's menu bar).
- Huawei: the full-screen adhan over the lock screen.

### Fixed
- Linux: prayer alerts are planned and the adhan plays; reminders show while the app runs.

## [1.0.1] (build 62) - 2026-11-25

### Added
- Adhan: play and stop buttons for each muezzin, and a muezzin picker with photos.
- Android: the full-screen adhan shows over the lock screen.
- Home: a first-use «ابدأ القراءة» arch before any reading.
- Settings: an «إعدادات الأذان» card.
- Android: press back twice to exit.

### Changed
- A redesigned downloads center.
- The adhan scene closes by itself after the adhan, or after 3 minutes.
- Soft shadows; the wide-screen layout is aligned; search fields stay pinned.
- Notifications follow the app language.

### Fixed
- The app no longer hangs during onboarding.
- macOS: the adhan plays while the app is in the background.

## [1.0.0] (build 61) - 2026-11-24

### Removed
- Android Auto support removed.

### Added
- Home: a next-prayer card in the living-sky style, with the next prayer, its time and a countdown.
- Home: the redesigned «مسيرة الحفظ» memorization card with a juz ladder.
- Prayer times computed on the device, with per-prayer alerts, an adhan library (13 muezzins), per-prayer adhan sound, muezzin, length and volume, and a summary under each prayer row.
- A full-screen adhan scene with gentle motion for each prayer and the moon of the Hijri day.
- Qibla: a big compass with the Kaaba on its ring, an optional camera view (only on tap) and a map on desktop.
- «صلواتي»: a prayer log with a qada counter and a calm weekly summary; «صليت؟» in the prayer-times rows.
- Hijri calendar with occasions and day-before reminders.
- Morning and evening adhkar with reminders, and the salawat reminder.
- Repeat a verse or a range for memorization.
- Root search, with the verse number first.
- Tafsir: chip bar, compare, read more, go-to-verse, cross-surah navigation and a half sheet in the mushaf.
- Wide screens: a «الصلاة» group in the sidebar (prayer times, qibla, my prayers, adhkar).
- Windows (Store build): opens at login, hidden in the tray, for prayer alerts.
- Tafsir: new tafsirs — al-Mukhtasar, al-Jalalayn and al-Jami' al-Wajiz — plus 59 Quranpedia books as optional downloads; show or hide each tafsir.
- Tafsir library: more tafsirs, including al-Tustari and al-Durr al-Manthur; library packs install reliably.
- Nuqayah per-verse tafsir audio.
- Downloads: toasts when a download starts and ends, a shared delete confirmation, a reorganized downloads center with a tafsir section, and verse-only playback.
- Misbaha: a new 3D misbaha with six materials and new bead sounds.
- Tafsir: the tafsir title opens the index.
- Prayer times: «صلّيت الكل» marks every prayer that has come.
- Misbaha: bead sounds on desktop too.
- Misbaha: a «تسبيح ختام الصلاة» section (99 or 100).

### Changed
- Home: a compact arch with a «تابع القراءة» capsule button.
- Android: no hardware is required (camera, GPS and microphone are optional), so every device can install the app.
- Home: search in row 2; prayer times, qibla, my prayers and adhkar in row 3; no tile subtitles.
- Adhan notifications follow the app language; the adhan test opens the full-screen scene and stays silent during a call.
- Android: the launcher finds the app by both «تبيان» and Tibyan.
- Huawei AppGallery build: keeps the localized name approved by AppGallery (تبيان in Arabic, Tibyan otherwise).
- Downloads and updates use altibyan.app, with the old host as a fallback.

### Fixed
- Adhan library: muezzin photos always show; playing an undownloaded muezzin downloads it, then plays it, without a notification.
- Tafsir: a clear settings icon; during a standalone tafsir the player sheet keeps only speed, sleep and the player's look.
- Browsing a reciter no longer switches the playing recitation.
- Volume keys adjust the adhan on Android; a stopped adhan stays stopped.
- Misbaha: when a round's target is not whole laps of 33, its last count lands on the imam, so the beads stay in sync.
- Misbaha: a restored staged round no longer closes early.

## [0.8.7] (build 56) - 2026-11-16

Android only (Google Play and Huawei AppGallery); the other platforms stay where they are.

### Changed
- Android: app name localized. The launcher shows «تبيان» on Arabic phones and «Tibyan» in every other language, matching the store listing (AppGallery rule 1.20). The Wear OS app follows the same rule.

## [0.8.7] (build 55) - 2026-11-11

iOS and macOS only (replaces build 54 on the App Store); the other platforms stay where they are.

### Fixed
- Mac: Spotlight now finds the app by «تبيان» when the system language is English (and by «Tibyan» in Arabic). The app declares both names as alternate names and marks its display name as localized.

## [0.8.7] (build 54) - 2026-11-11

iOS and macOS only (replaces build 52 on the App Store); the other platforms stay where they are.

### Changed
- iPhone, iPad and Mac: the app's name under its icon is «تبيان» when the system language is Arabic and «Tibyan» in every other language. Spotlight finds the app under both names, whatever the language (alternate app names plus the app's own Spotlight item, now titled «تبيان — Tibyan»).
- App Store creative assets no longer mention pricing (guideline 2.3.14).

## [0.8.7] - 2026-11-10

Linux only; the other platforms stay on 0.8.6 (build 52).

### Fixed
- On Linux, text now renders correctly on virtual machines and computers without graphics acceleration, and crash reports work.

## [0.8.6] - 2026-11-09

### Added
- Linux on arm64: a `.deb`, an AppImage and a tar.gz, also in the APT repository.
- Huawei build: on first launch a notice asks the reader to read the privacy policy (AppGallery rule 7.5).
- iOS crash visibility: the system's own crash and hang reports (MetricKit) are kept on the device and, only for readers who agreed to crash reports, sent to our crash server on the next launch; otherwise they are dropped unread. iOS and macOS App Store / TestFlight archives now fail when `SENTRY_DSN` or `TIBYAN_CHANNEL` is missing from the build (`tools/apple/check_release_defines.sh`).

### Fixed
- iOS: the recitation no longer dies in the background at the gaps where nothing plays: the silence between repetitions, and the next surah's file (or a translation clip's return to the surah) loading. Each gap now runs inside a short iOS background task, so iOS no longer suspends the app before the sound starts again. This builds on the earlier background fixes (0.7.0). Reported again as «background player crash» (TestFlight 0.7.2 build 44); on the simulator, 170 s in the background across surah ends and across 20 s silences between repetitions played through.

## [0.8.5] - 2026-11-08

### Fixed
- Sidebar tap targets stay at 56 px in elderly mode.

## [0.8.4] - 2026-11-08

### Fixed
- Desktop and wide screens: the sidebar's fold arrow sits on the settings row.

## [0.8.3] - 2026-11-08

### Added
- Desktop and wide screens: the sidebar lists every section, grouped under «القراءة», «الاستماع» and «الورد والحفظ», folds to icons (remembered), and hides in the mushaf.
- Windows: a Microsoft Store (MSIX) build; the in-app updater is off in the Store build.
- Windows: a square app icon.
- Windows: a real installer (`Tibyan-Windows-Setup-v<version>.exe`, Arabic and English, per-user, Start menu and optional desktop shortcut, listed in Add/Remove Programs), built from the release zip by `scripts/build-win-remote.sh`.
- Windows: in-app updates. The app checks 10 seconds after start and every 4 hours, downloads and verifies the new installer, and «Settings › About › Check for updates» offers «Restart to update».

## [0.8.2] - 2026-11-06

### Fixed
- Mushaf: the «continue reading» page picture is taken when the app leaves focus, not once hidden; drawing it after the window surface was released crashed some Huawei devices.
## [0.8.1] - 2026-11-05

### Fixed
- Android: a widget's look settings read right to left when the app is in Arabic.
- Tasbih widget: no second «المسبحة» before a dhikr is chosen, and no English placeholder when the app is in Arabic.
- Android: a resized widget keeps its picture's proportions, framed by the look's ground, instead of stretching it.
## [0.8.0] - 2026-11-05

### Added
- Home screen widgets in the app's interface look: Verse of the Day, Today's portion, Tasbih and Shortcuts are drawn as Geometric, Golden night or Manuscript, light or night, following the app by default.
- Each widget can be set to its own look and mode (Android: the widget's settings; iOS and macOS: Edit Widget).
- Verse of the Day has a «Listen» button that recites that verse; Today's portion shows the plan's day and a progress bar.
## [0.7.2] - 2026-11-03

### Fixed
- iOS: recitation shows a single lock-screen card (the system Now Playing); the recitation Live Activity no longer starts, and a leftover one is ended on launch.
- Downloads: tapping a surah's downloaded check now asks before deleting it (Cancel is the default; Delete is marked destructive).

## [0.7.1] - 2026-11-02

### Added
- Instant «متابعة القراءة»: the last page is prepared ahead and opens with a grow transition; an Index row's page is prepared on touch-down.
- The animated splash plays once a day (reduce-motion users included); later launches and link, shortcut, notification and widget launches go straight on.
- Share as video: the start card shows the reciter's photo, the end card invites viewers to get the app.
- Huawei AppGallery build without Google Play services (docs/HUAWEI.md).
- altibyan.app/download/android serves the arm64-v8a APK, with links for armeabi-v7a, x86_64 and universal.

### Changed
- Normal page turn is the default and the first choice.
- Every interface number uses bold IBM Plex Sans Arabic.

### Fixed
- Fawasil tabs hang over the frame and info bar, never over the text; one fawasil tab in the Index.
- The keyboard never moves or resizes the page; the page ground fills the camera cutout on Android.
- Interface polish: Arabic percent sign, a dash for zero, settings tiles grow with text size, aligned rows and cards, side rail scrolls on short windows.

## [0.7.0] - 2026-11-02

### Changed
- Metadata separators («الآية ٨٤ · صفحة ٣٠٣») are now a small gold eight-pointed star instead of a middle dot, which read as the Arabic-Indic zero («٨٤٠»): home card, mushaf banners and bars, player, khatma, hifz, tasmee, downloads, storage, search and more. Screen readers hear a pause; plain-text places (notifications, shared images and reels, the tasbih widget and shortcut) use « – » or «،».

### Added
- «ما الجديد» (What's new) for builds 40, 41 and 42 (build 42 also lists the distinct night and black modes, the Friday al-Kahf reminder, Siri and Google Assistant shortcuts, the recitation Live Activity and the Windows and Linux apps), grouped by build under a gold star rule: shown once after updating (never on a first install), and from Settings > About.
- «الفواصل» in the Index: every fasil with its look, surah, verse and page in the edition being read; «انقل إلى…» (a surah and verse, a page number, or where you are reading; the verse finds its own page in every edition), «أعد التسمية», «غيّر الشكل والخامة واللون», «احذف» with «تراجع», and drag (or screen-reader actions) to set their order on the page edge.
- Each fasil can keep its own look (tinted verse, ribbon or domed tab), cloth (silk, linen, velvet) and colour, from the Index or a long press on it; «اتبع الإعداد الافتراضي» returns it to the settings. Un-customized fawasil keep following the settings, and mixed looks share one page edge in order without overlapping. Synced; user.db schema 10 (two nullable columns, nothing existing changes).
- Up to eight fawasil in all, counting the fixed marks (قراءة، مراجعة، حفظ، تدبر) the reader has placed; a fixed mark never set takes no place, and setting or moving one is never refused. Adding one more opens a sheet to move one of them here or delete one. Readers who already had more keep them all and are told how many to delete before adding; sync never adds a named fasil past eight (it stays on the other device).
- Ribbons hang only in the page margin, beside the text, like a mushaf's ribbon: never over a line, in every edition, frame, size and theme. Where the margin is thin they narrow; where there is no room for one (most phones), that page shows a short tab above the text instead.
- Anonymous crash reports to Tibyan's own GlitchTip server (errors.altibyan.app): asked once at first launch (and once for existing users) with «ساعدنا على تحسين تبيان» / «أوافق» / «لا، شكرًا», changeable in Settings; «أوافق» is suggested on TestFlight/beta builds. Covers Dart errors, native crashes (iOS/macOS, Android NDK), app hangs/ANRs and iOS watchdog (out-of-memory) terminations. No user, IP, device name, screenshots, request data or typed text; network and tap breadcrumbs are stripped. Release builds pass `sentry.env`, keep `--split-debug-info` symbols, and upload them with `tools/upload_symbols.sh`. Privacy policy updated.
- «مشاركة كمقطع فيديو» (Share as video) in the verse menu: a vertical 1080x1920 MP4 (720x1280 on Android) of whole verses of one surah, made on the device (no server): Tibyan intro and closing cards, the verses on a mushaf page in the reader's own page frame with the surah banner, each recited word lit as the reciter reaches it (the whole verse for reciters without word timings), and the chosen reciter's recitation only, faded in and out; no music or sound effects. Up to 90 seconds, progress with cancel, then the share sheet; works offline once the surah's audio is downloaded. Hafs editions only for now.
- Sync now also carries tadabbur notes and the last reading position. The misbaha's daily counts add up across devices (each device keeps its own counter, watch counts included) instead of the latest device's count winning, and a change stamped more than a day in the future (a wrong clock) counts as when it arrived.
- Watch («الساعة»): an Apple Watch app (and WidgetKit complications for accessoryCircular, accessoryRectangular, accessoryInline and accessoryCorner) and a Wear OS tile, app and complication data source showing today's khatma portion (pages and the surah and verse it starts at), with a misbaha whose counts join the phone's count immediately in the background and sync across devices. Phone side included; the watch apps are not shipped yet (Apple Watch App ID and Play Wear OS setup pending, docs/WATCH.md).
- Settings > Data > «المزامنة» (Sync), opt-in: bookmarks and marks, khatmas and progress, misbaha, hifz record and look/page-turn/reciter settings sync between your devices through your own iCloud (Apple) or Google Drive app folder (Android); no Tibyan server or account. Last write wins per record, deletions sync, works offline, «زامن الآن», and «إيقاف المزامنة وحذف بيانات السحابة». Shows «غير متاحة في هذه النسخة» until the iCloud capability / Google OAuth client are set up.
- «التقرير الأسبوعي» (Weekly report), from Khatma > Reports or Settings > Khatma: seven days of reading and listening minutes per day (chart), pages, recitation sessions and verses recited, tasbih counts and each khatma's progress with the share read that week; up to three earlier weeks. Calm notes only: a quiet week reads as a fresh start, a gentle line (also read by screen readers) says how many days had no reading when there were any, and weeks are never compared. All local.
- Optional weekly reminder for the report (off by default) on a chosen day and time, from the report or Settings > Khatma.
- Settings > Mushaf > Reading: «الصفحة في الوضع الأفقي» for a phone held sideways: «بعرض الشاشة» (default, the page as wide as the screen, read by scrolling) or «الصفحة كاملة» (the whole page fitted to the screen height).
- Fit-to-width pages follow the recitation: the recited line (or word, and the last word shown in a hifz test) scrolls smoothly into view, jumping instead with reduce motion, and waits a few seconds after a manual scroll.

### Accessibility
- Crash report question scrolls at large text instead of overflowing; fasil colour swatches have 48 dp targets and are read as «اللون ٣ من ١٢», not a hex code.
- An audit test of the newer screens in Arabic and English (fawasil in the Index, the move dialog, a fasil's own look, the limit sheet, what's new, crash consent): labels, 48 dp targets, 200% text.
- Screen readers: every verse on a mushaf page now also offers «Listen from this verse» (starts the recitation when nothing is playing) and «Tafsir and translation» as actions.
- Large text (up to 200%): the tasbih screen scrolls with a fixed large counter area; section headings, edition badges, onboarding steps, the surah index and the listening screen no longer overflow.
- Small icon buttons (copy, tafsir and tasmee controls) now have 48 dp targets; small gold and muted text keeps a contrast margin in every look and mode.
- Reduce motion: screens cross-fade instead of sliding or zooming (Android and others; iOS/macOS keep their slide and back swipe); small indicator and press animations stop.
- A per-screen semantics audit test (labels, tap targets, contrast in all looks and modes, 200% text).
- Settings > «إمكانية الوصول» (Accessibility): «تقليل الحركة» (follows the device by default, can be forced on), «قراءة رقم الآية مع نصها» for screen readers (on by default), and a link to the device accessibility settings (Android and macOS; hidden on iOS, which has no public link to that page).

### Fixed
- Fawasil: a tab above the text (the open one too) hangs from under the page's info bar (surah, juz, hizb) in the plain, heritage and Zakhrafa frames instead of covering it.
- Fasil move dialog takes Arabic-Indic digits; the khatma screen shows a localized message instead of a raw error.
- iOS: listening in the background is lighter and safer: the audio session is set to playback at launch (before any sound can start it in another category), page turns and fit-to-width scrolls that follow the recitation happen at once instead of queuing animations while the app is off screen, and the decoded page images are released when the app goes to the background. Reported as the app closing when a surah plays with the app in the background (TestFlight 0.6.0 build 41); not reproduced on the simulator.
- Toasts: every toast now dismisses itself (about 4 s, 6 s when it offers Undo), has a close (×) button and can be swiped away; all toasts go through one shared helper.

### Changed
- Mushaf: tapping a folded fasil from another page now jumps there with a light, quick fade instead of the chosen page-turn effect, in every edition.
- Mushaf: new installs turn pages with a light fade by default; readers who installed before keep the fold they were reading with, and any page-turn effect already chosen is kept.
- Mushaf: new installs start with the plain page (no ornamented frame); readers who installed before keep the Zakhrafa frame, and a chosen frame is never changed. The first-run page step still offers every frame.
- Share as images: a passage longer than one picture is shared as the mushaf's own pages (1441, 1405, Shamarly and the riwaya editions), one picture per page in the share frame, cut at line boundaries where the passage starts or ends mid-page; a switch goes back to the verses set as text.

### Added
- Memorization mode («وضع الحفظ»): the mushaf hides words for memorizing, from the bottom bar, a verse's services («احفظ هذه الآيات», the selected verses only) or the hifz screen (a page, quarter or surah). Five hiding styles, remembered: all words, the first letter or first word of each verse as a cue, every other word, or progressively more with each repetition. Hidden words are covered in the page's own colour with a faint line, exactly over each word's box, so verse markers and surah headers stay. Tap a word to reveal it, long-press and drag to reveal several, or reveal the verse, all, or hide all again. «أتقنتها / أخطأت» after each verse updates the verse's strength on the hifz map. With the tasmee model downloaded (Hafs editions), words can also reveal themselves as you recite. Works in 1441, 1405, Shamarly and the riwaya editions; where an edition has no word positions for a verse, that verse is hidden and revealed whole, and the bar says so.
- Group khatma («ختمة جماعية»), from the Khatma screen: create one (30 juz or 60 hizb, optional name, organizer name and target date) and share its link `https://altibyan.app/k/…`; whoever opens it claims a part under a name they type and marks it done, with an optional local reminder for their part. No account, e-mail or phone; the organizer can rename, free a part or delete the khatma. The link opens the app where it is installed (Android app links, iOS universal links), otherwise a web page that shows progress and lets visitors claim a part. Offline, the last saved state is shown and nothing is queued. The server keeps only the khatma's title, typed names and part states, and deletes a khatma 30 days after it is completed or 180 days after its last activity; the privacy policy says so.
- First run: a new step to choose the page-turn effect, each shown as a small book turning its page in a loop (still when animations are off).

## [0.5.1] - 2026-10-21

### Fixed
- Digital Misbaha: fixed counter reset button (`R`) responsiveness, long-press handling, touch feedback, and pressed states across all styles.
- Digital Misbaha: fixed TargetBar reset button callback propagation across all styles.
- Audio player: fixed player bottom sheet toggle gesture and adjusted settings screen bottom padding.
- Reciter avatar: fixed fallback initials when photo is missing.

### Added
- Tasbih: added localized descriptions for all 64 predefined tasbih items in Arabic and English.
- Contributing: documentation for adding and managing localized strings.
- Audio tests: unit test coverage for reciter avatar initials fallback.


## [0.5.0] - 2026-10-19

## تبيان 0.5.0 — نسخة تجريبية

أول إصدار تجريبي واسع منذ 0.4.0. مجاني بالكامل، بلا إعلانات ولا تتبع.

**الجديد**

- **المصحف:** أربع روايات جديدة (ورش وقالون والدوري وشعبة) من صفحات مجمع الملك فهد، وثمانية أشكال تراثية بجانب «زخرفة»، والتجويد الملوّن (مطفأ افتراضيا، 18 حكما بألوان تختارها)، والصفحتان المتقابلتان على الشاشات العريضة، و«آية آية» بخط كبير لكبار السن.
- **الفواصل:** شكل واحد لكل فاصل، ثلاثي الأبعاد، باسم ولون.
- **التلاوة:** قراء جدد (منهم السديس والعفاسي والغامدي والدوسري وإبراهيم الأخضر) وتلاوات بالروايات، وتظليل الآية والكلمة، والسرعة من ×0.75 إلى ×2، وتقصير السكتات، وتوقيتات يصححها أي أحد من المتصفح.
- **الحفظ والتسميع:** شاشة الحفظ، واختبار كلمة بكلمة، والمراجعة المتباعدة (FSRS)، وخريطة الحفظ، والتسميع الصوتي على جهازك دون إرسال صوتك لأي خادم.
- **خدمات الآية:** دراسة الكلمة ومعاني الكلمات، والمتشابهات، والنسخ والمشاركة نصا وصورة، وتحديد آيات عبر أكثر من صفحة.
- **الختمة:** مخطط الختمة وتذكيرها، وتقارير القراءة والاستماع، ودفتر التدبر.
- **المسبحة:** عداد بأشكال متعددة، مع سجل يومي وأداة شاشة.
- **أدوات الشاشة:** ورد الختمة والاختصارات على أندرويد وiOS وماك، وAndroid Auto.
- **بياناتك:** نسخة احتياطية في ملف واحد (ومعها الإعدادات)، وشاشة التخزين والتنزيلات.
- **الواجهة:** ثلاثة أنماط (هندسي وليلي ومخطوطة)، وشاشات بداية جديدة، ووضع كبار السن، ودعم قارئ الشاشة، والبحث بالمعنى.

**التحميل:** APK لأندرويد (لكل معالج أو عام)، وتطبيق ماك. للآيفون: [TestFlight](https://testflight.apple.com/join/gxJ4rrdd). تحقق من الملفات بـ `SHA256SUMS`.

---

## Tibyan 0.5.0 — beta

The first wide beta since 0.4.0. Free, no ads, no tracking.

**What's new**

- **Mushaf:** four new riwayat (Warsh, Qalun, al-Duri, Shu'bah) from the King Fahd Complex's pages, eight heritage styles beside Zakhrafa, tajweed colouring (off by default, 18 rules in colours you choose), two facing pages on wide screens, and a large verse-by-verse view for older readers.
- **Bookmarks (fawasil):** one 3D look for every bookmark, each with a name and colour.
- **Recitation:** new reciters (including al-Sudais, al-Afasy, al-Ghamdi, al-Dosari and Ibrahim al-Akhdar) and riwaya recitations, verse and word highlighting, speed ×0.75 to ×2, shorter pauses between verses, and timings anyone can correct in the browser.
- **Memorization and tasmee:** a hifz screen, word-by-word tests, spaced review (FSRS), a hifz map, and recitation checking on your device; your voice is never sent to a server.
- **Verse services:** word study and word meanings, similar verses (mutashabihat), copy and share as text or image, and selecting verses across pages.
- **Khatma:** planner and reminder, reading and listening reports, and a reflection journal.
- **Tasbih:** a counter in several styles, with a daily log and a widget.
- **Widgets:** khatma portion and shortcuts on Android, iOS and macOS, plus Android Auto.
- **Your data:** one-file backup (now with your settings) and a storage and downloads screen.
- **Interface:** three styles (Geometric, Night, Manuscript), new first-run steps, an elderly mode, screen-reader support, and search by meaning.

**Downloads:** Android APKs (per ABI or universal) and the macOS app. iPhone: [TestFlight](https://testflight.apple.com/join/gxJ4rrdd). Verify files with `SHA256SUMS`.

Full list: [CHANGELOG.md](https://github.com/helalrules7/tibyan/blob/main/CHANGELOG.md)

### Detailed changes

### Added
- Reciter: Ibrahim al-Akhdar (إبراهيم الأخضر, Hafs, murattal) from mp3quran, with his photo and verse and word highlighting timed by Tibyan (forced alignment on his mp3quran surah files); his surah files are on our mirror.
- The home screen draws its cards, sections and buttons larger on tablets and desktop windows, with each section as a full card.

### Added (closed testing only — remove before a public release)
- Test packs on our server under `/mirror/test/`, listed in one place (`lib/core/testing/test_packs.dart`, one switch): the unreviewed drafts of al-Wahidi's asbab, al-Biqa'i, al-Damghani and the five tafsir books, the Nuqayah tafsir audio indexes (al-Muyassar, al-Sa'di, with per-verse offsets from the reader's times files), the QuranEnc English audio index and the English al-Mukhtasar pack. Every title says «(مسودة للاختبار)» / «(test draft)»; text copied exactly as imported. `tools/export_pack.py --test-drafts` and `tools/stamp_test_packs.py` stamp them; docs/MISSING_DATA.md (section 0) lists what to remove and which flags to turn off.

### Added (content ready, all hidden until reviewed and permitted)
- Book sections from reviewed packs, all through one section widget: the tafsir books (al-Tabari, al-Qurtubi, Ibn Kathir, al-Baghawi, al-Saadi) as extra choices on the tafsir screen, «المناسبات» (al-Biqa'i), and al-Damghani's wujuh in word study. Text verbatim with its citation; the storage screen names each pack's kind.
- «استمع للتفسير» (tafsir audio), the English translation heard after each verse during recitation, and the English tafsir (al-Mukhtasar) for the English interface, each behind a flag that is off, streamed from a small link index or an optional hash-checked pack, with its source line.

### Added (asbab al-nuzul, off)
- An «أسباب النزول» section in the verse services and the tafsir screen: the book's text as it is, with the verses it quotes coloured, and the source cited in the publisher's own wording. It shows only from an installed reviewed pack; none is published yet, and the feature is off.
- Reviewed book packs are downloaded, hash-checked and deleted from the storage screen. `tools/import_dar_alathar.py` imports Dar al-Athar's file as review drafts.

### Added (qiraat audio, off)
- A verse-level index of the AQQD qiraat clips in `data/qiraat_audio/` (`tools/qiraat_audio.py` builds it from the OSF listing and checks contributions in CI), a guide for contributors who mark where the differing word falls in a clip (`docs/QIRAAT_AUDIO.md`, with a second reviewer), and an app data layer that streams the verse clip, or only the reviewed word range, from sources with a clear licence only. Behind the `qiraat_audio` flag, off.

### Added (riwaya word boxes)
- Riwaya editions (Warsh, Qalun, al-Duri, Shu'bah): word boxes derived from each riwaya's KFGQPC page geometry, text and font (`tools/build_riwaya_word_boxes.py`), carried in the v2 page packs. With a v2 pack, the divine names are coloured on riwaya pages, recitation and test modes cover verses word by word, and word study opens for a word that is exactly a Hafs word (same verse, word count and letters); other words say why there is none. The packs on the mirror are still v1.

### Fixed
- The riwaya sources lost from `tools/sources.json` in the riwayat merge are restored.

### Added (tajweed review)
- The tajweed rules the app colours with can now be reviewed by a qualified reader: `tools/import_tajweed_review.py` puts Juz' 'Amma and a fixed sample of 300 other verses (864 verses, 5,715 rules) in a review file, and the review tool shows each verse coloured by its rules with the list under it.

### Added (recitation timing)
- `timing_files.py fix-known`: two rules that fix 30 of the 76 known source timing errors without listening (not yet applied: they go in with a rebuilt content.db).
- A `timing-measure` workflow, run by hand, measures missing verse and word timings by forced alignment on the files the app plays, riwaya recitations by their own count, and produces files for review; it never publishes.

### Added (review drafts, not shown in the app)
- The five tafsirs (al-Tabari, al-Qurtubi, Ibn Kathir, al-Baghawi, al-Saadi) and al-Biqa'i's Nazm al-Durar imported as review drafts from OpenITI's altafsir.com copies: one entry per verse group, each linked to its verses (`tools/import_altafsir.py`). The files are rebuilt locally and stay out of the repository until review starts.
- al-Damghani's «إصلاح الوجوه والنظائر» imported as 2,744 drafts (481 words, 2,236 senses), rebuilt with `tools/import_damghani_wujuh.py`.
- The review tool shows the entry kinds of al-wujuh wa-l-nazair (باب، كلمة، وجه) and lists the kinds present in each file.

### Added (CarPlay, waiting for Apple)
- CarPlay (iOS) is ready: choose a reciter and surah, or continue from where you stopped reading, with Now Playing. It switches on once Apple grants the CarPlay Audio entitlement (`tools/apple/carplay.rb enable`; the request steps are in docs/CARPLAY.md). Android Auto and CarPlay share one browsing tree (`CarBrowser`); CarPlay reaches it over the `app.tibyan/car` channel.

### Added (staging content that waits for permission)
- Tools that download pending sources into a git-ignored staging folder with their hashes, without shipping anything: `english_mokhtasar` and the `english_rwwad` audio index (QuranEnc), the Nuqayah tafsir audio index, the Quranpedia dumps and topics check, and the AQQD coverage measure. Reports in `docs/verification/2026-10-05_*`.
- `docs/outreach/APPROVALS.md`: how each reply is recorded, and what it switches on or what replaces it if refused.

### Added (widgets: iOS, macOS and an actions widget)
- The khatma widget as a WidgetKit extension on iOS 17 and macOS 14 (desktop widgets), generated into the Xcode projects by `tools/apple/add_widget_targets.rb` from `apple/`. The macOS app is new (`macos/`): it carries a channel that writes the widgets' keys into the App Group and receives `tibyan://` links, since `home_widget` has no macOS support.
- An actions widget, an extension of its own on iOS and macOS and a widget of its own on Android: continue reading, listen (the recitation starts from the opening page), search, and «قرأت الورد». The last one does not open the app: it queues the action and the app marks the day's portion read the next time it runs.
- `.github/workflows/native.yml` builds Android, iOS and macOS with the extensions on every native change.

### Fixed
- The juz, hizb and surah in the frame's top cartouche overflowed it with a long surah name or large system text; they now shrink to fit.

### Added (flow tests)
- Tests that go through the whole app from the router: open the mushaf, select a verse with a screen reader's double tap and copy it (with its link and credit), and turn pages with the arrow keys while the reading position follows (test/flows/).

### Added (recitation in the car)
- Android Auto: the car shows «تابع من موضع القراءة» (the recitation from the last reading position) and the reciters, each with the 114 surahs to play. This needs a hook that just_audio_background does not offer, so the package is vendored in `packages/just_audio_background` with that addition only (TIBYAN.md there).

### Added (verse links)
- `tibyan://verse?s=2&a=255` opens the app on that verse's page with the verse selected (in a riwaya edition, the riwaya verse holding it), on Android, iOS and macOS. Copied and shared verse text carries the link to its first verse. Flutter's own deep linking is switched off, so every link goes through the same handler as the widgets'. Windows and Linux do not register the scheme yet.

### Added (what's new)
- After an update, the home screen opens a short «ما الجديد» once, listing what came in it; a first install never shows it. It can be opened again from the settings.

### Added (search scope)
- Search by words can be kept to one surah or one juz: a chip under the search box opens the choice, and its × goes back to the whole mushaf.

### Added (verse by verse, for older eyes)
- «آية آية»: a button under the page (the first, labelled one in elderly mode) turns the phone sideways and shows one verse a screen, as large as it fits (long verses at a readable minimum, scrolling). Large buttons go to the previous or next verse, or swipe; «استماع» recites from that verse and the screen follows the recitation; the screen stays on. Closing it (or Back) returns to the mushaf at the last verse shown, and the phone turns back. The text is the Hafs text in every edition.

- «آية آية» can turn to the next verse by itself: a large button steps through off, 10, 20, 30 and 60 seconds a verse (kept for next time). A turn by hand starts the wait again, and while the recitation plays it leads instead.

### Added (two facing pages)
- On a wide screen held sideways (a tablet, a desktop window), the mushaf shows two facing pages like an open copy: the right page first, pages 1 and 2 together (2 and 3 in the Shamarly edition), the covers alone. Selection, sharing, following the recitation, going to a page and the page scrubber work across the spread; both pages count for the khatma once they have been on screen for twice a page's time. Off in a hifz test, and switchable in settings («صفحتان متقابلتان», on by default).

### Changed (releases)
- A release now also carries the Windows app (zip), the Linux bundle (tar.gz; the recitation needs libmpv on the system) and a macOS disk image, all unsigned; the native build workflow packages them the same way on every native change.

### Changed (backup)
- The backup file now carries your settings too (style, edition, reciter, speed, what shows under the verse…), and restoring it puts them back. Restored khatmas, notes and hifz progress are queued for sync like the app's own changes, so they reach your account once accounts are switched on.

### Added (translation under the verse)
- A continuous view («عرض متتالي», from the page's tools): a surah verse after verse in the KFGQPC text, opening at the page's first verse, with the reader's choice under each verse: the Arabic only, one or two translations (Saheeh International, Pickthall), or al-Tafsir al-Muyassar; smaller, quieter and justified. The choice is kept and changed from the top bar. A tap on a verse opens its tafsir and translations. The text is the Hafs text in every edition, and the view says so in a riwaya edition.
- The pages stay as printed: selecting a verse shows the chosen texts for it in the verse services. On screens 900 points wide or more, the page can show the chosen texts for its verses beside it (off by default).

### Fixed
- Settings showed version 0.1.1 whatever the build; it now shows the app's own version and build number.

### Added (storage and recitation speed)
- Settings › «التخزين والتنزيلات»: every mushaf pack, each reciter's downloaded surahs, the search-by-meaning pack and the timing updates with their sizes, delete any of them (they download again when needed), and clean up the leftovers of downloads that stopped. The edition that ships with the app is shown but not deletable. Your own data is never listed or touched.
- Recitation speed (×0.75 to ×2) in the player's options, kept for the next time. Verse highlighting follows the audio, so it stays right at any speed.

### Added (backup and restore)
- Settings › «النسخ الاحتياطي»: save one JSON file with your bookmarks and marks, reading position, khatmas, reading and listening reports, tadabbur notes and hifz progress (through the system share sheet), and restore it on this or another device. Restoring merges: nothing is deleted and the newer copy of a row wins; restoring the same file twice adds nothing. No account is needed. Settings (theme, edition, reciter) are not part of it.

### Added (release pipeline)
- `tools/release/prepare.py` cuts a release (pubspec version and build, changelog section, compare links); the release workflow checks the tag against both, builds a signed Android APK and AAB when the keystore secrets exist, uploads the bundle to Google Play's internal track when the service account exists, and attaches unsigned iOS and macOS builds. docs/RELEASE.md lists what needs the owner's accounts.

### Added (selection over page breaks)
- «تحديد عدة آيات»: turn the page while selecting and tap a verse to extend the selection to it (up to six pages); the services then work on the whole stretch: copy and share as text, marks and the fasil at its first verse. A picture of such a stretch turns the pages itself and joins the pieces in one image.

### Added (copy and share verses)
- «نسخ» (copy), «مشاركة نصًا» (share as text) and «مشاركة صورة» (share as image) in the verse services, for one verse or a selected stretch. The text is Tanzil's Uthmani text exactly as published (CC BY 3.0, no changes), with each verse's number in ornate brackets, a reference line per surah and Tanzil's credit; the basmala that Tanzil puts at the start of verse 1 is left out. The riwaya editions share the picture only: their text is encoded for the Complex's fonts and does not read right outside the app.
- The picture is cut from the page as drawn (its edition, theme, ink and paper), with no frame and no caption. It is found by capturing the page with and without the selection, so it works in every edition without each page's drawing code reporting its boxes.
- Known: Tanzil writes «مَا لِىَ» (separate) in an-Naml 20 and Ya-Sin 22 where the reviewers decided «مَالِيَ» (docs/review/DECISIONS.md 4 and 6); Tanzil's licence forbids changing its text, so the copied text keeps Tanzil's spelling.

### Added (recitation timings anyone can correct)
- The timings of al-Sudais, al-Minshawi, al-Husary, Abdul Basit, al-Banna and Mustafa Ismail (verses and words), and of ten riwaya recitations (verses), are now text files in `data/timing/`, published under CC BY 4.0 with their sources' credit; content.db is built from them, with the same rows as before. Which reciters' timings may be published, and why, is in docs/TIMING.md.
- A timing editor on the web (https://helalrules7.github.io/tibyan/, Arabic, works on a phone): listen with the waveform, the word being recited highlighted in the mushaf text, drag a word's start or end, tap to mark words while listening, nudge by 10 or 50 ms, loop a word or verse, slow down to half speed, undo, and see problems as you go. «اقترح التعديل» opens GitHub's editor with the new file, so the correction arrives as a pull request.
- Pull requests that change timings are checked automatically and get a comment with a link that opens the change in the editor for review; once merged, the timings are packed and published on our server.
- The app picks up corrected timings from our server (at most twice a day), verifies them, and prefers them over the ones it shipped with; offline, nothing changes.
### Changed (recitation timing)
- al-Banna (murattal) is now highlighted verse by verse and word by word in all 114 surahs (6,236 verses, 77,430 words; before: 100 surahs, 5,117 verses with words). QuranLab's words are kept wherever his verses are found by their sound; a verse that is not found no longer costs its surah its timing, and is timed by forced alignment on the surah file (wav2vec2 Arabic, Apache-2.0), which agrees with QuranLab's word starts within 51 ms for 95% of words where both exist.

### Added (hifz)
- A «الحفظ» screen from the home tile (it replaces «قريبا»): today's review, start a test, the hifz map, and every review unit with its next date.
- Word-by-word recitation test: a unit (a page of the edition being read, a hizb quarter or a surah) opens with its verses covered; «الكلمة التالية» or a tap on a verse shows its next word, in all three editions and on the opening pages. Verses without word positions (219 in the old edition, the Shamarly verses whose split is not reviewed) are shown line by line, and the bar says so. «حفظت» / «أخطأت» judges each verse.
- Spaced review: grading a test (Again, Hard, Good, Easy; the choice is suggested from the verse results) schedules the unit with our own implementation of FSRS 4.5 (default weights, 90% retention, whole days). Units and verse strengths are kept in user.db (`srs_item`, `memorization`, schema step 4) with uuid, updated_at and deleted_at, and queue in the sync outbox.
- Mutashabihat: a «متشابهات (n)» button in the test bar and in the verse services opens the similar verses, each shown as its own text, with the source's credit and no commentary. Links from Waqar144/Quran_Mutashabihat_Data (no licence file yet, MISSING_DATA.md إ17), in content.db `mutashabih` (schema 14).
- Hifz map: the pages of the edition being read, or the 114 surahs, coloured by the weakest memorized verse in four strengths that also step in lightness, each with one to four bars and a spoken label; pinch or the zoom buttons to scale the cells; tap a cell to test it.
### Added (tajweed colours)
- Tajweed colouring, off by default: only the letters and marks a rule applies to are coloured, on the pages of all three editions, including the opening pages. Turn it on in «شكل المصحف» or with the new button under the page number (a long press shows the colour key).
- A colour for each of the 18 rules, chosen by the reader from 11 colours or none, with defaults after the usual printed tajweed mushafs; every colour has a shade for light and for dark paper, at least 3:1 against every theme's paper.
- The colour key lists each rule with its colour, and says where the data comes from: cpfair/quran-tajweed (CC BY 4.0), machine-generated and not yet reviewed by a qualified reader.
- Precision: new Madina edition, every letter placed (exact for a letter that stands alone, estimated inside joined letters); old Madina edition, 94% of the coloured letters; Shamarly, 44% (only words whose bounds are known).
### Added (riwayat)
- Four more mushafs to choose from in settings: the King Fahd Complex's Madina mushaf in the riwayat of Warsh, Qalun, al-Duri and Shu'bah, each its own download from the Tibyan mirror (70 to 83 MB). The pages are the Complex's own artwork (quran-ws SVG), drawn like the new Madina edition with every theme, frame, recitation mode and touch reading.
- Each riwaya keeps its own verse count and numbers. Bookmarks, the reading position, tafsir, translation, word meanings, reflections and search go through a verse map between the riwaya and Hafs, worked out from the Complex's texts of both and checked against Quranpedia's published map (they agree at every verse); the tafsir screen names the verse as read in the riwaya, shows its text in the riwaya's KFGQPC font, and says which Hafs verses it matches.
- Riwaya recitations from mp3quran: Warsh (al-Husary, al-Qari Yasin, al-Oyoun al-Koushi, Omar al-Qazabri, Mohammad Sayed, Abdul Basit), Qalun (al-Husary, al-Hudhaifi, al-Dokali), al-Duri (al-Husary, Noreen Siddiq, al-Fatih al-Zubair) and Shu'bah (al-Hudhaifi, Ahmad Deban), offered only while that riwaya is read, with the verse highlighted and pages turned for the ten with published timings.
- Not in the riwaya editions yet: word highlighting, word study and divine-name colouring (no word boxes), and hizb and quarter labels (not in the sources). al-Susi, al-Bazzi and Qunbul: no page artwork found (docs/MISSING_DATA.md ث5).

### Added (data review; nothing changes in the app)
- A review tool (Flutter web, `apps/review/`): each imported passage beside its verses in the mushaf text; editors link, reviewers approve or return with a note, never their own work; an append-only log of every action. Works on a review file now; a Supabase schema with row-level security is ready for later.
- al-Wahidi's «أسباب نزول القرآن» (OpenITI) imported as 534 drafts with suggested verse links, waiting for review. `tools/export_pack.py` builds packs from reviewed entries only.
### Added (phase 8: accessibility and search by meaning)
- «وضع كبار السن» (elderly mode) in settings: text at least a quarter larger, buttons and rows at least 56 px, colours raised to 7:1 for text in every theme and mode, a home with only continue reading, listening and search (and a labelled settings button), the page in the plain frame so it is as large as the screen allows, the page's small tools as labelled buttons, and a slower cross-fade between screens and slower page turns.
- Search by meaning («بالمعنى») beside search by words: describe an idea in Arabic or English and the verses whose meaning is closest in al-Tafsir al-Muyassar, Saheeh International or Pickthall are listed, each with its own text and the matched text exactly as stored, with its source. An optional 134 MB pack (multilingual-e5-small, MIT, int8, run in Dart; one vector per verse of each text) downloads in the background from the Tibyan mirror; until then the same mode searches the words of those texts.
- Screen readers: every verse on the page is its own node («سورة البقرة، الآية ٥» then its text), selectable with a double tap, with an action to set or remove the reading mark, in all three editions; the surah and page are announced after a page turn; the menu veil, frame labels, theme and marker choices and page grid can be activated (they were announced without an action); sheet titles and sections are headings; the player's second line, search counts and download progress are live regions (download progress in steps of ten percent); spinners and progress bars are labelled; reading tools are 48 px targets; marker and tint choices have distinct names.


### Added (themes)
- Eight heritage themes beside Zakhrafa (still the default): Seljuk, Umayyad, Timurid, Hijazi, Fatimid, Andalusi, Mamluk and Abbasid. Each draws its frame, surah header and verse marker from quran-assets as they are, recoloured per mode (light, bright white, night, black), in all three editions and on the opening pages. The juz, hizb and surah sit above the frame, the page number inside the theme's marker below it.
- A theme picker in «شكل المصحف» and on the first-launch style screen, and a verse-marker shape «حسب الثيم» (the default in the new themes).
- Sources and licences of the theme art in DATA_SOURCES.md and the «عن المصحف» screen; the traced mushaf ornaments are provisional (CC BY-NC-SA 4.0, permission not yet obtained, MISSING_DATA.md إ14).

### Added (word study)
- «دراسة الكلمة» (word study) in the verse services: tap it, then tap a word on the page, in all three editions. A sheet shows the word, its meaning quoted from «الميسر في غريب القرآن» (Nuqayah, by permission), its root and lemma from the Quranic Arabic Corpus 0.4, and every verse where the root occurs (count shown; a tap opens that verse's page with it selected). The verse's words are listed in the sheet, so any of them can be studied, including where the page has no word boxes.
- «معاني الكلمات» (word meanings) in the verse services: every entry of the book for the selected verses.
- A word the book does not explain shows no meaning; nothing is filled in. Roots cover 6,229 of 6,236 verses (the other 7 split words differently from the corpus); 11,233 of the book's 11,362 entries are tied to their words, the rest are shown with their verse.
### Added (khatma, reports and journal)
- Khatma planner: plan a full reading by an end date or by a daily amount of pages, juz or hizb, in the pages of the edition being read (all three editions). Today's portion, progress and days left; pages that stay on screen for 15 seconds in the mushaf count automatically (a page read in another edition counts through its verses), and a portion read in a printed mushaf can be marked by hand.
- Catch-up when behind: earlier pages join today's portion, with a choice to spread them over the days left or move the end date. Wording is neutral; nothing is shown as a failure.
- Daily reminder at a chosen time with the day's pages, scheduled 14 days ahead and rescheduled on every open (within iOS's limit of 64 pending notifications); tapping it opens the page.
- Reading reports: reading and listening sessions are recorded automatically; days, pages, reading and listening minutes over 7 or 30 days, and a week strip where only days with reading are marked. Gentle streak notes that can be turned off, and a missed day is never shown.
- Tadabbur journal: write a note on a verse from the verse services, then list, search, edit and delete notes, and open their verse.
- Home screen widget on Android with today's portion and the verse it starts at; tapping opens the page. The iOS WidgetKit extension is written and waits for its Xcode target (docs/HOME_WIDGET.md).
- The home screen's khatma tile opens the khatma, and a «Today» card shows today's portion.
- Sync layer for accounts, behind the `accounts_sync` flag (off): every new table carries uuid, updated_at and deleted_at, changes queue in an outbox, and rows merge by last write wins. Nothing leaves the device until a Supabase project is set up (docs/SYNC.md, which also covers Google/Apple sign-in and group khatma).

### Fixed
- Notes under the home screen tiles were white on white in the Zakhrafa style.

### Added (reading and downloads)
- The new Madina edition ships with the app and opens on first launch; while another chosen edition downloads, it is read meanwhile, with a progress banner.
- Editions download in the background (the system's downloader), with progress and completion notifications, and a "download all editions" button in settings and on the edition screen.
- Listening: an option to shorten the long silences reciters leave between verses (as recorded, 1 second, or half a second), from each verse's measured speech span.

### Changed
- Arabic is the default language whatever the device's language.
- Recitation mode covers only the words, so verse markers with their numbers and the hizb sign stay visible.
- The continuous view is no longer offered on the first-launch and download screens.

### Added (listening)
- Seven recitations from mp3quran.net: al-Minshawi, al-Husary, Abdul Basit, al-Banna and Mustafa Ismail (murattal), and al-Banna and Mustafa Ismail (mujawwad).
- The recited verse is highlighted and pages turn with it, using mp3quran's published verse timings (five recitations; two surahs with a verse missing in the source play without highlighting).
- The recited word is highlighted too, in both editions, for al-Minshawi, al-Husary and Abdul Basit: quran-align's word timings (CC BY 4.0) placed on the mp3quran files using the speech and pauses heard in each verse (99.8% of verses; under 0.2% of words fall in a pause).
- Verse and word highlighting for al-Banna (murattal) in 100 of 114 surahs: QuranLab's word timings (CC BY 4.0) placed on the mp3quran files, with verse boundaries found by matching each verse's sound (0.16% of words fall in a pause); the other 14 surahs play without highlighting.
- Touch reading: tap the verse you are reading and it is shaded in red, replacing the last one. Its button and the hide-verses button sit just under the page number.
- Repeat a verse or a selected stretch 1 to 10 times or until stopped, with silence between repeats; sleep timer; background playback with lock-screen controls; per-surah downloads that resume.

### Changed
- The verse highlight is a framed box per line instead of following every letter.
- Page packs and recitations are fetched from the Tibyan mirror first, with the original source as the fallback (the mirror was only a fallback before, and the sources were slow).

### Changed (recitations)
- Only murattal recitations are offered: the two mujawwad ones (al-Banna and Mustafa Ismail) are removed.
- New recitation: Yasser al-Dosari (murattal), from quranicaudio.com, with verse and word highlighting from quran.com's QDC timings (110 surahs, 95.7% of words).
- Four more from mp3quran.net, each with every verse of all 114 surahs timed: Abdul-Rahman al-Sudais, Mishary al-Afasy, Saad al-Ghamdi and Muhammad al-Tablaway. Their verse is highlighted and the page turns with it; their words are not, mp3quran publishing no word timings. al-Sudais is here rather than on quranicaudio.com: quran.com's timings for him name files that are not the bytes his own URL serves.
- Mustafa Ismail (murattal) now has verse timing for nearly all the Quran, derived from the recitation itself, so changing to him no longer restarts the surah.

### Fixed
- Android release builds now declare the INTERNET permission needed to download pages and recitations.
- Changing the reciter while listening no longer turns the page to the first page of the surah: the page no longer follows the verse reported while the new file is still loading.
- The page clips of the new Madina edition are built once per page instead of on every rebuild, and the divine names are drawn once per line instead of redrawing the whole page for every one of them; the Shamarly catchword is cut from a page decoded at the size it is drawn; the bundled database is no longer read and hashed on every launch. Pages either side of the one being read are now built ahead, so turning a page does not wait.

## [0.4.0] - 2026-09-29

### Added (tafsir and translation)
- Tafsir and translation screen, opened from verse services: al-Tafsir al-Muyassar (KFGQPC, via QuranEnc), Saheeh International 1.1.2 with its footnotes (via QuranEnc), and Pickthall (public domain, via Tanzil). Every text is shown verbatim with its source's credit and version.
- Swipe or use the arrows to move through the surah's verses; texts sit side by side on wide screens for comparison.
- Tafsir settings: Uthman Taha Naskh or the interface font, text size, and which texts are shown.
- Trial, off by default: justify Arabic tafsir with kashida (tatweel) instead of wider spaces. Display only; Quran words in brackets are never stretched, and a copy button gives the original text.

## [0.3.0] - 2026-09-29

### Added (Zakhrafa style)
- New default style «Zakhrafa»: an illuminated turquoise, coral and navy frame, built from vector ornaments provided by Ahmed.
- Page view: immersive reading with controls on touch; cartouches for juz, hizb and surah (each opens the index at the current place) and a centred page number (go to page); catchword under the frame; surah headers and hizb quarter marks in the frame's design; cover page; al-Fatiha and the opening of al-Baqarah in a fully ornate page; light and golden splash screens.
- Verse services on long press, multi-verse selection with handles, four one-tap marks (reading, review, memorizing, reflection); tapping a verse marker sets the reading mark.
- Recitation mode, auto-scroll with ten speeds, verse marker shape and colour settings, a hizb tab in the index.
- Page packs fall back to the Tibyan mirror when the source fails.

### Fixed
- Both editions fill the frame's height; lines are split where no mark is clipped.

### Changed
- Old edition (1405H) pages now fill the screen: the text takes the full width, and the 15 lines spread evenly over the full height, without stretching the calligraphy. Pages 1 and 2 are centred whole, so their ornament stays intact.

### Added
- First launch now starts with the interface language (Arabic, English or the device language), titled in both languages; then style and colours, then the edition.

## [0.2.0] - 2026-09-29

Phase 1: the mushaf.

### Added
- First launch: choose the style and colours with a live preview of a real mushaf page, then the Madina edition (new 1441H or old 1405H). Defaults: Calm, Light, new edition.
- Page view of the new Madina edition (1441H): the KFGQPC page artwork, unchanged, downloaded once (65 MB, resumable, checked by SHA-256 page by page) and then offline. Pages turn right to left in every language; tap a verse to highlight it.
- Page view of the old Madina edition (1405H): page images downloaded directly from quran.com (63 MB, checked by SHA-256), not re-hosted. Verses highlight through quran.com's glyph boxes.
- Continuous view: the KFGQPC Hafs text (version 2.0, digitally signed), verbatim, in the KFGQPC Hafs font, justified, with the basmala above each surah and adjustable size.
- Index: surahs, juz and pages; search by surah name, page number, or a reference such as 2:255.
- Fawasil: named bookmarks that move to where you last read with them, plus automatic last-position saving.
- About this mushaf: every source with its license and attribution, and the Tanzil notice.
- Settings: edition, keep the screen on while reading, Quran text size.
- Word boxes for all 77,430 words of the new edition, derived from the page geometry (`tools/build_word_boxes.py`); not used in the app yet, pending human review.
- Bundled content database (`assets/db/content.db`), built reproducibly by `tools/build_content_db.py`: KFGQPC text (shown), Tanzil Uthmani text (kept verbatim for comparison), Tanzil search text, surah, juz, hizb, sajda and page metadata for both editions, verse outlines, word boxes, and the reviewer's decisions.

### Text review
- Six places where Tanzil and the KFGQPC text differ (two juz boundaries, four spellings) went to a qualified reviewer. All six are decided and recorded in `docs/review/DECISIONS.md`; the KFGQPC text matches all six.
- Permission to include the KFGQPC Hafs text has been requested from KFGQPC (letter 13). If refused, the continuous view returns to the Tanzil text.

### How to test
1. Fresh install: pick a style and mode (the page preview follows), then an edition.
2. Download the pages (Wi-Fi recommended). Pause and resume once.
3. Page view: swipe through pages, tap a verse, save it to a new fasil, reopen the app: it opens where you stopped.
4. Index: search `2:255`, then open surah 114 and page 604.
5. Continuous view: open Al-Isra 7 and Ya-Sin 22; change the text size in Settings.
6. Settings: switch to the old edition, download its pages, open 5:77 (page 121 there, 120 in the new edition).
7. About this mushaf: every source is listed with its license.

## [0.1.1] - 2026-09-28

### Fixed
- Selected radio buttons and switches were invisible in several styles (for example, white on white in Calm light). Controls now use a dedicated colour that is at least 7:1 against the page in all 12 style/mode combinations, and a test guards it.

### Added
- Changa as a third interface font option.

### How to test
1. Settings: the selected language option is clearly marked in every style and mode.
2. Turn the crash-report switch on and off: both states are clear.
3. Settings > Appearance > Interface font: choose Changa.

## [0.1.0] - 2026-09-28

Phase 0: foundation. No Quran or religious text appears in this release.

### Added
- Flutter app (Android, iOS) with Arabic and English interfaces and full right-to-left layout.
- Theme token system: 4 styles (Classic, Manuscript, Royal, Calm) x 3 modes (Light, Night, Black), defined as JSON files. A test fails the build if any combination breaks a contrast rule.
- Settings: style, colour mode (automatic follows the device), interface font (IBM Plex Sans Arabic or KFGQPC AN), language, and crash-report opt-in.
- Feature flags; every scholarly feature starts switched off.
- Opt-in crash reporting that sends no personal data.
- CI on every push (format, analyze, test) and release builds on tags.
- `tools/fetch_sources.py`: downloads and verifies raw sources by SHA-256.
- Planning documents: data sources, missing data, permission requests, source links and saved license evidence in `docs/`.
- Text verification tool `tools/verify_text/compare_tanzil_kfgqpc.py`.

### How to test
1. Install the APK from this release, or run `flutter run`.
2. Settings > Appearance: try all 4 styles in Light, Night and Black; check that text is easy to read everywhere.
3. Switch the interface font between IBM Plex Sans Arabic and KFGQPC AN.
4. Switch the language to English and back to Arabic; the layout should flip direction.
5. Close and reopen the app: every choice should be kept.

[Unreleased]: https://github.com/helalrules7/tibyan/compare/v2.2.2...HEAD
[2.2.2]: https://github.com/helalrules7/tibyan/compare/v2.2.0...v2.2.2
[2.0.5]: https://github.com/helalrules7/tibyan/compare/v2.0.4...v2.0.5
[2.0.4]: https://github.com/helalrules7/tibyan/compare/v2.0.3...v2.0.4
[2.0.3]: https://github.com/helalrules7/tibyan/compare/v2.0.2...v2.0.3
[2.0.2]: https://github.com/helalrules7/tibyan/compare/v2.0.0...v2.0.2
[2.0.0]: https://github.com/helalrules7/tibyan/compare/v1.0.7...v2.0.0
[1.0.7]: https://github.com/helalrules7/tibyan/compare/v1.0.6...v1.0.7
[1.0.6]: https://github.com/helalrules7/tibyan/compare/v1.0.5...v1.0.6
[1.0.5]: https://github.com/helalrules7/tibyan/compare/v1.0.4...v1.0.5
[1.0.4]: https://github.com/helalrules7/tibyan/compare/v1.0.3...v1.0.4
[1.0.3]: https://github.com/helalrules7/tibyan/compare/v1.0.2...v1.0.3
[1.0.2]: https://github.com/helalrules7/tibyan/compare/v0.9.0...v1.0.2
[0.9.0]: https://github.com/helalrules7/tibyan/compare/v0.8.7...v0.9.0
[0.8.7]: https://github.com/helalrules7/tibyan/compare/v0.8.6...v0.8.7
[0.8.6]: https://github.com/helalrules7/tibyan/compare/v0.8.2...v0.8.6
[0.8.2]: https://github.com/helalrules7/tibyan/compare/v0.8.1...v0.8.2
[0.8.1]: https://github.com/helalrules7/tibyan/compare/v0.8.0...v0.8.1
[0.8.0]: https://github.com/helalrules7/tibyan/compare/v0.7.2...v0.8.0
[0.7.2]: https://github.com/helalrules7/tibyan/compare/v0.7.1...v0.7.2
[0.7.1]: https://github.com/helalrules7/tibyan/compare/v0.7.0...v0.7.1
[0.7.0]: https://github.com/helalrules7/tibyan/compare/v0.5.1...v0.7.0
[0.5.1]: https://github.com/helalrules7/tibyan/compare/v0.5.0...v0.5.1
[0.5.0]: https://github.com/helalrules7/tibyan/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/helalrules7/tibyan/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/helalrules7/tibyan/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/helalrules7/tibyan/releases/tag/v0.2.0
[0.1.1]: https://github.com/helalrules7/tibyan/releases/tag/v0.1.1
[0.1.0]: https://github.com/helalrules7/tibyan/releases/tag/v0.1.0
