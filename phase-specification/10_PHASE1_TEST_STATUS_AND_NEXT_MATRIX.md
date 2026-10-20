# ماتریس وضعیت آزمون Phase 1 و قدم بعدی

**وضعیت:** DRAFT — بازبینی اسنادی از TEST_INDEX و ANSWER_SYSTEM_COMPLETION_ROADMAP در 2026-10-20.  
**هدف:** مشخص‌کردن آنچه قبلاً تست شده، آنچه فقط به‌صورت محدود PASS شده، آنچه هنوز باز است و آنچه به دلیل نبود مسیر ایزوله مسدود است.  
**قاعده:** PASS_SCOPED فقط برای سناریوی مشخص است؛ به معنی پوشش کل هدف یا آمادگی Production نیست.

## 1. جمع‌بندی وضعیت

| گروه | موضوع | وضعیت فعلی | نتیجه |
|---|---|---|---|
| A / Gate 10 | صحت فیلد، موجودی/Availability، ادعاهای بدون پشتوانه، ترکیب قیمت/واحد/مدت | PARTIAL | T-382 تا T-386 چند حالت مهم را پوشش داده‌اند؛ A1/A2 را از نو اجرا نکن مگر بررسی artifact نشان دهد تفاوت مؤثری دارند. A3/A4 و باقیماندهٔ دقیق A5 نیازمند تطبیق شواهد‌اند. |
| B / R-278 | قرارداد adapter و عمومی‌بودن domain | PARTIAL / BLOCKED برای منبع واقعی | T-387 پنج کنترل قراردادی synthetic را PASS_SCOPED کرده؛ این‌ها منبع واقعی غیر Product/Service را جایگزین نمی‌کنند. R-278 هنوز BLOCKED است. |
| C | حافظه، Recent_Turns، ترجیحات و state rollover | PARTIAL | T-388 ساختار 5/10 را تست کرد؛ T-390 یک نمونهٔ رفع ارجاع و کنترل clarification را بررسی کرد. به‌روزرسانی واقعی حافظه/state پس از تحویل هنوز end-to-end اثبات نشده است. |
| D | بودجهٔ توکن، projection و کیفیت پاسخ | PARTIAL | T-279 مصرف prompt واقعی و کیفیت را در یک fixture مقایسه کرد؛ T-389/T-390 usage مدل را ثبت کردند. بودجه و latency کل workflow و fallbackها هنوز کامل نیست. |
| E / R-276 | caller output: success/empty/error/transport | BLOCKED | مسیر اجرای امن برای mock کردن خروجی Execute Workflow callerها مشخص نشده است. Callerهایی که HTTP gateway دارند اجرا نشوند تا boundary امن موجود باشد. |
| F | regression یکپارچه و release gates | NOT_READY | به پیش‌نیازهای B–E وابسته است؛ اجرای مسیر یکپارچه از parent زنده ممنوع است. |

## 2. Crosswalk دقیق سناریوهای قبلی

وضعیت‌ها در این جدول از اسناد پروژه خوانده شده‌اند، نه از یک اجرای تازهٔ n8n در این مرحله.

### Group A — Gate 10
| Case | وضعیت | مدرک/اقدام |
|---|---|---|
| A1/A2: Availability مفقود در برابر موجود | REVIEW_EXISTING_EVIDENCE | T-382–T-386 انواع مهم row-level، متن مثبت/منفی و phrasing جایگزین را پوشش داده‌اند؛ فقط اگر acceptance دقیق یکسان پوشش ندارد تست جدید ساخته شود. |
| A3: ادعای رزرو/booking بدون فیلد معتبر | OPEN | کنترل منفی مستقل و شواهد field-level لازم است. |
| A4: قابلیت رزرو صریح در منبع | OPEN | کنترل مثبتِ متقارن با A3 لازم است، در صورت قرارگرفتن booking در scope پاسخ. |
| A5: ترکیب price/currency/inventory/duration با فیلدهای مفقود | PARTIAL | T-332/T-334–T-339 و تست‌های بعدی چند ترکیب را پوشش داده‌اند؛ فقط ترکیب‌های واقعاً جدید با assertion جدا ثبت شوند. |

