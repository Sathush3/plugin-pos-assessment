# PLUGIN POS — Monorepo

> **Status: Phase 2 local Firebase foundation.** The shared menu domain and
> cart rules are implemented and tested (Phase 1). This phase adds the local
> Firebase layer in `plugin_firebase`: Firestore menu service, mapper,
> repository implementation, Firebase auth service/repository, and typed
> domain errors, plus production-minded Firestore security rules (not yet
> deployed). Production screens, authentication UI, themes, and routing are
> not implemented yet.

## Purpose

A lightweight point-of-sale (POS) with remote menu control, built as a
job-assessment project. A phone **Manager** app edits a live menu; a web/tablet
**POS** app displays that menu and builds local orders, updating in real time
from Firestore.

## Planned two-app architecture

```text
Manager (Android/iOS) ──┐
                        ├──> plugin_core (domain contracts)
POS (web/tablet) ───────┤          ^
                        │          |
                        └──> plugin_firebase (Firebase impls) ──> Firebase
```

- **PLUGIN POS** (`apps/pos`) — web/tablet ordering surface, no login.
- **PLUGIN POS Manager** (`apps/manager`) — phone app for menu create/edit/
  delete/availability, with email/password sign-in.
- **`packages/plugin_core`** — pure Dart domain models, validation, repository
  contracts, and domain-facing errors (no Flutter, no Firebase).
- **`packages/plugin_firebase`** — Flutter package implementing those contracts
  against Firestore/Auth. Services receive Firebase SDK instances by
  constructor; nothing in this package is exported as global state.

## Workspace structure

```text
apps/
  pos/                 Flutter app, web only
  manager/             Flutter app, Android and iOS
packages/
  plugin_core/         Pure Dart package
  plugin_firebase/     Flutter package
```

The repo is a native Dart Pub workspace: one root `pubspec.yaml`, one
dependency graph, and one root `pubspec.lock`.

## Firestore schema

One collection:

```text
menu_items/{itemId}
```

| Field       | Type      | Notes                                   |
| ----------- | --------- | --------------------------------------- |
| name        | string    | required, non-empty                     |
| priceCents  | integer   | required, > 0                           |
| category    | string    | required, non-empty                     |
| isAvailable | boolean   | required                                |
| imageUrl    | string    | optional; omitted from writes when empty|
| createdAt   | timestamp | server timestamp, set on create only    |
| updatedAt   | timestamp | server timestamp, refreshed on update   |

Role documents live at `users/{uid}` with `{ "role": "manager" }` and are
created out-of-band (Firebase Console).

## Security rules

The rules in `firestore.rules` implement:

- `menu_items`: **public read**; create/update/delete only for an authenticated
  Manager (role document exists at `users/{uid}` with `role == "manager"`).
- Field validation on create/update: approved fields only, non-empty name and
  category, integer `priceCents > 0`, boolean `isAvailable`, optional string
  `imageUrl`, and timestamp `createdAt`/`updatedAt` with the server-timestamp
  contract.
- `users/{uid}`: the authenticated user may read only their own role document;
  clients cannot create, update, or delete role documents.

**These rules have not been deployed or exercised against a live/emulator
Firestore yet.** See "Firebase setup" below.

## Firebase setup (still required)

No Firebase project has been created or configured for this repository, and no
generated Firebase options (`firebase_options.dart`), `google-services.json`,
`GoogleService-Info.plist`, or `.firebaserc` are committed. Real application
configuration is required before either app can connect.

Human steps (do not invent a project ID here):

1. Create/select one Firebase project in the Firebase Console.
2. Enable **Cloud Firestore**.
3. Enable **Email/Password** in Authentication.
4. Register the POS **Web** app.
5. Register the Manager **Android** and **iOS** apps.
6. From `apps/pos`, run `flutterfire configure` and select the same project.
7. From `apps/manager`, run `flutterfire configure` and select the same
   project. This generates each app's `firebase_options.dart` and updates the
   platform config.
