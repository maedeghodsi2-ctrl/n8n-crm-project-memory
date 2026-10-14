# T-195 retry pretest audit — 2026-10-14

- Workflow: `bale_crm 2` / `5JoiNHqrA5YFLnYS` only.
- Live read at the start of this retry: versionId `b2de8a35-be17-4e66-a974-f616b4d0fd1f`, updatedAt `2026-10-13T16:21:00.012Z`, active=false, activeVersionId=null, triggerCount=0.
- Live graph: 72 nodes, 90 edges.
- A fresh full-workflow backup creation attempt was blocked before any file was created. To avoid mutating without a complete baseline, the exact existing full snapshot `backups/bale_crm_2_t195_execution2489_retrieval_only_postcleanup_2026-10-13.json` was re-read and compared against the live workflow before testing.
- Verification: all 72 node objects/configurations and the full connections object matched exactly; the snapshot records the same versionId, 72 nodes, and 90 graph edges.
- Live guard checks: both TEMP nodes disabled; TEMP Input has the original code and route to Identify Business; Task Generator Agent routes to Enforce Configured Relation Filters; Customer State cap=768; Switch outputs 3 and 5 go to Unsupported Domain Lookup; Response Guard has no outgoing connection.
- This file is an audit note, not a substitute for the referenced full JSON snapshot.
- Fixture to be used is the exact recorded synthetic T-195 fixture from `backups/bale_crm_2_t195_execution2489_retrieval_only_precleanup_2026-10-13.json`. No real customer data or retrieval/CRM/Sheets/Qdrant node is intended to run.
