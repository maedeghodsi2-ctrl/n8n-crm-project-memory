# اقدام بعدی واحد

- تاریخ checkpoint: 2026-10-11
- آخرین آزمون retrieval/aggregation: **T-084 / n8n Execution 2231 — PASS**.
- شمارهٔ بعدی آزمون مستقل: **T-085**.
- فاز فعال: طراحی و پیاده‌سازی مرحله‌ای Answer System؛ طرح پایه در `ANSWER_SYSTEM_DESIGN.md` v0.1 ثبت شده است.
- Workflow هدف: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, آخرین checkpoint ثبت‌شده versionId=`3283a019-01b6-4264-b67a-12f5823058ed`, 50 nodes, inactive/unpublished. پیش از هر write این وضعیت را از n8n زنده read-back کن؛ اگر اختلاف دارد، آن را ثبت کن.
- ورودی پاسخ‌گو: قرارداد ثابت `RETRIEVAL_OUTPUT_CONTRACT.md` نسخهٔ `retrieval-aggregation/1.0.0`.
- Backup فعلی: `backups/bale_crm_2_retrieval_aggregation_v1_2026-10-11.json`.

## اقدام بعدی

**اولین گام اجرایی پاسخ‌گو را در draft و با گلوگاه‌محوری شروع کن: وضعیت زنده را بخوان، backup sanitized پیش از تغییر را تأیید/تازه کن، و فقط نود قطعی `Build Answer Context` را بعد از `Knowledge Builder` اضافه کن. هنوز Agent پاسخ‌ساز، composer یا مسیر ارسال نساز.**

- ورودی دقیق: خروجی کامل `Knowledge Builder` طبق contract v1.0.0.
- خروجی مورد انتظار: یک context کوچک و ساختاریافته که پیام اصلی، taskهای درخواستی، پاسخ‌تنظیمات کسب‌وکار، وضعیت بازیابی و فقط داده/رکوردهای دامنه‌های مرتبط را حفظ کند؛ context تاریخچه فقط وقتی وارد شود که برای ارجاع، follow-up یا شخصی‌سازی لازم است.
- معیار PASS برای T-085: یک item استاندارد بسازد؛ request، وضعیت هر دامنه، شناسه‌ها و فیلدهای موردنیاز را بدون تغییر معنایی حفظ کند؛ رکورد دامنهٔ درخواست‌نشده و diagnostics حجیم را به promptهای بعدی ندهد؛ `empty`/`error`/`missing_result`/`partial` را از هم جدا نگه دارد؛ متن پاسخ مشتری تولید نکند.
- روش سنجش context: actual token usage اگر provider نشان دهد؛ در غیر این صورت فقط character-count proxy و با همین برچسب. کیفیت اطلاعات مفید و follow-up context نباید افت کند.
- پس از PASS، همان نود و خروجی آن را read-back کن و checkpoint را به‌روز کن؛ سپس به‌صورت جداگانه اولین Answer Agent تک‌دامنه‌ای طراحی و تست شود.

## مواردی که در این فاز همچنان defer شده‌اند
- CRM Lookup بر اساس تاریخچهٔ واقعی تا آماده‌شدن دادهٔ CRM واقعی.
- `technical_specs` برای آینده.
- SQL برای قیود/ترتیب‌دهی ساختاریافته‌ای که از محدودیت‌های فعلی Qdrant فراتر می‌رود.
- انتشار workflow و ارسال واقعی Bale.

## Guardrails
- هیچ workflowای publish نشود؛ مسیر outbound متصل یا تست واقعی مشتری اجرا نشود.
- هیچ write به Google Sheets/Qdrant/CRM در گام context projection انجام نشود.
- Retrieval و aggregation دوباره از ابتدا بررسی یا ساخته نشوند؛ شواهد T-082 تا T-084 و پوشش IDs محصولات/خدمات تا وقتی شواهد متناقض نداریم معتبر بمانند.
- هر تست/تغییر در GitHub checkpoint بخورد؛ اگر ابزار خطا داد از `CURRENT_STATE.md` و این فایل ادامه بده، نه از صفر.
