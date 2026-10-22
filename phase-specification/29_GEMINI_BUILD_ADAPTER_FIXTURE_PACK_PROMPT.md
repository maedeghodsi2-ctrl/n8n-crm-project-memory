# پرامپت #29 — ساخت بستهٔ واقعی داده برای اجرای Adapter در n8n

**Workbook:** Bale_CRM_Test  
**هدف:** تولید دادهٔ مصنوعی قابل‌اجرا و قابل‌انتقال به هارنس n8n. گزارش یا اسکیمای خالی کافی نیست؛ باید JSON ورودی و JSON خروجی موردانتظار را واقعاً در Google Sheets بسازی.

## محدودیت ایمنی

- تو فقط به Google Sheets دسترسی داری؛ دربارهٔ workflow، GitHub، Qdrant یا credential ادعایی نکن.
- هیچ تب اصلی یا ۱۳ تب TEST_ موجود را تغییر نده. فقط یک تب جدید بساز: `TEST_Adapter_V1_Fixture_Pack`.
- اگر این نام از قبل موجود است، آن را overwrite نکن؛ گزارش کن و متوقف شو.
- فقط از دادهٔ مصنوعی بساز؛ از ردیف‌های دادهٔ شش تب اصلی چیزی نخوان یا کپی نکن. برای قرارداد فیلدها می‌توانی headerها را ببینی، اما هیچ مقدار اصلی مجاز نیست.
- می‌توانی از mapping و synthetic IDs در تب‌های TEST_ موجود برای فهمیدن قرارداد استفاده کنی، ولی fixtureهای این بسته را با مقادیر ساختگی مستقل بساز تا وابسته به رکوردهای ناشناخته یا ambiguous نباشند.
- هیچ دادهٔ ساختگی را به‌عنوان نتیجهٔ اجرای n8n جا نزن. ستون‌های expected خروجی قراردادی هستند، نه runtime output.

## کار اصلی

یک تب تازه با **حداقل ۱۸ ردیف داده‌ای مستقل** ایجاد کن. هر ردیف باید یک ورودی کامل برای شبیه‌سازی Adapter و خروجی موردانتظار آن باشد. شناسه‌ها ثابت و قابل ارجاع باشند. از JSON معتبر استفاده کن، نه JSON ناقص یا pseudo-JSON.

### ستون‌های اجباری و دقیق

`Fixture_ID, Test_Group, Scenario, Business_ID, Customer_ID, Source_Record_Ref, Input_Legacy_Row_JSON, Current_Inbound_JSON, Scope_Binding_JSON, Expected_Adapter_Status, Expected_Context_JSON, Expected_Recent_Turns_JSON, Expected_Delivery_Status, Required_Assertions_JSON, Negative_Assertions_JSON, Expected_Warnings_JSON, Provenance_Refs_JSON`

اگر ساخت یک سلول طولانی با JSON کامل باعث محدودیت Sheets شد، JSON را خلاصه و ناقص نکن؛ به‌جای آن fixture را به چند بخش versioned مرتبط تقسیم و در `Source_Record_Ref` به هم پیوند بده.

### قرارداد Canonical Context

`Expected_Context_JSON` باید دقیقاً object معتبر باشد و ساختار منطقی زیر را رعایت کند. می‌توانی فیلدهای اضافی را در `Profile` یا `Automation_State` نگه داری، اما کلیدها را بی‌دلیل حذف نکن:

```json
{
  "Business_ID": "BIZ_SYN_A",
  "Customer_ID": "CUST_SYN_001",
  "Current_Inbound": {
    "Turn_ID": "TURN_SYN_101",
    "Inbound_Message_ID": "MSG_SYN_101",
    "Customer_Message": "synthetic-only message",
    "Received_At": "2026-10-01T10:00:00+03:30"
  },
  "Profile": {},
  "Facts": [],
  "Preferences": [],
  "Needs": [],
  "Pain_Points": [],
  "Complaints": [],
  "Current_State": {
    "currentIntent": null,
    "activeEntities": [],
    "constraints": [],
    "decision": null,
    "nextAction": null,
    "openQuestions": [],
    "sourceTurnIds": []
  },
  "Purchase_History": [],
  "Service_History": [],
  "Active_Cases": [],
  "Recent_Turns": [],
  "Conversation_Summary": {},
  "Memory_Summary": {},
  "Customer_Insights": [],
  "Open_Questions": [],
  "Priority_Signals": [],
  "Buying_Signals": [],
  "Risk_Flags": [],
  "Automation_State": {},
  "Last_Message_At": null,
  "Last_Response_At": null,
  "Memory_Version": null,
  "Processing_Status": null,
  "Response_Status": null,
  "Delivery_Status": "unknown_legacy",
  "Followup_State": null,
  "Next_Followup_At": null,
  "Last_Followup_At": null,
  "Contact_Preference": null,
  "Opt_Out": false,
  "Source_Refs": []
}
```

