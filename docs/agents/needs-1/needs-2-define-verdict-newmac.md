# NEEDS-2 Define: cross-lead verdict (new Mac)

**GAPS** — 1 HIGH, 9 MEDIUM, 11 LOW. The plan is mostly right: it reads `state`, keeps a READ_ONLY module reachable, has one
parser and one words table, only offers the override when the refusal says `overridable`, and adds `overrideNeeds` without
encoding it when false. The fixes below are Define edits. None of them needs a backend change or Jabran's product call. After
the edits the Define is READY, and the same seat does not need to review it again. The exception is the HIGH: its write-gate
shape changes a security-pinned gate (`docs/risk-paths.txt:354-370`), so the security seat should see the edited §4.3/§5.

Reviewed: App `origin/ds/needs-2-define` `306b224b9` (`docs/agents/needs-2/define.md` and `contract/*`), App
`origin/develop` `1babb9f3d`, BE `origin/develop` `1cebd083d`. The two contract copies are byte-identical to BE
`docs/api/org-entitlements-effective.md` and `docs/security/module-read-only.md` (`diff` empty). Also checked against the ADR
(`docs/drafts/ADR-038-module-needs.md`), `docs/domain/RULES.md` §3/§4, and the App's `docs/design/` and `docs/i18n/` pages.
All of this was read only: no Gradle runs, no edits.

Spot-checked §2 citations, all correct: `PayrollGate.kt:66,74`, `HrDirectoryScreen.kt:591`, `NeoFailureCause.kt:134-147,
205-228`, `NeoEntitlementRefusal.kt:20-26`, `NeoEntitlementRefetch.kt:7-9`, `AuthSessionMapper.kt:96,348-358,363-391`,
`NeoShellHelpers.kt:145-163`, `NeoSmartContentArea.kt:259,282-317`, `NeoOffline.kt:49,57,66-71,100-108`,
`NeoStatusVocabulary.kt:96-98` (all 6 `NeoOnOffPill` calls are on entitlement rows), `CompanyModulesTab.kt:432-434,1135`,
`OrgModuleMatrix.kt:290-291`, `EntitlementDtos.kt:81-93`, `PeopleAccessDtos.kt:471`.

## Gaps

### HIGH

**H1. Replacing `LocalNeoOffline` is not safe as written: its users are not listed, a security build rule is missed, and
the gate does not cover every write (judge 2, Q2).**
- **The local means "offline" to callers that are not write gates.** Some of them sit inside the routed page, where the
  READ_ONLY provider would also reach them:
  - `NeoFeatureRouteHost.kt:37` refuses a record of another company "offline". Under ReadOnly it would refuse record links
    on a Payroll page.
  - `PayrollRunApproveScreen.kt:134-135` (`vm.setOffline`) and `:277` (`enabled = !LocalNeoOffline.current`).
- **Other callers sit outside the page:** `NeoSmartSidebar.kt:279` (workspace chips), `NeoSmartTopBar.kt:1136` (company
  switch) and `:1221` (sign-out "this device only").
- **Screen-level readers:** `CompanyAccessBanner.kt:110`, `DashboardNoAccess.kt:68`, `InboxFeatureScreen.kt:96`,
  `PeopleListUi.kt:253`, `PlatformPeopleScreen.kt:287`, `ReferenceAgreementSettings.kt:150`, `EssMe.kt:211`,
  `EssRoute.kt:114`, `EssScreen.kt:432`.
- **Design-system and core readers:** `NeoToast.kt:196`, `NeoActionMenu.kt:285,412`, `NeoFooterActions.kt:201`,
  `NeoFooterLayout.kt:67`, `NeoDiscardChanges.kt:45` (lifts the gate), `NeoStepUpHost.kt:138` (lifts the gate), and
  `NeoConnection.kt:18`.
