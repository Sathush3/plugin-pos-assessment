# Product Image Firestore Handover

## 1. Scope

The Manager app can select an optional menu-item image from the device gallery,
convert and compress it to JPEG, preview it, and create or update the item. The
processed bytes are stored in the existing Firestore `menu_items` document and
displayed by both the Manager and POS applications.

Editing an item without choosing a replacement leaves its stored image
unchanged. Choosing a replacement overwrites the byte image and removes the
legacy `imageUrl` field.

## 2. Approved constraints

- One image per menu item.
- Firestore `Blob` storage in the existing menu-item document.
- No Firebase Storage and no Base64 representation.
- Final output is JPEG and no larger than 500 KiB.
- JPEG, JPG, PNG, HEIC, and HEIF sources are accepted where supported by the
  device and plugins.
- Compression starts at quality 80. If needed, quality 70 is retried from the
  original source bytes.
- EXIF metadata is removed and orientation correction is enabled.
- The image is optional; existing documents without one remain valid.

## 3. Architecture

The implementation follows the existing application boundaries:

```text
image_picker / XFile
  -> MenuImageProcessor
  -> MenuEditorCubit
  -> MenuRepository
  -> FirestoreMenuRepository
  -> FirestoreMenuService
  -> MenuItemMapper (Uint8List <-> Blob)
  -> Firestore menu_items/{id}.image
  -> menu snapshot stream
  -> MenuItem.imageBytes
  -> Image.memory in Manager and POS
```

`plugin_core` contains only the neutral `Uint8List?` representation. The
Firebase-specific `Blob` conversion remains inside `plugin_firebase`.

## 4. Important files

- `apps/manager/lib/services/menu_image_picker.dart` selects a gallery image,
  reads its bytes, and checks the supported source type.
- `apps/manager/lib/services/menu_image_processor.dart` performs JPEG
  conversion, quality fallback, size enforcement, and typed error mapping.
- `apps/manager/lib/ui/menu/menu_editor_cubit.dart` coordinates selection and
  processing while preserving the previous image after a failed replacement.
- `apps/manager/lib/ui/menu/menu_editor_page.dart` provides create/edit image
  selection and previews the processed bytes.
- `apps/manager/lib/ui/menu/manager_menu_page.dart` displays stored image bytes
  in the Manager menu list.
- `apps/pos/lib/ui/menu/widgets/menu_item_card.dart` displays stored image bytes
  on POS menu cards.
- `packages/plugin_core/lib/src/menu/models/menu_item.dart` and
  `menu_item_input.dart` carry neutral image bytes through the domain contract.
- `packages/plugin_firebase/lib/src/menu/mappers/menu_item_mapper.dart` maps
  between `Uint8List` and Firestore `Blob`.
- `packages/plugin_firebase/lib/src/menu/services/firestore_menu_service.dart`
  persists replacements and preserves existing images when no replacement is
  supplied.
- `firestore.rules` limits the optional `image` field to Firestore bytes no
  larger than 500 KiB while retaining Manager-only writes.

## 5. Firestore schema

The existing `menu_items/{itemId}` document now supports:

```text
name          string
priceCents    integer
category      string
isAvailable   boolean
image         bytes, optional, maximum 500 KiB
imageUrl      string, optional legacy field
createdAt     timestamp
updatedAt     timestamp
```

No MIME or size metadata field is stored. The client always writes processed
JPEG bytes, and the security rule independently enforces the maximum byte
length.

## 6. Error handling

- Unsupported source types are rejected before compression with a supported
  format message.
- Empty or undecodable inputs produce an invalid-image failure.
- An output still above 500 KiB after the quality-70 retry produces a typed
  too-large failure.
- Plugin and conversion exceptions are mapped to a safe processing message.
- Repository and Firestore failures continue through the existing typed
  repository error path and keep the form available for retry.
- Missing images use the existing restaurant placeholder.
- Rendering errors from malformed bytes use each screen's image placeholder.
- A failed replacement keeps the existing preview and does not submit new
  image bytes.

## 7. HEIC / HEIF behavior

HEIC and HEIF inputs are passed to `flutter_image_compress` and converted on
the client to JPEG before persistence. Firestore is not intentionally given
HEIC or HEIF bytes.

The native integration compiles for the iOS simulator, but physical-iPhone
testing is still required. Simulator testing is not authoritative for HEIC
selection, conversion, or photo-orientation behavior.

## 8. Testing completed

Validated with the FVM-pinned Flutter 3.44.9 toolchain:

```text
fvm flutter pub get                                      PASS
first-party dart format --set-exit-if-changed            PASS
fvm flutter analyze                                      PASS, 0 issues
plugin_core tests                                        PASS, 58
plugin_firebase tests                                    PASS, 37
POS tests                                                PASS, 63
Manager tests                                            PASS, 87
fvm flutter build web --release (POS)                    PASS
fvm flutter build apk --debug (Manager)                  PASS
fvm flutter build ios --simulator --no-codesign          PASS
```

Coverage includes size fallback, typed processing failures, source-type
validation, Blob mapping, missing-image compatibility, create and replacement
flows, preservation during ordinary edits, memory rendering, and malformed
byte placeholders.

The Firestore emulator was not run because Firebase CLI 15.22.0 requires Java
21 and the available local runtime is older. The rules were not deployed.

## 9. Manual acceptance tests still required

### Android

- [ ] Upload JPEG
- [ ] Upload PNG
- [ ] Create menu item
- [ ] Reload menu item
- [ ] Replace menu-item image

### Physical iPhone

- [ ] Upload JPEG
- [ ] Upload HEIC
- [ ] Confirm orientation
- [ ] Confirm HEIC becomes JPEG
- [ ] Create menu item
- [ ] Reload menu item
- [ ] Replace menu-item image

### Flutter Web

- [ ] Image loads from Firestore bytes
- [ ] Image uses `Image.memory`
- [ ] Missing image placeholder works
- [ ] Replacement image appears
- [ ] Menu item without an image remains valid

### Firestore Console

- [ ] `image` field is binary bytes
- [ ] Final size is no larger than 500 KiB
- [ ] Existing menu-item fields remain valid

No MIME metadata field is stored by this implementation.

### Firestore Rules

- [ ] Review the rule diff
- [ ] Deploy rules manually
- [ ] Verify authorized Manager writes
- [ ] Verify unauthenticated and non-Manager writes are rejected
- [ ] Verify oversized and wrong-type image payloads are rejected

## 10. Future production considerations

These are not part of the current implementation:

- Firebase Storage and CDN delivery for a larger catalog or device fleet.
- Generated thumbnails and dimension normalization.
- Multiple images per menu item.
- Server-side image validation or processing.
- More advanced decoded-image caching.
- Preserving transparent source formats.
- Richer upload progress and cancellation.