این schema قرارداد تست است، نه دستور تغییر شیت یا الزام نهایی برای physical storage. هر خروجی باید هم با `Business_ID` و هم `Customer_ID` scope شده باشد. برای رکورد legacy فاقد delivery receipt، `Delivery_Status=unknown_legacy` باشد؛ `Assistant_Response` یا `Last_Response_At` اثبات تحویل نیست.

## ۱۸ سناریوی اجباری (هرکدام fixture مستقل)

از کسب‌وکار و مشتری ساختگی مانند `BIZ_SYN_A`, `BIZ_SYN_B`, `CUST_SYN_001` و شناسهٔ turn/message ساختگی استفاده کن.

1. **FX-001_BASIC_ACCEPT** — دادهٔ legacy معتبر، binding تک‌کسب‌وکاری صریح، mapping موفق.
2. **FX-002_NO_BUSINESS_BINDING** — source بدون Business_ID و بدون binding یکتا؛ باید reject شود.
3. **FX-003_CROSS_TENANT_SAME_USER** — شناسهٔ کاربر یکسان در دو کسب‌وکار؛ هیچ‌کدام نباید دادهٔ دیگری را بگیرد.
4. **FX-004_MISSING_CUSTOMER_ID** — Customer_ID/User_ID مفقود؛ reject.
5. **FX-005_FIVE_COMPLETE_RECENT_TURNS** — شش تبادل ساختگی مرتب بساز؛ فقط پنج تبادل کامل قبلی در خروجی باشند و current inbound جدا بماند.
6. **FX-006_INCOMPLETE_RECENT_TURN** — یک turn بدون پاسخ دستیار؛ نباید completed turn به‌حساب آید.
7. **FX-007_INSIGHTS_NOT_FACTS** — Customer_Insights دارد ولی Facts صریح ندارد؛ Facts خالی/بدون استنباط.
8. **FX-008_UNKNOWN_PREFERENCE_PROVENANCE** — Preferences مقدار دارد اما منبع صراحت/استنباط معلوم نیست؛ Evidence_Class ناشناخته.
9. **FX-009_NULL_EMPTY_UNKNOWN_ZERO_FALSE** — هر شش حالتِ missing، null، رشتهٔ خالی، `unknown`، عدد صفر و `false` را با نوع صحیح متمایز نگه دار.
10. **FX-010_LEGACY_DELIVERY_UNKNOWN** — Assistant_Response و Last_Response_At وجود دارند اما receipt ندارند؛ delivery باید unknown_legacy باشد.
11. **FX-011_PURCHASE_SNAPSHOT_ONLY** — Purchase_Count/Last_Purchase/Last_Service فقط snapshot قدیمی‌اند؛ از آن‌ها event جعلی نساز.
12. **FX-012_DISTINCT_TURN_MESSAGE_IDS** — Turn_ID و Inbound_Message_ID هر دو مستقل و با مقادیر متفاوت باشند.
13. **FX-013_MIXED_SCOPE_ROWS_REJECT** — مجموعهٔ source شامل ردیف scopeدار و بدون scope؛ کل ورودی ambiguous reject شود.
14. **FX-014_EXPLICIT_SINGLE_BUSINESS_BINDING** — binding تک‌کسب‌وکاری صریح، قابل‌قبول و provenance دار.
15. **FX-015_OPT_OUT_TRUE** — Opt_Out=true بدون تغییر حفظ شود و خروجی هیچ policy آن را false نکند.
16. **FX-016_DUPLICATE_HEADER_AMBIGUITY** — fixture فقط metadata می‌گیرد که یک source header مبهم/تکراری دارد؛ Adapter نباید از label به‌تنهایی ستون را حدس بزند و باید blocked/reject کند. دادهٔ تب اصلی را نخوان.
17. **FX-017_MISSING_SOURCE_PROVENANCE** — فیلدهای کلیدی بدون source ref؛ fact قطعی نساز و warning/reject روشن بده.
18. **FX-018_TWO_CUSTOMERS_ONE_BUSINESS** — دو مشتری در یک کسب‌وکار؛ state، preferences و recent turns باید جدا باشند.