- **The Define never mentions `OfflineGateLiftRule`**
  (`build-rules/.../OfflineGateLiftRule.kt:3-12,41-68`). The rule lets only the design system, `NeoShellOffline.kt` and
  `NeoStepUpHost.kt` provide the local. Two more pieces are missing with it: its opt-out baseline
  (`offline-opt-outs-baseline.txt`) and `BuildingBlockChecksTest`. All three are pinned (`risk-paths.txt:330-336`). A
  provider in `NeoSmartContentArea.kt` breaks the rule, so the rule would have to be widened, and the Define says nothing on
  how.
- **The shared gate never covered every write.** `NeoOffline.kt:46` says screens "keep disabling their own write
  actions", and Ghost links and `NeoFooterInline` actions are exempt (`building-blocks.md:630-631`). Payroll screens draw
  about 70 direct `NeoButton(` calls (grep over `feature/payroll/.../presentation`). So D2 ("its writes are off with the
  reason") is not true from the gate alone: Payroll's T3 money Approve at `PayrollRunApproveScreen.kt:277` would stay on.
- **The write shortcuts are not covered.** The frame's key guard (`NeoShellOffline.kt:105`, `neoOfflineWriteKeys`) sits
  above the page, so it never sees a provider placed inside the page: Ctrl/Cmd+S would still send.

**Fix.** Keep Q2's direction: one shared gate, no flags per screen. Change its shape to this:
1. **Leave `LocalNeoOffline` exactly as it is**: a Boolean meaning offline only. Every reader listed above stays as it is,
   so nothing about offline changes.
2. **Add a design-system-internal `LocalNeoModuleReadOnly`** that carries the module name. The shell provides it around
   the routed page of a READ_ONLY module only, as `NeoSmartContentArea` does for `LocalNeoFeatureOff` at `:283`.
3. **Make each shared gate function read it.** The functions are `neoOfflineGate`, `neoOfflineBlocks`, `neoOfflineMenu`,
   `neoOfflineNote`, `neoPanelFooterWriteOff`, the `NeoToast` action and a page-level `neoOfflineWriteKeys`. Each reads
   blocked as `offline || readOnly`. The words come from whichever holds, and offline wins.
4. **Widen `OfflineGateLiftRule` in the same PR:** only that one shell file may provide the new local, and nobody may lift
   it. Its test gets a red case for both.
5. **Add a table to the Define: every `LocalNeoOffline` reader → unchanged (offline only) or "reads the write block too".**
   `PayrollRunApproveScreen.kt:134,277` must read the write block. Under the fix's shape the shell readers stay offline
   only.
6. **List every Payroll write control the shared gate does not cover, with how each is turned off.** Payroll is the only
   module that can be READ_ONLY today, so this list is short and finite.
7. **Prove offline is unchanged:** `NeoOfflineGateTest`, `NeoOfflineActionsTest`, `NeoMenuEntryOfflineTest`,
   `OfflineFrameTest`, `ShellOfflineSidebarTest`, `PayrollApproveOfflineTest` and `OfflineGateLiftRuleTest` pass
   **unmodified** in PR1.

### MEDIUM

**M1. Name source and language (R4, judge 5).** `missing[]`/`needs[]` `displayName` is the catalogue's English. The App
names modules in the user's language through `neoModuleNameText` (`NeoModuleNames.kt:19-24`; nb "Lønn", "Økonomi" at
`values-nb/strings_core_shell.xml:39-40`), so nb would read "Lønn … trenger Payroll"-style mixes. The banner title's
source is also not stated, and MODULE_READ_ONLY details carry no display name (`Refusals.kt:173-189`).
*Fix:* write one rule into R4:
- a needs item with `featureCode == null`, and every module named in a title or refusal, uses
  `neoModuleNameText(moduleCode)`;
- a feature uses the catalogue `displayName`, as admin rows already do (`CompanyModulesTab.kt:412,666`);
- an area code (`ITEMS`) falls back to `neoModuleNameText`'s plain words.

This maps names only, never needs, so ADR §1.10 still holds.

