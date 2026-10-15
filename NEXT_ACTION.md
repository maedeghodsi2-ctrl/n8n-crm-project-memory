# NEXT ACTION — T-271: eight-part long/multipart answer without duplication

## Latest verified state

T-270 PASS, Execution 2583, **20/20 assertions** after correction of two faulty assertion-oracle checks (without rerunning the workflow). The six fields were covered once with correct evidence: workspace rate=250000 تومان در ساعت, capacity=8, facilities=وایت‌برد/نمایشگر; course open seats=7, total capacity=16, start time=جمعه ۱۷:۰۰. Status complete; Guard passed.

Cleanup PASS: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `86bbd992-4e69-4c46-b733-c2aaf46b1aa3`, updated `2026-10-15T09:40:28.887Z`; inactive/unpublished, zero triggers, 72 nodes / 91 edges, TEMP disabled, exact node/connection parity with T-269 clean baseline, prior Guard fixes retained. See four T-270 snapshots.

## Objective — acceptance matrix item 11

Six-part input passed, but long/multipart coverage is still sampled. Use the same two synthetic records and request eight fact parts in one long natural-language message:
1. workspace room name;
2. hourly rate;
3. room total capacity;
4. facilities;
5. course-session name;
6. currently open registration seats;
7. total course capacity;
8. recorded start time.

Use exact fields already configured in the fixture (`Name`, `Hourly_Rate`, `Capacity`, `Facilities`; `Session_Name`, `Available_Seats`, `Capacity`, `Starts_At`). Static source only. Keep TEMP→Answer System path, Knowledge Builder disconnected, Response Guard outbound disconnected. No live retrieval, CRM/Sheets/Qdrant write, integration or message send.

## Acceptance checks

Every one of the eight parts answered exactly once; field values and units correct; workspace record `SYNTH-WS-T270-R1` and course record `SYNTH-COURSE-T270-R1` each cited for the appropriate fields; room capacity (8), course capacity (16) and open seats (7) not conflated; start time unchanged; answer complete, no unresolved requests, Guard passed. Save full pretest and raw execution evidence, cleanup, verify exact node/connection parity and update matrix from actual output.
