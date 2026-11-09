# Phase 4 — Owner-controlled SMS invitation, opt-in and audience routing

**Date:** 2026-11-09  
**Status:** DRAFT — owner wording is captured, but SMS.ir eligibility, sender identity, inbound capability and final SMS template rules remain unverified. No real send is authorized by this document.  
**Scope:** The first controlled message test is limited to the project owner’s own mobile number. Broader contact outreach is a later step, one small cohort at a time, after the applicable consent and provider gates are satisfied.

## 1. Owner and first test record

- Full name: محمد حسن اسماعیلی
- Preferred greeting for the owner’s test: محمد حسن (first/compound given name only; do not append the surname)
- Role: سناریونویس و استراتژیست محتوا، ارائه‌دهنده خدمات هوشمند CRM
- The owner supplied a private test mobile number in the conversation. Do not copy the number into this repository or public project documentation. Store it only in a private runtime/test sheet if required.
- The recipient’s personal mobile number is not the sender identity. The sender number must come from the approved SMS.ir line configuration; keep it as {SENDER_NUMBER} until verified.

## 2. Current Bale channel links

- Invited contacts: https://ble.ir/join/DyW4ADbWtN
- General/public audience and unknown numbers: https://ble.ir/join/W9tjE2XtRw
- Earlier link supplied before these two audience-specific links: https://ble.ir/join/7v4wYd5BpH — treat as superseded; do not use in current patterns unless the owner reconfirms it.

## 3. Message pattern drafts

Tone: natural Persian, conversational and warm. Do not add a role/title signature at the end of the initial invitation. The greeting uses exactly one preferred name form (first/compound first name OR surname OR an explicitly preferred name), not first name plus surname. The logical placeholders below are internal labels; confirm SMS.ir's exact variable syntax and limits before creating provider templates.

### P4-INVITE-KNOWN-01 — Initial invitation to a selected contact

Trigger: manual/controlled invitation to a contact selected by the owner.

> {GREETING_NAME} عزیز، بازی شروع شد!
>
> CRM هوشمند وارد فاز آزمایشی شده و دوست دارم برای همراهی با نسخه اولیه دعوتت کنم.
>
> برای دریافت خبرهای پروژه و اطلاع از دسترسی‌های زودهنگام، کلمه «قرمز» رو به شماره {SENDER_NUMBER} بفرست.
> برای لغو دریافت پیام‌ها هم کلمه «آبی» رو به همین شماره بفرست.

The invitation is not itself consent. Keep the first invitation wording the same for the cohort, with only the greeting name populated from the contact’s stored preference. This content is promotional/informational in nature; do not assume that a contact-book entry alone is enough authority to send it.

### P4-WELCOME-INVITED-01 — Welcome after «قرمز» from an invited contact

Trigger: exact inbound «قرمز» from a number that matches the invited-contact cohort and is not carrier-blocked.

> مرسی از همراهیت، {GREETING_NAME} عزیز.
>
> عضویتت توی فهرست اطلاع‌رسانی نسخه آزمایشی CRM ثبت شد.
>
> از این به بعد خبرهای مربوط به پروژه CRM برات ارسال می‌شه. توی کانال بله هم می‌تونی از دسترسی‌های زودهنگام به ابزارهای هوشمند دیگه‌م باخبر بشی و زودتر از بقیه امتحانشون کنی.
>
> کانال بله مخصوص همراه‌های دعوت‌شده:
> https://ble.ir/join/DyW4ADbWtN
>
> برای لغو دریافت پیام‌ها، کلمه «آبی» رو به شماره {SENDER_NUMBER} بفرست.

### P4-OPTOUT-01 — Confirmation after «آبی»

Trigger: inbound «آبی» from an active CRM subscriber.

> {GREETING_NAME} عزیز، درخواست لغو دریافت پیام‌های CRM ثبت شد و از این به بعد پیام‌های اطلاع‌رسانی و دعوت‌های آزمایشی برات ارسال نمی‌شه.
>
> فقط حواست باشه این دعوت فقط یک‌بار برات ارسال می‌شه و تا مدت نامشخصی دعوت‌نامه‌ی جدیدی نمی‌فرستم. اگه بعداً خودت خواستی دوباره پیام‌ها رو دریافت کنی، کلمه «قرمز» رو به همین شماره بفرست.

The CRM unsubscribe takes effect immediately. Never ask the person to send «آبی» a second time. The re-subscribe instruction applies only to this CRM’s internal opt-out state and cannot override a carrier/provider-level block such as an operator unsubscribe.

### P4-PUBLIC-UNKNOWN-01 — Public-information reply for an unknown number

Trigger: a request for project information or «قرمز» from a number that is not present in the invited-contact list.

> سلام! نسخه اولیه CRM هوشمند در حال آزمایشه. اگه دوست داری خبرها و اطلاع‌رسانی‌های پروژه رو دنبال کنی، به کانال عمومی ما توی بله بپیوند:
> https://ble.ir/join/W9tjE2XtRw
>
> فعلاً خبرهای عمومی و زمان دسترسی نسخه‌های بعدی از همین کانال اعلام می‌شه.

This branch only directs the unknown person to the public Bale channel. It does not add the number to the invited-contact list, create CRM SMS consent, or start a campaign.

### P4-REACTIVATE-01 — Welcome after a new «قرمز» following internal opt-out

Trigger: a person previously opted out with the CRM keyword «آبی» explicitly sends «قرمز» again, and there is no unresolved carrier/provider block.

