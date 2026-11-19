# گزارش جمع‌بندی و تحویل کار Phase 1 + Phase 4

**تاریخ:** 2026-11-19  
**وضعیت:** تدوین معماری و برنامه‌های اجرای مرحله‌ای کامل؛ اجرای فیزیکی و اتصال عملیاتی هنوز انجام نشده و به تأییدها/مدارک مشخص وابسته است.  
**مخزن مرجع:** maedeghodsi2-ctrl/n8n-crm-project-memory

## 1. نتیجهٔ کار این مرحله

معماری مشترک Phase 1 و Phase 4 بازبینی و به چهار بستهٔ اجرایی تقسیم شد. برنامه‌ها و وابستگی‌ها به‌صورت یکپارچه ثبت شدند تا هر ایجنت از یک قرارداد استفاده کند و قواعد جداگانه و متناقض نسازد.

چهار بسته:

- **A — Business Registry / Lifecycle / M005 / M006:** هویت کسب‌وکار، چرخهٔ عمر، مرزبندی نگهداری داده، bootstrap و safe-ack.
- **B — Business Profile / Behavior Config Revision Engine:** نسخه‌بندی تغییرناپذیر Config، اعتبارسنجی، تأیید، فعال‌سازی و current pointer.
- **C — Resource Binding / Resolver / Source Sync / Qdrant:** اتصال دقیق منبع به کسب‌وکار، مجوزهای فیلد و عملیات، Source Reader و جداسازی tenant.
- **D — Money Unit / Price Evidence / Price-aware Guard:** منبع معتبر قیمت، نسخهٔ واحد پول، شواهد اپراتور، محاسبهٔ دقیق و محافظ قیمت.

قرارداد معماری مشترک که قبلاً تأیید شده بود همچنان مرجع اصلی همهٔ فازها و ایجنت‌ها است:
PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md

## 2. فایل‌های اصلی و برنامه‌های اجرا

### Package A
- Baseline: PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md
- Plan: docs/superpowers/plans/2026-11-19-business-registry-m005-m006-physical-release-plan.md

### Package B
- Baseline: PHASE1_PHASE4_BUSINESS_CONFIG_REVISION_ENGINE_CANONICAL_BASELINE_V1_2026-11-19.md
- Plan: docs/superpowers/plans/2026-11-19-business-config-revision-engine-release-plan.md

### Package C
- Baseline: PHASE1_PHASE4_RESOURCE_BINDING_REGISTRY_RESOLVER_CANONICAL_BASELINE_V1_2026-11-19.md
- Plan: docs/superpowers/plans/2026-11-19-resource-binding-resolver-source-sync-release-plan.md

### Package D
- Baseline: PHASE1_PHASE4_MONEY_UNIT_PROFILE_PRICE_EVIDENCE_AND_GUARD_CANONICAL_BASELINE_V1_2026-11-19.md
- Plan: docs/superpowers/plans/2026-11-19-money-unit-profile-price-evidence-guard-release-plan.md

### نقشه و گزارش‌های کنترل
- نقشهٔ وابستگی‌ها: PHASE1_PHASE4_IMPLEMENTATION_BASELINES_AND_GATED_EXECUTION_ROADMAP_V1_2026-11-19.md
- فهرست تصمیم‌های مالک پلتفرم: PHASE1_PHASE4_PLATFORM_OWNER_RELEASE_DECISION_PACKET_V1_2026-11-19.md
- بازبینی سازگاری بسته‌ها: PHASE1_PHASE4_CROSS_PACKAGE_STATIC_CONSISTENCY_REVIEW_2026-11-19.md

## 3. ترتیب قطعی اجرای فیزیکی

چرخهٔ وابستگی Config، منبع قیمت و Source Sync با ترتیب زیر حل شده است:

