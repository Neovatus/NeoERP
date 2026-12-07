# Device test findings — 2026-12-07

Jabran's device round on itqan-test (Funnel). Collected as he reports them; fixed after the round
(same module -> fix lane; other module -> backlog). Format: ID · device · area · what he saw · expected · status.

| ID | Device | Area | Finding | Expected | Status |
|---|---|---|---|---|---|
| DF-01 | iPhone | Navigation (app-wide) | No iOS back navigation: swipe from the left edge does not go back. | Standard iOS edge-swipe back on every pushed screen (and the back button), like native apps. | Open |
| DF-02 | iPhone | Error states (app-wide) | Two different designs for the same failure: Overview shows a yellow banner "This request couldn't be completed / Check the details, then go back" (wrong words for a top-level screen with nothing to check); Accounts shows the newer "You're offline / Try again" empty state. Likely Overview (and possibly Company, People, other older screens) still use the old banner. | One shared error state everywhere: offline -> "You're offline" + Try again; server error -> one consistent message + Try again. Audit every screen for the old banner. | Open |
| DF-03 | itqan-test (Funnel) | Test stack | 15:07–15:24 UTC every service failed to fetch the sign-in keys from the public :8443 address (Connection refused), so all API calls failed (cause of the screens in DF-02). Funnel was off/not reachable then; fine again from 15:24. In Funnel mode the services depend on Funnel being on. | Services should reach the issuer keys locally (not via the public URL), or funnel.sh/status should warn loudly that the stack is broken while Funnel is off. | Open (BackEnd tooling) |
