# اقدام بعدی واحد

- updated_on: 2026-10-10
- ساعت ثبت دقیق: در این نوبت تأیید نشده است.
- هدف: یک تست caller روی draft برای بررسی خروجی Task Generator و Service Query Builder، با trigger موقت و rollback کامل.

## اقدام جاری: test harness موقت
- Live baseline: versionId=45924b33-7b61-4363-a140-6a777c90671e، inactive/unpublished، 47 nodes، Edit Fields.User_Message=«باتری برای پژو 206 می‌خوام».
- دلیل: اجرای caller از ابزار BLOCKED شد چون workflow trigger ندارد.
- اقدام موقت: Manual Trigger به نام TEMP Retrieval Test Trigger اضافه و به Edit Fields وصل شود؛ User_Message فقط برای همین تست به «تعویض روغن موتور برای پژو 206» تغییر کند.
- یک execution manual؛ سپس همان execution بخوان و خروجی Planner/Task Generator/Build Final Tasks/Service Query Builder/Service Lookup را استخراج کن.
- Rollback فوری: restore User_Message اصلی، حذف اتصال TEMP و حذف TEMP node؛ read-back باید 47 nodes، active=false، activeVersionId=null و مقدار اصلی را نشان دهد.
- No publish, no outbound, no Google Sheets/Qdrant writes.
- بعد از caller test، token/context audit بر اساس اجرای واقعی و errorهای موجود؛ ورودی مفید حذف نشود. Backup پس از رسیدن به معیارهای نسخهٔ پایه.