### Group B — R-278 / retrieval adapter
| Case | وضعیت | مدرک/اقدام |
|---|---|---|
| B1: domain مجاز و source واقعی درست | BLOCKED_ON_APPROVED_SOURCE | منبع غیر Product/Service و schema تأییدشده لازم است. |
| B2: domain پشتیبانی‌نشده fail-closed | PASS_SCOPED | T-387، synthetic contract harness. |
| B3: alias/filter ناشناخته بدون broadening خاموش | OPEN | پذیرش قرارداد و کنترل دقیق لازم است. |
| B4: exact ID از منبع غیر Product/Service | BLOCKED_ON_APPROVED_SOURCE | قرارداد تنها کافی نیست. |
| B5: relation mapping، field، ID و unit صحیح | BLOCKED_ON_APPROVED_SOURCE | منبع و schema واقعی لازم است. |
| B6: empty معتبر از error جدا | PASS_SCOPED | T-387، synthetic empty control. |
| B7: source/transport error از empty جدا | PASS_SCOPED | T-387، synthetic failure control. |
| B8: رکورد ناقص، factهای موجود حفظ و missingها unresolved | OPEN | تست field-level لازم است. |
| B9: رقم لاتین/فارسی/عربی در ID و کنترل near-match | KNOWN_ACTIVE_GAP | T-306/T-317/T-318 تشخیص fail در نسخهٔ active ثبت کرده‌اند؛ نسخهٔ draft/manual جای active را نمی‌گیرد و draft ناهمسان نباید منتشر شود. |
| B10: mode صریح و عدم ورود به indexing | PARTIAL | T-387 rejection برای mode=index را بررسی کرده؛ نبود mode/invalid mode و مسیر واقعی active باید جداگانه، فقط ایزوله، ارزیابی شوند. |

### Group C — حافظه و context
| Case | وضعیت | مدرک/اقدام |
|---|---|---|
| C1: 5 تبادل کامل، ترتیب صحیح، پیام فعلی جدا | PASS_SCOPED | T-388، synthetic structural harness. |
| C2: 10 تبادل و مرز truncation | PASS_SCOPED | T-388، synthetic structural harness؛ 10 پیش‌فرض همهٔ Agentها نیست. |
| C3: حل ارجاع وقتی مرجع واضح و داخل window است | PASS_SCOPED | T-390، Groq actual LLM، یک سناریوی مقایسهٔ خدمات. |
| C4: ambiguity/out-of-window منجر به clarification | PASS_SCOPED | T-390، کنترل امن؛ پوشش کامل زبان طبیعی اثبات نشده است. |
| C5: fact/preference پایدار پس از delivery و با provenance | OPEN | نیازمند قرارداد update/persistence و synthetic test. |
| C6: inferred preference به fact صریح تبدیل نشود | OPEN | fixture inference-vs-explicit لازم است. |
| C7: preference قدیمی/متناقض supersede یا stale شود | OPEN | fixture تعارض زمانی و provenance لازم است. |
| C8: جداسازی customer/business history | OPEN | آزمون دو مشتری و دو Business_ID لازم است. |
| C9: history empty در برابر history retrieval error | OPEN | دو کنترل جدا لازم است. |
| C10: پیام فعلی نیت قدیمی را override کند؛ opt-out hard constraint بماند | OPEN | fixture ترکیبی لازم است. |
| C11: Conversation_Summary/Current_State پس از پاسخ موفق roll forward شود | NEXT_PRIORITY | T-389 نشان داد summary کهنه می‌تواند گزینه‌های مهم را از دست بدهد؛ این شکاف اثر زیادی بر دقت ادامهٔ گفتگو دارد. |
| C12: persistence به delivery acknowledgment وابسته باشد | OPEN | mock delivery confirmed/failed/unknown همراه persistence retry لازم است. |