> خوش برگشتی، {GREETING_NAME} عزیز! عضویتت در فهرست اطلاع‌رسانی CRM دوباره فعال شد.
>
> از این به بعد خبرهای پروژه و دعوت‌های آزمایشی برات ارسال می‌شه.
> برای لغو دریافت پیام‌ها، کلمه «آبی» رو به شماره {SENDER_NUMBER} بفرست.

Do not send this when an operator-level opt-out or status is unknown. The carrier/provider path must be checked first.

## 4. Audience routing and consent state

1. **Invited-contact cohort:** an outbound invitation is recorded as invited_pending_consent; it is not proof of consent.
2. **«قرمز» from an invited contact:** record source, inbound text, received time and provider evidence; set CRM consent to granted; send the invited-contact welcome template once.
3. **Repeated «قرمز»:** idempotent. Do not create duplicate consent events or resend welcome each time; an already-subscribed acknowledgment may be considered separately.
4. **«آبی» from an active subscriber:** immediately set internal CRM consent to revoked, suppress future non-essential CRM messages, then send only the opt-out acknowledgment.
5. **Later «قرمز» after internal «آبی»:** allow reactivation only if no carrier/provider suppression exists; use the reactivation pattern once.
6. **Unknown number sends «قرمز» or asks for project information:** route to the public reply with the W9tjE2XtRw link; do not enroll the number in CRM SMS messaging.
7. **Unknown unrelated text:** no promotional response by default; avoid reply loops. A public-information response may be used only when the inbound message indicates an information request.
8. **Operator/provider stop command (11 / لغو ۱۱):** enforce it independently of the CRM keyword; do not let a later CRM «قرمز» silently override the provider-level block.
9. **12:** do not treat it as CRM consent. It is an operator/provider reactivation mechanism for certain service-information SMS flows; the CRM still requires its own explicit «قرمز» opt-in.
10. **Unknown number throttle:** at most one public auto-reply within a configurable cooldown (suggested initial default: 24 hours), to prevent automated reply loops. The cooldown value is a design default, not a provider limit.

## 5. Contact-personalization model

Keep the first invitation identical for the cohort except for the greeting name. Personalize subsequent messages only using relevant, supported facts.

Recommended contact fields:
- Full_Name, First_Name, Compound_First_Name, Surname
- Greeting_Name, Greeting_Mode (first_name, surname, preferred_name, no_name; use full name only when specifically preferred)
- Tone_Preference, Preferred_Language, Preferred_Channel
- Role, Industry, Organization (where supplied and relevant)
- Interest_Tags, Need_Tags, Relevant_Tools, Relevant_Offers
- Audience_Segment (e.g. invited contact, public/unknown, CRM interest, creator, business owner; editable and non-sensitive)
- Consent_Per_Channel, Consent_Source, Consent_At, Revoked_At, Optout_Type
- Data_Source, Evidence, Last_Verified_At, Interaction_History

Rules:
- Store the full name for identity matching, but render one chosen greeting form only. Do not concatenate first name and surname by default.
- Keep SMS consent separate from joining a Bale channel; joining a channel is not permission for SMS.
- Record the source and date of personalization facts. Distinguish declared facts from assumptions; do not treat inferred needs as verified.
- Do not infer or store sensitive personal attributes. Only collect data useful to the relationship and the user’s stated CRM purpose.
- Use interest/need tags to decide whether a later tool, service or message is relevant; do not send every offer to every contact.
- Respect tone preference and message frequency, and keep a global suppression check immediately before each send.

## 6. SMS.ir and compliance gates

- A public SMS.ir .NET SDK repository shows VerifySendAsync(mobile, templateId, parameters), Bulk with a line number and free-form message text, and APIs for latest/live/archived received messages and send reports. This establishes that public SDK wrappers exist; it does not prove that the owner’s account has inbound access enabled or that this campaign is allowed on the returned line.
- The SDK sample's receive model visibly includes mobile, receiving line number, message text and received time. A stable unique inbound identifier is not evident from the README example and must be checked before implementing safe deduplication.
- A report quoting a CRA consumer-protection representative says prior permission is required for bulk informational/advertising SMS, and service-information senders on service numbers must include the prescribed «لغو ۱۱» mechanism; 11 stops and 12 can re-enable service-information SMS at that sender. These provider/operator rules are separate from the custom CRM keywords «قرمز» and «آبی».
- The proposed invitations and early-access channel information are promotional/informational in substance. Do not relabel the use case as transactional/service solely to fit a Verify or service-line route.
- Still to confirm with SMS.ir: permissible message class and line type; written approval for these patterns and Bale links; Verify/template route and sender binding; exact approved opt-out footer for the applicable class; inbound receive eligibility and API scopes; unique receive/dedup fields; SMS segment/length calculation; report/delivery semantics.
- Do not use Production Bulk/LikeToLike or any other POST/send until all applicable gates are closed and the owner separately authorizes the first send.
- Do not claim delivered based only on API acceptance or a MessageID; use a verified provider delivery report.

## 7. Implementation plan

1. Owner approves or edits the drafts in the private workbook.
2. Confirm the SMS.ir constraints and account-specific permissions.
3. Register separate approved templates and parameter schemas; keep unresolved records disabled and unverified in Phase4_Message_Template_Registry.
4. Connect the inbound receiver to the invited-contact/public-number router only after receive API and dedup semantics are verified.
5. Run synthetic tests for invited red, duplicate red, blue immediate suppression, red reactivation after internal opt-out, carrier STOP protection, and unknown-number public routing.
6. First real send, if later approved, is one owner-only controlled test to the private owner number. Keep the parent workflow inactive until separately authorized.
7. Add other contacts gradually only after the owner supplies their names, relevant context and appropriate consent basis.

**Safety invariant:** Current workflows remain inactive; no real message is sent; the private owner mobile number is not stored in this repository.
