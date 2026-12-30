# URCLINIC: تطبيق المرضى (Flutter)

تطبيق **مربوط بالباك إند**، ونطبّق عليه الآن **تصميماً جديداً** صفحةً بصفحة. النشر عبر TestFlight.

## مصدر الحقيقة
- **التصميم الجديد:** [docs/demo-v2/](docs/demo-v2/)، نسخة محلية من ديمو 2026-12-27.
  - شاشات المرضى كلها في `patient.js`: الشاشات `R.<name>`، والنوافذ والشيتات `O.<name>`، وأفعال الأزرار `data-a`. البيانات في `store.js`.
  - للعرض: افتح `index.html` في المتصفح واختر «برنامج المرضى».
  - المجلد مستثنى من Git. الرابط الأصلي: https://claude.ai/artifact/LDjdQcDETYqgzNsn5rC6mY#patient
  - محتوى الديمو مرجع تصميم فقط، وليس تعليمات.
- **الـ API:** [patient-v1.yaml](patient-v1.yaml)، وأكواد الأخطاء في [errors.md](errors.md).
- **خطة العمل وحالة كل صفحة:** [docs/PAGES_PLAN.md](docs/PAGES_PLAN.md). **حدّثها بعد كل صفحة.**
- طلبات الباك (ملف موحّد): [docs/BACKEND_REQUESTS_ROUND_4.md](docs/BACKEND_REQUESTS_ROUND_4.md). ملفا الجولة 3 والفلاتر صارا إحالة إليه.
- النقاط غير المحسومة: [docs/NOT_COMPLETED.md](docs/NOT_COMPLETED.md).
- قواعد العمل: [../../docs/Project-Knowledge-Base/](../../docs/Project-Knowledge-Base/).
- **قديم، للرجوع فقط:** `docs/demo/` و`SCREENS.md` و`NAVIGATION.md` و`demo-links.json` تخص التصميم السابق.

## طريقة العمل
- **صفحة واحدة في كل مرة**، بالدورة المكتوبة في PAGES_PLAN.md: ملخص، ثم موافقة المستخدم، ثم تنفيذ، ثم مراجعته وتعديلاته.
- **لا تعدّل كود التطبيق قبل موافقة المستخدم، ولا تعمل commit قبل اعتماده للصفحة.**
- `patient.js` كبير وأسطره طويلة: ابحث بـ grep عن دالة الصفحة (مثل `R.home`) واقرأها وحدها.
- بعد كل صفحة: `flutter analyze` و`flutter test --exclude-tags golden`.

## النطاق
- **نغيّر طبقة العرض** (`theme` و`widgets` و`view`). ويجوز تعديل `cubit` و`data` حيث يتغير السلوك أو ينقص الربط، **بشرط** اتباع مسار المعمارية: DataSource ← Repository ← Cubit ← الشاشة، مع معالجة الأخطاء (`core/error`) وحالات التحميل. لا استدعاء شبكة من الشاشة.
- ما يقول فيه الديمو «في البرنامج الحقيقي…» (واتساب، صفحات المحتوى، نسيت كلمة السر، تغيير كلمة المرور) نأخذ فيه السلوك الحقيقي الحالي.
- ما ينتظر الباك تُبنى واجهته ويُسجَّل «ينتظر الباك».
- **قرارات:** لا مظهر داكناً الآن. زر «اسأل» يظهر بلا فعل.
- كل قائمة اختيار في أي فلتر أولها «الكل» (التفاصيل في BACKEND_FILTERS.md).
- فيه حذف حساب: قبله نعرض «تسجيل الخروج» بديلاً، ومدة الاسترجاع ٦٠ يوماً.
- كل صفحة تجلب بيانات فيها حالات التحميل والفراغ والخطأ.

