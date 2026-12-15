# Persop copy replacements

Status: agreed wording implemented. Browser verification is recorded below.

## Direction

Persop is a personal Telegram manager with agent assistance, intended for business and other orchestration. Its name comes from personal / perso-plus. Do not position the whole product as a market or healthcare application. Preserve the meaning of existing offer, source-assignment, and seller-conversation functions; copy changes do not add capabilities.

Prefer short labels and one useful explanation over large headings, repeated introductions, and technical implementation descriptions. Keep units, access scope, message approval, data provenance, error recovery, and destructive consequences explicit. The friendly slogan does not require switching every form and error to colloquial Persian.

## Confirmed: login

| Element | Agreed replacement |
| --- | --- |
| Branding | Small symbol only; hide the persop wordmark on the login page |
| Main line | تلگرام تو، به سبک تو |
| Form heading | ورود به فضای کاربری |
| Primary action | ورود / Log in |
| Fields | نام کاربری / رمز عبور; Username / Password |
| Preview link | پیش‌نمایش / Preview |
| Secondary controls | Move theme, language, and preview above the form; theme icon only with accessible name/current-state description |
| Remove | Large introductory paragraph, PERSOP WORKSPACE, redundant login instructions, privacy/purchase tagline |
| Preserve | Sample-data disclosure inside the preview; authentication feedback and field labels |

## Implemented: remaining pages

| Page / element | Current | Proposed |
| --- | --- | --- |
| Shared header subtitle | دستیار پایش بازار | Remove repeated subtitle |
| Shared eyebrow | فضای کاری شما | Remove above an already clear page heading |
| Offers navigation | پیشنهادهای سلامت | پیشنهادها |
| Offers introduction | قیمت بهتر، با اطلاعات روشن‌تر. + introductory paragraph | Remove; retain page heading, filters, results |
| Offer search | جست‌وجوی سراسری پیشنهادها (کالا، برند، شهر)… | جست‌وجوی پیشنهادها… |
| Offer provenance action | مشاهده آگهی اصلی در تلگرام | مشاهده در تلگرام |
| Score disclaimer | امتیاز، ارزیابی قیمت و تطبیق است و تأیید فروشنده نیست. | این امتیاز، تأیید فروشنده نیست. |
| No matching offers | نتیجه‌ای برای این جست‌وجو یافت نشد | پیشنهادی پیدا نشد |
| Offer empty-state help | Repeated no-offers explanation | منابع و فیلترها را بررسی کنید. |
| Interests navigation | پایش محصولات | نشان‌ها / Bookmarks |
| Interests introduction | دنبال چه محصولی هستید؟ + two explanatory areas | One line: محصولات مورد نظرتان را نشان کنید. |
| Catalog form toggle | افزودن محصول جدید به کاتالوگ | افزودن محصول |
| Catalog form heading | افزودن محصول به کاتالوگ سلامت | محصول جدید |
| Interest filters | حداکثر قیمت (تومان) / حداقل تعداد / شهر ترجیحی | سقف قیمت (تومان) / حداقل تعداد / شهر |
| Interest save action | ذخیره فیلترها | ذخیره, within the labeled filter form |
| Sources navigation | منابع سلامت | منابع / Sources |
| Sources introduction | منابع معتبر، داده‌های روشن‌تر. + introduction | Remove promotional introduction |
| Source address label | لینک یا نام کاربری تلگرام | پیوند یا نام کاربری |
| Source resolution action | بررسی منبع | بررسی |
| Source add action | افزودن به منابع | افزودن منبع |
| Assignment action | اختصاص خریداران | مدیریت دسترسی |
| Source timestamp | آخرین همگام‌سازی | آخرین دریافت |
| Source deletion | این منبع حذف شود؟ | Keep clear confirmation and accurate retention consequence |
| Conversation introduction | گفت‌وگوهای قابل پیگیری + introductory paragraph | Remove duplicated title; optional one line: ارسال پیام با تأیید شماست. |
| Sending-disabled notice | ارسال پیام در این فضای کاری غیرفعال است. پیش‌نویس‌ها و وضعیت‌ها قابل مشاهده‌اند. | ارسال پیام غیرفعال است. |
| Conversation tabs | نیازمند تأیید / در انتظار پاسخ / نیازمند توجه / خطا / تکمیل‌شده | نیاز به تأیید / در انتظار پاسخ / نیاز به بررسی / خطا / پایان‌یافته |
| Unresolved-field label | فیلدهای باقی‌مانده | اطلاعات تکمیل‌نشده |
| Consent-send approval | تأیید ارسال درخواست رضایت | ارسال درخواست رضایت; retain a nearby explanation of what will be sent |
| Conversation controls | ازسرگیری گفت‌وگو / توقف / بستن گفت‌وگو | ادامه / توقف / بستن گفت‌وگو |
| Settings account section | حساب من | حساب کاربری |
| Settings preferences section | تنظیمات شخصی | ترجیحات |
| Settings save actions | ذخیره مشخصات / ذخیره تنظیمات | ذخیره, within separately labeled forms |
| Password action | تغییر رمز و خروج | تغییر رمز; keep explicit warning that every session is revoked |
| Administration | مدیریت کاربران / کاربر جدید | کاربران / حساب جدید |
| Comparison title | مقایسهٔ پیشنهادها | مقایسه |
| Comparison criteria | شاخص‌های تطبیقی | مشخصات |
| Source provenance heading | شناسنامه منبع و پیام | منبع آگهی |
| Price-basis warning | هشدار ناسازگاری مبنای قیمت + long explanation | واحد قیمت‌ها متفاوت است. قیمت هر واحد را بررسی کنید.; do not imply every offer can be normalized |

## Confirmed terminology and helper policy

- Product bookmarks: «نشان‌ها». Actions: «نشان‌کردن» and «حذف نشان».
- Telegram groups and channels: «منابع». Buyer-specific access remains distinct from the operator’s Telegram account.
- Remove repeated introductions. Retain one short hint where useful, plus price units, sending consent, access restrictions, deletion consequences, and error recovery.
- Keep route names, API fields, stored data, role permissions, and product behavior unchanged.

## Verification

TypeScript, production build, and 18 UX/theme browser tests passed. Browser checks cover the login, offers, bookmarks, sources, conversations, settings, and comparison dialog using mocked API data. Screenshots cover desktop and mobile; they do not establish live Telegram ingestion or message delivery. The preview keeps its sample-data disclosure and uses the same navigation terminology. Browser metadata now describes Telegram management, without market positioning. A filter-layout fix restores the bookmark checkbox and category selector to their intended sizes.

## Minimal-copy refinement

- Prefer noun phrases for routine labels and statuses; use verbs when needed for clarity.
- Header connection warning: «اتصال تلگرام», subtle amber badge with a small warning icon and accessible «نیاز به بررسی» state.
- Remove the role-management introduction and lengthy password implementation notice.
- New passwords: «۸ تا ۶۴ کاراکتر», counted consistently as Unicode code points in UI and API. No composition rules. Existing bcrypt passwords remain valid.
- Password changes still revoke sessions. New hashes use a versioned pre-hash followed by bcrypt; rollback to older backend versions requires retaining support for that format.

## Layout follow-up

- Login symbol, slogan, and form share a centered single-column layout on desktop and mobile.
- Connection badges retain their border and inner padding on mobile. Text is separated from the dot/icon styling so status colors do not paint the label background.
- Recommended design skills: Anthropic `frontend-design` for visual hierarchy and layout; Vercel `web-design-guidelines` for interface review. These are recommendations, not dependencies of the app.
