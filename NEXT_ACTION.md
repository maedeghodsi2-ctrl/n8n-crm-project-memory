# NEXT ACTION — T-278: configuration-driven genericity on an additional configured domain

## Latest verified state

T-277 PASS 35/35 across existing synthetic executions 2602–2604: workspace error + course success (12/12), valid-empty + success (11/11), and partial/truncated + success (12/12). Successful course_session values and attribution were preserved in all three; error did not collapse to empty, and partial coverage was disclosed. Cleanup PASS: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `559539c0-c563-432d-8aca-3a7d1e2afb6d`, inactive/unpublished, 72 nodes / 91 edges, TEMP nodes disabled, original routes restored, Knowledge Builder route restored and Response Guard disconnected. Exact graph parity with the T-277 pretest snapshot was verified.

R-276 remains PARTIAL: six isolated Product/Service lookup-subworkflow probes passed, but parent-level caller tests are blocked by possible live HTTP gateway calls. Do not execute those parent callers unless a supported safe isolation exists.

## Objective — Answer System gate 12; Retrieval Baseline area D

Verify field mapping, aliases, units and relations remain configuration-driven on an existing configured synthetic domain outside Product/Service assumptions.

## First action

Read the existing `policy_catalog` configuration and T-256 / Execution 2568 raw Enforcer evidence; inspect the live main workflow’s declared domain/field configuration and available adapters. Select only a domain actually configured and safely testable in isolation. Do not add a new domain/adapter or assume a fixture-only domain is supported.

## Definition of Done

- Domain and record-name/ID mapping derive from existing configuration.
- Supported aliases and units preserve exact value, unit and source ID.
- Relation rules and allowed filters are applied only when configured for the selected task/domain.
- Unsupported filters or unknown domains fail closed; no silent broadening.
- Include a negative unsupported-domain control if fully synthetic and isolated.
- Save raw execution and independent assertions, then restore TEMP nodes/routes; verify inactive/unpublished state, graph parity, and no external I/O.
- If no non-Product/Service domain adapter can be safely invoked, record evidence and mark that portion BLOCKED rather than inventing an adapter.