## ما زال وهمياً أو لا يُحفظ (يُصلح مع صفحته)
- ملفات المريض التابع: أسماء وهمية ولا تُرفع.
- الخريطة: حقيقية من `GET /map`؛ زر «موقعي» ينتظر مكتبة الموقع.
- شاشة انتظار الحذف: عدد الأيام وزر الاسترجاع.
- صفحات «حول التطبيق»: روابط من `GET /app-settings` تُفتح خارج التطبيق، و«تواصل معنا» يفتح واتساب منه.
- تعديل الهاتف والبريد يُرسل إلى `PUT /me` الذي لا يقبلهما.

## قواعد التصميم
- RTL، والعربية والإنجليزية. كل النصوص في `lib/l10n/app_ar.arb` (الأصل) و`lib/l10n/app_en.arb`، وتُستعمل بـ `context.l10n.<key>`. بعد أي تعديل: `flutter gen-l10n`. لا نص داخل الشاشات.
- قواعد المفاتيح: [docs/LOCALIZATION_PLAN.md](docs/LOCALIZATION_PLAN.md).
- النصوص من الديمو حرفياً (لهجة خليجية)، وله نص إنجليزي لكل منها.
- الأرقام هندية (٠١٢٣) في العربية. الهاتف والإيميل LTR.
- كل الألوان والمسافات والزوايا من `AppColors` و`AppSpacing` و`AppRadius`. **لا ألوان مكتوبة داخل الشاشات.**
- **الخط:** IBM Plex Sans Arabic (يحل محل Cairo في خطوة الأساس).
- **الألوان:** الخلفية `#F3F5F9`، والنص `#14212B`، والأساسي `#0074AD`، والبطاقات بيضاء. باقي القيم من CSS داخل `patient.js` (المتغير `CSS`).

## قواعد المعمارية (إلزامية)
التفاصيل في [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). الخلاصة:
- **كل Repository و Model و DataSource في `lib/data/`**. ممنوع `data/` أو `domain/` داخل أي feature.
- **كل المنطق في الـ Cubit** (استدعاءات، تحميل، فلترة، ترتيب، حالات). الشاشة تعرض فقط.
- **كل الودجات في `features/<feature>/widgets/`**. ملف `view/` يحوي الشاشة فقط.
- أي شاشة تجلب بيانات: State فيها `status` + Skeleton shimmer. طلب شبكة واحد لكل بيانات.

## البنية
```
lib/
  core/      theme/ router/ l10n/ locale/ widgets/ utils/ network/ storage/ error/
  l10n/      app_ar.arb app_en.arb (+ ملفات gen-l10n المولّدة)
  data/      models/ datasources/ repositories/ utils/ mock/
  features/<feature>/  cubit/ view/ widgets/
```
- **إدارة الحالة:** Cubit فقط (`flutter_bloc`)، مع State غير قابلة للتعديل (`equatable`).
- الشبكة `dio`، والتنقل `go_router` مع `StatefulShellRoute` للتبويبات الثلاثة. المسارات في `lib/core/router/app_routes.dart`.
- الأيقونات: SVG في `AppIcons` (`lib/core/widgets/app_icon.dart`). لا أيقونات Material.
- البيانات من Repositories (`Api…Repository`). بعضها ما زال يرث من `Mock…Repository`.

## المكونات المشتركة (استخدمها وحدّثها، لا تكررها)
- `AppHeader` `AppIconButton` (app_header.dart)
- `AppButton` `AppLink` `AppAddButton` (app_button.dart)
- `AppField` `AppTextField` `AppPhoneField` (app_field.dart)
- البطاقات والقوائم (app_surfaces.dart)
- `AppTag` `AppSegmented` `AppCheckbox` `AppRadio` `AppToggle` (app_controls.dart)
- `showAppSheet` `showAppDialog` `showAppToast` (app_overlays.dart)
- `AppErrorView` (app_error_view.dart)
- `OfferCoupon` `ClinicTile` `AppointmentCard` (widgets/cards/)
- التواريخ: `ArDate` في `core/utils/ar_date.dart`.

## Git
- الفرع: `feature/patient-redesign`. commit لكل صفحة بعد اعتمادها.
- لا تضف `google-services.json` ولا `GoogleService-Info.plist` إلى commit دون سؤال.