8. Create the Manager auth user in Authentication → Users.
9. Create the `users/{uid}` document with `{ "role": "manager" }`.
10. Deploy and test the rules, e.g. `firebase deploy --only firestore:rules`,
    then verify public reads, anonymous-write rejection, and Manager writes.

## Setup

Prerequisites:

- Flutter 3.44 or later with Dart 3.12 or later.
- Chrome for the POS web build.
- Xcode or Android Studio for the Manager app.

Resolve the whole workspace from the repository root:

```bash
dart pub get
dart pub workspace list
```

Run the placeholder applications:

```bash
cd apps/pos && flutter run -d chrome
cd apps/manager && flutter run
```

Until Firebase options are generated (see above), the apps boot but do not
connect to any backend.

## Architecture

The repository is a native Dart Pub workspace so both apps and shared packages
use one dependency resolution and lockfile. `plugin_core` is a pure Dart
boundary with no Flutter or Firebase imports; it also owns the domain-facing
errors (`MenuRepositoryException`, `AuthRepositoryException`,
`AuthFailureReason`) so future Cubits never depend on Firebase exception types.
Firebase SDK code lives entirely in `plugin_firebase`:

- `FirestoreMenuService` owns Firestore paths, snapshots, server timestamps,
  and write maps; the repository consumes its stream of raw documents.
- `MenuItemMapper` maps Firestore documents ↔ domain types with strict type
  checks (malformed documents throw, never silently skipped or converted).
- `FirestoreMenuRepository` implements `MenuRepository`, sorts client-side
  (category, then name, then ID) and translates all errors to
  `MenuRepositoryException`.
- `FirebaseAuthService` wraps `FirebaseAuth` and maps `User` → `AuthUser`;
  `FirebaseAuthRepository` implements `AuthRepository` and maps
  `FirebaseAuthException` codes to `AuthFailureReason`.

Services receive Firebase SDK instances via constructors; apps will call
`FirebaseFirestore.instance` / `FirebaseAuth.instance` only inside their own
composition roots (a later phase), never from widgets.

## Tests

From the repository root:

```bash
flutter analyze
flutter test apps/pos/test apps/manager/test packages/plugin_firebase/test
dart test packages/plugin_core/test
```

Build the web target with:

```bash
cd apps/pos && flutter build web --release
```

Current tests cover menu value semantics, input validation, exact price
parsing, CartCubit operations/totals/reconciliation, Firestore mapping (valid,
malformed, double/zero/negative price, write normalization), repository
stream sorting and error translation, and auth error mapping. All Firebase
tests run against fakes — no live project or emulator is required.

## Tradeoffs

- Clean scaffold instead of an imported enterprise starter whose sample REST,
  cache, flavor, and release features are outside scope.
- Native Pub workspaces avoid adding Melos solely for package management.
- Malformed Firestore documents fail loudly with typed errors rather than being
  silently skipped, so data problems surface during development.
- Client-side menu sorting avoids composite Firestore indexes, which keeps the
  snapshot query index-free (the menu is small).
- Firebase rules are authored but not yet deployed or emulator-verified; this
  is called out rather than claimed.
- Apps do not call Firebase singletons from widgets; service instances are
  injected through constructors.

## AI use

AI tools are used as reviewed engineering assistants. ChatGPT supported initial
requirements and UI exploration; Codex converted the specification into phased
acceptance gates and reviewed the resulting workspace and business rules;
DeepSeek generated the Phase 0 scaffold, the Phase 1 domain/cart
implementation, and the Phase 2 local Firebase foundation from bounded prompts.
Commands and source changes are reviewed before each commit. This section will
be updated as the workflow continues.

## Future work

The next phases add the POS ordering surface and Manager menu control on top of
the Firebase layer, then theming and final verification. Longer-term ideas will
be documented only after the required assessment scope is complete.
