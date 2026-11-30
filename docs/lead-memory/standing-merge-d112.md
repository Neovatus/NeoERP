---
name: standing-merge-d112
description: D-112 — old-Mac lead merges to main without asking while holding the baton (to ~Tue 2026-12-01 evening), if review/tests/invariants pass; report after
metadata:
  type: feedback
---

Jabran 2026-11-29: "you can merge without asking me, otherwise it might get stuck waiting on me" → recorded as D-112 in `.review-channel/lead-decisions.md`.

**Why:** he hands over all lanes (budgets, hardening, brand loader, HR-1, Accounts App) and doesn't want flows to sit idle waiting for his word.

**How to apply:** merge when the review has no open HIGH/MEDIUM, main is taken in and targeted tests/compiles are green (incl. tests faking changed beans), money-invariants green for Accounts, no applied migration edited. Tell him after each merge. Still ask for unsettled money rules/product scope, customer release beyond decided add-ons, anything published outside the repos, and full test runs (D-106). Ends when the baton goes back. Supersedes the "merge word" rule only for this period; see [[standing-merge]] (old, superseded).