**M2. Place fragments glued into sentences.** `org_modules_label_place_company/_branch/_other_branch` ("for %1$s" / "at
%1$s") go into `%3$s` of `org_modules_error_needs_not_met` and into `{places}` of the override body. That breaks
`naming-standard.md:62`, rule 5 ("Never glue texts together in code"). *Fix:* write whole-sentence variants per place
(company / one branch / several or another branch) for `needs_not_met`, `needed_by_others` and `override_body`. The
name lists may stay joined with `NeoJoin.And`.

**M3. Payroll's in-form refusal table is missed (R5).** `PayrollRefusals.copyOf` (`PayrollRefusals.kt:48-59`, pinned
`risk-paths.txt:566`) turns any unknown code, MODULE_READ_ONLY included, into the generic "couldn't be completed". Save
notices in Payroll forms come from this table, not from `PayrollGate.toFailureInput`. *Fix:* add
`PayrollRefusals.copyOf` to R5 and §5: MODULE_READ_ONLY → "Not saved: {module} is read-only". Do it by delegating to the
shared `needsRefusalCopy`, not a second sentence. Add a test in `PayrollFailureInputTest` or a PayrollRefusals test.

**M4. The second session path is missed (D1).** `ContextRepositoryImpl.kt:45` (a company-wide context that landed on a
branch, pinned `risk-paths.txt:275`) builds `enabledModuleCodes` from `selectedCompanyModules[].enabled`. That is
`false` for READ_ONLY (contract §3.1), so Payroll vanishes from the menu on that path only. The fallback at
`AuthSessionMapper.kt:97` is the same. *Fix:* state the rule for both:
- either read company-level `state` from the bootstrap entitlements on that path;
- or keep fail-closed there and record it as an accepted difference.

Then add a test to `AuthSessionMapperNeedsTest` or a context test.

**M5. Ask still offered on a READ_ONLY module's features (Q5).** `offersFeatureAsk` (`CompanyModulesTab.kt:238-241`)
keys on `module.companyEnabled` and `!feature.effective`. A READ_ONLY module is configured on, and its features are
`effective: false` (cause `NEEDS_MISSING`), so each of them offers Ask Neovatus. The server refuses that request
(`NEEDS_NOT_MET` at raise, contract §4.1; ux §6 "never offers something the backend will refuse"). *Fix:* widen Q5 to
`cause !in {NEED_OFF, NEEDS_MISSING}`. The missing module's row carries the Ask. Add a test in `EntitlementViewRulesTest`.

**M6. Q6 hides a wrong word.** Under READ_ONLY Payroll, preview cells come back `entitled: false` for the write codes
(contract §2 "Readers"). The App then words them "· Not in agreement" (`PersonPermissionRows.kt:237`,
`PeopleWording.kt:136`), which is false: Payroll is in the agreement. The BE confirms the preview has no new reason
(BE `docs/agents/needs-1/report-1.3.md:101`). The N1 excerpt's "new reason" is wrong. No backlog row exists: grep of
workspace and BE `docs/backlog.md` finds nothing. *Fix:* keep "no App change" only if Q6 does three things:
- names this wrong word;
- adds the BE backlog row now (a per-cell `state` or a reason on `cells[]`, owner BE, with an App follow-up row);
- puts the known gap in the PR2 user-guide text.

**M7. Q8 settles less than it says.**
- **The banner is a new page state with a new place.** The Define calls it "a notice at the top of the card" (§4.2), yet
  also "drawn once by the shell above the routed page". `building-blocks.md:217-231` has no such row, and the States page
  wins (`:215`).
