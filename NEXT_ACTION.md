# قدم بعدی واحد

آخرین به‌روزرسانی: 2026-10-10

## وضعیت تأییدشده
- توپولوژی زنده Product Lookup خوانده شد؛ Workflow ID: `Sos2bwKzNFh1Bnoq`.
- چهار نود و اتصال خطی تأیید شدند:
  `When Executed by Another Workflow → Prepare Product Search → HTTP Product Search Gateway → Parse Product Results`.
- تناقض nodeCount حل شد: تعداد زنده چهار نود است؛ عدد سه در سابقه قبلی اشتباه بود.
- Execution 1888 و 1883 موفق بودند؛ برای فیلتر `brand=کاسترول` سه محصول برگشت و Brand هر سه نتیجه کاسترول بود.
- گزارش کامل snapshot در `SESSION_LOG.md` ثبت شده است؛ `PROJECT_MASTER.md` نیز به‌روز شده.

## قدم بعدی پروژه n8n
**یک تست کنترل‌شده برای فیلترهای ساختاریافته در Service Search انجام بده؛ فعلاً هیچ workflow/configurationای را تغییر نده.**

Workflowهای درگیر:
- Product Indexer (gateway گیرنده): `HWl3w4iMas70Owsq`
- Service Lookup (wrapper): `gONgzHHGqdCHDDge`

### تست
ابزار اجرای مستقیم Service Lookup آن را رد کرد چون trigger از نوع Execute Workflow Trigger است. قدم بعدی، ابتدا مسیر واقعی caller را بخوان؛ اگر trigger آزمایشی موجود در `bale_crm 2` امن است و به ارسال پیام مشتری/نوشتن داده وصل نیست، از همان caller سرویس را اجرا کن. اگر side effect احتمالی دارد، gateway واقعی `/webhook/service-search` را با درخواست POST آزمایش کن. اجرای Code node به‌تنهایی و pin/mock data قابل قبول نیست. ورودی نمونه:

```json
{
  "query": "تعویض روغن موتور پژو 206 با مشخصات 10W40",
  "filters": {
    "category": "تعویض و سرویس",
    "car": "پژو 206",
    "related_product": "روغن موتور",
    "specification": "10W40"
  },
  "user_id": "service-filter-regression-20261010",
  "lookup_type": "service_search"
}
```

### معیار قبولی
- خروجی نهایی `services` آرایه باشد.
- تمام نتایج باید با مقادیر exact فیلترهای category، car، related_product و specification مطابقت کنند.
- برای داده فعلی انتظار می‌رود مورد `Service_ID=2002` برگردد؛ مورد 2001 با Specification=5W30 نباید برگردد.
- ثبت کن آیا همهٔ مراحل واقعی اجرا شدند؛ صرف `status=success` کافی نیست.

### نکته امنیتی مهم
در snapshot زنده، نود `HTTP Gemini` در Product Indexer حاوی API key به صورت مقدار مستقیم در header بود. مقدارش در گزارش ذخیره نشده. کلید را در سرویس مربوطه rotate و بعد آن را به credential امن منتقل کن. تا آن زمان از کپی‌کردن یا افشای مقدار فعلی خودداری شود.
