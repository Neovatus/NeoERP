# NeoERP working principles

Read this first. Every brief links it. When a rule in [the workflow page](process/workflow.md) doesn't cover a situation, apply these. When a rule seems to
contradict them, follow the rule and tell your lead. Jabran 2026-11-22 (D-63).

1. **Test each change once alone, once combined.** The builder proves the change on its own branch (a test per fix that fails
   on the old code). The gate proves it on the combined code before it lands. Everything else is a repeat.
   *Examples: the workflow page steps 4 and 8, the neighbour set.*

2. **Don't redo what already has evidence; check first, ask if unsure.** Before running a test, review, check or simulator step,
   look at what already ran on the same code (test ledger, review files, gate markers, reports). Unsure → ask the person who
   ran it, in one line. Report what you ran with the commit, the time and counts from that run's own output.
   *Examples: the workflow page §4 (targeted tests; reviewers do not re-run the builder's tests), the done list.*

3. **A second pair of eyes only where a mistake is costly.** The books, company isolation, auth and security, and the gate itself
   get two independent reviewers in round 1. Everything else gets one, plus a real flow test for screens. Only the reviewer who
   asked for a fix checks it again.
   *Examples: the workflow page §2 (risk switch) and steps 5–6.*

4. **Find problems as early and as cheaply as possible.** A brief gap found before building costs minutes; the same gap found by
   a gate or a tester costs a round trip. Check briefs before building, run flow tests before review, check reviews before a gate.
   *Examples: the workflow page steps 1–3 and 7.* A check that repeats belongs in an automated test; the simulator is for first looks and real-device behaviour (D-69).

5. **Cut work by feature and keep it small.** One feature = one backend lane + one App lane, tested as one user flow. Small,
   proven fixes travel together; cross-cutting work stays separate.
   *Examples: D-57, the phase plan's lanes table.* A sub-agent is for independence (reviews), large context (builders) or
   parallel work (testers); otherwise the lead does it, and a fix round resumes the builder that knows the code (D-65).

6. **One integrator where work meets.** Each module's lead lands its own lanes; one lead merges phases into `main`, checks the
   combined result and owns the phase plan. Code that is fine alone can break when combined.
   *Examples: D-53, D-61.*

7. **Secrets are never visible, and nothing is forced.** Never open, print or grep `.env`, `.local-secrets`, tokens, keys or
   `~/.gradle/gradle.properties`. No `--no-verify`, no force push, no AI attribution. Money rules and product scope are Jabran's.

8. **Measure, then change the process.** Every lane records time per bucket, cost, first-pass gate result and where failures
   came from. Each phase review keeps, changes or drops every rule added during the phase based on those numbers. Rules that
   don't help are removed.
   *Examples: MEASURE-1, the phase plan review (D-55, D-63).*
   Every builder, reviewer and tester hand-back ends with one line **"Brief: unclear or missing — …"** (or "none"). The lead counts these per lane and fixes the brief template and the brief check where they repeat (D-67).

9. **Every outside service sits behind a connector.** Any service or provider the system uses (authorities, networks, e-mail, SMS,
   file storage, identity sign-in, payments, banks, maps, exchange rates, document reading, AI, and any added later) is reached
   only through a port (an interface we define in our own terms) with one adapter per provider, chosen by configuration. The core
   never names a provider, so a provider can be replaced or added with a new adapter and no core change. Users see these as
   **connectors** on the Integrations page; engineers say port and adapter. Never call them plugins (they are not installed at
   run time; every adapter ships in our release). Jabran 2026-12-16 (L-442, L-444, L-449); *design: BE ADR-037.*
   **Libraries too.** A replaceable library (PDF, spreadsheet, barcode/QR, charts, image, crypto helpers, HTTP clients,
   maps/analytics SDKs, and the like) is used only through our own interface, and only its adapter imports it; its types never
   reach domain or screen code. The foundation (Kotlin, coroutines, serialization, Spring Boot, Compose Multiplatform, the
   database) is chosen once by ADR and used directly: wrapping it would cost much and give a false promise of swapping. The App
   design system already works this way (screens use Neo components, never Material directly). Architecture tests and build
   rules enforce "only the adapter imports the library".
   These rules are system-wide: a feature never needs its own rule for this; it follows the principle.

10. **Clean design in both repos: separation of concerns, SOLID, DRY.** Each part has one job (screen, state, domain rule, data,
    connector stay apart). Depend on interfaces, not on concrete providers (principle 9 is this rule applied to outside
    services). Small, focused interfaces. Every business rule, wording and design value lives in one place and is reused:
    shared components and tokens in the App, one domain service per rule in the backend, one connector per provider. DRY is
    about knowledge, not look-alike code: don't merge two things that only happen to look the same today.
    *Details: BE `AGENTS.md` §6 and `docs/architecture/architecture-and-standards.md` §6.9; App `ARCHITECTURE.md`.* Jabran 2026-12-16.

11. **Decide once, at the source, for the whole system.** When a situation comes up (a design gap, a provider, a library, a
    wording, a pattern, a check), the answer is a system-wide principle, pattern or shared component in its source of truth
    (this page, an ADR, the design system, `RULES.md`, a build rule), never a one-off fix in one feature. Features follow the
    source; nothing is copied, so nothing goes stale. Before fixing something locally, ask: "where else does this happen, and
    where does the rule belong?" Then fix it there, record it, and add the automatic check that keeps it true. This is the
    design-system rule applied to everything. Jabran 2026-12-15/16.

12. **Facts from sources, never from memory; re-verified at every stage.** This is a standing rule for every module,
    feature, fix and decision.
    - **Outside facts:** a law, regulation, tax, format, industry standard, good practice, or authority route cites its
      **official** source: the law text, the authority's or standard body's own page, with URL, a short quote and the
      date read. A vendor blog or memory is never enough.
    - **Code facts:** `file:line` at a named commit.
    - **Past decisions:** their record (D-, L- or decision number).
    - **Product fit:** every plan is checked against our own product: `docs/domain/RULES.md`, these principles, the
      product promise below, the design system and the approved scopes of the modules it touches. A conflict is written
      down and decided, never silently worked around.
    - **Not verified:** a fact that could not be checked goes into a "Not verified" list, never into the body as if true.
    - **Re-verified at every stage:**
      - scope/plan → **the final verdict comes from the other Mac's lead** (cross-lead): it runs the independent check
        (Fable when Jabran asks for it, otherwise a fresh Opus) and gives READY/GAPS. The Mac that wrote the plan never
        gives its own final verdict. Jabran gets the questions only after the cross-lead READY (Jabran 2026-12-17);
      - plan/Define → the reader re-checks the sources and the code facts it rests on (code moves, laws change);
      - review → the reviewer checks the built code against the same sources.
      A source older than the last stage, or a cited line that moved, is re-read, not trusted.

    Jabran 2026-12-05 / 2026-12-17.

13. **Decide first, then start or stop: one action, never a flip-flop.** When something forces a change of course (a plan
    conflict, a missed step, a new instruction that touches running work), nothing is started or stopped right away. The lead
    first sets out:
    - what is in flight (runs, builders, merges, the other lead's work);
    - the options, and what each costs (lost runs, rework, peers blocked);
    - the recommendation.
    It asks Jabran when the choice is his (priority, order, scope), and otherwise agrees it with the other lead when it
    touches their work. Only then does it act, once. It posts to the other lead only after the decision is final, never
    hold/unhold/lapse in turn. This applies to both leads, every builder and every module, for the whole project.

    Jabran 2026-12-17 (after the promotion vs Inventory back-and-forth, lesson L70).

14. **Every module and add-on states what it needs and whose data it uses. The system keeps that true.**
    - **Needs.** Each module and each feature states, in the catalogue, the modules and features it cannot work without, or
      "none". All of them are needed: "and", never "or". No circles. The system never sells or switches on a thing without what
      it needs, for the company and at each branch.
    - **Removal.** Switching off or removing something that others still need is refused: the dependants go first, or together.
      Only a Neovatus Super Admin may override, with a reason. The dependent module then becomes read-only, keeps its data and
      shows "needs missing" until it is put right. A legal duty is never overridden.
    - **One owner for shared data.** Data that more than one module uses is kept and changed only by its owner module. Others
      pick and read it. If the owner is off, the field is not offered and the screen says what is needed.
    - **Areas are the approved exception.** When Jabran decides that companies without the owner must still use some data, that
      data becomes an area (ADR-016). "Any one of these modules" exists only in areas.
    - **One answer per use.** For each use of another module's data, a module picks exactly one: it needs the owner, it uses
      an area, or the use is optional ("no owner, no values").
    - **Stated once, checked by tests.** The statements live in the entitlement catalogue. org enforces them at the agreement,
      at every switch and at every branch override, and works out the answer once; every service and the App read org's answer.
      Automatic tests fail an entry with no statement, a circle, a released entry that needs an unreleased one, and a call
      between modules with no statement behind it.

    This rule is system-wide: a module never gets its own. Jabran 2026-12-17 (D-211). *Design: ADR-016 (areas) and the needs ADR (to be written).*

**Product promise:** every screen and endpoint is judged against [Mastery and precision](product/mastery-and-precision.md) (D-120): minimum effort, no dead ends, never lose work, exact numbers, correct by design, what you see is what you sign, consistency, craft, speed.
