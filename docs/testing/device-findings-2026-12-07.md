# Device test findings — 2026-12-07

Jabran's device round on itqan-test (Funnel). Collected as he reports them; fixed after the round
(same module -> fix lane; other module -> backlog). Format: ID · device · area · what he saw · expected · status.

| ID | Device | Area | Finding | Expected | Status |
|---|---|---|---|---|---|
| DF-01 | iPhone | Navigation (app-wide) | No iOS back navigation: swipe from the left edge does not go back. | Standard iOS edge-swipe back on every pushed screen (and the back button), like native apps. | Open |
| DF-02 | iPhone | Error states (app-wide) | Two different designs for the same failure: Overview shows a yellow banner "This request couldn't be completed / Check the details, then go back" (wrong words for a top-level screen with nothing to check); Accounts shows the newer "You're offline / Try again" empty state. Likely Overview (and possibly Company, People, other older screens) still use the old banner. | One shared error state everywhere: offline -> "You're offline" + Try again; server error -> one consistent message + Try again. Audit every screen for the old banner. | Open |
