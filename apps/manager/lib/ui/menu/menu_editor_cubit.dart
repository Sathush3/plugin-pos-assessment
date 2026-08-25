import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:manager/services/menu_image_picker.dart';
import 'package:manager/services/menu_image_processor.dart';
import 'package:manager/ui/menu/menu_editor_state.dart';
import 'package:plugin_core/plugin_core.dart';

/// Drives the shared create/edit item form: validates via plugin_core,
/// submits through the repository, and reports success/failure. Successful
/// create/update/delete navigate back to the menu list (handled by the page).
class MenuEditorCubit extends Cubit<MenuEditorState> {
  MenuEditorCubit(
    MenuRepository repository, {
    MenuImageProcessor? imageProcessor,
  }) : _repository = repository,
       _imageProcessor =
           imageProcessor ?? const MenuImageProcessor(compressJpegWithFlutter),
       super(const MenuEditorIdle());

  final MenuRepository _repository;
  final MenuImageProcessor _imageProcessor;
  bool _submitting = false;
  bool _processingImage = false;

  /// Validates raw form values and surfaces field-level errors without
  /// touching the repository. [priceCents] is the parsed price, or `null`
  /// when the price text is invalid.
  void validate(MenuItemInput input, int? priceCents) {
    final validation = const MenuItemValidator().validate(input);
    emit(
      MenuEditorIdle(
        selectedImageBytes: state.selectedImageBytes,
        imageError: state.imageError,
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

  Future<void> selectImage(MenuImagePicker picker) async {
    if (_submitting || _processingImage || isClosed) {
      return;
    }
    _processingImage = true;
    final previousBytes = state.selectedImageBytes;
    emit(MenuEditorImageProcessing(selectedImageBytes: previousBytes));
    try {
      final picked = await picker();
      if (isClosed) {
        return;
      }
      if (picked == null) {
        emit(MenuEditorIdle(selectedImageBytes: previousBytes));
        return;
      }
      if (!picked.isSupported) {
        emit(
          MenuEditorIdle(
            selectedImageBytes: previousBytes,
            imageError: 'Choose a JPEG, PNG, HEIC, or HEIF image.',
          ),
        );
        return;
      }

      final processed = await _imageProcessor.process(picked.bytes);
      if (!isClosed) {
        emit(MenuEditorIdle(selectedImageBytes: processed));
      }
    } on MenuImageProcessingException catch (error) {
      if (!isClosed) {
        emit(
          MenuEditorIdle(
            selectedImageBytes: previousBytes,
            imageError: _imageFailureMessage(error.reason),
          ),
        );
      }
    } on Object {
      if (!isClosed) {
        emit(
          MenuEditorIdle(
            selectedImageBytes: previousBytes,
            imageError: 'Could not read this image. Please choose another.',
          ),
        );
      }
    } finally {
      _processingImage = false;
    }
  }

  /// Creates a new item from validated form values.
  Future<bool> create(MenuItemInput input) async {
    if (_submitting) {
      return false;
    }
    _submitting = true;
    final selectedImageBytes = state.selectedImageBytes;
    emit(MenuEditorSubmitting(selectedImageBytes: selectedImageBytes));
    try {
      await _repository.createMenuItem(input);
      _submitting = false;
      emit(MenuEditorIdle(selectedImageBytes: selectedImageBytes));
      return true;
    } on MenuRepositoryException catch (error) {
      _submitting = false;
      emit(
        MenuEditorFailure(
          _failureMessage(error, 'save'),
          selectedImageBytes: selectedImageBytes,
        ),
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
    final selectedImageBytes = state.selectedImageBytes;
    emit(MenuEditorSubmitting(selectedImageBytes: selectedImageBytes));
    try {
      await _repository.updateMenuItem(id: id, input: input);
      _submitting = false;
      emit(MenuEditorIdle(selectedImageBytes: selectedImageBytes));
      return true;
    } on MenuRepositoryException catch (error) {
      _submitting = false;
      emit(
        MenuEditorFailure(
          _failureMessage(error, 'save'),
          selectedImageBytes: selectedImageBytes,
        ),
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
    final selectedImageBytes = state.selectedImageBytes;
    emit(MenuEditorSubmitting(selectedImageBytes: selectedImageBytes));
    try {
      await _repository.deleteMenuItem(id);
      _submitting = false;
      emit(MenuEditorIdle(selectedImageBytes: selectedImageBytes));
      return true;
    } on MenuRepositoryException catch (error) {
      _submitting = false;
      emit(
        MenuEditorFailure(
          _failureMessage(error, 'delete'),
          selectedImageBytes: selectedImageBytes,
        ),
      );
      return false;
    }
  }

  String _imageFailureMessage(MenuImageProcessingFailure reason) {
    return switch (reason) {
      MenuImageProcessingFailure.unsupportedFormat =>
        'Choose a JPEG, PNG, HEIC, or HEIF image.',
      MenuImageProcessingFailure.invalidImage =>
        'This image could not be decoded. Please choose another.',
      MenuImageProcessingFailure.tooLarge =>
        'The compressed image is still larger than 500 KiB.',
      MenuImageProcessingFailure.processingFailed =>
        'Could not process this image. Please choose another.',
    };
  }

  String _failureMessage(MenuRepositoryException error, String operation) {
    if (error.reason == MenuFailureReason.permissionDenied) {
      return error.message;
    }
    return 'Could not $operation this item. Please try again.';
  }
}