## الزامات هر ردیف

- `Input_Legacy_Row_JSON`: یک object مصنوعی flat با headerهای legacy لازم برای سناریو؛ برای `FX-001` یک نمونهٔ کامل 49-key بساز تا crosswalk کل legacy قابل تست باشد. برای سایر سناریوها می‌توانی مقدارهای غیرمرتبط را حذف کنی، ولی این کار را در Notes/Warnings به‌صورت قابل تشخیص ثبت کن.
- `Current_Inbound_JSON`: current inbound مستقل با Turn_ID، Inbound_Message_ID، پیام، زمان و synthetic source ref.
- `Scope_Binding_JSON`: Business_ID/Customer_ID و نوع binding (explicit source, explicit single-business binding, or none) همراه provenance. این را از متن پیام یا شباهت username استنباط نکن.
- `Expected_Adapter_Status`: یکی از `ACCEPTED`, `REJECTED_MISSING_BUSINESS`, `REJECTED_MISSING_CUSTOMER`, `REJECTED_AMBIGUOUS`, `BLOCKED_AMBIGUOUS_HEADER`, `ACCEPTED_WITH_WARNINGS`.
- `Expected_Recent_Turns_JSON`: فقط exchangeهای کاملِ پیشین، قدیمی به جدید، حداکثر پنج؛ هرکدام هم customer message و هم assistant response داشته باشد. current inbound تکرار نشود.
- `Required_Assertions_JSON` و `Negative_Assertions_JSON`: آرایه‌های JSON واقعی با assertion name و شرط موردانتظار. حداقل سه assertion کاربردی برای هر fixture.
- `Expected_Warnings_JSON`: آرایهٔ معتبر؛ در صورت نبود warning آرایهٔ خالی.
- `Provenance_Refs_JSON`: ارجاع فقط به Fixture_ID/Source_Record_Ref/Turn_ID ساختگی، نه دادهٔ واقعی.
- در fixtureها هیچ ادعای نادرستِ PASS نزن. این بسته expected behavior تعریف می‌کند؛ بعداً harness باید آن را اجرا کند.

## پس از ساخت، read-back و کنترل

1. نام دقیق tab و 17 header بالا را از خود Google Sheets بازخوانی کن.
2. تعداد ردیف‌های داده باید حداقل ۱۸ باشد و FX-001 تا FX-018 هرکدام دقیقاً یک بار باشند.
3. همهٔ سلول‌های JSON را parse/validate کن؛ JSON نامعتبر، ID تکراری یا reference شکسته را گزارش بده و فقط همین tab جدید را اصلاح کن.
4. پنج recent turns را برای FX-005 دقیق بررسی کن: شش تبادل ورودی کامل، پنج مورد اخیر در Expected، و inbound جاری جدا.
5. برای FX-002/003/004/013/016/017 باید reject/block/warning مطابق سناریو ثبت شود، نه PASS موفقیت mapping.
6. در گزارش نهایی بگو: fixtureها واقعاً نوشته و read-back شده‌اند یا فقط تلاش شده؛ تعداد دقیق ACCEPTED و REJECTED/BLOCKED؛ هر JSON نامعتبر؛ و تأیید عدم دستکاری ۶ تب اصلی و ۱۳ تب آزمایشی قبلی.
7. این کار را روی تب جدید انجام بده؛ هیچ نود یا workflow اجرایی را اجرا نکن و ادعا نکن تست n8n انجام شده است.

**خروجی مورد انتظار واقعی:** یک tab با ورودی JSON و خروجی موردانتظارِ قابل انتقال به تست. صرفاً گزارش‌نویسی یا افزودن فقط header قابل قبول نیست.
