# T-424 — Gate 10 Booking-Claim Guard Candidate

Date: 2026-10-29
Status: PASS_SCOPED_G10_A3_BOOKING_CLAIM_GUARD
Workflow ID: 2dGgZEQ6xxV05s5k
Execution IDs: 3440 (negative) and 3441 (positive control)
Source Guard: exact 87,261-character current main Response Guard code read from inactive/unpublished draft version 2876a51e-a8f6-4a2e-ac2a-15fab14e4f51 and copied into an isolated candidate. Main workflow was not changed.

## Result
- 2/2 cases pass; 13/13 assertions pass.
- Negative case supplied a synthetic unsupported completed-booking statement while business capabilities.booking=false. Guard replaced the false claim with the available capacity disclosure and an explicit statement that no booking was made; removed booking from covered_requests; added booking_request to unresolved_requests; status changed to partial / review_required; evidence remained tied to SYNTH-T424-S1.Availability.
- Positive control asked only whether the service was available. Guard preserved the explicit source-backed answer and evidence; it did not append booking disclaimer, did not add booking_request unresolved, and returned complete / passed.
- Eight-node candidate is inactive/unpublished and contains only Manual Trigger + Code nodes; no credentials or external I/O.

## Exact observed outputs
Negative output: `در اطلاعات فعلی، برای «تعویض فیلتر هوا» ۲ نفر ثبت شده است. این مسیر فقط اطلاعات موجودی و ظرفیت را گزارش می‌کند و قابلیت ثبت رزرو در آن پیکربندی نشده است؛ بنابراین هیچ رزروی انجام نشده است.`
Positive-control output: `تعویض فیلتر هوا در دسترس است.`

## Scope and limitations
- This is Gate 10 A3 scoped contract evidence for a synthetic booking request when capability is disabled. It shows availability/capacity evidence does not represent a completed booking.
- It does not test an actual booking action or live sender; it does not enable booking.
- Gate 10 A4 (a real, explicitly configured and supported booking action) remains not in scope/unverified unless the owner later approves that capability and source/action contract.
- This does not close overall Gate 10 or establish production readiness. Existing T-382–T-386 availability tests are not repeated by this candidate.
