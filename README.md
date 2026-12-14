# Plugin POS | Flutter + Firebase Build Task

A lightweight point-of-sale system with remote menu management. The project
contains two Flutter applications connected to one Firebase backend:

- **Plugin POS** — responsive web/tablet ordering interface.
- **Plugin Manager** — authenticated Android/iOS menu management app.

Menu changes made in the Manager app are delivered to the POS in real time
through Firestore snapshot streams.

## Build-task coverage

### POS

- Live menu with name, price, category, image, and availability.
- Responsive tablet, desktop, and narrow-screen layouts.
- Category filtering and available/sold-out states.
- Local cart with quantity controls and a running total.
- Automatic cart reconciliation when an item is edited, sold out, or deleted.
- Order confirmation and completion flow.
- System, light, and dark themes with persisted selection.

### Manager

- Firebase Email/Password authentication.
- Create, edit, delete, and toggle menu-item availability.
- Input validation and permission-aware error messages.
- Real-time menu updates.
- Branded launcher icons and startup screen.
- System, light, and dark themes with persisted selection.

## Project structure

```text
apps/
  pos/                 Flutter web/tablet application
  manager/             Flutter Android/iOS application
packages/
  plugin_core/         Shared domain models, validation, and contracts
  plugin_firebase/     Firebase implementations of shared contracts
```

The repository uses a native Dart Pub workspace with one dependency graph and
lockfile.

## Architecture

```text
Manager app ── Firestore writes ──┐
                                  ├── Firebase ── snapshot streams ── POS app
POS app ───── public menu reads ──┘

Both apps ──> plugin_core <── plugin_firebase
```

`plugin_core` is a pure Dart package containing the shared menu models,
validation, repository contracts, and domain errors. `plugin_firebase`
implements those contracts using Firestore and Firebase Auth. Firebase SDK
types remain outside widgets and shared domain code.

Application dependencies follow this direction:

```text
View → Cubit → repository contract ← Firebase repository → Firebase service → Firebase
```

Firestore is the source of truth for menu data. The cart remains local to the
POS because order persistence is outside this assessment's scope. Constructor
injection and Cubits keep UI state testable without a live Firebase project.

## Firestore data

Menu items are stored at `menu_items/{itemId}` with these fields:

| Field | Type | Requirement |
| --- | --- | --- |
| `name` | string | Non-empty |
| `priceCents` | integer | Greater than zero |
| `category` | string | Non-empty |
| `isAvailable` | boolean | Required |
| `imageUrl` | string | Optional image URL |
| `createdAt` | timestamp | Set on creation |
| `updatedAt` | timestamp | Updated on writes |

Manager roles are stored at `users/{uid}` with `role: "manager"`.

The checked-in Firestore rules allow public menu reads and restrict menu writes
to authenticated Manager users. Clients cannot create or change role
documents.

## Firebase setup

Nothing Firebase-project-specific is committed. Point the apps at your own
project by passing the client configuration at build time:

```bash
cp apps/pos/dart_defines.example.json apps/pos/dart_defines.json
cp apps/manager/dart_defines.example.json apps/manager/dart_defines.json
# fill in the values from your Firebase project settings
```

`dart_defines.json` is gitignored. `FirebaseBootstrap` reads
`FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`,
`FIREBASE_PROJECT_ID`, `FIREBASE_STORAGE_BUCKET` and `FIREBASE_AUTH_DOMAIN`.
`FIREBASE_AUTH_DOMAIN` is required for the web build. When the values are
incomplete it falls back to `Firebase.initializeApp()` and the platform files
(`google-services.json`, `GoogleService-Info.plist`); the POS web build throws a
clear error instead, because web has no platform files.

Android builds still need your `google-services.json` (the Google Services
Gradle plugin is applied), so drop your own copy into
`apps/manager/android/app/` as well.

Firestore provides the shared `menu_items` collection, and Firebase
Authentication provides Manager Email/Password sign-in. A Manager account also
requires a `users/{uid}` document with `role: "manager"`.

Deploy the checked-in security rules from the repository root with:

```bash
firebase deploy --only firestore:rules --project <your-firebase-project>
```

## Running the project

### Prerequisites

- FVM 4 or later.
- Chrome for the POS application.
- Xcode or Android Studio for the Manager application.

The repository pins Flutter 3.44.9 in `.fvmrc`.

From the repository root:

```bash
fvm install
fvm flutter pub get
```

Generated Freezed files are committed. Regenerate them after changing a shared
model with:

```bash
cd packages/plugin_core
fvm dart run build_runner build --delete-conflicting-outputs
```

Run the POS (web needs the defines):

```bash
cd apps/pos
fvm flutter run -d chrome --dart-define-from-file=dart_defines.json
```

Run the Manager:

```bash
cd apps/manager
fvm flutter run --dart-define-from-file=dart_defines.json
```

Then, in your Firebase project, enable Email/Password authentication, create a
Manager user, add its `users/{uid}` role document, and deploy
`firestore.rules`.

## Real-time demo flow

1. Open the POS in Chrome and the Manager on a simulator or device.
2. Sign in to the Manager.
3. Create or edit an item and observe the POS update without refreshing.
4. Toggle the item to sold out and observe its POS and cart state update.
5. Delete the item and observe the POS update immediately.

## Validation

Run static analysis and tests from the repository root:

```bash
fvm flutter analyze
fvm dart test packages/plugin_core/test
fvm flutter test packages/plugin_firebase/test
(cd apps/pos && fvm flutter test)
(cd apps/manager && fvm flutter test)
```

Build the POS release target:

```bash
cd apps/pos
fvm flutter build web --release
```

Tests cover shared validation and value semantics, Firestore mapping and error
translation, authentication state, menu management, cart reconciliation,
router guards, themes, and key POS/Manager widget flows.

## Tradeoffs and deliberate scope

The assessment targets a controlled six-to-eight-hour implementation and
explicitly values correctness over breadth. The following choices keep the
required end-to-end workflow complete:

- Menu sorting is performed client-side, avoiding a composite Firestore index
  for this small dataset.
- The POS cart is local and orders are not persisted.
- Images use direct URLs; there is no upload or Firebase Storage workflow.
- Payments, taxes, discounts, receipts, inventory, and multi-venue support are
  intentionally excluded to keep the required workflow complete and focused.
- Cloud Functions and persistent order storage are outside the required scope.
- Authentication is required only for the Manager; the POS menu is publicly
  readable under the included security rules.

## AI-assisted workflow

This project was built through human-led, AI-assisted development. The product
scope, architecture choices, visual direction, Firebase project setup, security
configuration, and acceptance decisions were handled by the developer.
ChatGPT helped explore the requirements and early UI direction;
Codex and terminal coding harnesses, including CommandCode and Pi, assisted during
implementation, test development, and code review.

## What I would build next

- Persist completed orders with transaction-safe totals and order history.
- Add Firebase Storage-backed image uploads instead of external image URLs.
- Add Firestore Emulator security-rule tests to CI.
- Introduce venue scoping and role administration for multi-venue deployment.
- Add payment, receipt, and printer integrations behind dedicated service
  interfaces.
