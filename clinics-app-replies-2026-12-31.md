# رد الـ Backend على طلبات تطبيق العيادات (2026-12-31)

الرد على `BACKEND_REQUIREMENTS.md`. العقد المحدّث هو `clinic-v1.yaml` في نفس المجلد.

**كل ما في هذا الرد جاهز ومُختبر عندنا، ولم يُرفع على السيرفر بعد.** سنبلغكم بالموعد قبل الرفع.

- العنوان: `https://api.urclinicapp.com/v1/clinic`، مع `Authorization: Bearer <token>`.
- أرسلوا `X-Locale: ar` لتصل رسائل `422` بالعربية.
- الأمثلة ردود حقيقية من بيئة الاختبار ببيانات تجريبية.

| # | الطلب | الحالة |
|---|---|---|
| 1 | حجز بالتلفون بلا رقم مدني | جديد |
| 2 | تسكير وقت بلا مريض وفتحه | موجود، ومشروح هنا |
| 3 | صاحب الحساب في موعد التابع | موجود، ومشروح هنا |
| 4 | رقم الموعد | هو `id` نفسه |
| 5 | طلبات الطوارئ | تغيير الحالة صار يرجع رقم النسخة الجديد |
| 6 | الإشعارات | موجودة. أضفنا `createdAt` وسبب رفض الفرع وإشعار نشر الفرع |

**تغيير على النسخة الحالية:** `PUT /emergency-requests/{id}` يرجع `200` مع `updatedAt` بدل `204`.

## أخطاء مشتركة لكل المسارات

| الرمز | الرد | متى |
|---|---|---|
| `401` | `{"message": "Unauthenticated."}` | بلا token أو token منتهٍ. افتحوا شاشة الدخول |
| `403` | `{"message": ""}` | الحساب غير معتمد أو موقوف أو محذوف. اطلبوا `GET /me` لمعرفة الحالة |
| `404` | `{"message": ""}` | الرقم غير موجود أو ليس لهذه العيادة |
| `500` | `{"message": "Server Error"}` | خطأ في السيرفر |

كل البيانات تُقرأ من `GET /bootstrap`. أعيدوا طلبه بعد أي `409`.

## 1. الحجز بالتلفون

```
POST /phone-bookings
{ "branchId": 1, "doctorId": 1, "day": "2027-01-02", "time": "09:00",
  "name": "عمر سالم", "birthDate": "1990-01-01", "phone": "55557777", "specialityId": 1 }
```

الرد `201`:

```json
{
  "id": 1,
  "branchId": 1,
  "doctorId": 1,
  "day": "2027-01-02",
  "time": "09:00"
}
```

- `civilId` اختياري في التطبيق. إذا أُرسل يجب أن يكون ١٢ رقماً.
- `specialityId` مطلوب فقط إذا كان للطبيب أكثر من تخصص.
- `birthDate` اختياري في السيرفر. اجعلوه إلزامياً في التطبيق إن أردتم.
- `Idempotency-Key` في الـ header اختياري، ونوصي به: إعادة الطلب بنفس المفتاح ونفس البيانات ترجع نفس الحجز ولا تكرره.

| الرمز | `message` | متى |
|---|---|---|
| `409` | `slot_taken` | الوقت محجوز أو مسكّر أو فات أو لم يعد منشوراً |
| `409` | `idempotency_conflict` | نفس المفتاح مع بيانات مختلفة |
| `422` | `unknown_department` | للطبيب أكثر من تخصص و`specialityId` ناقص أو ليس من تخصصاته |
| `422` | `invalid_key` | المفتاح فارغ أو أطول من ٢٠٠ حرف |
| `422` | نص مع `errors` | بيانات غير صحيحة (المثال أدناه) |
| `429` | `Too Many Attempts.` | أكثر من ٦٠ طلباً في الدقيقة. اقرؤوا `Retry-After` |

