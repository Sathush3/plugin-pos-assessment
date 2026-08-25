import 'dart:async';
import 'dart:typed_data';

import 'package:manager/ui/core/theme/theme_mode_enum.dart';
import 'package:manager/ui/core/theme/theme_preferences.dart';
import 'package:plugin_core/plugin_core.dart';

/// In-memory [ThemePreferences] fake so widget tests never touch platform
/// plugins. Stores the mode under the same `theme_mode` string contract.
class FakeThemePreferences implements ThemePreferences {
  FakeThemePreferences({String? initial})
    : _store = <String, Object?>{
        'theme_mode': initial,
      };

  final Map<String, Object?> _store;
  int saveCount = 0;
  Exception? saveError;

  @override
  Future<AppThemeMode> load() async {
    final value = _store['theme_mode'];
    return AppThemeMode.fromStorage(value is String ? value : null);
  }

  @override
  Future<void> save(AppThemeMode mode) async {
    final error = saveError;
    if (error != null) {
      throw error;
    }
    saveCount++;
    _store['theme_mode'] = mode.storageValue;
  }
}

/// Controllable fake [AuthRepository] driven by a broadcast stream.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository() {
    _controller = StreamController<AuthUser?>.broadcast(
      onCancel: () => authCancellationCount++,
    );
  }

  late final StreamController<AuthUser?> _controller;
  int subscriptionCount = 0;
  int authCancellationCount = 0;

  Exception? signInError;
  Completer<void>? signInGate;
  final signIns = <({String email, String password})>[];
  int signOutCount = 0;

  @override
  Stream<AuthUser?> watchAuthState() {
    subscriptionCount++;
    return _controller.stream;
  }

  void emitUser(AuthUser? user) => _controller.add(user);

  @override
  Future<AuthUser?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final error = signInError;
    if (error != null) {
      throw error;
    }
    final gate = signInGate;
    if (gate != null) {
      await gate.future;
    }
    signIns.add((email: email, password: password));
    return const AuthUser(id: 'uid-1');
  }

  @override
  Future<void> signOut() async {
    signOutCount++;
  }
}

/// Controllable fake [MenuRepository] driven by a broadcast stream.
class FakeMenuRepository implements MenuRepository {
  FakeMenuRepository() {
    _controller = StreamController<List<MenuItem>>.broadcast(
      onCancel: () => menuCancellationCount++,
    );
  }

  late final StreamController<List<MenuItem>> _controller;
  int subscriptionCount = 0;
  int menuCancellationCount = 0;

  final created = <MenuItemInput>[];
  final updated = <({String id, MenuItemInput input})>[];
  final deleted = <String>[];
  final availability = <({String id, bool isAvailable})>[];
  Exception? createError;
  Exception? updateError;
  Exception? deleteError;
  Exception? availabilityError;
  Completer<void>? availabilityGate;

  @override
  Stream<List<MenuItem>> watchMenu() {
    subscriptionCount++;
    return _controller.stream;
  }

  void emitMenu(List<MenuItem> items) => _controller.add(items);

  void emitError(Object error) => _controller.addError(error);

  @override
  Future<void> createMenuItem(MenuItemInput input) async {
    final error = createError;
    if (error != null) {
      throw error;
    }
    created.add(input);
  }

  @override
  Future<void> updateMenuItem({
    required String id,
    required MenuItemInput input,
  }) async {
    final error = updateError;
    if (error != null) {
      throw error;
    }
    updated.add((id: id, input: input));
  }

  @override
  Future<void> deleteMenuItem(String id) async {
    final error = deleteError;
    if (error != null) {
      throw error;
    }
    deleted.add(id);
  }

  @override
  Future<void> setAvailability({
    required String id,
    required bool isAvailable,
  }) async {
    final error = availabilityError;
    if (error != null) {
      throw error;
    }
    final gate = availabilityGate;
    if (gate != null) {
      await gate.future;
    }
    availability.add((id: id, isAvailable: isAvailable));
  }
}

MenuItem item(
  String id, {
  String name = 'Item',
  int priceCents = 1000,
  String category = 'Burgers',
  bool isAvailable = true,
  Uint8List? imageBytes,
  String? imageUrl,
}) {
  return MenuItem(
    id: id,
    name: name,
    priceCents: priceCents,
    category: category,
    isAvailable: isAvailable,
    imageBytes: imageBytes,
    imageUrl: imageUrl,
  );
}
