# Itqan full manual test list

Written 2026-12-05 for Jabran. It merges the existing click lists for everything built so far: HR, Accounts and Payroll
(App slices S1 to S9). First run: the local dev stack. Later run: the same list on itqan-test.

How to use it: work top to bottom. Tick the box when a test passes. If a step does not match "Expected", stop and report it
(see "How to report a finding").

## Contents

1. [Where to run it](#where-to-run-it)
2. [How to report a finding](#how-to-report-a-finding)
3. [Setup and sign-in](#setup-and-sign-in) (SET-1 to SET-5)
4. [HR](#hr) (HR-1 to HR-30)
5. [Accounts](#accounts) (ACC-1 to ACC-16)
6. [Payroll](#payroll) (PAY-1 to PAY-24, slice order S1 to S8)
7. [Inbox and approvals](#inbox-and-approvals) (APR-1 to APR-5, Payroll slice S9)
8. [Coming (not built yet)](#coming-not-built-yet)
9. [Later: the same list on itqan-test](#later-the-same-list-on-itqan-test)

Rules for every test in this list:

- "Demo password" means the demo password from the demo sign-in sheet (BackEnd `docs/local-demo-data.md`, "Signing in").
  No password, code or token is written here, and none belongs in a finding.
- "Second code" means the six-digit code for people who need a stronger sign-in. Read it with the BackEnd helper
  `scripts/demo-totp-code.sh <user>` (dev stack). Never copy it into a note.
- A tag in square brackets, such as [real device], means the test only makes sense on that kind of target.
  Tests without a tag work on any target.
- A step that works only in mock mode is marked [mock only]. On the real stack, use the real-stack version given beside it.

---

## Where to run it

You will test on four targets. All of them talk to the same backend on this Mac.

Start the backend first (once, for all targets): from `NeoERP-BackEnd`, run `scripts/run-all-services.sh`. Then seed the
demo data as written in SET-1.

| Target | Start it | Server address to pick | One-time step |
|---|---|---|---|
| iOS simulator | Open `NeoERP-App/iosApp/iosApp.xcodeproj` in Xcode. Scheme **iosApp**, configuration **Debug**, pick an iPhone SE (3rd gen) or an iPad simulator, press Run. The Gradle step builds the shared framework first. | Dev (default): `localhost`. No change needed. | Put your own team in `iosApp/Configuration/Config.xcconfig` (`TEAM_ID=`) if Xcode asks for signing. Do not commit that edit. |
| Mac desktop App | In `NeoERP-App` run `./gradlew :composeApp:run --no-daemon`. Or build the packaged test app: `./gradlew :composeApp:createDevDistributable --no-daemon`, then open `composeApp/build/compose/binaries/main/app/Itqan Dev.app`. | Dev (default): `localhost`. | None. The packaged "Itqan Dev" app is fixed to the local backend. |
| Android emulator | In Android Studio, open `NeoERP-App`, choose the `composeApp` Android run configuration with the **debug** build variant, and run it on the emulator. | `localhost` (Dev default). The docs do not use 10.0.2.2. The emulator reaches the Mac through port forwarding instead. | Every time the emulator starts: run `NeoERP-BackEnd/scripts/android-reverse.sh`. It forwards ports 8080, 8082 and 8083 (itqan-test: 9080, 9083, 9082). |
| Android phone on a USB cable | Same as the emulator, but pick the phone as the run target. | `localhost`. | Same `android-reverse.sh` step each time the phone connects. |
| Physical iPhone or Android phone on Wi-Fi | Build and install the **Debug** build from Xcode or Android Studio. | **Conflict in the docs.** See the note below the table. | See the note below the table. |

Server choice (debug builds only): at the bottom of the sign-in screen, tap **Change server**, pick a choice, tap **Use this
server**. The app signs out first, clears its stored tokens and returns to the sign-in screen. Choices: Dev (default,
gateway `localhost:8080`, sign-in `localhost:8083`), itqan-test on this Mac (`localhost:9080` / `9083`), itqan-test over
Tailscale (`https://<name>:9480` / `9483`), Custom (https only). Release builds have no Server field. Source:
`docs/operations/device-server-address.md` in the `app-server-address` worktree.

Note, the Server choice is not on `main` yet. It lives on the branch `app/debug-server-address` (not merged). On a build from
`main` there is no Server field and the app always uses Dev (`localhost:8080` / `8083`). Check the bottom of the sign-in
screen before you start.

Note, physical phones on Wi-Fi. The docs disagree. The newer doc (`device-server-address.md`) says a phone cannot use the
Mac's `localhost` and that the Mac's Wi-Fi address will not work: sign-in tokens carry the issuer the stack was seeded with
(`http://localhost:...`), and debug builds allow plain http for `localhost` only. For a physical iPhone it says to use
Tailscale (itqan-test over Tailscale, "not tested end to end yet"). The older `NeoERP-App/README.md` says a physical iPhone
can use the Mac's Wi-Fi address by editing `NEOERP_LOCAL_HOST` in `NeoLocalHost.kt` and starting the backend with
`NEOERP_HOST=<same IP>`, with "current auth limitations". This list follows the newer doc:

- Physical **Android** phone: use the USB cable and `android-reverse.sh` (above). It then works like the emulator.
- Physical **iPhone**: no local path is confirmed. Either try Tailscale (see the last section), or use the README's
  Wi-Fi address route at your own risk and note what happens. If neither works, skip the [real device] tests and keep them
  for the itqan-test round. iOS may ask once to allow **Local Network** access when the app first reaches a Wi-Fi address.
  Allow it. (The repo has no Local Network usage text in `Info.plist`, so check that the prompt appears.)

Test tags used in this list:

- [simulator or device] works on the iOS simulator, a real iPhone or iPad.
- [real device] needs real hardware: Touch ID or passkey, real airplane mode, VoiceOver on hardware, a screenshot or screen
  recording block you want to see on a real screen.
- [desktop] only on the Mac App.
- [Android] only on an Android target.
- [Larger Text] set the system text size to the largest (iOS: Settings, Display, Text size, or Accessibility, Larger Text;
  Android: Settings, Display, Font size).
- [iPad] needs the wide layout.

---

## How to report a finding

Send, in plain words:

1. The test id (for example `PAY-12`).
2. The step number.
3. What you saw, and what "Expected" said.
4. The target (iOS simulator, desktop, Android emulator, phone) and the server choice.
5. A screenshot, kept on your own machine. Never commit it, and never share one that shows a readable CNIC, bank account,
   password, code or token. Delete it when the finding is closed.

Do not paste passwords, second codes or tokens into the note.

---

## Setup and sign-in

### Before you start

- Company: none yet. These tests prepare the stack.
- Data: the demo data from BackEnd `docs/local-demo-data.md`. One person with Payroll data needs the Payroll seed too.

- [ ] **SET-1 · Prepare the dev stack (operator, once per reset)**
  Demo user: none (a terminal).
  1. Start the backend: `scripts/run-all-services.sh`. Expected: no `no payroll keys` warning in the log.
  2. Seed in this order, as in `docs/local-demo-data.md`: tenants and sign-ins (`seed-demo-tenants.sh`), then the HR seeds
     (`seed-demo-hr.sh`, `seed-demo-hr-sensitive.sh`, `seed-demo-hr-documents.sh`, `seed-demo-hr-ess.sh`), then the budget
     seed (`seed-demo-budgets.sh`) for Accounts. Expected: each ends without an error.
  3. For Payroll, follow BackEnd "Payroll (P1)" operator steps 1 to 7 (`payroll-dev-keys.sh`, gateway routes, restart,
     the ORG-FACTS-2 seed, demo tokens, `seed-demo-payroll.sh` twice). Expected: the first run ends `writes: N` with N above 0.
     The second run ends `writes: 0` and asks for no sign-in again.
  4. Expected overall: the stack is up and the demo people below exist.

- [ ] **SET-2 · Pick the server and open the sign-in screen**
  Demo user: none.
  1. Start the App on your target (see "Where to run it").
  2. Look at the bottom of the sign-in screen. Expected: on a debug build with the Server choice, a **Server** line shows
     **Dev**. On a build without the branch, there is no line.
  3. For the dev stack keep Dev. Expected: sign-in opens in the system browser on the local sign-in page.

- [ ] **SET-3 · First sign-in and the company chooser**
  Demo user: Bilal Ahmed (HR Manager and HR Admin, Lahore Textiles; also a member of Sialkot Mills).
  1. Sign in with the demo password. Expected: a company chooser (he has two companies). Pick **Lahore Textiles**.
  2. Look at the top right. Expected: the company name shows. The menu shows HR items.
  3. Switch to **Sialkot Mills** and back. Expected: the page reloads for each company, nothing from one company shows in
     the other.

- [ ] **SET-4 · Change the language**
  Demo user: Bilal Ahmed, Lahore Textiles.
  1. Open the profile menu, then Language, then Norsk bokmål. Open HR, then Employees, then any employee.
     Expected: tabs read "Oversikt, Jobb, Personlig, Lønn". Nothing is English except people's data.
  2. Switch back to English. Expected: English again.

- [ ] **SET-5 · Sign out and sign in again**
  Demo user: Bilal Ahmed.
  1. Profile menu, then Sign out. Expected: the sign-in screen.
  2. Sign in again. Expected: you land back in the app with no crash.

---

## HR

Status: HR is complete. The only open row is the Touch ID passkey test (HR-25). It is not a blocker for other work.
Sources: `docs/jabran-device-test-hr.md`, `docs/hr-closeout.md`, `NeoERP-App/docs/agents/hr-2b/tester.md`, `hr-3a/tester.md`,
`hr-3b/tester.md`. (HR-1, the directory and organisation screens, has no written click list beyond the smoke test HR-1.)

### Before you start

- Company: **Lahore Textiles** unless a test says otherwise (Kystgruppe Nordic for Ola Nordmann, Stockholm Handel for Erik Berg).
- Data: all four HR seeds must have run (SET-1), plus `seed-demo-hr-ess.sh --d16` from BackEnd main. They create: Omar Farooq
  (EMP-0058) with a waiting address request, a waiting tax-residence request, an approved legal-name change and an HR-made
  waiting bank change; Sara Malik with two employments; an ended employee; a login with no employee record; an invited employee.
- Demo users used below: Bilal Ahmed (HR Admin), Nadia Hussain (HR officer: cannot decide requests, no Sensitive data),
  Ayesha Khan (Owner, also an employee), Zainab Raza (Line Manager), Omar Farooq (employee), Sara Malik (employee at two
  companies), Ola Nordmann (Owner of Kystgruppe Nordic), Neovatus support (superadmin, platform).
- Testing leaves data behind (new requests, new contacts). If a test seems to start from the wrong state, re-run the HR
  seeds from SET-1.

- [ ] **HR-1 · Build, start and open an employee (smoke)**
  Demo user: Bilal Ahmed (HR Admin), Lahore Textiles.
  1. Sign in. Expected: the app starts, no crash.
  2. HR, then Employees, then Omar Farooq. Expected: the record has the tabs Overview, Job, Personal, Pay, Documents, Activity.

- [ ] **HR-2 · Pay tab: masked values and Reveal**
  Demo user: Bilal Ahmed.
  1. Omar Farooq, then Pay. Expected: Identity card with CNIC "••••5671", date of birth "12 Apr ••••", legal sex "••••", each
     with **Reveal**. Salary account is masked with holder, bank code, Effective from, Approved by. Other pay details show
     Tax residence PK and masked EOBI and PESSI. "Salary: Set in Payroll".
  2. Tap **Reveal** on the CNIC. Expected: the full CNIC, a line "Hidden again in 30 seconds" counting down, and a **Hide** button.
  3. Wait 30 seconds. Expected: masked again.
  4. Reveal the account, switch to the Job tab and back. Expected: masked again.
  5. Reveal the account, then send the app to the background and return. Expected: masked again.
  6. On a phone: repeat steps 1 and 2. Expected: rows stack, Reveal buttons are full height (44 pt).

- [ ] **HR-3 · Decide a bank change (approval card)**
  Demo user: Bilal Ahmed.
  1. Omar, then Pay. Expected: a card at the top "Ayesha asked to change the salary account of Omar Farooq on {date}", status
     Waiting, masked old and new account, holder, bank code, reason, document name, a tick "I confirmed the new details with
     Omar Farooq by a channel I already had", **Approve** (off) and **Reject**, and "Tick the confirmation above to approve."
  2. Tap **Reveal** on the new account. Expected: the full account for 30 seconds.
  3. Tap **Reject**, then Cancel. Expected: a dialog "Reject Ayesha's request" with a reason field. After Cancel nothing changed.
  4. Tick the confirmation, tap **Approve**. Expected: toast "Account change approved", the card is gone, the salary account
     shows the new mask, History lists it Approved "Decided by Bilal Ahmed".
  5. Download the bank letter (document row, **Download**). Expected: save dialog or share sheet with the file name, toast "Saved ...".

- [ ] **HR-4 · Own request cannot be decided by the maker, Owner's own**
  Demo users: Ayesha Khan (Owner, Lahore Textiles), then Ola Nordmann (Owner, Kystgruppe Nordic).
  1. As Ayesha, open an employee with a waiting bank change she made. Expected: "This is your own request. Someone else decides
     it." and **Withdraw** only.
  2. As Ola, open Ole, then Pay. Expected: Approve and Reject. Approve opens "Approve as the Owner's own" and asks for a reason.
     Reveal of the new account asks for a reason first.
  3. Approve with a reason. Expected: a toast, and History shows "Owner's own".

- [ ] **HR-5 · Change an account and other pay details**
  Demo user: Bilal Ahmed (an employee with no waiting change).
  1. Pay, then **Change account**. Expected: panel "Change salary account" with a note that a second person approves it,
     account type, number, bank code, holder, Effective from, Reason, Supporting document.
  2. Type an IBAN with one wrong digit. Expected: "This IBAN's check digits don't match. Check the number." Correct it.
     Expected: hint "Check digits match".
  3. Set Effective from to yesterday and **Send for approval**. Expected: the date field refuses it (pay already sent can't be redirected).
  4. Set today, add a PDF bank letter and a reason, **Send for approval**. Expected: toast "Account change sent for approval",
     and a waiting card with your name replaces **Change account**.
  5. **Edit pay details**: change EOBI and PESSI with a reason, Save. Expected: toast "Pay details saved", masks end in the new digits.

- [ ] **HR-6 · Identity panel and Add employee**
  Demo users: Bilal Ahmed, then Ola Nordmann, then Nadia Hussain.
  1. Bilal: Pay, then Identity, then **Edit**. Expected: Type of id (CNIC, Other id), National id empty with "The stored number
     stays hidden", Date of birth, Legal sex, Reason.
  2. Type Rashid Mahmood's CNIC and a reason, Save. Expected: "Another current employee already has this id. Rashid Mahmood, EMP-0107".
  3. Employees, then **Add employee** as Bilal. Expected: an Identity section (Type of id, National id, Date of birth, Legal sex).
  4. As Ola (Norway): Add employee. Expected: Type of id shows Fødselsnummer, D-nummer, Other id and there is no Legal sex.
  5. As Nadia: Add employee. Expected: no Identity section, and "National id, date of birth and app access are added on the record later."
  6. As Bilal: Add employee (quick add), tick **Give app access after saving**, Save. Expected: People's invitation sheet opens for the new employee.

- [ ] **HR-7 · Rights: Nadia, line manager, support**
  Demo users: Nadia Hussain, Zainab Raza, Neovatus support (platform sign-in, see HR-25).
  1. Nadia: Omar, then Pay. Expected: only "Pay details need the Sensitive data permission."
  2. Zainab (Line Manager): a team member's record. Expected: no Pay tab. Personal shows the work contact only with "You see the
     work contact only...". The directory says "My team". Opening someone outside the team is refused.
  3. Support inside Lahore (after Enter company, HR-25): Omar, then Pay. Expected: only "Not shared with Neovatus." Personal shows no date of birth.

- [ ] **HR-8 · Personal tab (HR side)**
  Demo user: Bilal Ahmed.
  1. Omar, then Personal. Expected: Personal details, Contact details, Emergency contacts "1/5" with Sana Farooq, Spouse.
  2. **Edit**, change the legal name, Save without a reason. Expected: the reason error is visible. Add a reason, Save. Expected:
     toast "Personal details saved", the header shows the new name.
  3. **Add emergency contact** until 5/5. Expected: at 5/5 Add is replaced by a note about the maximum of 5.
  4. **Remove** one. Expected: a confirm dialog, then toast "Emergency contact removed", 4/5, Add is back.

- [ ] **HR-9 · Documents tab**
  Demo user: Bilal Ahmed.
  1. Omar, then Documents. Expected: rows with type badge, file name, "{size} Added {date} by {name}", document type, **Download**
     and **Delete** where allowed.
  2. A bank letter of an approved account change. Expected: no Delete, with "Kept as evidence of an approved account change.
     It can't be deleted."
  3. **Download** the certificate. Expected: "Downloading...", then the save dialog (desktop) or Save to (Android) or share sheet
     (iOS), then toast "Saved {name}". Cancel the dialog once: nothing is said.
  4. **Upload**, then Upload without choosing. Expected: "Choose the document type."
  5. Pick Certificate and a PDF over 10 MB. Expected: refused as too large.
  6. Pick a PDF under 10 MB, Upload. Expected: toast "Document added", the new row shows your name.
  7. **Delete** it: 3 characters of reason keeps Delete off. A full reason works. Expected: toast "Document deleted", row gone.
  8. Readers: Nadia sees only non-sensitive rows with "N documents need the Sensitive data permission." and Upload offers only
     Certificate and Other. Support (Enter company) sees no sensitive rows, no Upload, no Delete. Line manager has no Documents tab.

- [ ] **HR-10 · Activity tab**
  Demo users: Bilal Ahmed, then Nadia Hussain, support, Zainab Raza.
  1. Bilal: Omar, then Activity. Expected: entries by day, newest first, plain sentences ("Account change asked for, from {date}"),
     "{time} {name}", changes as "Field: before to after". No codes (no PK_CNIC, BANK_ACCOUNT).
  2. Filter Job, Pay details, Personal, All. Expected: only that kind. **Load more** at the end if more exist.
  3. Switch the language to Norwegian. Expected: every sentence is Norwegian (names and values are data).
  4. Nadia, Pay details filter. Expected: "Values hidden: they need the Sensitive data permission." Field names only, no masks.
  5. Support: Expected "Not shared with Neovatus." Zainab: "You see job changes only." Job entries only, no filter.

- [ ] **HR-11 · Export CSV**
  Demo users: Bilal Ahmed, then Zainab Raza and support.
  1. Employees. Expected: **Export CSV** beside Add employee.
  2. Filter Department = Weaving, then **Export CSV**. Expected: "Exporting...", a save dialog with `employees-{date}.csv`, toast
     "Saved ...". The file has only the filtered people, no national id, birth date or bank column.
  3. Zainab (My team) and support: Expected: no Export CSV.

- [ ] **HR-12 · Self-service Home and Me**
  Demo user: Omar Farooq (employee, Lahore Textiles).
  1. Sign in. Expected: Self-service Home. "Hello, Omar", header "Lahore Textiles" with position and EMP-0058, the bell, bottom bar
     Home, Pay, Leave, Time, Me with Home selected. My requests shows the waiting address request and HR's bank change.
  2. Tap **Me** and scroll. Expected: Profile, Contact, Emergency contacts ("Called first" on the first), Personal details (address
     "Waiting for HR since {date}", ID line "To change your ID number, contact HR."), Bank and tax (••••6702; "HR is changing your
     account to ••••4410."), My requests newest first. No full account or national id anywhere.

- [ ] **HR-13 · Edit contact, with the sign-in check**
  Demo user: Omar Farooq. Second code needed.
  1. Contact, then **Edit**, change the private phone, **Save**. Expected: a sheet "Confirm it's you".
  2. Tap **Cancel** on that sheet. Expected: the contact sheet stays open, the new phone still typed, "Not saved: sign-in needed.
     Your entries are kept. Try again and sign in when asked."
  3. **Save** again, **Continue**, sign in with the demo password and the second code. Expected: saved once, toast "Contact
     details saved", the new phone is on Me.

- [ ] **HR-14 · Emergency contacts (no sign-in asked)**
  Demo user: Omar Farooq.
  1. Emergency contacts, **Add**, a name and phone, **Send**, then **Make first** on the new one. Expected: no sign-in asked.
     The new contact is added, then first with "Called first".
  2. Remove a contact, then **Undo** on the toast. Expected: removed, then back in place.

- [ ] **HR-15 · Address and tax-residence requests**
  Demo user: Omar Farooq.
  1. My requests, the waiting address, **Withdraw**. Expected: "Request withdrawn".
  2. Tap **Ask again** on the toast, change line 1, **Send**. Expected: no sign-in. "Request sent to HR". The address row says
     "Waiting for HR since {today}".
  3. Tax residence, **Ask to change**, country AE, date 1 Jan of last year, **Send**. Expected: refused on the date field with
     "Pick a date from {earliest} to {latest}."
  4. Change the date to the 1st of next month, **Send**. Expected: sent, no sign-in.

- [ ] **HR-16 · Bank change request (self-service)**
  Demo user: Omar Farooq. Second code needed. This needs HR's waiting bank change to be gone first (Bilal rejects it, or HR-3 step 4).
  1. While HR's change waits: Bank account. Expected: no **Ask to change**, the line "HR is changing your account to ••••4410.",
     and no Withdraw on HR's card ("HR decides this.").
  2. After it is cleared: **Ask to change**, an IBAN and holder, **Send**, **Continue** on the sheet ("Payments and bank details need
     a recent sign-in."), sign in with the second code. Expected: no reason field and no date on the bank sheet. "Bank change sent
     to HR". My requests shows ••••{last four} waiting.
  3. Repeat to the sign-in sheet and tap **Cancel**. Expected: the bank sheet stays open with every field typed and "Not saved:
     sign-in needed".

- [ ] **HR-17 · Two employers**
  Demo user: Sara Malik (Lahore Textiles and Sialkot Mills).
  1. Tap the employer name in the header. Expected: "Your employers" with both, positions and codes.
  2. Pick **Sialkot Mills**, open Me. Expected: the header says Sialkot Mills and EMP-S-0009. Only Sialkot's record shows.
  3. Switch back. Expected: Lahore again, on Me. Nothing of one employer shows at the other.

- [ ] **HR-18 · Ended employee, no record, self-service off**
  Demo users: Waqas Anwar (employment ended), Saima Akhtar (no employee record), Erik Berg (Stockholm Handel, self-service off).
  1. Waqas: Home, Me, Pay. Expected: the ended card ("Your employment has ended", end date), a banner on Pay, no Edit, Add,
     Ask to change or Withdraw anywhere.
  2. Saima: Expected "Your employer has not linked you to a record yet. Ask HR." No retry button.
  3. Erik: open Self-service. Expected: "Self-service isn't on for {company}."

- [ ] **HR-19 · HR decides a change request**
  Demo user: Bilal Ahmed. Second code needed. A waiting request must exist (see seeds).
  1. Employees, Omar, **Personal**. Expected: a card "Omar asked to change address" with old and new address, his note, "Told by the
     app, private e-mail.", **Approve** and **Reject**, "Add a note" folded.
  2. **Approve**, then **Cancel** on the sign-in sheet. Expected: nothing was decided, the card still has Approve and Reject.
  3. **Add a note**, type, **Approve**, sign in. Expected: toast "Request approved.", the card turns Approved with Bilal's name and
     time, Omar's address is the new one.
  4. Pay, the tax-residence card, **Reject**, a reason of 5 characters, then 6 or more. Expected: under 6 is refused visibly. Then
     sign-in, then "Request rejected." and the card shows Rejected with the reason. It said "Applies from {date}, earlier than
     today; payroll recalculates." before.
  5. Nadia: Omar, Personal. Expected: the card with "Only people who decide change requests can approve this." and no buttons.

- [ ] **HR-20 · Save with a waiting request (conflict)**
  Demo user: Bilal Ahmed. A new waiting address request for Omar must exist (make one as Omar, HR-15).
  1. Omar, Personal, **Edit**: change line 1 and the work phone, **Save**. Expected: nothing is saved. "Nothing was saved: Omar asked
     to change address on {date}. Decide that request first, or save your other changes." with **Open request** and **Save the
     other changes**. Both typed values stay.
  2. **Open request**, then **Keep editing**. Expected: "Discard changes?", you stay in the panel with the values.
  3. **Open request**, then **Discard changes**. Expected: the panel closes, the page scrolls to the card.
  4. Edit again, **Save the other changes**. Expected: the work phone is saved, the request still waits, the old address is unchanged.
  5. Pay, **Change bank account** while Omar's own change waits. Expected: "Decide Omar's bank change first." with **Open**.

- [ ] **HR-21 · Own record**
  Demo user: Ayesha Khan (Owner).
  1. Her own record, Personal, **Edit**. Expected: legal name, address, private phone and private e-mail are read-only under "Change
     your own legal name, address and private contact in Self-service." with **Open self-service**. The work phone can be edited.
  2. **Open self-service**. Expected: the Self-service Home opens.

- [ ] **HR-22 · App access: give, link, invite**
  Demo user: Bilal Ahmed. Second code needed for linking.
  1. An employee with no app access, App access tab. Expected: "No app access yet." with **Give app access** and **Link an
     existing login**, and the line "Employee self-service comes with app access. They see only their own data." No unlink anywhere.
  2. **Give app access**. Expected: People's invitation sheet opens with the work e-mail filled in. Cancel returns unchanged.
     Sending returns to the tab, which now says "Invitation sent {date}, expires {date}".
  3. **Link an existing login**, pick the login without an employee record, **Link**, sign in. Expected: the list shows only logins
     without an employee record. After sign-in: "Linked to {name} ({e-mail})". A login that belongs to someone else says "Nothing
     was changed: ..." with a reason.
  4. Sara Malik, App access. Expected: "Also an employee at Sialkot Mills (EMP-S-0009), same login". **Open their access in People**
     opens her People page.
  5. People, a company login without an employee record. Expected: **Link to employee** is shown. Its sheet lists active employees
     without app access, with search.
  6. Employees, filter **App access: Invited**. Expected: only invited people, the column says Invited.

- [ ] **HR-23 · Link return (App #85)**
  Demo user: Ayesha Khan (Owner), Lahore Textiles.
  1. People, an employee without app access, App access, **Link an existing login**, pick the login without a record, confirm.
     Expected: you land back on that employee's App access tab, showing "Linked". No "Give app access" next to it.

- [ ] **HR-24 · Inbox and company page**
  Demo user: Bilal Ahmed, on an iPad or wide screen for step 2.
  1. Inbox, the item for Omar's change request, and the bank change. Expected: each shows only **Open**. Open switches company if
     needed, opens Omar's record on Personal (request) or Pay (bank) and scrolls to the card.
  2. [iPad] Organisation, the company page. Expected: "{n} employees" opens Employees. It is not shown for a team manager, inside
     Enter company, or on another company's page.

- [ ] **HR-25 · Touch ID passkey and Enter company [real device]**
  Demo user: superadmin (Neovatus support). Desktop App on a Mac with Touch ID. This is the only open HR acceptance row.
  Before you start, the lead must have run the branch seeding for superadmin so a passkey is requested.
  1. Desktop App, Sign in, username and demo password (the superadmin entry is on `docs/dev-seed-users.md`, not the HR sheet).
     Expected: Keycloak asks you to register a passkey. No Mobile Authenticator (TOTP) setup page.
  2. Register the passkey with Touch ID. Expected: back in the app on the platform home. Sign out and in again: it asks for the
     passkey, not a code.
  3. Companies, **Lahore Textiles**, **Enter company**, give a reason. Expected: a passkey check (Touch ID). Cancel there leaves
     you outside the company with nothing changed. After Touch ID you are inside Lahore Textiles with the support banner.
  4. HR, Employees, Omar, Personal. Expected: no change-request cards, no Approve or Reject, nothing editable.

- [ ] **HR-26 · Offline [real device]**
  Demo user: Omar Farooq. On the iOS simulator there is no airplane mode: stop the backend instead.
  1. Airplane mode on, open **Me**. Expected: an offline strip. What was loaded stays visible.
  2. Contact, **Edit**. Expected: Send is off with "You're offline. Nothing was sent; your entries are kept."
  3. Airplane mode off. Expected: the strip goes, Save works again (it asks you to confirm it's you).

- [ ] **HR-27 · VoiceOver [real device]**
  Demo user: Omar Farooq. iPhone with VoiceOver on.
  1. Swipe through the bottom bar. Expected: each tab says its name once (no "Home, Home") and the current one says "selected".
  2. Swipe through Me. Expected: every button names its action. No unlabelled "button".

- [ ] **HR-28 · Languages and Larger Text [Larger Text]**
  Demo user: Omar Farooq (Home, Me, the bank sheet), then Bilal Ahmed (HR-19 step 1, HR-20 step 1, HR-22 step 1).
  1. Set Norwegian and the largest text size. Run the listed steps. Expected: Norwegian text, nothing cut (bar labels stay one line),
     touch targets at least 44 pt, every control labelled, the typed field above the keyboard.
  2. Repeat in Swedish and Danish. Expected: translated wording, no cut text.

- [ ] **HR-29 · Landscape and iPad [iPad]**
  Demo users: Omar Farooq, Bilal Ahmed.
  1. Phone in landscape: Home, Me, the contact sheet. Expected: from 600 wide the places are a list beside the page. The sheet
     opens as a dialog with Close and Cancel visible. The panel scrolls with Cancel and Save visible.
  2. iPad: Home and Me. Expected: the side list, the page centred.

- [ ] **HR-30 · Android and desktop smoke [Android] [desktop]**
  Demo users: Bilal Ahmed (pick Lahore Textiles), then Omar Farooq.
  1. Android: Bilal, HR, Employees, Omar, Personal, the waiting address request, **Approve** (confirm it's you). Expected: decided
     once, card gone, toast.
  2. Android: Omar, Me. Expected: the request shows as decided after you reopen Me (no relaunch).
  3. Desktop: repeat 1 and 2 for the tax-residence request. Expected: same. The layout uses the wide page (list and record side by side).
  4. Both: Home. Expected: one bell only (top bar), no large gap above the first card.

---

## Accounts

Status. Done and merged to App main (PR #105, "Accounts App batch"): step-up retry and sign-in sheets, PK CNIC field and Reveal,
secure-window checks, budgets (BP1 to BP3), approval limits, allocations, spreading, journals, receivables, payables, reports,
lazy-line editors, UI sweep. In progress (new Mac, "Accounts final checks"): a list of small leftover fixes in `docs/backlog.md`
(step-up wording, budget grid totals after Load more, bank-details history button, allocation run dialog guard, and others), the
timing re-check on a Release build, and two device checks that agents could not do (CNIC reveal and iOS secure window, tests
ACC-5 to ACC-10). Only the written click lists below exist; for the other Accounts pages (journals list, customers and
suppliers, invoices and bills, payments, reports, dimensions, period close, spreading, allocations) there is no written click
list yet. Do those after the new Mac hands over its finished list. Do not make steps up.
Sources: `NeoERP-App/docs/agents/accounts-app-batch/jabran-steps.md` (App batch #105 sign-in steps), the budget plans
(`accounts-app-bp2`, `accounts-app-bp3`) and their simulator runs.

### Before you start

- Company: **Kystgruppe Nordic (Norway)** for ACC-1 to ACC-4 and the budgets. **Sialkot Sports Traders or Sialkot Mills
  (Pakistan)** for the CNIC tests ACC-5 to ACC-10.
- Data: the Accounts demo seeds (BackEnd `docs/local-demo-data.md`: "Accounts A0 demo", "A1 demo journals", and
  `scripts/seed-demo-budgets.sh`). Draft journals such as JV-DRAFT-000003 must exist. If a named draft is gone, use another draft journal.
  The budget tests need FY2026 and FY2027 versions. Part 3 of the budget seed (a Forecast v2, saved views, a 100 000-line version)
  may be missing on your stack. Where a step needs it and it is missing, note that and skip.
- Demo users: Kari Hansen (Finance Manager, Kystgruppe, a second approver), Anna Lindh (Accountant, Kystgruppe), Ola Nordmann
  (Owner, Kystgruppe), Bjorn Eriksson (Finance Manager), Hina Rauf (Finance Manager, Sialkot, Payroll Approver too).
  Stronger sign-in needs the second code.

- [ ] **ACC-1 · Sign in and the company bar**
  Demo user: Kari Hansen.
  1. Sign in. Expected: **Kystgruppe Nordic, Norway** shows at the top right.
  2. Open Accounts. Expected: the menu shows Journals, Receivables, Payables, Budgets, Reports and the other Accounts pages.

- [ ] **ACC-2 · Post a journal with a step-up sign-in**
  Demo user: Kari Hansen. Second code needed.
  1. Accounts, Journals, open **JV-DRAFT-000003** (5 000,00), **Post**, with a reason. Expected: a sheet "Confirm it's you"
     ("Changes to the books need a recent sign-in").
  2. Tap **Continue** and sign in with the demo password and the second code. Expected: back in the app the journal is posted,
     with no second sheet.

- [ ] **ACC-3 · Step-up, come back quickly**
  Demo user: Kari Hansen.
  1. Open another draft journal and tap **Post**. When the sheet shows, tap **Continue**, sign in, and go back to the app quickly.
     Expected: the journal is posted once. If the app says "may already be done" or "changed", note the words. Either way the
     journal must be posted only once: check Journals.

- [ ] **ACC-4 · Approval limits: the Owner switch**
  Demo user: Kari Hansen (or Ola Nordmann, Owner).
  1. Accounts, Approval limits, **Owner switch**, **Continue**, sign in. Expected: one summary sheet. After the sign-in each kind
     shows as proposed. There is no second sign-in for the next kind unless the app says why.

- [ ] **ACC-5 · PK CNIC field**
  Demo user: Hina Rauf (Sialkot, Pakistan).
  1. Profile menu, **Sign out**, sign in as Hina. Expected: **Sialkot ... Pakistan** at the top right.
  2. Accounts, Receivables, Customers, open any customer, **Edit**. Expected: a **CNIC** field after the tax id, with the mask
     00000-0000000-0 as the placeholder. (A Norway company shows no CNIC field.)
  3. Type a made-up 13-digit CNIC (for example 35202-1234567-1), **Save**, sign in if asked. Expected: saved. The customer shows the
     CNIC masked ("•••••-•••••••-1") with a **Reveal** button.

- [ ] **ACC-6 · CNIC Reveal and the 30-second timer**
  Demo user: Hina Rauf.
  1. Tap **Reveal**, sign in if asked. Expected: the full CNIC shows with a 30-second countdown. No copy option on long-press.
  2. Wait 30 seconds. Expected: it hides again by itself.

- [ ] **ACC-7 · Secure window: Home hides the value [simulator or device]**
  Demo user: Hina Rauf. iOS.
  1. Reveal the CNIC. Press Home (simulator: Cmd+Shift+H) and come back. Expected: the CNIC is hidden again when you return.

- [ ] **ACC-8 · Secure window: recording and screenshot [real device]**
  Demo user: Hina Rauf. A real iPhone or iPad shows this best. A simulator may not block recording or screenshots.
  1. Reveal the CNIC, then start a screen recording (Control Centre, Record). Expected: the CNIC hides while recording. Stop the
     recording and delete it.
  2. Reveal it again and take a screenshot. Note whether the screenshot shows the CNIC. Delete the screenshot at once. Never keep
     a picture with a readable value.
  3. [Android] The Android target uses FLAG_SECURE: a screenshot should be blocked or blank. Note what you see.

- [ ] **ACC-9 · Bank details Reveal on a supplier**
  Demo user: Hina Rauf.
  1. Open a supplier with bank details, **Reveal** on the bank details, sign in if asked. Expected: the details show with a 30 s
     countdown.
  2. Repeat ACC-7 and ACC-8 on this reveal. Expected: hidden on Home and while recording [real device].

- [ ] **ACC-10 · Cancel the reveal sign-in**
  Demo user: Hina Rauf.
  1. Tap **Reveal**, then **Cancel** on the sign-in sheet. Expected: nothing is revealed. Note the words. Known: today it says
     "Not saved...", which is being fixed.

- [ ] **ACC-11 · Budget report opens first**
  Demo user: Kari Hansen (iPad portrait or desktop for the wide table; an iPhone for the phone layout).
  1. Accounts, Budgets. Expected: the report opens, not the list. "Budget vs actual, FY2026, Original v1 (official), NOK". Toolbar:
     Saved view, Filters, Versions, Save view, Export.
  2. Month Aug 2026, account 6300 to 6300, group by Cost centre. Expected: HQ Budget 185 000,00, Actual 0,00, Variance +185 000,00 in
     green, "+100,0 %". Other cost centres show actuals only with "No budget".
  3. Tap HQ Actual. Expected: the general ledger opens with "From the budget report: ...". Go back. Expected: the report is as you left it.

- [ ] **ACC-12 · Forecast view**
  Demo user: Kari Hansen.
  1. Choose Forecast (actuals plus budget). Expected: a marker like "Actuals to Nov 2026, budget from Dec 2026". Past months read
     "Actual", later months "Budget".
  2. Choose **One column per year** and **side by side**. Expected: the first column stays frozen while the 12 months scroll.

- [ ] **ACC-13 · Saved views**
  Demo users: Kari Hansen, then Anna Lindh.
  1. Kari: **Save view** "HQ rent", shared. Expected: it is saved. A second view with the same name is refused.
  2. Anna: Saved view. Expected: "HQ rent" is under Shared. She clears the cost centre and saves her own copy.
  3. Two devices, same view: change it on both, Save on the older one. Expected: "{name} changed this at {time}. Reload to see
     their change." with **Load their version**, and nothing is overwritten.

- [ ] **ACC-14 · Copy and revise a version**
  Demo user: Anna Lindh.
  1. Budgets, Versions, **New version**, **Copy a version**: FY2026 Original v1 into FY2027, +5,0 % on 3000 to 3999, -2,5 % on 6000
     to 6999, **Preview**. Expected: "What will change" lists lines added, revenue, cost and result.
  2. **Copy**. Expected: a new Draft opens. Back on the list, open an Approved version and choose **Revise**: a Revised Draft opens
     with the same lines.
  3. In a draft: select an account cell, **Spread**, Evenly, 100 000,00, **Preview**, **Apply**, then **Undo**. Expected: twelve
     cells selected, spread evenly, undo restores them.

- [ ] **ACC-15 · Import and export a budget**
  Demo users: Anna Lindh (import), Kari Hansen (export).
  1. Anna: Versions, **Import a file**, **Download template**. Expected: `budget-template.csv` with the header
     `account;measure;unit;note;2027-01;...;2027-12`.
  2. Import a file with a mistake, **Check**. Expected: problems are listed by row. Fix the file, **Check**, then **Import**.
     Expected: a new Draft with the lines.
  3. Kari: open a version, **Export**, Excel, **Start export**. Expected: "Export started. It shows in Your exports when it is
     ready." Then Your exports shows a Ready .xlsx file you can download.

- [ ] **ACC-16 · Budget rights**
  Demo users: Tone Haugen (budget editor with no profit-and-loss report), Anna Lindh.
  1. Sign in as Tone. Expected: Budgets and the grid open and can be edited, but the report's actual figures are hidden.
  2. Note: a person with the P&L report right removed lost the whole Budgets menu in an earlier run (finding F4). If you test that,
     note what you see.

---

## Payroll

Status. Built and accepted in the App: slices S1 to S8. S9 (approve, send back, withdraw, Inbox) is built and listed under
"Inbox and approvals". S10 Payslips, S11 Payees and S12 Overview are not built: see Coming. Sources: App `done-s1.md` to
`done-s8.md`, plan `plan.md`, BackEnd `device-test.md` and `local-demo-data.md` ("Payroll (P1)").

The slices S1 to S4 and S5 to S7 click lists were written for **mock mode** (names such as Asif Raza and Sana Iqbal as a joiner,
"December 2026 Parallel"). This list gives the real-stack version, using the seeded people. Where only the mock wording exists,
the test says so.

### Before you start

- Company: **Lahore Textiles**, unless a test names another.
- Data: the Payroll seed (SET-1, step 3). It creates: Karachi employees EMP-0901 Asif Qureshi, EMP-0902 Nida Baig (40 % part-time),
  EMP-0903 Kamal Hyder, EMP-0904 Rubina Aslam (Monthly workers); Lahore HQ people Sana Iqbal and Bilal Hussain; pay groups Monthly
  salaried and Monthly workers; payees FBR, EOBI, PESSI, SESSI; an approved Sep 2026 Regular run of Monthly salaried; a company
  element BASIC and HRA. Sialkot Mills has Sara Malik (EMP-S-0009) and a blocked Oct run.
- Expected gaps on purpose: no EOBI lines (awaiting the official 2026 notification) and no Punjab PESSI. Lahore HQ and Sialkot
  people show the blocker "REGION_SCHEME_MISSING" when calculated. Islamabad people have no region row either. There is no
  missing-bank warning yet.
- Demo users: Ayesha Khan (Owner and payroll preparer, Lahore Textiles), Omar Farooq (Payroll Approver at Lahore, Owner at
  Sialkot Mills), Hina Rauf (Payroll Approver, Sialkot Mills), Ola Nordmann (Owner, Kystgruppe Nordic). Money steps need the
  second code (stepped-up sign-in).
- The Oct 2026 run is a chain. PAY-14 creates it, PAY-15 to PAY-20 work on it, and the Inbox and approvals group approves it.
  Do them in order, or the Oct run is not in the state a later test expects.

### S1 Module, gates and Country rules

- [ ] **PAY-1 · Payroll menu and Country rules**
  Demo user: Ayesha Khan, Lahore Textiles.
  1. Sign in, switch to Lahore Textiles. Expected: the sidebar shows **Payroll** with **Payroll setup**.
  2. Click **Payroll setup**, then Country rules. Expected, top to bottom: the warning "Country rules not verified" with an
     unchecked count, a parallel-runs notice naming Lahore Textiles, the card "Country rules, Pakistan rules 2026.1, In force
     from 1 Jul 2026, N rows" with the tag "Ready for runs", a read-only line, then rows grouped by Tax brackets, Payees, Rates,
     Rounding and Thresholds, each "Not checked". No EOBI rate rows and no Punjab PESSI rows.

- [ ] **PAY-2 · A country with no Payroll rules**
  Demo user: Ola Nordmann, Kystgruppe Nordic.
  1. Switch to Kystgruppe Nordic, open Payroll. Expected: "Payroll for Norway is coming" and "HR and self-service work now." No
     setup, run or other action is offered. (Kystgruppe's agreement has no Payroll module, so "Payroll isn't on" is also a pass.)
  2. Without the Payroll module on: Expected: no Payroll group in the menu.

### S2 Setup: elements, policies, settings

- [ ] **PAY-3 · Company policies**
  Demo user: Ayesha Khan.
  1. Payroll, **Payroll setup**, **Company policy** card. Expected: five policies under the Country rules.
  2. Set "Provident fund, employer percent" to 5, **Save**. Expected: the field turns red: "The legal minimum is 8%. Enter that or
     more."
  3. Set 9, **Save**. Expected: toast "Provident fund, employer percent saved", "In force since" today. A later "Starts on" date is
     allowed, a past or blank date is refused.

- [ ] **PAY-4 · Pay elements**
  Demo user: Ayesha Khan.
  1. **Pay elements** tab. Expected: PK.BONUS and PK.ARREARS marked Locked, "From Pakistan rules 2026.1", one-off allowed (the first
     read creates them). BASIC and HRA are the company's own elements.
  2. Filter Kind = Deduction. Expected: only deduction elements.
  3. Open PK.BONUS. Expected: a notice that it comes from the country rules, the code read-only, only name, payee and order
     editable. Rename it, **Save**. Expected: toast "... saved".
  4. **Add pay element**: code `SPOT_BONUS`, name "Spot bonus", **Save**. Expected: listed, not locked. Add another with code
     `BASIC`. Expected: the code field says another element already has it.
  5. Open BASIC, change its calculation, **Save**. Expected: a notice that pay rows already use it, naming the calculation.
  6. Deactivate an element from its row menu. [mock only]: the mock list names "Travel allowance". On the real stack, deactivate the
     SPOT_BONUS you just added. Expected: a confirm, then the row reads Inactive. Deactivating one that pay rows use is refused
     with "Pay rows still use {name}, so it can't be deactivated. End those rows first."

- [ ] **PAY-5 · Pay run settings**
  Demo user: Ayesha Khan.
  1. **Settings** tab, change the variance threshold to 12.5, **Save**. Expected: toast "Pay run settings saved". The minimum shows
     `5,000.00 PKR`. Set it back to 10 after the test so the run tests match the seed.

### S3 Setup: pay groups and periods

- [ ] **PAY-6 · Pay groups and calendar**
  Demo user: Ayesha Khan.
  1. Payroll setup, **Pay groups**, Monthly salaried. Expected: the calendar. A pay day moved by a holiday reads "Moved from 25 Dec
     (Quaid-e-Azam Day)" (December 24). The pay-day rule is worded with its shift, for example "Day 25 of the month, or the
     working day before".
  2. **Add group** with a code and name. Expected: it is listed. The confidential switch appears only for a person with
     CONFIDENTIAL.READ.

- [ ] **PAY-7 · Periods: lock and unlock**
  Demo user: Ayesha Khan.
  1. Periods 2026: **Lock** December with a reason, then **Unlock** it. Expected: each works, with a toast.
  2. Try to lock November (a run is in approval or approved). Expected: refused, with the reason.
  3. Year 2027, **Generate year**. Expected: the 2027 periods appear.

### S4 Employee pay

- [ ] **PAY-8 · Employee pay list**
  Demo user: Ayesha Khan.
  1. Payroll, **Employee pay**, search "asif". Expected: Asif Qureshi only.
  2. Chip **No tax card**. Expected: people without a tax declaration (on the real stack Asif Qureshi, Nida Baig, Sana Iqbal and
     Bilal Hussain; Kamal Hyder and Rubina Aslam have declarations). [mock only]: the mock names Kamal Hussain here.
  3. Clear filters, sort by employee number, **Load more**. Expected: more rows load. [mock only]: the mock has 58 rows.

- [ ] **PAY-9 · Change an employee's pay (preview first, T2)**
  Demo user: Ayesha Khan. Second code needed.
  1. Open **Sana Iqbal**, then **Add change** on Basic salary. Expected: a form with a start date.
  2. Enter an amount from 1 Jan 2027, **Preview**. Expected: the preview shows the split and the affected periods.
  3. Add a reason, **Save**. Expected: one step-up is asked. After it the toast shows, and the history shows the change from that
     date. The old row ends the day before.
  4. **Add change** with a past start date (for example 15 Oct 2026). Expected: the preview splits October and shows back pay.
     After Save the past-date notice appears.
  5. Change the pay group to Hourly from 15 Jan 2027. Expected: the date choices are 1 Jan, 1 Feb, 1 Mar. [mock only]: Hourly
     exists in the mock. On the real stack use Monthly workers.
  6. Open a person with a scheduled move and **Withdraw** it. [mock only]: the mock uses Bilal Ahmed's January move. If none is
     scheduled on the real stack, make one in step 5 and withdraw it.

- [ ] **PAY-10 · Your own pay cannot be changed**
  Demo user: Ayesha Khan.
  1. Open her own linked record (EMP-0001 Ayesha Khan), then Pay. Expected: no edit actions and the line "You can't change your
     own pay. Ask another payroll person."
  2. Try a change anyway (a direct link). Expected: refused, "Someone else in the company handles payroll".
  3. Open Nadia Shah or a person at a branch with a moved pay. [mock only]. Skip on the real stack.

### S5 Tax card and YTD openings

- [ ] **PAY-11 · Tax declaration**
  Demo user: Ayesha Khan. Second code needed.
  Real stack note: Kamal Hyder already has a declaration with previous-employer income. The mock list starts with a person who
  has none (Kamal Hussain). On the real stack use Asif Qureshi (no declaration).
  1. Open Asif Qureshi. Expected: "No tax card for this tax year." and **Set declaration**.
  2. **Set declaration**, keep Valid from 1 Jul 2026, enter a previous employer and a taxable salary, a reason, **Save**.
     Expected: under Valid from, the declaration-start words.
  3. Set Valid from 1 Aug 2026, **Save**. Expected: toast "Declaration saved". The card shows 2026-27 from 1 Aug with the fields.
  4. Open Kamal Hyder, tap **Show declared items**. Expected: each item with "Amount hidden".
  5. **Set declaration** on a person who has one. Expected: a notice that the new one replaces the old.

- [ ] **PAY-12 · Opening balances (YTD)**
  Demo user: Ayesha Khan. Second code needed.
  1. Open Asif Qureshi. Expected: openings under Tax year 2026-27 (the seed gives Taxable and income tax at 31 Aug; the mock shows
     three). Edit one amount and **Save**. Expected: if a pay run already used it, the "pay run already used" notice.
  2. Open a person with no opening (Rubina Aslam or Kamal Hyder), **Add opening**: Gross pay, 250000, **Save**. Expected: toast,
     the opening is listed.
  3. On a pay row (row menu), **Correct value**. Expected: Save stays off until **Preview**.
  4. Change a pay group and look at the "Payee overrides that move with the pay group" list. Expected: it lists the payee overrides.

### S6 Pay runs

- [ ] **PAY-13 · The September run (figures)**
  Demo user: Ayesha Khan.
  1. Payroll, **Pay runs**. Expected: the list shows the Sep 2026 Regular run of Monthly salaried as Approved. (Mock: "December
     Parallel draft on top", [mock only].)
  2. Status filter Draft. Expected: only draft runs. Clear filters: all rows back. Year filter 2025: "No pay run matches these filters."
  3. Open the Sep run. Expected: Approved. Sana Iqbal and Bilal Hussain are left out with a reason. Three Karachi items are
     included with these figures (PKR):

     | Employee | Gross | SESSI (employer) | Tax | Net |
     |---|---|---|---|---|
     | Asif Qureshi | 150 000.00 | 2 580.00 | 6 220.00 | 143 780.00 |
     | Nida Baig | 44 000.00 | 2 580.00 | 0.00 | 44 000.00 |
     | Kamal Hyder | 115 000.00 | 2 580.00 | 2 130.00 | 112 870.00 |

     Net equals Gross minus Tax. SESSI is an employer line and is not deducted. Rubina Aslam (Monthly workers) is not in this run.

- [ ] **PAY-14 · New regular run: Oct 2026**
  Demo user: Ayesha Khan. A step-up is asked if the sign-in is old.
  1. **New run**, pay group Monthly salaried, type Regular. Expected: the period is Oct 2026 (the first unpaid period). The
     previous run (September) is paid or approved, so Save is on. [mock only]: the mock shows "The previous run isn't paid yet" and
     "Only parallel runs can start" because the country rules are unchecked. On the real stack the demo companies run Regular runs
     on the unchecked rows, so Regular works.
  2. Save. Expected: a Draft run opens at the **Prepare** step. The stepper shows Prepare, Calculate and review, then later steps
     greyed with reasons.
  3. Optional: **New run**, type Off-cycle. Expected: an employee picker and a required reason. Save stays off until both are given.
     Type Parallel: the new Parallel run opens at Prepare. [mock only] results differ on the real stack. Note what you see.

- [ ] **PAY-15 · One-off pay and leaving people out (S7)**
  Demo user: Ayesha Khan. Real stack: the October run from PAY-14.
  1. Open the Oct run, Prepare step. Expected: employees listed, "Left out by hand" (none), "One-off pay" (none).
  2. One-off pay, **Add one-off**: Employee Asif Qureshi, Pay element **Bonus**, an amount, **Save**. Expected: toast "One-off saved",
     the row shows the amount. Add an **Arrears** line for Kamal Hyder. Expected: both listed.
  3. **Add one-off**, Unpaid days, leave Number of days empty, **Save**. Expected: "Required" under Number of days.
  4. Prepare row Sana Iqbal, **Leave out of run**, reason "Punjab PESSI rates awaited", confirm. Expected: a toast. She is listed
     under Left out by hand with the reason, who and when. Do the same for Bilal Hussain.
  5. Try to put Asif Qureshi out as well, then **Put back** from the Left out list. Expected: toast "Back in the run".

- [ ] **PAY-16 · Calculate (S6, S7)**
  Demo user: Ayesha Khan.
  1. Before leaving Sana and Bilal out (try this once for the blocker text): choose **Calculate**. Expected: "Calculating N
     employees...", then Calculated with errors. Sana Iqbal and Bilal Hussain read "Couldn't calculate" with the blocker for
     REGION_SCHEME_MISSING.
  2. Leave both out with a reason, **Calculate** again. Expected: Calculated without errors. The left-out count shows both with the reason.
  3. Expected for each Karachi employee: the income-tax trace (projected annual taxable, tax for the year, already deducted,
     remaining months, this month). Asif's Bonus is taxed in the payment month ("All taxed this month"). SESSI for Karachi.
     Nida's pay at 40 %. No EOBI line.
  4. Open **Show calculation** on Asif Qureshi. Expected: a side panel with lines (Basic, House rent, Bonus, Income tax), rule,
     release, "Not checked", and the tax trace words.

- [ ] **PAY-17 · A calculation goes stale**
  Demo user: Ayesha Khan.
  1. Back to Prepare (stepper), add another one-off. Expected: the banner "must be calculated again" shows at once.
  2. On the left-out list, **Put back** one person. Expected: toast "Back in the run". The stale banner stays.
  3. Menu, **Edit pay date** to a new day, Save. Expected: toast. Banner "Changed since it was calculated" with "The pay date changed."
  4. Menu, **Back to prepare**. Expected: status Draft, stepper at Prepare. Calculate again before PAY-18.

- [ ] **PAY-18 · Delete a draft run**
  Demo user: Ayesha Khan. Use a spare Parallel draft, not the Oct Regular run.
  1. Menu, **Delete**, reason "Made by mistake", **Delete**. Expected: back on the list, the run is gone.

- [ ] **PAY-19 · Sialkot: a blocked run**
  Demo user: Omar Farooq, Owner of Sialkot Mills.
  1. Switch to Sialkot Mills, Payroll, **Pay runs**. Expected: the Oct 2026 Regular run reads Draft. A run listed "Owner's own" may show.
  2. Open it, choose **Calculate**. Expected: refused with "The run has no employee to pay" (RUN_EMPTY). The run stays Draft and nothing
     changes. (Sara Malik, Sialkot's only employee, is blocked by REGION_SCHEME_MISSING.)

### S7 One-offs, exclusions, drill-down

- [ ] **PAY-20 · Opening keys for a person**
  Demo user: Ayesha Khan.
  1. Employees, an employee, **YTD openings**. Expected: **Add opening** is offered (the keys come from the server).

### S8 Review: variances, checks, submit

- [ ] **PAY-21 · Compared with the last run**
  Demo user: Ayesha Khan. The Oct run is Calculated, with Sana and Bilal left out.
  1. Open the Oct run, scroll to **Compared with the last run**. Expected: Asif Qureshi, Nida Baig, Kamal Hyder only. Sana Iqbal and
     Bilal Hussain have no rows.
  2. Filter **Flagged**. Expected: Asif Qureshi (Gross changed, the Bonus) and Kamal Hyder (the Arrears line, over 10 % of 115 000.00).
  3. Open Asif's Gross. Expected: the lines under it read words ("Bonus", "Earning" for BASIC and HRA, "Income tax (salary)"), never
     a code such as PK.TAX.SALARY. One level opens at a time.
  4. Chip **Joiners and leavers**. Expected: "No lines match this filter" (the seed has no October joiner).

- [ ] **PAY-22 · Check a flagged line with a note**
  Demo user: Ayesha Khan.
  1. Clear the chip. Open Asif Qureshi's Gross, **Mark line as checked**, note "Bonus approved in October", confirm. Expected: toast
     "Line marked as checked". The row reads "Checked by Ayesha Khan on ..." with the note. Do the same for Kamal Hyder.
  2. Mark another line with a note that looks like a CNIC (13 digits). Expected: refused under the note, nothing saved.
  3. Row menu, **Undo check** on Kamal Hyder, then check it again. Expected: "Check undone", then checked again.
  4. **Pay input changes since the last run**. Expected: the October changes with the person's name and "Change made by ..." when
     known. A readable person is never "Someone you can't see".
  5. **Run totals**, By branch, then By cost centre. Expected: amounts per slice, named when the server sends names.

- [ ] **PAY-23 · Send the run for approval**
  Demo user: Ayesha Khan. A step-up if the sign-in is old.
  1. **Edit run**, clear the Pay date, Save. Expected: "Set a pay date first." with **Set pay date** and no Send button.
  2. Set the pay date back, Save. Expected: **Send run for approval** is offered.
  3. If a flagged line is not checked, a warning names it. Confirm. Choose **Send run for approval**. Expected: toast "Sent for
     approval", status Waiting for approval. No Approve for Ayesha. The "Calculate and review" step still offers Check and Undo
     check on flagged lines.

- [ ] **PAY-24 · Check the sent run still shows rows and figures**
  Demo user: Ayesha Khan.
  1. Open the Oct run again. Expected: status Waiting for approval, the figures unchanged, the history shows the send.
  2. [Larger Text] With the largest text, open the run page. Expected: nothing cut, buttons reachable.

---

## Inbox and approvals

Payroll slice S9 lives here. **S9: built, fix pending: Withdraw button missing on approved runs.** Its fix round is unfinished.
The review found one more HIGH (a backend change about hidden flags) and seven LOWs. Run APR-1 to APR-4 and report what differs.
Expected results for **Withdraw approval** on an approved run (APR-3 step 4 and APR-4 step 1) may FAIL until the fix lands.

### Before you start

- Company: **Lahore Textiles**.
- Data: the Oct 2026 Regular run of Monthly salaried is **Waiting for approval**: calculated by Ayesha Khan, Sana Iqbal and
  Bilal Hussain left out with "Punjab PESSI rates awaited", Asif Qureshi (Bonus) and Kamal Hyder (Arrears) flagged. That is the
  state after PAY-23.
- Demo users: Ayesha Khan (preparer), Omar Farooq (Payroll Approver). Omar's approvals need a fresh stepped-up sign-in with the
  second code.

- [ ] **APR-1 · The preparer gets no Approve (S9)**
  Demo user: Ayesha Khan.
  1. Payroll, Pay runs, **October 2026 Monthly salaried**. Expected: status Waiting for approval. The Approve step is shown.
  2. Read the Approve step. Expected: "Waiting for approval, Step 1 of 1". "Step 1, A payroll approver" with "Waiting for a payroll
     approver". The line "You calculated this run. Another payroll approver approves it." The card shows Employees, Total run
     cost, Net pay and Left out 2. No Approve run, Send back or Owner's own panel.

- [ ] **APR-2 · The approver finds it in the Inbox (S9)**
  Demo user: Omar Farooq.
  1. Sign in, Lahore Textiles, **Inbox**. Expected: a row "Pay run to approve", "Sent {date}", "Oct 2026 Monthly salaried waiting for
     approval", and **Open** only. No Approve or Reject, no codes or ids.
  2. **Open**. Expected: Pay runs opens the October run on its Approve step, "Waiting for you", with **Approve run** and **Send back**.

- [ ] **APR-3 · Approve with the T3 sheet (S9)**
  Demo user: Omar Farooq. Second code needed.
  1. To see the unchecked-flag panel, as Ayesha first **Undo check** on Kamal Hyder's line. Then as Omar, **Approve run**.
     Expected: a panel "1 flagged line isn't checked. Say why you approve without checking it." Type "ok", **Approve**: "at least 6
     characters" under the field, nothing sent. Type "Checked with Ayesha by phone", **Approve**. With every line checked the sheet
     opens at once.
  2. The sheet. Expected: "Approve with a fresh sign-in", "Payments and bank details need a recent sign-in." Rows: Action "Approve pay
     run", Run number, Period "Oct 2026", Paid on, Employees, Total cost and Net total with PKR, "Approval step 1 of 1", Calculated by
     "Ayesha Khan", Employees left out "2", Flagged lines not checked (only if any), "Rules check: Not verified yet", Country rules
     release, Company "Lahore Textiles". No ids and no word "version".
  3. Complete the sign-in with the demo password and the second code. Expected: toast "Run approved", status Approved, Step 1
     "Approved by Omar Farooq {time}". The history shows Approved by Omar Farooq.
  4. Expected: **Withdraw approval** is offered on the approved run. **Known open bug: the Withdraw button is missing on approved
     runs. Note whether it shows.**

- [ ] **APR-4 · Withdraw, send back, approve again (S9)**
  Demo users: Omar Farooq, Ayesha Khan. Second code for step-ups.
  1. Omar: **Withdraw approval**, type "short". Expected: Withdraw stays off. Type a 13-digit number: the ID-number error shows. Type
     "Pay date to be confirmed", **Withdraw approval**, sign in if asked (T2). Expected: toast "Approval withdrawn", status Calculated,
     history "Approval withdrawn" by Omar Farooq with the reason. (Blocked while the Withdraw button is missing.)
  2. Ayesha: the run, **Send run for approval**. Expected: Waiting for approval.
  3. Omar: Inbox, **Open**, **Send back**, reason "Bonus amount to be checked", **Send back**. Expected: toast "Sent back", status
     Calculated, and Ayesha sees "Sent back" by Omar Farooq with the reason in the history.
  4. Ayesha sends it again. Omar approves it (APR-2, APR-3). Expected: the run ends Approved for the payslip tests later.

- [ ] **APR-5 · Owner's own approval at Sialkot [mock only]**
  Demo user: Omar Farooq (Owner, Sialkot Mills).
  1. The mock list shows a run at Sialkot with "Owner's own" and a panel for the Owner. On the real stack the Sialkot run cannot be
     calculated (PAY-19), so there is nothing to approve there. The Owner's-own refusal is covered by automated tests, not by this
     test. Skip on the real stack.

---

## Coming (not built yet)

Do not test these yet. Each is listed here so you know what is next.

- **S10 Payslips (Payroll App).** Payslip list and view. After APR-4 the backend already has FINAL payslips with year-to-date
  figures: Asif Qureshi's BASIC and HRA year-to-date are September plus October only, and his income tax year-to-date is the
  Jul-Aug opening of 9 800 plus Sep 6 220 plus Oct. The employer cost shows in the admin view. These show in the App with S10.
- **S11 Payees and account changes (Payroll App).** Payroll, Payees, EOBI, change account (Ayesha, T2 step-up, account masked),
  then Omar approves with the "confirmed with the institution" tick (T3 step-up). The backend is ready. The App screen is not.
- **S12 Overview and the HR record link (Payroll App).** The Payroll overview page and a link from the HR record.
- **S18 approval step on the pay runs list (Payroll App).** "Step n of m" in the list needs a backend list field.
- **Accounts, in progress (new Mac).** The remaining Accounts click lists (journals, receivables, payables, reports, dimensions,
  period close, allocations, spreading) and the "Accounts final checks" fix list. See the Accounts status above.
- **EOBI and Punjab PESSI rates.** They wait for the official 2026 notifications.

---

## Later: the same list on itqan-test

Source: `NeoERP-BackEnd/docs/operations/itqan-test.md` (on `origin/develop`) and `device-server-address.md`.

What it is: the whole backend (Postgres, Keycloak, Mailpit and nine services) running from Docker images built from `main`
(decision D-134). It runs on this Mac, on ports 9080 (gateway), 9083 (sign-in) and 9082 (Keycloak). It never touches the dev
stack.

Start it (on the Mac), in this order:

1. `scripts/itqan-test/set-address.sh local` (choose the address before the first seed).
2. `scripts/itqan-test/init-secrets.sh`, then `scripts/itqan-test/build-images.sh origin/main`, `scripts/itqan-test/up.sh`,
   `scripts/itqan-test/seed.sh`. For Payroll and Accounts data run the matching seeders through `seed.sh run seed-demo-<name>.sh`.
3. In the App, **Change server**, choose **itqan-test on this Mac**, **Use this server**. Then run this list from SET-3.
4. For second codes use `scripts/itqan-test/seed.sh totp <user>`. Demo people and passwords are the dev ones.

What changes in the list:

- Simulator and desktop work with `localhost` (itqan-test on this Mac).
- Android (emulator or USB phone): forward ports with
  `adb reverse tcp:9080 tcp:9080 && adb reverse tcp:9083 tcp:9083 && adb reverse tcp:9082 tcp:9082` each time the device connects.
- A physical iPhone, or an Android phone on Wi-Fi, cannot use local mode. Use **itqan-test over Tailscale** (Tailscale on the Mac
  and the phone; on the Mac `set-address.sh tailscale <mac>.<tailnet>.ts.net` before the first seed, then `tailscale-serve.sh`,
  `up.sh`; in the App, enter the Tailscale name). Tailscale mode is **not tested end to end yet**.
- The passkey test HR-25 for superadmin needs `ITQAN_SEED_PASSKEY_USERS=superadmin` in the itqan-test local settings, then
  `seed.sh` again. Over Tailscale a real phone can register the passkey, which a loopback sign-in cannot.
- New code goes to itqan-test only after `develop` is promoted to `main`: `scripts/itqan-test/deploy.sh main` (add `--reset`
  for fresh demo data).
- Daily: `status.sh`, `down.sh`, `up.sh`. `reset.sh` deletes only the itqan-test data.
