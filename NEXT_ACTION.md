# اقدام بعدی واحد

- تاریخ checkpoint: 2026-10-11
- آخرین آزمون retrieval/aggregation: **T-084 / n8n Execution 2231 — PASS**.
- شمارهٔ بعدی آزمون مستقل: **T-085**.
- فاز فعال: طراحی و پیاده‌سازی مرحله‌ای Answer System؛ طرح پایه در `ANSWER_SYSTEM_DESIGN.md` v0.1 ثبت شده است.
- Workflow هدف: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, آخرین checkpoint ثبت‌شده versionId=`3283a019-01b6-4264-b67a-12f5823058ed`, 50 nodes, inactive/unpublished. پیش از هر write این وضعیت را از n8n زنده read-back کن؛ اگر اختلاف دارد، آن را ثبت کن.
- ورودی پاسخ‌گو: قرارداد ثابت `RETRIEVAL_OUTPUT_CONTRACT.md` نسخهٔ `retrieval-aggregation/1.0.0`.
- Backup فعلی: `backups/bale_crm_2_retrieval_aggregation_v1_2026-10-11.json`.


# اقدام بعدی — منتظر Credentialهای Groq

- Workflow: `bale_crm 2`, ID=`5JoiNHqrA5YFLnYS`, آخرین versionId=`40169ac5-1944-4d4c-8f02-ddc4f1e9da02`، 71 نود، inactive/unpublished.
- ورودی Answer System: قرارداد ثابت `retrieval-aggregation/1.0.0`.
- Snapshot پیش از تغییر: `backups/bale_crm_2_retrieval_aggregation_v1_2026-10-11.json`.
- Snapshot اسکلت جدید: `backups/bale_crm_2_answer_agents_scaffold_2026-10-11.json`.

## اقدام بعدی واحد

**کاربر ابتدا برای ۶ نود مدل Groq، Credentialهای موردنظر را از طریق n8n Credentials تنظیم می‌کند.** هیچ API key یا secret را در چت paste نکند. نودها الان نام‌گذاری و به Agent مناسب وصل هستند، اما Credential ندارند و هیچ تست مدلی اجرا نشده است.

مدل‌های ثبت‌شده:
- `Groq - Customer State [GPT-OSS-20B]`
- `Groq - CRM Questions [Qwen-27B]`
- `Groq - Product Evidence [GPT-OSS-120B]`
- `Groq - Service Evidence [GPT-OSS-20B]`
- `Groq - Response Strategy [Qwen-27B]`
- `Groq - Response Writer [GPT-OSS-120B]`

**مهم:** API keyهای متفاوت در همان سازمان Groq، به‌خودی‌خود سهمیه TPM سازمان را چند برابر نمی‌کنند. پیش از ساخت تعداد زیادی key، صفحهٔ Limits حساب را بررسی کن؛ keyهای جدا برای تفکیک دسترسی/ردیابی مفیدند، اما ظرفیت سازمانی را افزایش نمی‌دهند. منابع: https://console.groq.com/docs/rate-limits و https://console.groq.com/docs/projects.

پس از آماده‌شدن Credentialها:
1. فقط اتصال و در دسترس بودن مدل‌ها را تأیید کن.
2. یک تست کنترل‌شده از مسیر draft انجام بده و ورودی/خروجی هر Agent، مصرف/تعداد نویسه (به‌عنوان proxy، اگر توکن واقعی گزارش نشود)، latency و خطاها را ثبت کن.
3. سپس قرارداد و رفتار CRM Question Prioritizer و خروجی Response Guard را بررسی کن.
4. بعد از PASS، طراحی نوشتن به Google Sheets را با ساختار واقعی شیت تطبیق بده. هنوز writeback پیاده‌سازی نشده است.

## Guardrails
- Workflow inactive و unpublished بماند.
- هیچ مسیر Send/Bale به پاسخ‌گو وصل نشود؛ هیچ پیام واقعی ارسال نشود.
- هیچ write به Sheets/Qdrant/CRM تا یک تست مستقل و محدوده‌دار تأیید نشده است.
- Survey و proactive Follow-up/Lifecycle Messaging خارج از فاز فعلی‌اند.
- T-085 هنوز اجرا نشده؛ scaffold validation به‌تنهایی یک runtime acceptance test نیست.
