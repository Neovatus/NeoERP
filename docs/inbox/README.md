# Lead inboxes

**From 2026-12-09: the two peer leads (old Mac, new Mac) use one channel, `leads.md` (listener: `listen.sh leads`, which fetches origin every ~3 min). The tables below are history.**

Rules: `docs/handover/communication-protocol.md`. Append-only; others write to an inbox, the owner marks items in its `.done.md`.

| Lead (session title) | Code | Inbox | Owns |
|---|---|---|---|
| Code · ERP lead (trial) | ERP | erp-lead.md | Shared rules, security, Org/IAM/audit, order and capacity, cross-module |
| Code · Accounts lead (trial) | ACC | accounts-lead.md | Accounts A–H |
| Code · HR & Payroll lead (trial) | HRP | hr-payroll-lead.md | HR v2, Payroll v2, ESS |

## Mains (lead-agent-structure.md, 2026-10-10)

Handover for every main: `docs/handover/main-agent-handover.md`. Briefs go to the main's inbox; reports go to its lead's inbox.

| Main (session title) | Code | Inbox | Lead |
|---|---|---|---|
| ERP · Design | ERP-D | erp-lead-design.md | ERP lead |
| ERP · Backend | ERP-B | erp-lead-backend.md | ERP lead |
| ERP · App (now **Codex · ERP App**, 2026-10-24: shared design system and app screens) | ERP-A | erp-lead-app.md | ERP lead |
| Accounts · Design | ACC-D | accounts-lead-design.md | Accounts lead |
| Accounts · Backend (was CC · Accounts backend) | ACC-B | accounts-lead-backend.md | Accounts lead |
| Accounts · App (was CC · Accounts app) | ACC-A | accounts-lead-app.md | Accounts lead |
| Codex · Accounts backend (Accounts Phase 2) | ACC-C | accounts-lead-codex.md | Accounts lead |
| HR & Payroll · Design | HRP-D | hr-payroll-lead-design.md | HR & Payroll lead |
| HR & Payroll · Backend | HRP-B | hr-payroll-lead-backend.md | HR & Payroll lead |
| HR & Payroll · App | HRP-A | hr-payroll-lead-app.md | HR & Payroll lead |
| Codex · ERP backend (shared file-store, domain events) | ERP-C | erp-lead-codex.md | ERP lead |
| Codex · HR & Payroll backend (H0 + P0) | HRP-C | hr-payroll-lead-codex.md | HR & Payroll lead |
