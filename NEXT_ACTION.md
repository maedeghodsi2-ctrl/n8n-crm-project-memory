# اقدام بعدی واحد

- تاریخ: 2026-10-11
- هدف: مرور نسخهٔ پایهٔ retrieval و طراحی برنامهٔ فاز بعد با کاربر.

## وضعیت قبلی تثبیت شد
- Relation/filter enforcement: PASS روی سه مثال پیکربندی‌شده؛ نود deterministic از relation_rules و filter allowlist استفاده می‌کند.
- Context gates برای درخواست مستقیم و follow-up کوتاه تست شدند؛ سوابق تاریخی فقط وقتی نشانه/نیاز مرتبط وجود دارد به نودهای لازم داده می‌شود.
- Product Query Builder follow-up: Execution 2212 برای «قیمتش؟» query «قیمت روغن 10W40 کاسترول برای پژو 206» ساخت و Product_ID=1004 رتبهٔ اول شد. Execution 2215 برای درخواست مستقیم 10W40 نیز Product_ID=1004 را رتبهٔ اول برگرداند و category/brand/car filters حفظ شدند.
- Product data coverage (20 IDs) و Service parity (50 IDs) قبلاً PASS بوده‌اند؛ بدون evidence از drift دوباره اجرا نشوند.
- Final live workflow version efec4d69-f164-47b9-a9f1-b6f878bbd367 است؛ 50 node، inactive/unpublished، TEMP nodes disabled و input restore شده. Final backup در backups/bale_crm_2_retrieval_baseline_final_2026-10-11.json ذخیره شده.

## اقدام بعدی واحد
به کاربر ماتریس PASS / PARTIAL / DEFERRED و محدودیت‌های باقیمانده را ارائه کن و با او فاز بعد را طراحی کن: قرارداد خروجی/aggregation شاخه‌ها و معماری Multi-Agent Answer System. فعلاً هیچ Answer Agent نساز، هیچ مسیر ارسال Bale را وصل نکن و workflow را publish نکن.

## مرزهای باقی‌مانده
- Semantic-only retrieval هنوز نتایج مشابه/نامرتبط را هم در top-10 می‌آورد؛ exact filters برای شرط‌های صریح حفظ شوند.
- Generic بودن روی domainهای آینده فقط تا حد config-driven relation examples تست شده؛ adapter/source جدید خودکار پشتیبانی‌شده فرض نشود.
- Token count واقعی در execution metadata موجود نبود؛ کاهش‌ها character-count proxy هستند.
- CRM-assisted historical resolution با دادهٔ واقعی CRM و technical_specs خارج از فاز فعلی‌اند.