1. **A:** ثبت Business Registry و زیرساخت M005؛ سپس Lifecycle و M006 طبق وابستگی‌هایشان.
2. **B:** ساخت زیرساخت Config Engine، Schema، revision ledger و CAS با داده‌های ساختگی؛ هنوز بدون فعال‌سازی Config واقعی.
3. **C1:** ثبت Source Connection/Binding در حالت PENDING_VERIFICATION و غیرفعال؛ فقط با مجوز صریح و مسیر محدود تأیید اپراتور.
4. **D:** تأیید منبع واقعی قیمت، Money Unit Profile و Evidence؛ پیاده‌سازی Adapter و Price-aware Guard.
5. **B:** فعال‌سازی Config واقعی با Price_Currency_Unit معتبر و شواهد منطبق، از طریق expected-current CAS.
6. **C2:** فعال‌سازی Resource Resolver عادی، Source Sync و Projection در Qdrant، فقط بعد از فعال بودن Config و Binding و مجوزهای مربوط.
7. **یکپارچه‌سازی جداگانه:** Answer Core / Gateway / Customer State / Outbox؛ سپس مسیر Provider و کانال‌ها در release مستقل.

نکته‌های حفاظتی:
- Binding در حالت انتظار تأیید، مجوز خواندن برای مشتری، LLM، Sync عادی یا Qdrant ایجاد نمی‌کند.
- Registry اولیه نباید قبل از M005 رویداد عادی Lifecycle تولید کند.
- شواهد پول باید به Revision_ID و هش مستقل پروفایل واحد وصل شوند؛ سپس evidence_ref وارد Config می‌شود و در پایان Snapshot_Hash نهایی Config محاسبه می‌شود. هیچ hash دوری وجود ندارد.
- Package D هیچ Currency-only registry جداگانه‌ای اضافه نمی‌کند؛ شواهد از طریق قراردادهای Binding و Config و retention مصوب ثبت می‌شوند.

## 4. شواهد آزمون موجود و محدودیت آن‌ها

- Shared Runtime Conformance Harness: **۱۲ از ۱۲** سناریوی ساختگی موفق؛ workflow دستی، بدون I/O و غیرفعال/منتشرنشده.
- V3 intake/open-text/bias reference cases: **۳۸ از ۳۸** تصمیم ساختگی مورد انتظار.
- Money-unit: MU **۲۸/۲۸** + Guard Compatibility، CG **۱۲/۱۲** + Operator Evidence، CE **۸/۸** = مجموع **۴۸/۴۸** تصمیم ساختگی.

این اعداد فقط اثبات قواعد و سناریوهای مرجع هستند. آن‌ها تست زندهٔ Google Sheets، PostgreSQL، Qdrant، n8n integration یا Provider نیستند. در این مرحله آزمون‌های تکراری دوباره اجرا نشدند.

## 5. مشکلات و موانع باز

### دسترسی و Google Sheets
- آخرین بازخوانی Data_Dictionary/Crosswalk با خطای DNS EAI_AGAIN شکست خورده است.
- شناسهٔ ردیف و واژگان دقیق فعلی برای Source_Of_Truth و Update_Method در Price_Currency_Unit هنوز مجدداً تأیید نشده‌اند.
- تمام ۱۴۸ مجوز Read/Write در Crosswalk در آخرین وضعیت ثبت‌شده خاموش‌اند.
- هیچ مجوزی نباید از روی مقدار MAPPED استنباط شود.

### Business Registry / M005 / migration
- صادرکننده و قالب نهایی Business_ID و manifest معتبر ورود داده‌های قدیمی باید تأیید شوند.
- حالت‌های Lifecycle، قواعد GRACEFUL_DRAIN، نقش‌های درخواست‌دهنده/تأییدکننده و جزئیات bootstrap باید تصویب شوند.
- مدت نگهداری، زمان شروع شمارش، رفتار انقضا، دادهٔ قابل حفظ و Legal Hold برای هر class مشخص نشده‌اند.
- شناسهٔ نهایی migration جدید و disposition فایل قدیمی و بدون manifest به نام database/migrations/005_phase1_provider_update_poll_state.sql باید تعیین شود. فایل قدیمی نباید اجرا یا به‌جای M005/M006 استفاده شود.

### Config
- وضعیت Pilot_Business_Config.Status هنوز تعارض دارد: Crosswalk از active/draft/deprecated صحبت می‌کند، توضیح Data_Dictionary از active/suspended/expired.
- Schema دقیق هفت JSON و فهرست domain/transform/relation هنوز تصویب نشده‌اند.
- منبع و زمان cutover بین Business_Config_Master و Pilot_Business_Config باید مشخص شود؛ dual-write و fallback خودکار مجاز نیست.
- Profile_Version، Config_Version، Schema_Version و Revision_ID مستقل باقی می‌مانند.