```json
{
  "message": "حقل الاسم مطلوب. (وعدد الأخطاء الأخرى: 3)",
  "errors": {
    "name": [
      "حقل الاسم مطلوب."
    ],
    "civilId": [
      "عدد أرقام الرقم المدني غير صحيح."
    ],
    "phone": [
      "اكتب رقم هاتف كويتي من ٨ أرقام."
    ],
    "birthDate": [
      "تاريخ الميلاد لازم يكون 2026-12-31 أو قبله."
    ]
  }
}
```

## 2. تسكير وقت بلا مريض

نفس المسار، مع `reason` بدل بيانات المريض:

```
POST /phone-bookings
{ "branchId": 1, "doctorId": 1, "day": "2027-01-02", "time": "10:00", "reason": "صيانة" }
```

الرد `201`:

```json
{
  "id": 2,
  "branchId": 1,
  "doctorId": 1,
  "day": "2027-01-02",
  "time": "10:00"
}
```

`reason` إلزامي وحتى ٢٠٠ حرف. إذا لم يكن في شاشتكم حقل للسبب فأرسلوا نصاً ثابتاً مثل «مسكّر».

**فتح الوقت:** `DELETE /phone-bookings/{id}` ← `204` بلا محتوى. وهو نفسه مسار حذف الحجز بالتلفون.

**في `GET /bootstrap`** الاثنان في `blocked`. الوقت المسكّر فيه `reason` وليس فيه `patient`:

```json
[
  {
    "id": 1,
    "branchId": 1,
    "doctorId": 1,
    "day": "2027-01-02",
    "time": "09:00",
    "contacted": false,
    "patient": {
      "name": "عمر سالم",
      "phone": "55557777",
      "birthDate": "1990-01-01",
      "civilId": null,
      "specialityId": 1
    }
  },
  {
    "id": 2,
    "branchId": 1,
    "doctorId": 1,
    "day": "2027-01-02",
    "time": "10:00",
    "contacted": false,
    "reason": "صيانة"
  }
]
```

| الرمز | الرد | متى |
|---|---|---|
| `409` | `slot_taken` | التسكير: الوقت محجوز أو مسكّر من قبل أو فات |
| `422` | `errors.reason`: «حقل السبب مطلوب.» | التسكير: السبب فارغ |
| `404` | `""` | الفتح: الوقت مفتوح من قبل. أعيدوا طلب `bootstrap` |
| `429` | `Too Many Attempts.` | التسكير: أكثر من ٦٠ طلباً في الدقيقة، مع الحجز بالتلفون |

## 3. التابع في المواعيد

كل موعد في `appointments`، وهذا موعد كامل لتابع:

```json
{
  "id": 2,
  "branchId": 1,
  "doctorId": 1,
  "specialityId": 1,
  "day": "2027-01-03",
  "time": "09:00",
  "status": "confirmed",
  "note": null,
  "createdAt": "2026-12-31T06:24:50.000000Z",
  "updatedAt": "2026-12-31 06:24:50",
  "reports": [],
  "patient": {
    "id": 1,
    "isSelf": false,
    "relationship": "children",
    "name": {
      "ar": "عمر سالم",
      "en": "Omar Salem"
    },
    "birthDate": "2018-05-01",
    "gender": "male",
    "civilCountry": "KW",
    "civilId": null,
    "phone": "55550001",
    "medical": [],
    "reports": [],
    "holder": {
      "name": {
        "ar": "سارة علي سالم",
        "en": "Sara Ali Salem"
      },
      "phone": "55550001",
      "relationship": "children"
    }
  },
  "contacted": false
}
```

- `patient.holder` هو صاحب الحساب: اسمه وصلة القرابة وهاتفه. يوجد فقط عندما يكون المريض تابعاً (`isSelf` = `false`).
- `relationship`: `husband` و`wife` و`mother` و`father` و`children` و`grandchildren` و`siblings` و`grandparents` و`helper`. قد ترجع `other` في السجلات القديمة.
- `patient.phone` هو هاتف التابع، أو هاتف صاحب الحساب إذا لم يكن للتابع هاتف.

هذه قراءة فقط، فأخطاؤها هي الأخطاء المشتركة (`401` و`403`).

## 4. رقم الموعد