### Group D — context/token/quality
| Case | وضعیت | مدرک/اقدام |
|---|---|---|
| D1: actual provider token usage، نه character count | PARTIAL | T-279 و T-389/T-390 دادهٔ usage واقعی برای فراخوانی‌های مشخص دارند؛ coverage همهٔ Agentها/کل turn کامل نیست. |
| D2: context کوچک داخل بودجه | OPEN | حداقل/سقف provider و خروجی مشخص شود. |
| D3: تاریخچهٔ بلند compact شود و پیام فعلی حفظ شود | PARTIAL/OPEN | T-388 فقط اندازه/ساختار را بررسی کرد؛ compact-by-relevance با کیفیت پاسخ کامل اثبات نشده است. |
| D4: تاریخچهٔ نامرتبط حذف شود | OPEN | fixture با distractors لازم است. |
| D5: fact مهم بعد از compaction همراه provenance بماند | OPEN | fixture compaction و source refs لازم است. |
| D6: reserve کردن output tokens و safe degradation نزدیک سقف | OPEN | آزمون near-budget لازم است. |
| D7: quota/rate limit/timeout fallback امن | PARTIAL/OPEN | ثبت rate-limit در T-389 نشان‌دهندهٔ وجود ریسک است، نه PASS fallback امن end-to-end. |
| D8: baseline در برابر optimization با کیفیت و token/latency/cost | PARTIAL | T-279 یک fixture کنترل‌شده را پوشش می‌دهد؛ latency/cost سراسری و چند-domain ثابت نشده است. |

### Group E — caller errors
E1–E5 همه **BLOCKED_ON_SAFE_CALLER_ISOLATION** هستند. R-276 برای اجرای واقعی callerهای parent با توجه به HTTP gateway کودک‌ها و نبود پشتیبانی mock امن هنوز PARTIAL است. هیچ caller parent را برای پیشبرد این گروه اجرا نکن؛ ابتدا harness والد جداگانه با child stub و no I/O لازم است، اگر ابزار اجازه دهد.

### Group F — integration
F1–F6 همگی منتظر آمادگی fixture و مسیر ایزولهٔ مشترک هستند. این‌ها نباید به‌صورت main workflow run یا با callerهای زنده تست شوند. ترتیب پیشنهادی: ابتدا C5/C11 state rollover، بعد C12 delivery-gated persistence، سپس group-level regressions با mockها، و در نهایت F cases.

## 3. پیشنهاد قدم بعد: T-391 design-first برای Conversation State Rollover

**چرا این مورد بعدی است؟** T-389 actual LLM probe نشان داد context خام بزرگ‌تر به‌تنهایی تضمین نمی‌کند مقایسه/ترجیح قدیمی به Agent برسد؛ خلاصه و Current_State باید تازه بمانند. تست نزدیک‌ترین ارزش را دارد که بررسی کند پس از یک جواب موفق، موضوع فعال، گزینه‌های مطرح، ترجیح صریح و سؤال باز درست در summary/state جاری منعکس می‌شوند و مورد حل‌شده باقی نمی‌ماند.

### فرضیه
اگر یک turn مصنوعی با پاسخ موفق ثبت شود، Conversation_Summary و Current_State بعدی باید اطلاعات ضروری همان turn را اضافه کنند، فکت حل‌شده را از pending state خارج کنند، factهای قبلی غیرمتعارض را نگه دارند و provenance/Turn_ID را از دست ندهند. Retry همان inbound نباید turn/fact تکراری بسازد.

