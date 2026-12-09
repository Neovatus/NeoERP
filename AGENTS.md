# NeoERP: all-agent entry point

Codex, Claude and other agents must follow [the workflow page](docs/process/workflow.md)
(D-135, the only process page, both Macs), including reading shared state on pickup
and keeping the flow's records current at every step. Do not wait for the user to
request progress recording.

Choose the owning guide: [frontend](NeoERP-App/AGENTS.md) or
[backend](NeoERP-BackEnd/AGENTS.md); for UI work read [the design principles](docs/handover/design-principles.md) and [ux-principles](NeoERP-App/docs/design/ux-principles.md).
Repository skills retain their technical gates. Shared process and record ownership
come from [the workflow page](docs/process/workflow.md), not duplicated tool-specific instructions.

Read the canonical [PROJECT-STATE.md](PROJECT-STATE.md) on every task pickup.
It is the one current state file; the `.claude`/`.codex` copies were deprecated on
2026-11-20 (history only). The lead updates it at the end of every batch. Read the
[dated factual reference](docs/reconciliation-2026-09-06.md) on demand, not on every pickup.
State approval does not authorize implementation, login changes or migrations;
each workstream needs its owning checkpoint reconciled and scope separately approved.
Do not create a Git repository, retire documents or commit without applicable
authorization. Builders never push; the lead pushes verified commits ([workflow page](docs/process/workflow.md)). Do not change another agent's code or task ownership implicitly.