اعرضوا `appointments[].id`: «موعد #2». الموقع وبرنامج الإدارة وإشعارات المريض تعرض هذا الرقم نفسه، فلم نضف رقماً ثانياً حتى لا يختلف الرقم بين العيادة والمريض والإدارة.

الأرقام تسلسلية على مستوى النظام كله، فقد لا تكون متتالية داخل العيادة الواحدة. الأخطاء هي الأخطاء المشتركة.

## 5. طلبات الطوارئ

`emergencies` في `GET /bootstrap`، الأحدث أولاً:

```json
[
  {
    "id": 1,
    "branchId": 1,
    "day": "2026-12-31",
    "time": "09:24",
    "createdAt": "2026-12-31T06:24:50.000000Z",
    "patient": {
      "id": 1,
      "isSelf": false,
      "relationship": "children",
      "name": {
        "ar": "عمر سالم",
        "en": "Omar Salem"
      },
      "birthDate": "2018-05-01",
      "gender": "male",
      "civilCountry": "KW",
      "civilId": null,
      "phone": "55550001",
      "medical": [],
      "reports": [],
      "holder": {
        "name": {
          "ar": "سارة علي سالم",
          "en": "Sara Ali Salem"
        },
        "phone": "55550001",
        "relationship": "children"
      }
    },
    "status": "new",
    "updatedAt": "2026-12-31 06:24:50"
  }
]
```

- `id` هو رقم الطلب. وترقيم الطوارئ منفصل عن ترقيم المواعيد.
- `day` و`time` بتوقيت الكويت، و`createdAt` بتوقيت UTC.
- `status`: `new` (جديد) أو `arrived` (وصل) أو `not_arrived` (ما وصل).

**تغيير الحالة.** أرسلوا آخر `updatedAt` عندكم:

```
PUT /emergency-requests/1
{ "status": "arrived", "updatedAt": "2026-12-31 06:24:50" }
```

الرد `200`:

```json
{
  "updatedAt": "2026-12-31 06:24:50.365350"
}
```

**«تراجع»:** نفس الطلب مع `"status": "new"` و`updatedAt` الذي رجع في الرد السابق.

| الرمز | الرد | متى |
|---|---|---|
| `409` | `stale` | `updatedAt` ليس الأحدث: غيّر شخص آخر الحالة. أعيدوا طلب `bootstrap` |
| `404` | `""` | الطلب غير موجود أو ليس لهذه العيادة |
| `422` | `errors.status`: «قيمة الحالة غير صحيحة.» | حالة غير معروفة |
| `422` | `errors.updatedAt` | `updatedAt` ناقص |

## 6. الإشعارات

الموعد الجديد في `newBookings`، وكل الأنواع الأخرى في `notices`، وكلاهما في `GET /bootstrap`:

```json
"notices": [
  {"id": 10, "branchId": 1, "day": "2026-12-31", "time": "09:24", "createdAt": "2026-12-31T06:24:50.000000Z", "kind": "account_deleted", "seen": false, "appointmentId": 3},
  {"id": 8, "branchId": 1, "day": "2026-12-31", "time": "09:24", "createdAt": "2026-12-31T06:24:50.000000Z", "kind": "branch_request", "seen": false, "type": "freeze", "outcome": "rejected"},
  {"id": 7, "branchId": 1, "day": "2026-12-31", "time": "09:24", "createdAt": "2026-12-31T06:24:50.000000Z", "kind": "insurance_admin", "seen": false},
  {"id": 6, "branchId": 1, "day": "2026-12-31", "time": "09:24", "createdAt": "2026-12-31T06:24:50.000000Z", "kind": "emergency_admin", "seen": false, "on": false},
  {"id": 5, "branchId": 1, "day": "2026-12-31", "time": "09:24", "createdAt": "2026-12-31T06:24:50.000000Z", "kind": "new_branch", "seen": false, "outcome": "approved", "published": true},
  {"id": 4, "branchId": 1, "day": "2026-12-31", "time": "09:24", "createdAt": "2026-12-31T06:24:50.000000Z", "kind": "new_branch", "seen": false, "outcome": "approved"},
  {"id": 3, "branchId": 1, "day": "2026-12-31", "time": "09:24", "createdAt": "2026-12-31T06:24:50.000000Z", "kind": "new_branch", "seen": false, "outcome": "rejected", "reason": "صور الفرع ناقصة"},
  {"id": 2, "branchId": 1, "day": "2026-12-31", "time": "09:24", "createdAt": "2026-12-31T06:24:50.000000Z", "kind": "patient_cancelled", "seen": false, "appointmentId": 1},
  {"id": 1, "branchId": 1, "day": "2026-12-31", "time": "09:24", "createdAt": "2026-12-31T06:24:50.000000Z", "kind": "emergency_new", "seen": false, "requestId": 1}
]
```