### پیش‌شرط و روش
1. ابتدا فقط workflow/harnessهای موجود و artifactهای پذیرفته‌شده را read-only پیدا کن؛ workflow اصلی و parent caller اجرا نشوند.
2. از fixture مصنوعی و بدون Sheets/CRM/Qdrant/network writes استفاده کن.
3. قبل از تست، ورودی، خروجی، expected assertions، test ID، نسخه و cleanup را در NEXT_ACTION/TEST_INDEX طبق پروتکل پروژه ثبت کن.
4. اگر workflow جداگانهٔ no-I/O یا مسیر mock موجود نیست، فقط harness طرح/کپی جداگانه پیشنهاد شود؛ از روی main یا workflow Phase 2 واقعی اجرا نکن.
5. assertions حداقل: topic/current entities accurate؛ explicit preference with source retained؛ resolved question removed from open list؛ unrelated old fact retained; duplicate retry is idempotent; no status marked delivered unless fixture acknowledgement says confirmed.
6. پس از هر تست باید workflow وضعیت inactive/unpublished، graph/version و نبودن nodeهای I/O بررسی شوند. اگر این شرایط از طریق ابزار قابل اثبات نیستند، تست اجرا نشود و blocker ثبت شود.

**نکته:** هنوز هیچ T-391 اجرا نشده است؛ این یک پیشنهاد طراحی برای قدم بعدی است. شماره فقط پس از تطبیق با TEST_INDEX و آماده‌سازی پیش‌شرط امن ثبت می‌شود.

## 4. محدودیت‌های باقی‌ماندهٔ پروژه

- R-276: PARTIAL — safe parent caller mock/isolation.
- R-278: BLOCKED — approved non-Product/Service source/schema for end-to-end adapter.
- Answer System Gate 10 / AS-10: PARTIAL — exact residuals require accepted-artifact crosswalk.
- AS-12: PARTIAL — context/token performance and integrated behavior not complete.
- DATA-001: PARTIAL — Gemini didn't inspect all sheet rows.
- Product Indexer active Persian/Arabic-Indic exact ID normalization remains a known active-version gap; the divergent draft remains unpublished.
- No production-readiness claim.

## 5. References
- ANSWER_SYSTEM_COMPLETION_ROADMAP.md — detailed remaining 46-slot inventory.
- TEST_INDEX.md — canonical T-number and execution evidence.
- CURRENT_STATE.md — last checkpoint and test artifacts.
- NEXT_ACTION.md — next bounded safe step.


## 6. بازبینی گراف زنده — تغییر اولویت قدم بعدی

بازخوانی ساختار زندهٔ سه draft workflow نشان داد:
- Phase 1 main graph فعلاً path قابل مشاهدهٔ write/update دادهٔ ضروری و sender ندارد.
- Phase 2 history record و DataTable upsert به مسیر تحلیل متصل نیستند و main Phase 2 را صدا نمی‌زند.
- Phase 4 queue/safety DataTable branches دارد اما sender node در inventory دیده نشد؛ اجرای کلی می‌تواند queue را تغییر دهد.

بنابراین پیش از اجرای یک تست صرفاً مربوط به summary rollover، ابتدا **قرارداد persistence و harness no-I/O** باید طراحی شوند تا C5/C11/C12 به‌صورت منسجم در یک fixture بررسی شوند. T-391 هنوز اجرا نشده. مرجع کامل گراف: [11_LIVE_WORKFLOW_READONLY_AUDIT_2026-10-20.md](11_LIVE_WORKFLOW_READONLY_AUDIT_2026-10-20.md).


## 7. قرارداد داده پیش از T-391

با توجه به شکاف واقعی در گراف اصلی، تست بعدی نباید صرفاً prompt یا LLM دیگری را صدا بزند. ابتدا قرارداد و fixture DATA-004/DATA-005 در [12_DATA_PERSISTENCE_CONTRACT_DRAFT.md](12_DATA_PERSISTENCE_CONTRACT_DRAFT.md) باید به‌عنوان ورودی harness آماده شوند؛ سپس یک test ID مجاز برای synthetic no-I/O state rollover و delivery outcomes اختصاص یابد. T-391 هنوز اجرا نشده و شماره باید پیش از شروع با TEST_INDEX هماهنگ شود.
