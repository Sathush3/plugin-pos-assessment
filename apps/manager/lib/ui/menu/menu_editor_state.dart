import 'dart:typed_data';

/// Field-level validation errors for the item editor form.
class MenuEditorFieldErrors {
  const MenuEditorFieldErrors({
    this.name,
    this.price,
    this.category,
    this.imageUrl,
  });

  final String? name;
  final String? price;
  final String? category;
  final String? imageUrl;

  bool get hasErrors =>
      name != null || price != null || category != null || imageUrl != null;

  MenuEditorFieldErrors copyWith({
    String? name,
    String? price,
    String? category,
    String? imageUrl,
  }) {
    return MenuEditorFieldErrors(
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

/// State of the create/edit item form.
sealed class MenuEditorState {
  const MenuEditorState({this.selectedImageBytes, this.imageError});

  final Uint8List? selectedImageBytes;
  final String? imageError;
}

/// The form is ready for input.
class MenuEditorIdle extends MenuEditorState {
  const MenuEditorIdle({
    this.fieldErrors = const MenuEditorFieldErrors(),
    super.selectedImageBytes,
    super.imageError,
  });

  final MenuEditorFieldErrors fieldErrors;
}

/// A save or delete operation is in flight.
class MenuEditorSubmitting extends MenuEditorState {
  const MenuEditorSubmitting({super.selectedImageBytes});
}

/// A selected image is being converted and compressed.
class MenuEditorImageProcessing extends MenuEditorState {
  const MenuEditorImageProcessing({super.selectedImageBytes});
}

/// The last operation failed with a safe, user-facing message; the form keeps
/// its input for retry.
class MenuEditorFailure extends MenuEditorState {
  const MenuEditorFailure(
    this.message, {
    super.selectedImageBytes,
    super.imageError,
  });

  final String message;
}
