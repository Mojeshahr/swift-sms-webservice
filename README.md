<div align="center">

<a href="https://payam-resan.com">
  <img src=".github/assets/logo.svg" width="64" height="64" alt="پیام رسان">
</a>

<h1>نمونه‌کدهای Swift وب‌سرویس پیام رسان</h1>

اتصال به وب‌سرویس <a href="https://payam-resan.com"><b>پنل پیامکی پیام رسان</b></a> با Swift<br>
یک فایل قابل اجرا به‌ازای هر متد سرویس، بدون هیچ وابستگی

[![API](https://img.shields.io/badge/API-V4%20%26%20V3-0a7cbd)](https://payam-resan.com)
[![Swift](https://img.shields.io/badge/Swift-6.1-f05138)](https://swift.org)
[![Dependencies](https://img.shields.io/badge/dependencies-none-2ea44f)](#شروع-سریع-نسخه-۴)
[![License](https://img.shields.io/badge/license-MIT-6e7781)](LICENSE)

<b>فارسی</b> · <a href="README.en.md">English</a>

</div>

<sub>دنبال زبان دیگری هستید؟ همین نمونه‌ها برای زبان‌های دیگر هم در
[github.com/Mojeshahr](https://github.com/Mojeshahr) هست.</sub>

---

## شروع سریع نسخه ۴

**نسخه ۴ برای اتصال‌های جدید پیشنهاد می‌شود.** نمونه‌های نسخه ۳ برای سازگاری و مراجعه باقی می‌مانند.

```bash
git clone https://github.com/Mojeshahr/swift-sms-webservice.git
cd swift-sms-webservice
cp .env.example .env
```

فایل `.env` را باز کنید و کلید و خط فرستنده حساب را از پنل کاربری بگذارید:

```ini
PAYAM_RESAN_API_KEY=123456-XXXXXXXXXXXXXXX
PAYAM_RESAN_SENDER=30004040
```

نمونه‌ها این فایل را خودکار نمی‌خوانند؛ مقدارها را در همان ترمینال وارد محیط کنید:

```bash
set -a
. ./.env
set +a
swift examples/v4/get-account-info.swift
```

با نمونه [get-account-info.swift](examples/v4/get-account-info.swift) شروع کنید؛ چیزی نمی‌فرستد و اعتباری مصرف نمی‌کند. پاسخ موفق در محیط عملیاتی، کلید و اتصال را تأیید می‌کند.

**نیازمندی: Swift نسخه ۶.۱ یا بالاتر.** هر نمونه فقط از Foundation، `URLSession` و `JSONSerialization` استفاده می‌کند و مستقیم با `swift` اجرا می‌شود. بسته‌ای برای نصب یا دریافت وابستگی لازم نیست.

نشانی پایه نمونه‌های نسخه ۴ برابر `https://www.payam-resan.com/uapi/v4` است. همه درخواست‌ها هدر `source-app` را با مقدار `fsc-swift` می‌فرستند. این هدر نام برنامه فراخوان را مشخص می‌کند و جایگزین کلید حساب نیست.

برای قالب‌ها، متغیر `PAYAM_RESAN_TEMPLATE_KEY` را با کلید قالب تأییدشده از `GetToken` پر کنید. برای تغییر مخاطبان، مقدار `PAYAM_RESAN_GROUP_ID` شناسه گروه موجود و برای نهایی‌سازی یا گزارش کمپین، مقدار `PAYAM_RESAN_CAMPAIGN_ID` شناسه کمپین است. این تنظیمات اختیاری در فایل [.env.example](.env.example) آمده‌اند.

پیش از اجرای عملیاتی، گیرندگان و مقدارهای نمونه را تغییر دهید. عملیات ارسال و نهایی‌سازی کمپین اعتبار مصرف می‌کنند؛ عملیات دفترچه تلفن اطلاعات حساب را تغییر می‌دهند.

---

## کدام متد نسخه ۴ را انتخاب کنم

<div dir="rtl">

| اگر… | این متد |
|---|---|
| یک متن به چند گیرنده با شناسه پی‌گیری می‌خواهید | `Send` یا `SendBulk` |
| متن متفاوت برای هر گیرنده می‌خواهید | `SendMultiple` |
| کد پیامکی ۴ تا ۸ رقمی بدون قالب اختصاصی می‌خواهید | `SendOtp` |
| کد ۴ تا ۸ رقمی با تماس صوتی می‌خواهید | `SendVoiceOtp` |
| قالب تأییدشده به یک گیرنده می‌فرستید | `SendTokenSingle` با POST |
| مقدارهای قالب در یک رشته با نقطه‌ویرگول هستند | `SendTokenSingleConcatParam` با POST |
| قالب به چند گیرنده با شناسه پی‌گیری می‌فرستید | `SendTokenMulti` |
| پیش از ارسال کمپین برآورد هزینه می‌خواهید | `campaign/draft` و سپس `campaign/draft/finalize` |

</div>

---

## متدهای نسخه ۴ (پیشنهادی)

این ۲۶ نمونه مستقل در [examples/v4/](examples/v4/) همه عملیات [مشخصات نسخه ۴](https://github.com/Mojeshahr/sms-webservice-spec/tree/main/specs/v4)، از جمله دو روش GET را پوشش می‌دهند.

<div dir="rtl">

| نمونه | روش HTTP و مسیر | کار |
|---|---|---|
| [get-account-info.swift](examples/v4/get-account-info.swift) | `POST /GetAccountInfo` | اعتبار و خطوط مجاز |
| [send.swift](examples/v4/send.swift) | `POST /Send` | یک متن به گیرندگان با شناسه پی‌گیری |
| [send-bulk.swift](examples/v4/send-bulk.swift) | `POST /SendBulk` | یک متن به چند گیرنده |
| [send-multiple.swift](examples/v4/send-multiple.swift) | `POST /SendMultiple` | متن متفاوت برای هر گیرنده |
| [send-otp.swift](examples/v4/send-otp.swift) | `POST /SendOtp` | کد پیامکی ۴ تا ۸ رقمی بدون قالب اختصاصی |
| [send-voice-otp.swift](examples/v4/send-voice-otp.swift) | `POST /SendVoiceOtp` | کد ۴ تا ۸ رقمی با تماس صوتی؛ شماره ثابت هم پذیرفته می‌شود |
| [send-token-multi.swift](examples/v4/send-token-multi.swift) | `POST /SendTokenMulti` | یک قالب تأییدشده برای چند گیرنده |
| [send-token-single.swift](examples/v4/send-token-single.swift) | `POST /SendTokenSingle` | قالب با پارامترهای جداگانه |
| [send-token-single-get.swift](examples/v4/send-token-single-get.swift) | `GET /SendTokenSingle` | همان، با پارامترهای نشانی |
| [send-token-single-concat-param.swift](examples/v4/send-token-single-concat-param.swift) | `POST /SendTokenSingleConcatParam` | قالب با پارامترهای جداشده با نقطه‌ویرگول |
| [send-token-single-concat-param-get.swift](examples/v4/send-token-single-concat-param-get.swift) | `GET /SendTokenSingleConcatParam` | همان، با پارامترهای نشانی |
| [get-token.swift](examples/v4/get-token.swift) | `POST /GetToken` | فهرست قالب‌ها و وضعیت تأیید؛ توکن ورود تولید نمی‌کند |
| [status-by-id.swift](examples/v4/status-by-id.swift) | `POST /StatusById` | وضعیت تحویل با شناسه پیام‌ها |
| [status-by-user-trace-id.swift](examples/v4/status-by-user-trace-id.swift) | `POST /StatusByUserTraceId` | وضعیت تحویل با شناسه‌های پی‌گیری شما |
| [get-inbox.swift](examples/v4/get-inbox.swift) | `POST /GetInbox` | پیام‌های خوانده‌نشده؛ پیام‌های برگشتی خوانده‌شده می‌شوند |
| [phonebook-groups.swift](examples/v4/phonebook-groups.swift) | `POST /phonebook/groups` | فهرست گروه‌های دفترچه تلفن |
| [phonebook-group.swift](examples/v4/phonebook-group.swift) | `POST /phonebook/group` | ساخت گروه |
| [phonebook-group-with-contacts.swift](examples/v4/phonebook-group-with-contacts.swift) | `POST /phonebook/group-with-contacts` | ساخت گروه همراه مخاطبان |
| [phonebook-contacts.swift](examples/v4/phonebook-contacts.swift) | `POST /phonebook/contacts` | افزودن یا ویرایش مخاطبان گروه |
| [phonebook-contacts-remove.swift](examples/v4/phonebook-contacts-remove.swift) | `POST /phonebook/contacts/remove` | حذف مخاطبان گروه |
| [campaign-draft.swift](examples/v4/campaign-draft.swift) | `POST /campaign/draft` | پیش‌نویس و برآورد هزینه بدون ارسال |
| [campaign-draft-finalize.swift](examples/v4/campaign-draft-finalize.swift) | `POST /campaign/draft/finalize` | نهایی‌سازی پیش‌نویس برای ارسال |
| [campaign-submit.swift](examples/v4/campaign-submit.swift) | `POST /campaign/submit` | ساخت و نهایی‌سازی کمپین در یک درخواست |
| [campaign-get.swift](examples/v4/campaign-get.swift) | `POST /campaign/get` | پیشرفت و هزینه کمپین |
| [campaign-search.swift](examples/v4/campaign-search.swift) | `POST /campaign/search` | جست‌وجوی صفحه‌به‌صفحه کمپین‌ها |
| [campaign-recipients.swift](examples/v4/campaign-recipients.swift) | `POST /campaign/recipients` | گیرندگان و وضعیت آن‌ها، صفحه‌به‌صفحه |

</div>

در نسخه ۴، هر دو متد `Send` و `SendBulk` از POST و اسکیمای درخواست
`SendBulkRequest` و پاسخ یکسان استفاده می‌کنند. هر دو چند گیرنده با شناسه
پی‌گیری جداگانه می‌پذیرند؛ مشخصات، جز مسیر متدها تفاوت رفتاری دیگری بیان نمی‌کند.
تفاوت GET و POST این دو متد در نسخه ۳ را به نسخه ۴ تعمیم ندهید.

مخاطبان دفترچه تلفن با `mobile` شناسایی می‌شوند. متد `phonebook/contacts`
اطلاعات شماره موجود را ویرایش یا شماره تازه را اضافه می‌کند؛ برای تغییر خود شماره،
مخاطب تازه را اضافه و شماره قدیمی را حذف کنید. پیش از حذف، موفقیت افزودن را
بررسی کنید. متد `phonebook/groups` فقط اطلاعات گروه و تعداد مخاطبان را برمی‌گرداند،
نه جزئیات مخاطبان؛ مشخصات، متدی برای دریافت فهرست مخاطبان ندارد.

**نام و نوع فیلدهای نسخه ۴ مهم است.** بدنه JSON در POST از `apiKey`،
`templateKey`، `destination`، فیلدهای `p1` تا `p10` یا `p` استفاده می‌کند؛ دو روش
ارسال با GET از `ApiKey`، `TemplateKey`، `Destination`، فیلدهای `P1` تا `P10` یا
`P` استفاده می‌کنند. برای نرفتن اطلاعات محرمانه در نشانی، POST را ترجیح بدهید.
پاسخ JSON را با `JSONSerialization` به دیکشنری تبدیل و معتبر بودنش را پیش از خواندن `success`، `errorCode`،
`error`، `moreInfo` و `result` بررسی کنید. دریافت HTTP `200` به‌تنهایی موفقیت
نیست؛ پاسخ HTTP `429` و دیگر خطاهای HTTP ممکن است این پاکت را نداشته باشند.
کد خطای API برابر `20` با نام `OtpApiLimitReached` یعنی سهمیه مجزای روزانه یا
شبانه OTP حساب تمام شده است؛ این خطا با محدودیت نرخ درخواست HTTP `429` تفاوت دارد.

شناسه پیام، پی‌گیری، گروه و کمپین را در تمام مسیر رشته نگه دارید؛ آرایه‌های
`ids` و `userTraceIds` در درخواست وضعیت هم رشته می‌گیرند. هرجا ورودی
`userTraceId` وجود دارد آن را بفرستید و پس از نتیجه نامعلوم، پیش از ارسال مجدد
با `StatusByUserTraceId` استعلام کنید. دو متد قالب تکی ورودی شناسه پی‌گیری ندارند؛
متد `SendTokenMulti` برای هر گیرنده آن را می‌پذیرد. مقدار `status` قالب:
`1` در انتظار، `2` تأییدشده، `3` ردشده و `4` رد قطعی است. فیلد فرستنده پیام
ورودی `from` است؛ نسخه ۳ از `Form` استفاده می‌کند. پیام‌های برگشتی را در کار
پس‌زمینه ذخیره کنید، چون `GetInbox` آن‌ها را خوانده‌شده می‌کند.

در گزارش تحویل، تصمیم را از `statusCode` بگیرید، نه متن فارسی `status`.
کدهای `0`، `1`، `2`، `3` و `10` در جریان هستند؛ چند دقیقه بعد دوباره استعلام
کنید. کدهای `4` تا `7`، `9` و `11` تا `16` نهایی‌اند؛ کدهای `17` تا `21`
یعنی ارسال انجام نشده و علت باید بررسی شود. کد `8` یعنی شناسه پیدا نشد.
کد ناشناخته را تا بررسی جدول همان نسخه، نامشخص نگه دارید. این کدهای وضعیت
تحویل با کدهای خطای API و وضعیت گیرندگان کمپین متفاوت‌اند.
زمان‌های نسخه ۴ به وقت محلی تهران (`UTC+03:30`) و بدون `Z` یا offset هستند.
برای فیلدهای `date-time-local` از `YYYY-MM-DDTHH:mm:ss` با بخش اعشاری اختیاری
ثانیه استفاده کنید؛ قالب فیلد `time` پیام ورودی `yyyy-MM-dd HH:mm:ss` است.
مقدار `sendTime: null` در کمپین یعنی ارسال فوری. شکست نهایی‌سازی، پیش‌نویس را
نگه می‌دارد؛ شکست `campaign/submit` آن را حذف می‌کند. جست‌وجو و گیرندگان کمپین
از `page: 1` تا `totalPages` با فیلدهای `items` و `totalCount` صفحه‌بندی می‌شوند؛
اندازه صفحه را سرور تعیین می‌کند. دریافت گیرندگان را پس از `recipientsSeeded: true`
انجام دهید. وضعیت گیرنده کمپین جدول کد جداگانه‌ای از وضعیت تحویل پیام دارد.
مبلغ‌ها به ریال هستند؛ مقدار `reducedCredit` مبلغ کسرشده منهای مبلغ برگشتی است.
زمان `createdAt` کمپین، زمان ساخت است، نه زمان درخواستی `sendTime`.
خالی بودن `scheduledAt` پاسخ را به معنی ارسال فوری نگیرید؛ وضعیت کمپین را
بررسی کنید. پایان پردازش به معنی تحویل به همه گیرندگان نیست؛ وضعیت هر گیرنده را
ببینید. جست‌وجوی کمپین، کمپین‌های ساخته‌شده با API را فهرست می‌کند، نه لزوماً
همه کمپین‌های ساخته‌شده در پنل حساب.

### آزمون نسخه ۴ بدون ارسال عملیاتی

از نمونه دلخواه کپی بگیرید و پیشوند نشانی `https://www.payam-resan.com/uapi/v4/` را با `https://www.payam-resan.com/uapi/v4/sandbox/` جایگزین کنید. متغیرهای محیطی لازم را وارد کنید و کپی را با `swift` اجرا کنید.

محیط آزمایشی پیام واقعی نمی‌فرستد و اعتبار مصرف نمی‌کند. متد `SendMultiple` در این محیط ارائه نمی‌شود؛ دریافت HTTP `404` یا `405` موفقیت آزمون نیست. دیگر پاسخ‌های ناموفق HTTP یا پاکت پاسخ نامعتبر یا خالی نیز شکست آزمون هستند. آزمون محیط آزمایشی کلید، مجوز یا تحویل پیام در محیط عملیاتی را ثابت نمی‌کند.

---

## آی‌اواس و کلید حساب

کلید حساب را داخل اپ نگذارید. هر رشته‌ای که در بسته اپ برود قابل استخراج است،
و هر کسی که آن را دربیاورد با اعتبار شما پیامک می‌فرستد. نه در کد، نه در
`Info.plist`، نه در Keychain که خود اپ پرش کرده باشد.

جای درستش بک‌اند خودتان است. اپ به سرور شما می‌گوید «برای این کاربر کد
بفرست»، سرور شما تصمیم می‌گیرد و با کلید خودش این سرویس را صدا می‌زند.

نمونه‌های این مخزن کلید را از متغیر محیطی می‌خوانند، که روی macOS و لینوکس و
Vapor درست کار می‌کند. در اپ آی‌اواس متغیر محیطی وجود ندارد؛ آنجا شکل درخواست
همین است ولی صدازننده باید سرور شما باشد، نه اپ.

---

## استفاده از نمونه‌های نسخه ۴ در پروژه خودتان

### ۱. نمونه را کپی کنید

هر فایل مستقل اجرا می‌شود و به فایل دیگری در این مخزن وابسته نیست. آن را در پروژه سرور خود کپی و متغیرهای محیطی را تنظیم کنید. مهلت ۳۰ ثانیه، بررسی وضعیت HTTP و بررسی موفقیت سرویس را نگه دارید؛ خطای ارتباط در `catch` جداگانه گزارش می‌شود.

### ۲. فقط شکل درخواست را بردارید

اگر پروژه شما کلاینت HTTP دارد، مسیر متد، بدنه درخواست، هدر `source-app` و بررسی پاسخ را بردارید. برای پاسخ‌های نوع‌دار از `Codable` استفاده کنید. شناسه پیام و پی‌گیری نسخه ۴ را رشته نگه دارید:

```swift
struct SendResult: Decodable {
    let id: String
    let userTraceId: String?
    let parts: Int
    let credit: Decimal
}

struct SendResponse: Decodable {
    let success: Bool
    let errorCode: Int?
    let error: String?
    let moreInfo: String?
    let result: [SendResult]?
}

let response = try JSONDecoder().decode(SendResponse.self, from: data)
```

نمونه‌ها از دیکشنری استفاده می‌کنند تا شکل متد بدون اعلان نوع‌های اضافی دیده شود. فیلد `sender` در نسخه ۴ و `Sender` در نسخه ۳ عدد است؛ نمونه‌ها مقدار محیطی را با `Int(...)` بررسی می‌کنند.

### روی لینوکس

این importها را در هر فایل نگه دارید. در پلتفرم‌های اپل، `URLSession` در Foundation است؛ روی لینوکس به ماژول شبکه جداگانه نیاز دارد:

```swift
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
```

یک بسته قابل نصب SwiftPM در دست تهیه است و در مخزن جداگانه منتشر می‌شود.

---

## متدهای نسخه ۳ (سازگاری و مرجع)

این ۱۳ نمونه در [examples/v3/](examples/v3/) از نشانی `https://www.payam-resan.com/api/V3` استفاده می‌کنند. برای اتصال موجود نسخه ۳، ابتدا نمونه فقط‌خواندنی [account-info.swift](examples/v3/account-info.swift) را اجرا کنید:

```bash
swift examples/v3/account-info.swift
```

<div dir="rtl">

| نمونه | روش HTTP و مسیر | کار |
|---|---|---|
| [account-info.swift](examples/v3/account-info.swift) | `POST /AccountInfo` | اعتبار و خطوط فعال |
| [send.swift](examples/v3/send.swift) | `GET /Send` | یک متن به یک یا چند شماره، با GET |
| [send-bulk.swift](examples/v3/send-bulk.swift) | `POST /SendBulk` | یک متن به چند گیرنده، با شناسه پی‌گیری |
| [send-multiple.swift](examples/v3/send-multiple.swift) | `POST /SendMultiple` | متن متفاوت برای هر گیرنده |
| [send-token-single.swift](examples/v3/send-token-single.swift) | `POST /SendTokenSingle` | ارسال قالب به یک شماره |
| [send-token-single-get.swift](examples/v3/send-token-single-get.swift) | `GET /SendTokenSingle` | همان، با GET |
| [send-token-single-concat-param.swift](examples/v3/send-token-single-concat-param.swift) | `POST /SendTokenSingleConcatParam` | ارسال قالب با پارامترها در یک رشته |
| [send-token-single-concat-param-get.swift](examples/v3/send-token-single-concat-param-get.swift) | `GET /SendTokenSingleConcatParam` | همان، با GET |
| [send-token-multi.swift](examples/v3/send-token-multi.swift) | `POST /SendTokenMulti` | یک قالب، چند گیرنده |
| [token-list.swift](examples/v3/token-list.swift) | `POST /TokenList` | فهرست قالب‌ها و وضعیت تأییدشان |
| [status-by-id.swift](examples/v3/status-by-id.swift) | `POST /StatusById` | وضعیت با شناسه سامانه |
| [status-by-user-trace-id.swift](examples/v3/status-by-user-trace-id.swift) | `POST /StatusByUserTraceId` | وضعیت با شناسه خودتان |
| [get-inbox.swift](examples/v3/get-inbox.swift) | `POST /GetInbox` | پیامک‌های رسیده به خطوط شما |

</div>

نسخه ۳ از `ApiKey`، `Success`، `ErrorCode`، `Error` و `Result` و شناسه‌های عددی پیام و پی‌گیری استفاده می‌کند. متد `Send` از GET استفاده می‌کند؛ برای ارسال عملیاتی `SendBulk` را ترجیح بدهید. رمز یک‌بارمصرف را با متد قالب و POST بفرستید. متد `SendTokenSingleConcatParam` مقدارها را به ترتیب جای‌گاه، در رشته `p` با جداکننده `;` می‌گیرد؛ مانند `BARCODE-AAA;شیراز` برای `{1}` و `{2}` قالب `postcode`.

سقف متدهای `Send`، `SendBulk`، `SendMultiple` و `SendTokenMulti` نسخه ۳ برابر ۹۹ گیرنده در درخواست است. شماره‌ها را به شکل `9121112222` یا `989121112222` یکسان کنید. هرجا پشتیبانی می‌شود، `UserTraceId` یکتا بفرستید و پس از نتیجه نامعلوم، پیش از تکرار ارسال با `StatusByUserTraceId` استعلام کنید. کد وضعیت `8` یعنی شناسه پیدا نشد؛ کدهای `0`، `1`، `2`، `3` و `10` در جریان هستند. چند دقیقه میان استعلام‌ها فاصله بگذارید. متدهای قالب تکی ورودی شناسه پی‌گیری ندارند؛ برای آن از `SendTokenMulti` استفاده کنید.

وضعیت HTTP و فیلد `Success` را هر دو بررسی کنید؛ همه عملیات نسخه ۳ پاسخ‌های `200`، `429` و خطای پیش‌فرض را مستند کرده‌اند و خطای HTTP ممکن است پاکت معمول را نداشته باشد. خطای `20` نسخه ۳ یعنی تعداد درخواست بیش از حد مجاز است. خطای تنظیمات، مجوز، ورودی نامعتبر یا اعتبار را پیش از تکرار رفع کنید.

برای آزمون، در یک کپی از نمونه `/api/V3/` را با `/api/V3SandBox/` عوض کنید. متد `TokenList` در آنجا قالب‌های ساختگی برمی‌گرداند؛ برای قالب‌های واقعی حساب از محیط عملیاتی استفاده کنید. محیط آزمایشی هر کلیدی را می‌پذیرد و اعتبار کلید را بررسی نمی‌کند.

همه درخواست‌های نسخه ۳ نیز هدر `source-app: fsc-swift` دارند. پارامترهای GET با `URLComponents` و `URLQueryItem` فقط یک بار کدگذاری می‌شوند. متد `GetInbox` نسخه ۳ فیلد `Form` دارد و همه پیام‌های برگشتی را برای همیشه حذف می‌کند؛ آن‌ها را در کار زمان‌بندی‌شده سرور ذخیره کنید.

---

## امنیت کلید

کلید حساب محرمانه است. آن را از محیط بخوانید، فایل `.env` را وارد Git نکنید و کلید را در جاوااسکریپت مرورگر یا اپ موبایل نگذارید. روش POST را ترجیح بدهید؛ در GET کلید و مقدارهای قالب داخل نشانی و لاگ سرور ثبت می‌شوند. در صورت افشا، کلید را در پنل لغو و کلید تازه صادر کنید.

---

## ساختار مخزن

<div dir="rtl">

| مسیر | محتوا |
|---|---|
| [examples/v4/](examples/v4/) | ۲۶ نمونه مستقل برای نسخه پیشنهادی سرویس |
| [examples/v3/](examples/v3/) | ۱۳ نمونه مستقل برای سازگاری و مراجعه |
| [.env.example](.env.example) | الگوی متغیرهای محیطی |

</div>

پوشه‌های نسخه‌دار، نمونه‌های نسخه ۴ و نسخه ۳ را جدا نگه می‌دارند.

---

## مستندات و پشتیبانی

راهنمای کامل وب‌سرویس در [docs.payam-resan.com](https://docs.payam-resan.com)
است. توصیف ماشین‌خوان OpenAPI هم در
[sms-webservice-spec](https://github.com/Mojeshahr/sms-webservice-spec).

سؤال یا خطایی هست؟ [issue باز کنید](https://github.com/Mojeshahr/swift-sms-webservice/issues)
یا با [پشتیبانی](https://payam-resan.com) تماس بگیرید.

## مجوز

منتشرشده با مجوز MIT. متن کامل در [`LICENSE`](LICENSE).

<br>
<div align="center">
  <sub>
    <img src=".github/assets/logo.svg" width="16" height="16" alt="" align="top">
    &nbsp;<b>پنل پیامکی پیام رسان - موج شهر</b>&nbsp;
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset=".github/assets/mojeshahr-dark.svg">
      <img src=".github/assets/mojeshahr-light.svg" width="16" height="16" alt="" align="top">
    </picture>
  </sub>
  <br>
  <sub>
    <a href="https://payam-resan.com">payam-resan.com</a>
    &nbsp;·&nbsp;
    <a href="https://mojeshahr.ir">mojeshahr.ir</a>
  </sub>
</div>