### Source Binding / Qdrant
- مدل مالکیت منبع باید مشخص شود: فایل مستقل برای هر Business یا فایل مشترک با Business_ID معتبر در هر رکورد. Product و Services فعلی ستون Business_ID ندارند.
- نسبت‌دادن A001 به Workbook موجود هنوز تأییدشده نیست.
- هویت Google service principal، Drive ACL، Credential ثابت و مجوزهای دقیق فیلد/عملیات باید تأیید شوند.
- جداسازی tenant در کالکشن‌های عملیاتی Qdrant هنوز release نشده؛ کالکشن‌های فعلی بدون اثبات مهاجرت امن نباید تغییر کنند.

### Money Unit / Price Guard
- منبع و فیلد دقیق قیمت/انبار هنوز از طریق مسیر مجاز اپراتور تأیید نشده‌اند.
- Price_Currency_Unit در آخرین metadata snapshot، Required و Non-nullable بوده است؛ تا زمان read تازه نباید با null، متن حدسی یا placeholder دور زده شود.
- Guard فعلی که واحد را به‌صورت scalar string می‌خواند با money-unit/v1 سازگار نیست؛ Adapter و Price-aware Guard لازم‌اند.
- قواعد freshness، precision، parser و rounding باید به‌صورت دقیق تصویب شوند.

### مسیر اصلی پاسخ
موارد قبلی همچنان بازند و در این مرحله تغییر نکردند:
- fallback ثابت تومان برای A001؛
- اثبات‌نشدن مرز tenant/resource در Gateway؛
- lookup قدیمی Customer_State بر پایهٔ User_ID تنها؛
- مسیر ارسال مستقیم به‌جای Outbox پایدار.

## 6. وضعیت تغییرات واقعی

این مرحله فقط مستندسازی، بازبینی و هماهنگ‌سازی قراردادها و checkpointها بود.

تغییرات زیر انجام نشد:
- هیچ SQL، DDL، migration یا تغییر زندهٔ PostgreSQL؛
- هیچ تغییر Sheet، Data_Dictionary یا Crosswalk؛
- هیچ خواندن رکورد واقعی مشتری، انبار، محصول یا قیمت؛
- هیچ ایجاد/فعال‌سازی Credential، Source Binding یا مجوز؛
- هیچ تغییر Point/Collection در Qdrant؛
- هیچ تغییر، اجرا، انتشار یا فعال‌سازی Workflow؛
- هیچ درخواست Provider/Bale/SMS، تغییر Docker یا Deployment.

Phase 4 همچنان متوقف است. bale_crm 2 (ID 5JoiNHqrA5YFLnYS) در آخرین خواندن موفق غیرفعال و منتشرنشده بود؛ تلاش بازخوانی جدید در پایان به timeout خورد و وضعیت زندهٔ تازه تأیید نشد. در این کار هیچ تغییری روی آن انجام نشده است.

## 7. نقطهٔ ادامهٔ کار

مرجع شروع ایجنت بعدی:
1. همین گزارش؛
2. CURRENT_STATE.md؛
3. NEXT_ACTION.md؛
4. SESSION_COORDINATION.md؛
5. قرارداد معماری مشترک و بستهٔ متناظر با کاری که قرار است انجام شود.

قدم بعدی تکرار تدوین معماری نیست؛ ابتدا باید تصمیم‌های یک‌جای مالک پلتفرم در PHASE1_PHASE4_PLATFORM_OWNER_RELEASE_DECISION_PACKET_V1_2026-11-19.md و مدارک لازم فراهم شوند. سپس Package A، و بعد ترتیب B/C1/D/B-activation/C2 اجرا می‌شود.

**نتیجه:** تدوین و کنترل سازگاری معماری A/B/C/D کامل است؛ اجرای فیزیکی و اتصال عملیاتی هنوز کامل نیست و تا گذر از gateهای مشخص نباید آغاز شود.
