# HR device session (Jabran) — the last HR acceptance row

Stack: local, BE main dbd8a922, App main 00f123375 (started 2026-12-03). Build the App from main before you start.
Passwords: BE `docs/local-demo-data.md` (demo people) and `docs/dev-seed-users.md` (superadmin). Write PASS/FAIL + a note after each Expected.

## A. Touch ID passkey + Enter company (desktop app, Mac with Touch ID)
Sign in as **superadmin** (Neovatus support).
1. Desktop app › Sign in › username and password.
   Expected: Keycloak asks you to register a passkey (no Mobile Authenticator / TOTP setup page).
2. Register the passkey › Touch ID.
   Expected: back in the app on the platform home. Signing out and in again asks for the passkey, not a code.
3. Companies › Lahore Textiles › **Enter company**, give a reason.
   Expected: a passkey check (Touch ID); Cancel there leaves you outside the company with nothing changed; after Touch ID you are inside Lahore Textiles with the support banner.
4. HR › Employees › Omar Farooq › **Personal**.
   Expected (HR-3b step 24): no change-request cards, no Approve/Reject; nothing editable.

## B. Offline (iPhone, HR-3a step 12)
Sign in as **omar.farooq**, company Lahore Textiles.
1. Airplane mode on › **Me**.
   Expected: offline strip on the page; what was loaded stays visible.
2. Contact › **Edit**.
   Expected: Send/Save is off with "You're offline. Nothing was sent; your entries are kept."
3. Airplane mode off.
   Expected: the strip goes; Save works again (it asks you to confirm it's you).

## C. VoiceOver (iPhone, HR-3a step 20)
Sign in as **omar.farooq**. VoiceOver on.
1. Swipe through the bottom bar.
   Expected: each tab says its name once (no "Home, Home") and the current one says "selected".
2. Swipe through Me.
   Expected: every button names its action; no unlabelled "button".

## D. App #85 Link return (iPhone or desktop)
Sign in as **ayesha.khan** (Owner), Lahore Textiles.
1. People › an employee **without app access** › App access › **Link an existing login**, pick the company login without a record, confirm.
   Expected: you land back on that employee's App access tab, showing "Linked"; no "Give app access" next to it.

## E. Android + desktop smoke
Sign in as **bilal.ahmed** (pick Lahore Textiles), then **omar.farooq**.
1. Android emulator: Bilal › HR › Employees › Omar › Personal › the waiting address request › Approve (confirm it's you).
   Expected: decided once, card gone, toast.
2. Android: Omar › Me.
   Expected: the request shows as decided after you re-open Me (no relaunch needed).
3. Desktop app: repeat 1 and 2 for the tax-residence request.
   Expected: same; the layout uses the wide page (list + record side by side).
4. Both: Home.
   Expected: one bell only (top bar), no large gap above the first card.
