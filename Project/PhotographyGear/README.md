# Photography Gear & Lens Inventory App — Wipro Project 37

Native iPhone app, SwiftUI + MVVM + SwiftData, iOS 17+. No Studio Mode or workspace selection.

## Run on a Mac
1. Extract ZIP. Open PhotographyGear.xcodeproj in Xcode 15 or newer.
2. Select PhotographyGear scheme and an iPhone simulator, then Run (Cmd+R).
3. For a real iPhone choose your signing team under Signing & Capabilities; change bundle ID if needed.
4. Optional: regenerate the project with XcodeGen (`xcodegen generate`).

## First use
After the splash screen, create a local account with an email and password of at least 8 characters. There is no server or email verification. On later launches enrolled device biometrics can unlock the local inventory; manual login is the fallback. The credential verifier is salted SHA-256 stored in device-only Keychain; this is a learning implementation, not a production password-hardening system. No recovery or cloud sync. On first successful login, 12 example records are inserted if the database is empty: four categories, eight Ready, two In Bag and two Needs Service. They are editable and deletable; the seed does not run again after success. More includes a locally saved editable profile, biometric preference and logout. Email reflects the actual local account.

## Learning order
App/PhotographyGearApp.swift -> AppRouter.swift -> RootView.swift -> Models -> Services -> ViewModels -> Components -> Views. Each feature is separated. SwiftData persists records locally. Category thumbnails are cropped from the supplied UI reference; they are representative images, not exact photographs of every model. Delete uses a native confirmation dialog.

## Review checklist (manual, pending Mac testing)
- Launch, create account, reject invalid email/short password, logout, reject wrong password, log in again.
- Enroll Face ID in simulator settings and test matching/nonmatching face and manual fallback; test Touch ID on supported hardware.
- Add gear with all fields; reject blank name/location. Check dashboard totals and recent list.
- Open gear details; edit location, notes and status; confirm counts update.
- Search name and notes; filter category and status; clear filters.
- Cancel deletion, then confirm deletion. Verify results and dashboard.
- Relaunch and verify records persist, login is required, portrait orientation and icon work.

## Validation status
Source syntax parsed with Linux Swift frontend where available; project structure generated and checked. Apple SwiftUI/SwiftData/LocalAuthentication frameworks and Xcode are unavailable in this environment. No iOS build, simulator or device test has been performed; compiler warnings and runtime behavior require verification on a Mac. The visual design uses native controls and purple styling inspired by the reference, not a pixel-perfect reproduction.

## Professional V3 (iOS 17+)
V3 extends the existing V2 project and retains the single local inventory, original 12 sample records, purple accent, and five tabs. No workspace or studio mode.

- Add/Edit: compressed gallery photo, brand, model, serial number. Serial numbers are intentionally blank in the sample data.
- Dashboard: live Swift Charts status donut and category bars.
- Gear Details: favourites, maintenance history and one scheduled local reminder per item. More lists favourites and reminders.
- More: profile photo, appearance (system/light/dark), notification settings, export PDF/CSV, Help & About, biometric setting and logout.
- Exports: generate a file, then use Share to save/send it. PDF is a concise paginated summary; CSV includes notes and maintenance history.
- Reminder delivery requires iOS notification permission. Turning reminders off cancels saved reminders; re-enable and schedule again manually. No background server or push service.
- Haptic feedback on saves, favourites, exports and deletion; animated root navigation.

## Run and review
1. Extract the ZIP and open PhotographyGear.xcodeproj in Xcode 15 or newer (iOS 17+ simulator).
2. Select iPhone, then Command-R. For a physical device choose your signing team.
3. First launch: configure an email and password (minimum 8 characters); these are local credentials, not an online account. Empty fresh inventory receives 12 demo records once.
4. Test add/edit/delete, search and filters, photo selection, favourites, dashboard counts, maintenance history, schedule/cancel and permission denial, export and share, profile photo persistence, all themes, logout and biometric fallback. Test restart persistence and existing V2 store migration on a backup before using real records.
5. A clean install should show 12 records, 4 categories, 8 ready, 2 in bag and 2 needing service.

Validation in the generation environment: Swift frontend syntax parse, project references, plist parsing and ZIP integrity. Apple SDK type checking, actual Xcode build, device tests and V2 SwiftData migration are NOT verified. The original layout is retained, not a pixel-identical reproduction of the reference mockup.
