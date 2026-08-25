import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:plugin_core/plugin_core.dart';

import 'package:plugin_firebase/src/menu/models/firestore_menu_document.dart';

/// A controlled exception thrown when a Firestore menu document cannot be
/// mapped to a domain [MenuItem].
///
/// This is a data-mapping error, distinct from [MenuRepositoryException] which
/// wraps repository-level failures.
class MenuMappingException implements Exception {
  const MenuMappingException(this.message, {this.documentId});

  final String message;
  final String? documentId;

  @override
  String toString() =>
      'MenuMappingException: $message'
      '${documentId == null ? '' : ' (document: $documentId)'}';
}

/// Maps between Firestore menu documents and the domain [MenuItem] /
/// [MenuItemInput] types.
///
/// Pure and unit-testable without a Firebase instance. Field access uses
/// runtime type checks so malformed documents are rejected with
/// [MenuMappingException] rather than silently converted or skipped.
class MenuItemMapper {
  const MenuItemMapper();

  /// Maps a Firestore document (ID + raw map) to a domain [MenuItem].
  ///
  /// - ID always comes from the document ID, never from a map field.
  /// - `priceCents` must be an integer greater than zero; doubles are never
  ///   silently converted to integer cents.
  /// - `name` and `category` are trimmed.
  /// - `image` is converted from a Firestore [Blob] to neutral bytes.
  /// - Legacy `imageUrl` is retained while existing documents are migrated.
  /// - `createdAt` / `updatedAt` are persistence metadata and not exposed.
  MenuItem toMenuItem(FirestoreMenuDocument document) {
    final data = document.data;

    final id = document.id;
    final name = _requiredString(data, 'name', document.id).trim();
    final priceCents = _requiredInt(data, 'priceCents', document.id);
    final category = _requiredString(data, 'category', document.id).trim();
    final isAvailable = _requiredBool(data, 'isAvailable', document.id);

    if (priceCents <= 0) {
      throw MenuMappingException(
        'priceCents must be greater than zero',
        documentId: document.id,
      );
    }

    final imageBytes = _optionalBytes(data, 'image', document.id);
    final imageUrl = _optionalString(data, 'imageUrl', document.id);
    return MenuItem(
      id: id,
      name: name,
      priceCents: priceCents,
      category: category,
      isAvailable: isAvailable,
      imageBytes: imageBytes,
      imageUrl: imageUrl?.trim(),
    );
  }

  /// Builds the normalized base write map for a [MenuItemInput].
  ///
  /// - `name`, `category`, and legacy `imageUrl` are trimmed.
  /// - Neutral image bytes become a Firebase [Blob] only at this boundary.
  /// - Optional image fields are omitted when absent so an update can preserve
  ///   the currently stored image.
  /// - No timestamps here: server-timestamp sentinels belong to the service.
  Map<String, dynamic> toWriteMap(MenuItemInput input) {
    final imageUrl = input.imageUrl?.trim();
    return {
      'name': input.name.trim(),
      'priceCents': input.priceCents,
      'category': input.category.trim(),
      'isAvailable': input.isAvailable,
      if (input.imageBytes case final bytes?) 'image': Blob(bytes),
      if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
    };
  }

  String _requiredString(Map<String, dynamic> data, String field, String id) {
    final value = data[field];
    if (value is! String || value.trim().isEmpty) {
      throw MenuMappingException(
        'field "$field" must be a non-empty string',
        documentId: id,
      );
    }
    return value;
  }

  int _requiredInt(Map<String, dynamic> data, String field, String id) {
    final value = data[field];
    // int is distinct from double in Dart; `value is int` already rejects
    // doubles, so no double-to-cents conversion is ever attempted.
    if (value is! int) {
      throw MenuMappingException(
        'field "$field" must be an integer',
        documentId: id,
      );
    }
    return value;
  }

  bool _requiredBool(Map<String, dynamic> data, String field, String id) {
    final value = data[field];
    if (value is! bool) {
      throw MenuMappingException(
        'field "$field" must be a boolean',
        documentId: id,
      );
    }
    return value;
  }

  String? _optionalString(Map<String, dynamic> data, String field, String id) {
    final value = data[field];
    if (value == null) {
      return null;
    }
    if (value is! String) {
      throw MenuMappingException(
        'field "$field" must be a string when present',
        documentId: id,
      );
    }
    return value;
  }

  Uint8List? _optionalBytes(
    Map<String, dynamic> data,
    String field,
    String id,
  ) {
    final value = data[field];
    if (value == null) {
      return null;
    }
    if (value is! Blob) {
      throw MenuMappingException(
        'field "$field" must be Firestore bytes when present',
        documentId: id,
      );
    }
    return value.bytes;
  }
}
