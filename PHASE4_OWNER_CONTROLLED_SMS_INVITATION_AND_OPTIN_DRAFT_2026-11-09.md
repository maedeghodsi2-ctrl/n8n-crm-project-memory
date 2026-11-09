# Phase 4 — Owner-controlled SMS invitation and opt-in flow

**Date:** 2026-11-09  
**Status:** DRAFT — wording and provider eligibility not approved; no message may be sent from this document.  
**Scope:** First controlled test is limited to the project owner’s own mobile number. Do not use a contact list or send to other people until consent collection and SMS.ir permission are resolved.

## 1. Sender / project identity supplied by the owner

- Display/sign-off name: محمدحسن اسماعیلی
- Role description: سناریونویس و استراتژیست محتوا، ارائه‌دهنده خدمات هوشمند CRM
- The owner’s test mobile number was supplied in the conversation. It is intentionally **not copied into this repository**. Keep any full phone number in a private runtime/test record only; never place it in public project documentation or source control.
- The owner’s supplied Bale channel invitation link: https://ble.ir/join/7v4wYd5BpH

## 2. Proposed message pattern set

These are editorial drafts, not approved SMS.ir templates. `{NAME}` is a logical variable label only; do not assume this is SMS.ir’s literal placeholder syntax. The exact parameter names and body syntax must be confirmed in the SMS.ir panel/API before registration.

### P4-INVITE-01 — Invitation / request for opt-in

**Intent:** Explain the test and invite the recipient to opt in. Keep the Bale link out of this first message.

> {NAME} عزیز، بازی شروع شد!  
> CRM هوشمند وارد فاز آزمایشی شده است و از شما برای همراهی با نسخه اولیه دعوت می‌کنم.  
> برای دریافت خبرهای پروژه و دعوت‌های دسترسی زودهنگام، «قرمز» را ارسال کنید.  
> برای لغو دریافت، «آبی» را ارسال کنید.  
> محمدحسن اسماعیلی

**Important:** This invitation itself promotes an experimental CRM and early access. An opt-in request inside an unsolicited promotional SMS does not automatically establish prior consent. Do not bulk-send this to contacts merely because their numbers are in the owner’s phonebook. For anyone other than the owner’s self-test, first obtain permission through an appropriate prior interaction/channel, and confirm the provider’s permitted message class and sender-line eligibility.

### P4-WELCOME-01 — Welcome after a valid “قرمز” inbound message

**Intent:** Confirm the CRM-level subscription, explain what the person has opted into, and provide the requested channel link.

> از همراهی شما ممنونم، {NAME} عزیز.  
> عضویت شما در فهرست اطلاع‌رسانی نسخه آزمایشی CRM ثبت شد.  
> از این پس، خبرهای مرتبط با پروژه و دعوت‌های دسترسی زودهنگام به سایر ابزارهای هوشمند من را دریافت خواهید کرد.  
> کانال بله: https://ble.ir/join/7v4wYd5BpH  
> برای لغو دریافت، «آبی» را ارسال کنید.  
> محمدحسن اسماعیلی

**Provider gate:** The link, promotional wording, and use of a Verify/pattern route are not confirmed as permitted. Obtain SMS.ir approval for this exact use case before activating the pattern. If the provider or carrier requires the service-message footer `لغو ۱۱`, include it in the exact approved form and at the required position; do not assume that the custom word «آبی» replaces it.

### P4-OPTOUT-01 — Immediate opt-out confirmation

**Intent:** Confirm that the request has been processed. This response must not contain promotions, invitations, or an attempt to persuade the recipient to stay.

> {NAME} عزیز، درخواست لغو دریافت پیام‌های CRM ثبت شد. از این پس پیام‌های اطلاع‌رسانی و دعوت‌های آزمایشی برای شما ارسال نخواهد شد.  
> محمدحسن اسماعیلی

Do **not** require the recipient to send «آبی» a second time. An unsubscribe request must immediately suppress future sends; the confirmation is only an acknowledgment.

### Optional response — Already subscribed

> {NAME} عزیز، عضویت شما در فهرست اطلاع‌رسانی نسخه آزمایشی CRM از قبل فعال است. برای لغو دریافت، «آبی» را ارسال کنید.