- **The third status word changes the two-word rule in MR-1** (`module-rows.md:13`, Jabran's spec).
- **"MR-3" is already taken** (`module-rows.md:136`; MR-4 and MR-5 exist too).
- **PR1's screenshots do not show the PR2 module rows.**

*Fix:*
- fix the banner's one place: inside the routed page, under its `NeoPageHeader`, above the first card, as the off page
  does at `NeoSmartContentArea.kt:293-315`;
- add a "Read-only module" row to the building-blocks table;
- call the amendment MR-6;
- make Jabran's OK on the PR1 banner screenshots **and** the PR2 module-row screenshots a merge gate, with a
  JABRAN-TODO line. Do not leave it as a "sees".

**M8. A dropped contract field: `childCompanyId`** (contract §4; `NeedsRefusals.kt:52`). A group's agreement change that
breaks a franchise names the franchise only through `childCompanyId`. As written, `{place}` would say "for {group}".
*Fix:* add it to `NeoNeedsRefusal`, word it as "at the franchise {name}" (a name from the loaded franchise list, else
"a franchise of this group"), and add a parser test.

**M9. §12 leaves questions to the builder (judge 7).** Most of them can be closed now:
- (1) **Shapes are verified.** `entry`, `dependant`, `duty` and `details.feature` are all
  `{moduleCode, featureCode, displayName}` (`NeedsRefusals.kt:101,105`; `AgreementService.kt:1029-1030`). `branchIds[]`
  may hold JSON `null` (company).
- (3) **Verified:** `NeoFeatureRefusal.details` is a `JsonObject` (`NeoFeatureRefusal.kt:19`), so `details.missing`
  survives.
- (4) **Decide it:** when a module turns READ_ONLY, an open form stays open with its primary off and the banner shown,
  and `ClosedFormToasts` (`NeoEnterpriseShell.kt:403-420`) must not say "switched off". Make it read `reachable`, and add
  a test.
- (5) **Decide it:** a `ReadOnly`-declared action that hits a server write gets the 403 words. This is accepted, because
  the BE read-only-safe list is empty.
- (2) and (6) stay as builder checks with a stated default: "no details → generic words" and "no needs line".

Put these answers into the Define.

### LOW

- **L1.** Pin these in PR1: `PayrollGate.kt` and `HrDirectoryScreen.kt` (verified unpinned: not covered by
  `risk-paths.txt:540-584`), `build-rules/**` (`:330`, see H1), and the new `NeoNeedsRefusal.kt`, `NeoNeedsWords.kt` and
  `NeoNeedsOverrideGate`. The last three decide the override offer, so pin each by name.
- **L2.** Add `NeoNetworkFailureException.toFailureInput` (`NeoFailureCause.kt:200`) to the adapter list. Keep the
  area's `details.modules` in `ModuleReadOnly`.
- **L3.** R6 says the needs 409s re-read the session, but §8 tests only `isEntitlementRefusal` for MODULE_READ_ONLY, and
  that function is 403-only (`NeoEntitlementRefusal.kt:21`). A refused write changes nothing. *Fix:* drop the 409 half of
  R6 and re-read the org view after an applied override instead.
- **L4.** ADR deviations to record as resolved, with a reason:
  - §1.12 "Needs missing: {x}" badge and the §4 NEEDS-2 row's "badge and count" are replaced by the Read-only pill and
    the source line, with no count;
  - the §1.10 "App gate test" is only partly met. Add a build-rule check that the needs codes and words appear only in
    `NeoNeedsRefusal.kt`/`NeoNeedsWords.kt`.
- **L5.** The banner's tone: the Define is warning (§4.2), the lead's summary says "neutral". "Neutral" in Q1 is about
  the wording (no place). State that the tone is warning, per `building-blocks.md:244` ("module off").
- **L6.** A Super Admin who gets `overridable: false` because a legal duty is in effect (`NeedsRefusals.kt:84`) cannot
  tell that apart from "no right". Accept it, and say in `entitlements.md` that "Switch {x} off first" covers both.
  STATUTORY_DUTY_IN_EFFECT is reachable only in a race.
- **L7.** Add a Done row: "core keys moved and translated (nb/sv/da) by the lead at merge"
  (`naming-standard.md:102-104`). D6 counts module keys only.
- **L8.** For a branch-only READ_ONLY, the banner's owner help says "Ask Neovatus". An owner can switch a module at a
  branch themselves only off, not on, so this is right. Keep it, and add a one-line reason in §4.2.
- **L9.** Add a test that a confirmed override resends the same target: entry, `enabled`, branch, amendment reference.
  "Same reason" alone is not enough.
- **L10.** `CompanyModuleMatrix.kt:210` pills `row.companyOn` (configured), not effective. Say whether the state pill
  there shows configured or `state`. Recommend `state` for readers.
- **L11.** The nb/sv/da drafts have no native check (§12). That is accepted per the process. List the keys in the
  lead's language check.

## Judgements asked

1. **Contract → UI.** Every field and code maps to a UI behaviour except `childCompanyId` (M8) and the area `modules`
   (L2). Nothing is invented. `areas` waiting for INV-1 (Q3) is sound: there is no App reader today.
2. **Replacing `LocalNeoOffline`:** not safe as written (H1). Safe with the fix's shape.
3. **Q2, Q6, Q8.**
   - **Q2:** agree with one gate, disagree with the replacement (H1).
   - **Q6:** "no change" only with the wrong word named and the backlog row filed (M6).
   - **Q8:** not settled until the placement is fixed and Jabran's look is a merge gate (M7).
   - **Q1, Q3, Q4, Q5 and Q7:** agreed. Q5 is widened by M5.
4. **Rights.** Sound:
   - the override is offered only on `overridable: true`;
   - the server decides Super Admin (`NeedsOverrideAuthority.kt`; `NeedsRefusals.kt:84`);
   - `NEEDS_NOT_MET` is never overridable;
   - `overrideNeeds` is not encoded when false: `encodeDefaults` is off in `EntitlementServiceImpl.kt:19` and
     `AgreementServiceImpl.kt:21`;
   - the five App bodies cover all seven BE endpoints (`EntitlementDtos.kt:136-163`; `AgreementDtos.kt:126-139,198-211`);
   - enrolment create never sends it.

   L9 adds a test that the resend keeps the same target.
5. **i18n and design system:** M1, M2 and M7. Otherwise it uses existing pieces: notice, tag tones, reason gate,
   `NeoJoin.And`, and the existing keys.
6. **Tests, red plan and risk paths:** the red-first plan and the neighbour set are good. Missing tests: H1 (offline
   unmodified), M3, M4, M5, M8 and L9. Missing pins: L1.
7. **Conflicts:** M9 closes the open §12 items. L4 records the ADR deviations.

## Re-check 1

**GAPS**: 1 new HIGH, 2 MEDIUM, 2 LOW. All 21 first-round findings are closed or acceptably answered. The new gaps were
found while checking the three builder defaults and the revised R2 and §4.2. All are Define edits: no BE change, no product
call for Jabran.

Read only: App `origin/ds/needs-2-define` `92936e009` (`define.md`, verdict-response table at the top), App `origin/develop`
`1babb9f3d`, BE `origin/develop` `1cebd083d`.

### H1 closure (verified)

| Check | Result |
|---|---|
| `LocalNeoOffline` and `OfflineGateLiftRule` untouched | Yes. §4.3: `LocalNeoOffline` stays a Boolean, offline only; the rule and its baseline are unchanged. |
| Offline wins in the combined read | Yes. `neoWriteBlock()` returns `Offline` first, then `ReadOnly`, else null (§4.3 item 2). |
| The table lists which readers move | Yes. Every reader I listed is there. The table is correct: `NeoFooterLayout.kt:67` and `NeoConnection.kt:18` are comments only. `NeoFooterActions.kt:201` reads the local and correctly moves to the combined read. `NeoStepUpHost` is composed at shell level (`NeoEnterpriseShell.kt:355`), outside the scope, so the step-up sheet is never blocked by read-only. |
| The dialog roots see the scope | Yes. Dialog roots read the combined block (`NeoModalFocus.kt:396`, `NeoPhoneSheet.kt:309`), and the scope draws its own key guard inside the page. |
| New pinned rule | Specified with a red test: `ModuleReadOnlyScopeRule`. It is pinned by name and under `build-rules/**` (`risk-paths.txt:330`). Only `NeoSmartContentArea.kt` may provide the local; only `NeoDiscardChangesDialog` may lift it. |
| 7 offline tests unmodified | Yes. §8 "Offline unchanged" and D11 name all 7, and all 7 exist on develop. |
| Payroll writes outside the gate | Covered. `PayrollAccess.writesOn` ANDs into every flag at `PayrollAccess.kt:65-82`, and `offered(actions)` covers the `actions[]` paths. The builder lists each `NeoButton(` with its gate. |

### Other closures

All closed: M1, M2, M3, M5, M6, M8, M9 and L1 to L11.

- **L8 differs from my fix, and I accept it.** The workspace spec `NeoERP-App/docs/design/specs/org.md:207-209` gives an Owner
  or Company Admin the branch cells within the agreement (`ORG.BRANCH.MODULES.UPDATE`). The code already has that flag
  (`CompanyDetailAccess.kt:98`). The banner uses the right to pick a navigation label only. The server still decides.
- **M7 differs from my fix.** Placing the banner first in the page body is accepted: Payroll pages draw no `NeoPageHeader`
  (grep: none in `feature/payroll`). MR-6 is named. Jabran's screenshot OK is a merge gate (§9). Its second branch is
  wrong: see RC-M2.

### New gaps

**RC-H1. The Entitlement and Agreement services drop the 409 body.** The needs refusals cannot reach the gate, and a refused
agreement change reads as saved.
- **How the transport returns errors.** `putJson` and `postJson` return an HTTP error's body as the call's result; they
  do not throw (`NeoErpNetworkRuntime.jvm.kt:236-237`; `NeoNetworkFailure.kt:20-23,45`).
- **Entitlement path** (`EntitlementServiceImpl.kt:43-95`). It decodes that body as `ResolvedEntitlementsDto`
  (`:103-107`), and `companyId` is a required field (`EntitlementDtos.kt:46`). So a 409 fails to decode and becomes
  `NeoError.UnknownError`, with no status, code or body (`NeoResult.kt:176-225`, fallback at `:225`). The consequences:
  - `parseNeedsRefusal` never sees `details`;
  - `refusedInGate` is false;
  - the override is never offered;
  - D6 and D7 cannot be met for any switch.

  The Define treats this path as already fine (§12 lists only Agreement and Requests).
- **Agreement path** (`AgreementServiceImpl.kt:49-81`). Create, renew and the amendments ignore the returned body and
  return `Unit`. A 409 refusal (`NEEDS_NOT_MET`, `NEEDED_BY_OTHERS`, `FEATURE_NOT_RELEASED`, also the existing
  `AGREEMENT_ALREADY_ACTIVE`) is reported to the view model as success.
- **Requests path: verified fine.** `raiseRequest` and `approveRequest` go through `decodeSingle`, which calls
  `throwIfApiError` and keeps the body (`OrganizationServiceImpl.kt:123-166,480-486,496-507`). BE bodies carry `status`
  (`GlobalExceptionHandler.kt:151-158`).

These findings come from reading the code, not from a run.

*Fix:* settle this now, not as a builder check.
1. **In PR1, add an API-error check to both services**, the same as `OrganizationServiceImpl.kt:491-507`: an object with
   `status >= 400` throws `NeoApiException(status, message, fieldErrors, body = payload)`.
   - `EntitlementServiceImpl`: before `decodeResolved`.
   - `AgreementServiceImpl`: on every write's returned payload.
2. **Write red tests** with a fake runtime that returns the 409 body. They prove three things:
   - the entitlement switch yields `ServerError(409)` with `details`, and `parseNeedsRefusal` reads it;
   - a refused amendment is a `Failure`, not a `Success`;
   - an empty 2xx stays a success.
3. **Pin both service files by name** (beside the `features/entitlement/**` `:292` and agreement `:614` globs).
4. **Delete §12 bullet 1.**

**RC-M1. R2 as written changes today's main path and widens it.** It says a company-level effective answer (`branchId`
null) counts ON + READ_ONLY, "otherwise `selectedCompanyModules[].enabled`". On a branch-level bootstrap (the normal case
for a branch member) that would do two wrong things:
- hide a READ_ONLY Payroll, which fails D1;
- show a module switched **off at the branch** but on for the company. That widens today's rule: `AuthSessionMapper.kt:96`
  uses the effective set whatever its level.

