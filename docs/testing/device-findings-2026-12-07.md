# Device test findings — 2026-12-07

Jabran's device round on itqan-test (Funnel). Collected as he reports them; fixed after the round
(same module -> fix lane; other module -> backlog). Format: ID · device · area · what he saw · expected · status.

| ID | Device | Area | Finding | Expected | Status |
|---|---|---|---|---|---|
| DF-01 | iPhone | Navigation (app-wide) | No iOS back navigation: swipe from the left edge does not go back. | Standard iOS edge-swipe back on every pushed screen (and the back button), like native apps. | Open |
| DF-02 | iPhone | Error and empty states (all modules) | Different messages and designs for the same situation: Overview shows a yellow banner "This request couldn't be completed / Check the details, then go back"; Accounts shows the "You're offline / We couldn't reach Itqan / Try again" state. | One shared set used by every module: the same wording, design and action for offline, server error, not allowed, not found and empty lists. Audit every screen in every module (HR, Accounts, Payroll, Company, People, Overview, platform) against the design-system error/empty-state spec and replace the old banner. | Open |
