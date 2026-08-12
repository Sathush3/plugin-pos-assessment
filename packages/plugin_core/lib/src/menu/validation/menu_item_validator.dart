import 'package:plugin_core/src/menu/models/menu_item_input.dart';

/// Structured validation results for a [MenuItemInput]. This type has no
/// Firebase or presentation dependencies.
class MenuItemValidation {
  const MenuItemValidation({
    this.nameError,
    this.priceError,
    this.categoryError,
    this.imageUrlError,
  });

  /// A trimmed, non-empty error message per field, or `null` when valid.
  final String? nameError;
  final String? priceError;
  final String? categoryError;
  final String? imageUrlError;

  bool get isValid =>
      nameError == null &&
      priceError == null &&
      categoryError == null &&
      imageUrlError == null;
}

/// Validates a [MenuItemInput] for create/update operations.
class MenuItemValidator {
  const MenuItemValidator();

  MenuItemValidation validate(MenuItemInput input) {
    return MenuItemValidation(
      nameError: _validateName(input.name),
      priceError: _validatePrice(input.priceCents),
      categoryError: _validateCategory(input.category),
      imageUrlError: _validateImageUrl(input.imageUrl),
    );
  }

  String? _validateName(String name) {
    if (name.trim().isEmpty) {
      return 'Name is required.';
    }
    return null;
  }

  String? _validatePrice(int priceCents) {
    if (priceCents <= 0) {
      return 'Price must be greater than zero.';
    }
    return null;
  }

  String? _validateCategory(String category) {
    if (category.trim().isEmpty) {
      return 'Category is required.';
    }
    return null;
  }

  String? _validateImageUrl(String? imageUrl) {
    final url = imageUrl?.trim();
    if (url == null || url.isEmpty) {
      return null;
    }
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !uri.isAbsolute ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return 'Image URL must be an absolute http or https URL.';
    }
    const imageExtensions = ['.jpg', '.jpeg', '.png', '.webp', '.gif'];
    final path = uri.path.toLowerCase();
    if (!imageExtensions.any(path.endsWith)) {
      return 'Use a direct image URL ending in jpg, jpeg, png, webp, or gif.';
    }
    return null;
  }
}
