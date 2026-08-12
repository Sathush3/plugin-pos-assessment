import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:manager/ui/menu/menu_editor_state.dart';
import 'package:plugin_core/plugin_core.dart';

/// Drives the shared create/edit item form: validates via plugin_core,
/// submits through the repository, and reports success/failure. Successful
/// create/update/delete navigate back to the menu list (handled by the page).
class MenuEditorCubit extends Cubit<MenuEditorState> {
  MenuEditorCubit(MenuRepository repository)
    : _repository = repository,
      super(const MenuEditorIdle());

  final MenuRepository _repository;
  bool _submitting = false;

  /// Validates raw form values and surfaces field-level errors without
  /// touching the repository. [priceCents] is the parsed price, or `null`
  /// when the price text is invalid.
  void validate(MenuItemInput input, int? priceCents) {
    final validation = const MenuItemValidator().validate(input);
    emit(
      MenuEditorIdle(
        fieldErrors: MenuEditorFieldErrors(
          name: validation.nameError,
          price: priceCents == null
              ? 'Enter a valid price (e.g. 12.50).'
              : validation.priceError,
          category: validation.categoryError,
          imageUrl: validation.imageUrlError,
        ),
      ),
    );
  }

  /// Creates a new item from validated form values.
  Future<bool> create(MenuItemInput input) async {
    if (_submitting) {
      return false;
    }
    _submitting = true;
    emit(const MenuEditorSubmitting());
    try {
      await _repository.createMenuItem(input);
      _submitting = false;
      emit(const MenuEditorIdle());
      return true;
    } on MenuRepositoryException catch (error) {
      _submitting = false;
      emit(
        MenuEditorFailure(_failureMessage(error, 'save')),
      );
      return false;
    }
  }

  /// Updates the item being edited.
  Future<bool> update(String id, MenuItemInput input) async {
    if (_submitting) {
      return false;
    }
    _submitting = true;
    emit(const MenuEditorSubmitting());
    try {
      await _repository.updateMenuItem(id: id, input: input);
      _submitting = false;
      emit(const MenuEditorIdle());
      return true;
    } on MenuRepositoryException catch (error) {
      _submitting = false;
      emit(
        MenuEditorFailure(_failureMessage(error, 'save')),
      );
      return false;
    }
  }

  /// Deletes the item being edited (only after confirmation).
  Future<bool> delete(String id) async {
    if (_submitting) {
      return false;
    }
    _submitting = true;
    emit(const MenuEditorSubmitting());
    try {
      await _repository.deleteMenuItem(id);
      _submitting = false;
      emit(const MenuEditorIdle());
      return true;
    } on MenuRepositoryException catch (error) {
      _submitting = false;
      emit(
        MenuEditorFailure(_failureMessage(error, 'delete')),
      );
      return false;
    }
  }

  String _failureMessage(MenuRepositoryException error, String operation) {
    if (error.reason == MenuFailureReason.permissionDenied) {
      return error.message;
    }
    return 'Could not $operation this item. Please try again.';
  }
}
