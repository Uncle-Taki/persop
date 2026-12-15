# اتصال LLM به نسخهٔ محلی Persop

این راهنما برای پروژهٔ `perso-local` و فایل موجود `.env.local` است. اتصال LLM مستقل از ورود تلگرام است. کلید را فقط در فایل محیطی سرور قرار دهید؛ هیچ کلیدی در پرتال یا کد فرانت‌اند لازم نیست.

## ۱. انتخاب ارائه‌دهنده

پروژه دو مسیر دارد؛ فقط یکی را تنظیم کنید.

### Gemini

کلید را از [Google AI Studio](https://aistudio.google.com/app/apikey) بگیرید؛ [راهنمای رسمی کلید API](https://ai.google.dev/gemini-api/docs/api-key).

این مقادیر را در `.env.local` تنظیم کنید؛ مقدار قبلی هر متغیر را ویرایش کنید و ورودی تکراری نسازید:

```dotenv
LLM_ENABLED=true
LLM_PROVIDER=gemini
GEMINI_API_KEY=YOUR_KEY
GEMINI_MODEL=YOUR_AVAILABLE_MODEL_ID
OUTREACH_ENABLED=false
```

`GEMINI_MODEL` باید شناسهٔ دقیق مدلی باشد که در حساب شما در دسترس است و JSON در GenerateContent را پشتیبانی می‌کند. پیش‌فرض فعلی کد `gemini-2.5-flash` است؛ در دسترس بودن آن را در حساب ارائه‌دهنده بررسی کنید. برای این مسیر `LLM_API_KEY` و `LLM_MODEL` استفاده نمی‌شوند.

### API سازگار با OpenAI

```dotenv
LLM_ENABLED=true
LLM_PROVIDER=openai_compatible
LLM_BASE_URL=https://YOUR_PROVIDER_HOST/v1
LLM_MODEL=YOUR_MODEL_ID
LLM_API_KEY=YOUR_KEY
OUTREACH_ENABLED=false
```

آداپتور فعلی به انتهای base URL مسیر `/chat/completions` اضافه می‌کند و درخواست غیرجریانی با `response_format: {"type":"json_object"}` می‌فرستد. ارائه‌دهنده و مدل باید این قرارداد را پشتیبانی کنند. مسیر کامل `chat/completions` را در `LLM_BASE_URL` ننویسید. مقدار پیش‌فرض `http://llm-mock:8091/v1` فقط آزمایشی است؛ برای سرویس واقعی تغییرش دهید.

## ۲. اعمال تنظیمات

از ریشهٔ پروژه اجرا کنید:

```bash
cd /home/mehdi/Project/leela/persop
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml config --quiet
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml up -d --no-deps backend-api telegram-gateway message-worker
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml ps
```

این سرویس‌ها تنظیمات مشترک دارند؛ Compose با تغییر محیط، آن‌ها را دوباره ایجاد می‌کند. کلید ذخیرهٔ نشست تلگرام را تغییر ندهید. تغییر کلید LLM به ورود دوبارهٔ تلگرام نیاز ندارد.

برای بررسی بدون نمایش کلید:

```bash
rtk proxy docker compose -p perso-local --env-file .env.local -f compose.yaml exec -T message-worker sh -c 'printf "enabled=%s provider=%s\n" "$LLM_ENABLED" "$LLM_PROVIDER"; if [ "$LLM_PROVIDER" = gemini ]; then test -n "$GEMINI_API_KEY"; else test -n "$LLM_API_KEY"; fi && echo key=set'
```

### DNS و IPv4 اختصاصی LLM

برای سرویس‌های داخلی یا DNS متفاوت از سیستم، این دو مقدار را در `.env.local` تنظیم کنید:

```dotenv
LLM_DNS_SERVER=192.168.1.1
LLM_FORCE_IPV4=true
```

این تنظیم‌ها فقط روی کلاینت HTTP ارائه‌دهندهٔ LLM، در مسیر Gemini و API سازگار، اثر دارند. DNS سیستم، تنظیم شبکهٔ داکر، تلگرام و دیتابیس تغییر نمی‌کند. مقدار DNS می‌تواند IPv4 یا `IPv4:port` باشد؛ پورت پیش‌فرض ۵۳ است. hostname سرویس در URL باقی می‌ماند و گواهی TLS همچنان با همان hostname بررسی می‌شود؛ جایگزین‌کردن URL با IP لازم نیست.

پس از تغییر، نسخهٔ دارای این قابلیت را بسازید و API و worker را دوباره اجرا کنید:

```bash
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml up -d --build --no-deps backend-api message-worker
```

در شبکه‌هایی با DNS داخلی، `NXDOMAIN` از DNS عمومی لزوماً به معنی خراب‌بودن دامنه نیست. پاسخ DNS داخلی منتخب و دسترسی HTTPS به مقصد نیز باید بررسی شوند. کلاینت LLM صراحتاً از پروکسی‌های محیطی عبور نمی‌کند؛ حتی اگر HTTP_PROXY یا HTTPS_PROXY برای بخش دیگری تنظیم شده باشد. پروکسی تلگرام مستقل از این مسیر است.

## ۳. مجوز همان منبع

فعال‌بودن LLM به‌تنهایی کافی نیست. worker فقط پیام‌های منبع فعال با مجوز `external_llm_allowed=true` را به ارائه‌دهنده می‌فرستد. این کار متن پیام را از سیستم محلی خارج می‌کند؛ فقط منبعی را انتخاب کنید که قصد پردازش خارجی پیام‌هایش را دارید.

رابط فعلی کنترل تغییر این مجوز را ندارد. برای این نسخهٔ محلی، ابتدا شناسهٔ منابع را ببینید:

```bash
rtk proxy docker compose -p perso-local --env-file .env.local -f compose.yaml exec -T postgres psql -U perso -d perso_db -c "SELECT id,title,external_llm_allowed,is_active,ingestion_status FROM telegram_sources WHERE deleted_at IS NULL;"
```

سپس `SOURCE_UUID` را با شناسهٔ یک منبع آزمایشی خود جایگزین کنید؛ دستور فقط همان منبع را تغییر می‌دهد:

```bash
rtk proxy docker compose -p perso-local --env-file .env.local -f compose.yaml exec -T postgres psql -U perso -d perso_db -v ON_ERROR_STOP=1 -v source_id=SOURCE_UUID <<'SQL'
UPDATE telegram_sources SET external_llm_allowed=true, updated_at=NOW()
WHERE id=:'source_id'::uuid AND deleted_at IS NULL
RETURNING id,title,external_llm_allowed;
SQL
```

اگر `UPDATE 0` دیدید، شناسه تطبیق نداشته است. اگر منبع غیرفعال یا وضعیت دریافت آن غیر از `active` است، ابتدا دریافت پیام آن را از «منابع» بررسی کنید. مجوز گروه به کانال یا گروه گفت‌وگوی متصل منتقل نمی‌شود.

## ۴. آزمایش

یک پیام تازه و واضح در منبع آزمایشی فعال بفرستید؛ مثلاً «فروش کپسول ویاس، هر قوطی ۳۰ عدد، قیمت ۲۵۰۰۰۰ تومان». نام محصول را قبلاً در کاتالوگ ثبت و نشان کنید. برای حساب خریدار، دسترسی به منبع هم لازم است.

```bash
rtk docker compose -p perso-local --env-file .env.local -f compose.yaml logs --since=5m --tail=100 message-worker backend-api
```

در پنل ارائه‌دهنده، Usage را بررسی کنید تا ارسال واقعی درخواست تأیید شود. نبودن خطا به‌تنهایی اثبات فراخوانی LLM نیست؛ پردازش قطعی بدون LLM نیز کار می‌کند. در لاگ، `llm extraction failed, falling back to deterministic extraction` یعنی درخواست یا اعتبارسنجی شکست خورده و پردازش قطعی جایگزین شده است. لاگ را پیش از اشتراک‌گذاری از دادهٔ خصوصی پاک کنید.

موارد فعلی کد:

- پیام‌های بیش از ۶۰۰۰ کاراکتر وارد مسیر LLM نمی‌شوند.
- سقف رزرو درخواست در worker برابر ۳۰ درخواست در دقیقه برای فضای کار است؛ این سقف، محدودیت هزینهٔ ارائه‌دهنده نیست.
- کلید جدید فقط روی پردازش‌های بعدی اثر دارد؛ پیام‌های قبلاً پردازش‌شده خودکار دوباره استخراج نمی‌شوند.
- خطای 401/403: اعتبار و دسترسی کلید؛ 404: شناسهٔ مدل/مسیر؛ 429: سهمیه؛ timeout: دسترسی شبکهٔ کانتینر را بررسی کنید.
- موفقیت LLM لزوماً به ساخت پیشنهاد منجر نمی‌شود؛ نوع پیام، تطبیق محصول و دسترسی منبع نیز اثر دارند.

### خطای DNS

اگر لاگ `lookup ... no such host` دارد، درخواست هنوز به سرویس نرسیده است؛ تغییر مدل یا کلید راه‌حل این خطا نیست. ابتدا با نام میزبان Base URL، بدون کلید، آزمایش کنید:

```bash
rtk proxy docker compose -p perso-local --env-file .env.local -f compose.yaml exec -T message-worker nslookup YOUR_PROVIDER_HOST
```

پاسخ `NXDOMAIN` یعنی resolver آن نام را موجود نمی‌داند. یک دامنهٔ عمومی شناخته‌شده را هم به‌عنوان کنترل بررسی کنید. اگر DNS عمومی روی HTTPS نیز NXDOMAIN برمی‌گرداند، از ارائه‌دهنده، دامنهٔ فعال یا جزئیات DNS/VPN خصوصی را بگیرید. IP یا دامنهٔ جایگزین را حدس نزنید و بررسی TLS را خاموش نکنید. پس از اصلاح اتصال، یک پیام تازه برای آزمایش بفرستید؛ پیام پردازش‌شده خودکار دوباره تحلیل نمی‌شود.

## ۵. خاموش‌کردن

`LLM_ENABLED=false` را در `.env.local` قرار دهید و دستور `up -d --no-deps` بخش ۲ را تکرار کنید. برای لغو مجوز یک منبع هم دستور بخش ۳ را با `external_llm_allowed=false` اجرا کنید. هیچ‌یک داده‌ها یا نشست تلگرام را حذف نمی‌کند.

اعتبارسنجی این راهنما بر اساس `compose.yaml`، `internal/config/config.go`، آداپتورهای `internal/llm` و `internal/worker/processor.go` است. کلید واقعی نمایش یا تغییر داده نشده است. آزمون شبکه بدون کلید انجام شد؛ فراخوانی تحلیل با کلید واقعی از طرف عامل اجرا نشده است.