*Fix:* reword R2 as follows.
1. Wherever an effective answer exists, the set is its ON + READ_ONLY entries, at any level.
2. `selectedCompanyModules[].enabled` is used only where there is no effective answer (`:97`) and on the context path at
   `ContextRepositoryImpl.kt:45`, which stays fail-closed.

Add a test for a branch-level bootstrap with a branch-off module. Also add a branch-level READ_ONLY case to
`AuthSessionMapperNeedsTest`.

**RC-M2. §4.2's notes-line branch contradicts page anatomy.** PA-1.4 (`page-anatomy.md:89-92`) allows the head's notes line
"only for demo figures or a past-period notice", and a warning notice is not a notes line. *Fix:* use one rule for every
page. The notice is the first item of the page body, under the head when the page has one. Drop the notes-line sentence.
No page with a head can be READ_ONLY today, so nothing else changes.

**RC-L1.** `org_modules_error_needs_not_met_*` says "Switch it on first", but `%2$s` can be several names ("Payroll and
HRMS"). *Fix:* write "Switch %2$s on first, or both in one change."

**RC-L2.** The Q6 BE backlog row is written into §11 "for the lead" but is not filed yet. *Fix:* the lead adds it to BE
`docs/backlog.md` at the PR2 merge, with the App follow-up row. Make it a done row.

### The three builder checks

| Check | Default safe? | Settle now? |
|---|---|---|
| 409 details on the Agreement and Requests paths | **Requests:** verified, keeps the body. **Agreement:** not safe. The default "no details → generic words" never happens, because the refusal is reported as success. The Entitlement path has the same root cause. | **Yes: RC-H1.** |
| Franchise name loaded for `childCompanyId` | Yes. It affects words only; "A franchise of this group" is true and does not touch rights. | No. |
| BE strips payroll `actions[]` writes when READ_ONLY | Yes. The App drops them anyway (`offered`), and the server refuses with `MODULE_READ_ONLY`. | No. |

After RC-H1, RC-M1 and RC-M2 are edited in, the Define is READY. The same seat does not need to review it again. The
security seat should see RC-H1's error check in the PR1 diff.

## Re-check 2

**GAPS**: 1 MEDIUM, 3 LOW, all small Define edits. RC-H1, RC-M1, RC-M2, RC-L1 and RC-L2 are closed. Once M1 below is
edited in, the Define is READY. No other seat needs to review it again.

Read only: App `origin/ds/needs-2-define` `1a52d548f` (the "Re-check 1" table and the diff against `92936e009`), App
`origin/develop` `1babb9f3d`.

### Closures (verified)

- **RC-H1 → PR0 (§4.0, §8, §9, D14).** The Entitlement and Agreement services now go through one shared API-error check,
  with red tests per path and RISK. The pins resolve:
  - `features/entitlement/**` `:292`;
  - `features/organization/data/**` `:612`;
  - `features/agreement/**` `:614`;
  - `core/network/**` `:282`;
  - both service files by name.
- **Every agreement write path is listed.** The App has five agreement writes: create, renew, amend limit, amend module
  and amend feature (`AgreementServiceImpl.kt:49-81`; the interface `AgreementService.kt:25-33` has no others). There is
  no addendum writer in the App, and Platform → Agreements only reads (`:23`). PR0's `AgreementServiceErrorTest` covers
  all five.
- **Enrolment's agreement create is not an `AgreementService` path.** It goes through
  `OrganizationServiceImpl.enrollCompany` → `decodeSingle` → `throwIfApiError` (`:286-298`, `:480-486`), which already
  keeps the body. See L2.
- **RC-M1:** R2 now reads "any effective answer, at whatever level it was given → ON + READ_ONLY". Company module rows
  are used only without an effective answer (`AuthSessionMapper.kt:97`) and on the context path, which stays
  fail-closed. Branch-level tests are added (§8). Today's rule at `:96` is kept.
- **RC-M2:** one rule. The notice is the first body item, under the head when one exists, never in the head (PA-1.4).
- **RC-L1:** "Switch %2$s on first". **RC-L2:** the backlog row is now done row D13.

### Does moving the helper change today's Organization mapping?

**Not if it is moved verbatim. Nothing in the Define or the tests holds it verbatim.**
- **The Organization copy** (`OrganizationServiceImpl.kt:491-507`) has three properties that make today's mapping:
  1. The String overload parses **strictly**. `json.parseToJsonElement(payload)` has no `runCatching`, so a non-JSON
     error body, such as a gateway's HTML 502, throws and becomes `UnknownError`.
  2. It decodes `NeoApiErrorResponseDto` with the service's `Json { ignoreUnknownKeys = true }` (`:50`). A stricter
     `Json` would fail that decode, drop `fieldErrors`, and turn today's `ValidationError` (`NeoResult.kt:179`) into a
     `ServerError`. That would break `refusedInGate` (`OrgModuleMatrix.kt:290-291`).
  3. Its fallbacks are `apiError?.status ?: status`, the message chain, and `body = payload`.
- **Other copies differ.** `PlatformServiceImpl.kt:118-130` wraps the parse in `runCatching` and returns quietly on
  non-JSON. If the shared helper were built from that copy, an Organization status change (activate or deactivate,
  `:429-444`) that met a non-JSON error body would read as **success**.
- **The stated proof proves little.** "Organization service tests unmodified" holds no weight: no test covers the helper.
  The Organization service tests on develop are paging, branch-default and ownership tests, and none of them covers
  error bodies.

### Gaps

**M1. Hold the helper to today's Organization semantics, with a test written first.** *Fix:* add to §4.0 and §8, PR0:
1. The helper is the Organization copy moved verbatim: strict parse in the String overload, the caller's `Json` with
   `ignoreUnknownKeys` (or the helper's own, equivalent one), and the same fallbacks.
2. **Before the move, write `ApiErrorCheckTest`.** It pins today's behaviour, and it passes on develop against the
   Organization copy:
   - blank → no throw;
   - non-JSON → throws;
   - a JSON array, or an object without an int `status` → no throw;
   - `status < 400` → no throw;
   - `status >= 400` with `fieldErrors` → `NeoApiException` with `fieldErrors` and `body`, which maps to
     `ValidationError`;
   - `message` absent → falls back to `obj.message`, then "Request failed.".
3. PR0 does not merge the other copies (Platform, People, Roles, CompanyAccess, Security). They differ, for example
   Platform's `runCatching` and `iamErrorText`. If they are merged later, that is its own change.

**L1.** §8's Agreement line says "an existing 4xx the screens show … maps to the same display". Today these 4xx never
reach `saveError`, because the body is dropped and the call returns `Unit`. *Fix:* say that a 4xx now reaches `saveError`
(`AgreementViewModel.kt:193`) with its code and words, where it was a silent success before.

**L2.** Enrolment is the place where `NEEDS_NOT_MET` on create is met (§4.7), and it uses the Organization path. *Fix:*
add one PR0 case: `enrollCompany` with a 409 `NEEDS_NOT_MET` body gives `ServerError(409)` with `details`. It passes
today, and it guards the helper move.

**L3.** After PR0, today's non-needs 409s on switches reach the gate or page error with their code. These include
`STATUTORY_FEATURE_REQUIRED`, `MODULE_NOT_IMPLEMENTED` and `FEATURE_COMPANY_SCOPED`. Some are worded by the App; the
rest show the server's English (`NeoErrorDisplay.kt:200`), where they were a generic `UnknownError` before. This is
better, but people will see it. *Fix:* list it in PR0's report and in the test steps for Jabran.

### Coordinator's two questions

1. **Does moving the helper change any current Organization mapping?** It does not if moved verbatim. The Define must
   say so and pin it with a test first (M1). As written, nothing stops a tolerant copy from turning a non-JSON error on
   an Organization status change into a silent success.
2. **Are all agreement write paths listed?** Yes, all five, and enrolment is covered through the Organization path (L2).

## Final verdict (new-Mac lead, 2026-12-18): **READY** at App `ds/needs-2-define` `c40182878`

Re-check 2 MEDIUM and L1–L3 folded in, lines checked by the lead: define.md:49-50 (M1 rule, Organization copy verbatim, never the Platform copy; `ApiErrorCheckTest` first), :145, :337, :350. No further seat round (L-690).
