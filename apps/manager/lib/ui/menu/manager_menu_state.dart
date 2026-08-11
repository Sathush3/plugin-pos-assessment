import 'package:plugin_core/plugin_core.dart';

/// State of the live menu management screen.
sealed class ManagerMenuState {
  const ManagerMenuState();
}

/// The menu stream is loading its first snapshot.
class ManagerMenuLoading extends ManagerMenuState {
  const ManagerMenuLoading();
}

/// A complete menu snapshot (possibly empty) is available.
///
/// [pendingAvailabilityIds] tracks items with an availability toggle in
/// flight; [message] carries one-shot operation feedback.
class ManagerMenuLoaded extends ManagerMenuState {
  const ManagerMenuLoaded({
    required this.items,
    this.pendingAvailabilityIds = const {},
    this.message,
  });

  final List<MenuItem> items;

  /// Item IDs with an availability mutation currently in flight.
  final Set<String> pendingAvailabilityIds;

  /// One-shot success/error feedback, or `null` when idle.
  final String? message;

  bool get isEmpty => items.isEmpty;

  ManagerMenuLoaded copyWith({
    List<MenuItem>? items,
    Set<String>? pendingAvailabilityIds,
    String? message,
    bool clearMessage = false,
  }) {
    return ManagerMenuLoaded(
      items: items ?? this.items,
      pendingAvailabilityIds:
          pendingAvailabilityIds ?? this.pendingAvailabilityIds,
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}

/// The menu stream failed with a safe, user-facing message.
class ManagerMenuFailure extends ManagerMenuState {
  const ManagerMenuFailure(this.message);

  final String message;
}