```json
"newBookings": [3, 2, 1]
```

كل إشعار فيه `id` و`branchId` و`day` و`time` (بتوقيت الكويت) و`createdAt` (UTC) و`kind` و`seen`، ثم بيانات النوع:

| # | الإشعار | أين | بياناته | يشير إلى |
|---|---|---|---|---|
| 1 | موعد جديد | `newBookings` | أرقام المواعيد غير المقروءة | الموعد في `appointments`، ومنه الوقت (`createdAt`) والفرع |
| 2 | طلب طوارئ جديد | `notices`، `emergency_new` | `requestId` | الطلب في `emergencies` |
| 3 | المريض ألغى موعده | `notices`، `patient_cancelled` | `appointmentId` | الموعد في `appointments` |
| 4 | إلغاء بسبب حذف الحساب | `notices`، `account_deleted` | `appointmentId` | الموعد في `appointments` |
| 5 | الموافقة على الفرع الجديد أو رفضه | `notices`، `new_branch` | `outcome` = `approved` أو `rejected`، و`reason` عند الرفض | الفرع `branchId` |
| 6 | الموافقة على طلب أو رفضه | `notices`، `branch_request` | `type` = `freeze` أو `unfreeze` أو `delete` أو `restore`، و`outcome` | الفرع `branchId` |
| 7 | الإدارة نشرت الفرع | `notices`، `new_branch` | `outcome` = `approved` و`published` = `true` | الفرع `branchId` |
| 8 | الإدارة غيّرت طوارئ ٢٤/٧ | `notices`، `emergency_admin` | `on` = `true` (شغّلتها) أو `false` (أوقفتها) | الفرع `branchId` |
| 9 | الإدارة عدّلت شركات التأمين | `notices`، `insurance_admin` | لا شيء | `insuranceIds` في الفرع |

- يوجد نوع عاشر يعرضه الموقع: `ad_reply` (رد الإدارة على طلب إعلان)، ومعه `requestId` من `adRequests`. تجاهلوا أي `kind` لا تعرفونه.
- في `newBookings` تجاهلوا الموعد الذي حالته `cancelled`، كما يفعل الموقع.
- `reason` موجود فقط في إشعارات الرفض التي تصل بعد الرفع.
- **رقم الجرس لكل فرع** = الإشعارات التي `seen` = `false` لهذا الفرع + مواعيد `newBookings` غير الملغاة لهذا الفرع.

**تعليم كمقروء:**

```
POST /appointments/{id}/seen     رقم من newBookings   ← 204
POST /notices/{id}/seen          رقم من notices       ← 204
```

بعدها يختفي الموعد من `newBookings`، ويصير `seen` = `true` في الإشعار. تكرار الطلب لا يسبب خطأ. رقم غير موجود أو ليس للعيادة يرجع `404` مع `""`.

**لمعرفة الجديد بلا تحميل كل البيانات:** `GET /pulse` ترجع آخر رقم موعد وآخر رقم إشعار. إذا تغيّر أحدهما أعيدوا طلب `bootstrap`:

```json
{ "booking": 3, "notice": 10 }
```

## صور معرض العيادة

الموقع صار يقص صور المعرض بنسبة **٢:١** قبل رفعها، لأن تطبيق المرضى يعرضها بهذه النسبة. نرجو إضافة نفس القص في تطبيق العيادات. السيرفر لا يرفض النسب الأخرى.
