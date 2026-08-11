# PLUGIN POS — Monorepo

> **Status: Phase 1 domain foundation.** The workspace and placeholder apps
> boot, and shared menu contracts, validation, integer-cent parsing, and local
> cart reconciliation rules are implemented and tested. Firebase connectivity,
> authentication, production screens, and themes are not implemented yet.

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
- **`packages/plugin_core`** — pure Dart domain models, validation, and
  repository contracts (no Flutter, no Firebase).
- **`packages/plugin_firebase`** — Flutter package implementing those
  contracts against Firestore/Auth.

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

## Setup

Prerequisites for the current scaffold:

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

Firebase setup is intentionally deferred until the backend phase. The current
`firestore.rules` denies every read and write.

## Architecture

The repository starts as a native Dart Pub workspace so both apps and shared
packages use one dependency resolution and lockfile. `plugin_core` remains a
pure Dart boundary; Firebase SDK code will live in `plugin_firebase`. Each app
will own its UI and dependency-composition root.

Detailed feature-level reasoning will be added as implementation lands.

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
parsing, CartCubit operations, totals, and sold-out/deleted/live-price
reconciliation. Later phases add Firebase mapper, stream, and widget tests.

## Tradeoffs

- The project uses a clean scaffold instead of importing an enterprise starter
  whose sample REST, cache, flavor, and release features are outside scope.
- Native Pub workspaces avoid adding Melos solely for package management.
- Firebase rules default to deny until the authenticated data path is built and
  verified.
- Firebase integration and visual screens remain deferred until their bounded
  implementation phases; the cart rules are tested without backend or UI
  coupling.

## AI use

AI tools are used as reviewed engineering assistants. ChatGPT supported initial
requirements and UI exploration; Codex converted the specification into phased
acceptance gates and reviewed the resulting workspace and business rules;
DeepSeek generated the Phase 0 scaffold and Phase 1 domain/cart implementation
from bounded prompts. Commands and source changes are reviewed before each
commit. This section will be updated as the workflow continues.

## Future work

The next implementation phases add the Firestore and authentication adapters,
the POS ordering surface, and Manager menu control. Longer-term ideas will be
documented only after the required assessment scope is complete.