This response is optional and should only be sent in response to an inbound message.

## 3. Keyword and consent state machine

1. **Invitation sent:** state remains `invited_pending_consent`; this is not consent.
2. **Valid inbound «قرمز»:** record the inbound event, source, received time and provider receive identifier; set CRM consent to `granted`; send the welcome pattern once.
3. **Inbound «آبی»:** immediately set CRM consent to `revoked`, suppress all future non-essential CRM messages for this channel, and send only the opt-out confirmation.
4. **Inbound `11` / `لغو ۱۱`:** treat as an opt-out command as well, if the provider exposes it to the inbound receiver. Never ignore a carrier/provider opt-out.
5. **Inbound `12`:** do not treat this alone as CRM consent. Public CRA guidance says 12 can re-enable service-information SMS at the same sender after the operator-level 11 opt-out; the person must still explicitly opt in to this CRM list with «قرمز». Confirm SMS.ir’s handling before relying on this route.
6. **Repeated «قرمز»:** idempotent; do not send repeated welcome messages or create duplicate consent records.
7. **Unknown text:** no permission change. A generic help response can be considered later; do not build it into the first release unless needed.

## 4. Compliance and provider gates

- CRA material published on 2025-05-28, quoting the regulator’s consumer-protection representative, says prior permission is required for bulk informational/promotional SMS. It also says service-message senders must provide `لغو ۱۱` at the end and describes `11` to stop and `12` to re-enable service information. This is not a substitute for SMS.ir’s account-specific instructions.
- The proposed invitation and early-access channel promotion are promotional in substance, not a transactional purchase/service notification. Do not label them as “service” merely to use a service line or Verify route.
- The SMS.ir public .NET SDK shows Verify send takes a mobile, numeric template ID and named parameters; Bulk send takes a line number, free-form message text and recipient list. The official API docs host was not retrievable during this review. SMS.ir must confirm whether these exact invitation/welcome/opt-out patterns are eligible for Verify and how a Verify template is bound to a sender line.
- The production account previously returned one line from `GET /v1/line`, but this does not establish its service/promotional classification, inbound capability, template eligibility, or number-to-template binding.
- Pending provider confirmations: message class/marketing eligibility; approved sender/line and Verify-template binding; link allowance; exact unsubscribe suffix/position; whether inbound custom keywords and 11/12 are exposed via SMS.ir receive APIs; delivery-report interpretation.
- Do not use free-text Bulk or LikeToLike for this campaign unless SMS.ir explicitly confirms the account, sender line, consent basis, and message class are allowed.
- A successful API response or MessageID must not be represented as handset delivery. Use the verified delivery report before marking a message delivered.

## 5. Implementation path (not yet wired or activated)

1. Finalize and approve Persian wording with the owner.
2. Obtain SMS.ir’s written/account-specific response for the provider gates above.
3. Register each approved message as its own provider template, preserving the exact approved body and parameter schema.
4. Add the real provider template IDs, version, sender identity reference, approved parameters, validity window and evidence reference to the existing `Phase4_Message_Template_Registry`.
5. Keep the existing Message Template Resolver fail-closed: exactly one currently enabled, verified and approved match is required.
6. Build inbound keyword normalization and permission-state updates only after confirming SMS.ir’s receive endpoint and message/receive ID semantics.
7. Run synthetic tests first. The first actual send, if approved later, is one owner-only controlled test to the owner’s own number, with the parent workflow still disabled until separately authorized.
8. Do not import or contact the owner’s wider phonebook until the owner supplies the contact context and a valid consent basis for each person. A phonebook entry alone is not consent.

## 6. Open decisions

- Confirm whether the initial invitation should keep the exact headline «بازی شروع شد!» and whether the sender role should appear in the SMS signature or only the contact profile.
- Confirm final wording for the three core templates.
- Confirm whether «آبی» is the preferred user-facing unsubscribe keyword; it can be an application-level command but must not replace provider/carrier unsubscribe behavior.
- Confirm the exact approved template variable syntax and limits in SMS.ir’s panel.
- Confirm whether the provider permits the Bale URL and early-access promotional content through the intended line and Verify API.

**Safety invariant:** Until all applicable gates are closed, all workflows stay inactive, no provider POST/send request is made, and no message is sent to any recipient.
