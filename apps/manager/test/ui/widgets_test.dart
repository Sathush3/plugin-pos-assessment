import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:manager/app/app.dart';
import 'package:manager/services/menu_image_picker.dart';
import 'package:manager/services/menu_image_processor.dart';
import 'package:manager/ui/auth/auth_cubit.dart';
import 'package:manager/ui/core/theme/app_theme.dart';
import 'package:manager/ui/core/theme/theme_cubit.dart';
import 'package:manager/ui/core/theme/theme_mode_enum.dart';
import 'package:manager/ui/menu/manager_menu_cubit.dart';
import 'package:manager/ui/menu/manager_menu_page.dart';
import 'package:manager/ui/menu/menu_editor_cubit.dart';
import 'package:manager/ui/menu/menu_editor_page.dart';
import 'package:plugin_core/plugin_core.dart';

import '../fakes.dart';

void main() {
  group('LoginPage', () {
    testWidgets('contains no registration or forgot-password UI', (
      tester,
    ) async {
      final authRepository = FakeAuthRepository();
      final menuRepository = FakeMenuRepository();

      await tester.pumpWidget(
        ManagerApp(
          authRepository: authRepository,
          menuRepository: menuRepository,
          themeCubit: ThemeCubit(
            FakeThemePreferences(),
            AppThemeMode.system,
          ),
        ),
      );
      authRepository.emitUser(null);
      await tester.pumpAndSettle();

      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.textContaining('Register'), findsNothing);
      expect(find.textContaining('Forgot'), findsNothing);
      expect(find.textContaining('Sign up'), findsNothing);
    });
  });

  group('ManagerMenuPage', () {
    Widget buildMenuApp(
      FakeMenuRepository menuRepository,
      AuthCubit authCubit,
    ) {
      final themeCubit = ThemeCubit(
        FakeThemePreferences(),
        AppThemeMode.system,
      );
      addTearDown(themeCubit.close);
      return MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>.value(value: themeCubit),
          BlocProvider<AuthCubit>.value(value: authCubit),
          BlocProvider<ManagerMenuCubit>(
            create: (_) => ManagerMenuCubit(menuRepository),
          ),
          BlocProvider<MenuEditorCubit>(
            create: (_) => MenuEditorCubit(menuRepository),
          ),
        ],
        child: MaterialApp(
          theme: ManagerTheme.light(),
          darkTheme: ManagerTheme.dark(),
          home: const ManagerMenuPage(),
        ),
      );
    }

    testWidgets('menu row displays required fields', (tester) async {
      final repository = FakeMenuRepository();
      final authCubit = AuthCubit(FakeAuthRepository());
      addTearDown(authCubit.close);
      await tester.pumpWidget(buildMenuApp(repository, authCubit));

      repository.emitMenu([
        item(
          'a',
          name: 'Classic Burger',
          priceCents: 1299,
        ),
      ]);
      await tester.pumpAndSettle();

      expect(find.text('Classic Burger'), findsOneWidget);
      expect(find.text('Burgers'), findsOneWidget);
      expect(find.text(r'$12.99'), findsOneWidget);
      expect(find.text('Available'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
    });

    testWidgets('menu row renders Firestore bytes with a memory image', (
      tester,
    ) async {
      final repository = FakeMenuRepository();
      final authCubit = AuthCubit(FakeAuthRepository());
      addTearDown(authCubit.close);
      await tester.pumpWidget(buildMenuApp(repository, authCubit));

      repository.emitMenu([
        item(
          'a',
          imageBytes: base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk'
            '+A8AAQUBAScY42YAAAAASUVORK5CYII=',
          ),
        ),
      ]);
      await tester.pumpAndSettle();

      final image = tester.widget<Image>(
        find.byKey(const Key('manager-menu-image')),
      );
      expect(image.image, isA<MemoryImage>());
    });

    testWidgets('malformed menu image bytes use the row placeholder', (
      tester,
    ) async {
      final repository = FakeMenuRepository();
      final authCubit = AuthCubit(FakeAuthRepository());
      addTearDown(authCubit.close);
      await tester.pumpWidget(buildMenuApp(repository, authCubit));

      repository.emitMenu([
        item('a', imageBytes: Uint8List.fromList([0, 1, 2])),
      ]);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.restaurant_menu), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty menu shows create action', (tester) async {
      final repository = FakeMenuRepository();
      final authCubit = AuthCubit(FakeAuthRepository());
      addTearDown(authCubit.close);
      await tester.pumpWidget(buildMenuApp(repository, authCubit));

      repository.emitMenu(const []);
      await tester.pumpAndSettle();

      expect(find.text('No menu items yet.'), findsOneWidget);
      expect(find.text('Create Item'), findsOneWidget);
    });

    testWidgets('later Firestore snapshots repaint the menu list', (
      tester,
    ) async {
      final repository = FakeMenuRepository();
      final authCubit = AuthCubit(FakeAuthRepository());
      addTearDown(authCubit.close);
      await tester.pumpWidget(buildMenuApp(repository, authCubit));

      repository.emitMenu([item('a', name: 'Classic Burger')]);
      await tester.pumpAndSettle();
      expect(find.text('Classic Burger'), findsOneWidget);

      repository.emitMenu([item('b', name: 'Fresh Lemonade')]);
      await tester.pumpAndSettle();
      expect(find.text('Classic Burger'), findsNothing);
      expect(find.text('Fresh Lemonade'), findsOneWidget);
    });

    testWidgets('repeated availability failures each show feedback', (
      tester,
    ) async {
      final repository = FakeMenuRepository()
        ..availabilityError = const MenuRepositoryException('fail');
      final authCubit = AuthCubit(FakeAuthRepository());
      addTearDown(authCubit.close);
      await tester.pumpWidget(buildMenuApp(repository, authCubit));

      repository.emitMenu([item('a')]);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(
        find.text('Could not update this item. Please try again.'),
        findsOneWidget,
      );

      tester
          .state<ScaffoldMessengerState>(
            find.byType(ScaffoldMessenger),
          )
          .hideCurrentSnackBar();
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(
        find.text('Could not update this item. Please try again.'),
        findsOneWidget,
      );
    });
  });

  group('MenuEditorPage', () {
    Widget buildEditorApp({
      required FakeMenuRepository menuRepository,
      required String? itemId,
      required ManagerMenuCubit menuCubit,
      MenuImagePicker imagePicker = pickMenuImageFromGallery,
      MenuImageProcessor? imageProcessor,
    }) {
      final editorPath = itemId == null ? '/menu/new' : '/menu/$itemId/edit';
      final router = GoRouter(
        initialLocation: editorPath,
        routes: [
          GoRoute(
            path: '/menu',
            builder: (context, state) =>
                const Scaffold(body: Center(child: Text('menu list'))),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => MenuEditorPage(
                  imagePicker: imagePicker,
                ),
              ),
              GoRoute(
                path: ':id/edit',
                builder: (context, state) => MenuEditorPage(
                  itemId: state.pathParameters['id'],
                  imagePicker: imagePicker,
                ),
              ),
            ],
          ),
        ],
      );
      final themeCubit = ThemeCubit(
        FakeThemePreferences(),
        AppThemeMode.system,
      );
      addTearDown(themeCubit.close);
      return MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>.value(value: themeCubit),
          BlocProvider<ManagerMenuCubit>.value(value: menuCubit),
          BlocProvider<MenuEditorCubit>(
            create: (_) => MenuEditorCubit(
              menuRepository,
              imageProcessor: imageProcessor,
            ),
          ),
        ],
        child: MaterialApp.router(
          theme: ManagerTheme.light(),
          darkTheme: ManagerTheme.dark(),
          routerConfig: router,
        ),
      );
    }

    testWidgets('editor displays field-specific validation errors', (
      tester,
    ) async {
      final repository = FakeMenuRepository();
      final menuCubit = ManagerMenuCubit(repository);
      addTearDown(menuCubit.close);
      await tester.pumpWidget(
        buildEditorApp(
          menuRepository: repository,
          itemId: null,
          menuCubit: menuCubit,
        ),
      );
      await tester.pumpAndSettle();

      // Submit with empty fields.
      final createButton = find.widgetWithText(FilledButton, 'Create Item');
      await tester.ensureVisible(createButton);
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      expect(find.text('Name is required.'), findsOneWidget);
      expect(find.text('Enter a valid price (e.g. 12.50).'), findsOneWidget);
      expect(find.text('Category is required.'), findsOneWidget);
      expect(repository.created, isEmpty);
    });

    testWidgets('create mode previews and submits processed image bytes', (
      tester,
    ) async {
      final repository = FakeMenuRepository();
      final menuCubit = ManagerMenuCubit(repository);
      addTearDown(menuCubit.close);
      final processedBytes = Uint8List.fromList(const [
        137,
        80,
        78,
        71,
        13,
        10,
        26,
        10,
      ]);
      await tester.pumpWidget(
        buildEditorApp(
          menuRepository: repository,
          itemId: null,
          menuCubit: menuCubit,
          imagePicker: () async => PickedMenuImage(
            bytes: Uint8List.fromList([1, 2, 3]),
            name: 'burger.png',
            mimeType: 'image/png',
          ),
          imageProcessor: MenuImageProcessor(
            (sourceBytes, {required quality}) async => processedBytes,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Choose image'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('selected-menu-image-preview')),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextField, 'Name'),
        'Classic Burger',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Price (USD)'),
        '8.99',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Category'),
        'Burgers',
      );
      final createButton = find.widgetWithText(FilledButton, 'Create Item');
      await tester.ensureVisible(createButton);
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      expect(repository.created, hasLength(1));
      expect(
        repository.created.single.imageBytes,
        orderedEquals(processedBytes),
      );
    });

    testWidgets('editing other fields leaves the stored image unchanged', (
      tester,
    ) async {
      final repository = FakeMenuRepository();
      final menuCubit = ManagerMenuCubit(repository);
      addTearDown(menuCubit.close);
      final existingBytes = Uint8List.fromList([1, 2, 3]);
      repository.emitMenu([
        item(
          'a',
          name: 'Classic Burger',
          imageBytes: existingBytes,
          imageUrl: 'https://example.com/legacy.jpg',
        ),
      ]);
      await tester.pumpWidget(
        buildEditorApp(
          menuRepository: repository,
          itemId: 'a',
          menuCubit: menuCubit,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Image URL (optional)'), findsNothing);
      final saveButton = find.widgetWithText(FilledButton, 'Save Changes');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(repository.updated, hasLength(1));
      expect(repository.updated.single.input.imageBytes, isNull);
      expect(repository.updated.single.input.imageUrl, isNull);
    });

    testWidgets('edit mode submits a processed replacement image', (
      tester,
    ) async {
      final repository = FakeMenuRepository();
      final menuCubit = ManagerMenuCubit(repository);
      addTearDown(menuCubit.close);
      final replacementBytes = Uint8List.fromList([8, 8, 8]);
      repository.emitMenu([
        item('a', name: 'Classic Burger', imageBytes: Uint8List(1)),
      ]);
      await tester.pumpWidget(
        buildEditorApp(
          menuRepository: repository,
          itemId: 'a',
          menuCubit: menuCubit,
          imagePicker: () async => PickedMenuImage(
            bytes: Uint8List.fromList([4, 5, 6]),
            name: 'replacement.heic',
            mimeType: 'image/heic',
          ),
          imageProcessor: MenuImageProcessor(
            (sourceBytes, {required quality}) async => replacementBytes,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Choose another image'));
      await tester.pumpAndSettle();
      final saveButton = find.widgetWithText(FilledButton, 'Save Changes');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(repository.updated, hasLength(1));
      expect(
        repository.updated.single.input.imageBytes,
        orderedEquals(replacementBytes),
      );
      expect(repository.updated.single.input.imageUrl, isNull);
    });

    testWidgets('failed replacement keeps the existing image preview', (
      tester,
    ) async {
      final repository = FakeMenuRepository();
      final menuCubit = ManagerMenuCubit(repository);
      addTearDown(menuCubit.close);
      final existingBytes = Uint8List.fromList([3, 2, 1]);
      repository.emitMenu([
        item('a', name: 'Classic Burger', imageBytes: existingBytes),
      ]);
      await tester.pumpWidget(
        buildEditorApp(
          menuRepository: repository,
          itemId: 'a',
          menuCubit: menuCubit,
          imagePicker: () async => PickedMenuImage(
            bytes: Uint8List.fromList([9]),
            name: 'replacement.png',
          ),
          imageProcessor: MenuImageProcessor(
            (sourceBytes, {required quality}) async =>
                throw const MenuImageProcessingException(
                  MenuImageProcessingFailure.invalidImage,
                ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Choose another image'));
      await tester.pumpAndSettle();

      final preview = tester.widget<Image>(
        find.byKey(const Key('selected-menu-image-preview')),
      );
      final provider = preview.image as MemoryImage;
      expect(provider.bytes, orderedEquals(existingBytes));
      expect(
        find.text('This image could not be decoded. Please choose another.'),
        findsOneWidget,
      );
    });

    testWidgets('an item without an image can receive one while editing', (
      tester,
    ) async {
      final repository = FakeMenuRepository();
      final menuCubit = ManagerMenuCubit(repository);
      addTearDown(menuCubit.close);
      final replacementBytes = Uint8List.fromList([6, 6, 6]);
      repository.emitMenu([item('a', name: 'Classic Burger')]);
      await tester.pumpWidget(
        buildEditorApp(
          menuRepository: repository,
          itemId: 'a',
          menuCubit: menuCubit,
          imagePicker: () async => PickedMenuImage(
            bytes: Uint8List.fromList([1]),
            name: 'burger.jpeg',
          ),
          imageProcessor: MenuImageProcessor(
            (sourceBytes, {required quality}) async => replacementBytes,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Choose image'));
      await tester.pumpAndSettle();
      final saveButton = find.widgetWithText(FilledButton, 'Save Changes');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(
        repository.updated.single.input.imageBytes,
        orderedEquals(replacementBytes),
      );
    });

    testWidgets('edit mode shows delete confirmation', (tester) async {
      final repository = FakeMenuRepository();
      final menuCubit = ManagerMenuCubit(repository);
      addTearDown(menuCubit.close);
      repository.emitMenu([
        item(
          'a',
          name: 'Classic Burger',
          priceCents: 1299,
        ),
      ]);
      await tester.pumpWidget(
        buildEditorApp(
          menuRepository: repository,
          itemId: 'a',
          menuCubit: menuCubit,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Edit Item'), findsOneWidget);
      expect(find.text('Classic Burger'), findsOneWidget);

      await tester.tap(find.text('Delete Item'));
      await tester.pumpAndSettle();

      expect(find.text('Delete Classic Burger?'), findsOneWidget);
      expect(
        find.textContaining('removes it from the live menu'),
        findsOneWidget,
      );
      expect(find.textContaining('update immediately'), findsOneWidget);

      // Confirm delete.
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(repository.deleted, ['a']);
    });

    testWidgets('direct edit route updates after the menu finishes loading', (
      tester,
    ) async {
      final repository = FakeMenuRepository();
      final menuCubit = ManagerMenuCubit(repository);
      addTearDown(menuCubit.close);

      await tester.pumpWidget(
        buildEditorApp(
          menuRepository: repository,
          itemId: 'a',
          menuCubit: menuCubit,
        ),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      repository.emitMenu([
        item('a', name: 'Classic Burger', priceCents: 1299),
      ]);
      await tester.pumpAndSettle();

      expect(find.text('Edit Item'), findsOneWidget);
      expect(find.text('Classic Burger'), findsOneWidget);
    });

    testWidgets('pending availability toggle is disabled', (tester) async {
      final repository = FakeMenuRepository();
      final authCubit = AuthCubit(FakeAuthRepository());
      addTearDown(authCubit.close);
      final menuCubit = ManagerMenuCubit(repository);
      addTearDown(menuCubit.close);
      final themeCubit = ThemeCubit(
        FakeThemePreferences(),
        AppThemeMode.system,
      );
      addTearDown(themeCubit.close);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeCubit>.value(value: themeCubit),
            BlocProvider<AuthCubit>.value(value: authCubit),
            BlocProvider<ManagerMenuCubit>.value(value: menuCubit),
            BlocProvider<MenuEditorCubit>(
              create: (_) => MenuEditorCubit(repository),
            ),
          ],
          child: MaterialApp(
            theme: ManagerTheme.light(),
            darkTheme: ManagerTheme.dark(),
            home: const ManagerMenuPage(),
          ),
        ),
      );
      repository.emitMenu([item('a')]);
      await tester.pumpAndSettle();

      // Drive the cubit into a pending state.
      final gate = Completer<void>();
      repository.availabilityGate = gate;
      final pending = menuCubit.toggleAvailability('a');
      await tester.pump();
      await tester.pump();

      // While pending, the item's Switch is replaced by a progress indicator,
      // so the toggle cannot be interacted with.
      expect(find.byType(Switch), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      gate.complete();
      await pending;
      await tester.pumpAndSettle();
      // After completion the Switch is back.
      expect(find.byType(Switch), findsOneWidget);
    });
  });
}
