import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:manager/ui/menu/manager_menu_state.dart';
import 'package:plugin_core/plugin_core.dart';

/// Subscribes to the live menu stream for the management screen and owns
/// availability toggles. The live Firestore stream remains the source of
/// truth; no optimistic state is kept.
class ManagerMenuCubit extends Cubit<ManagerMenuState> {
  ManagerMenuCubit(MenuRepository repository)
    : _repository = repository,
      super(const ManagerMenuLoading()) {
    _subscribe();
  }

  final MenuRepository _repository;
  StreamSubscription<List<MenuItem>>? _subscription;
  bool _disposed = false;
  bool _subscribing = false;

  void _subscribe() {
    if (_disposed || _subscribing) {
      return;
    }
    _subscribing = true;
    emit(const ManagerMenuLoading());
    // The subscription is owned by this cubit and cancelled in
    // _cancelSubscription (retry and close).
    // ignore: cancel_subscriptions
    final subscription = _repository.watchMenu().listen(
      (items) {
        if (_disposed) {
          return;
        }
        _subscribing = false;
        final current = state;
        if (current is ManagerMenuLoaded) {
          emit(current.copyWith(items: items));
        } else {
          emit(ManagerMenuLoaded(items: items));
        }
      },
      onError: (Object error) {
        if (_disposed) {
          return;
        }
        _subscribing = false;
        emit(const ManagerMenuFailure('Unable to load the menu.'));
      },
      cancelOnError: true,
    );
    _subscription = subscription;
  }

  /// Resubscribes after a stream failure.
  Future<void> retry() async {
    if (_disposed || _subscribing) {
      return;
    }
    await _cancelSubscription();
    if (_disposed) {
      return;
    }
    _subscribe();
  }

  /// Toggles availability for [itemId]. Requests for an already-pending ID are
  /// ignored; the pending set is updated on success or failure.
  Future<void> toggleAvailability(String itemId) async {
    final current = state;
    if (current is! ManagerMenuLoaded) {
      return;
    }
    if (current.pendingAvailabilityIds.contains(itemId)) {
      return;
    }
    final item = current.items
        .where((candidate) => candidate.id == itemId)
        .firstOrNull;
    if (item == null) {
      return;
    }

    final nextAvailable = !item.isAvailable;
    emit(
      current.copyWith(
        pendingAvailabilityIds: {...current.pendingAvailabilityIds, itemId},
      ),
    );
    try {
      await _repository.setAvailability(
        id: itemId,
        isAvailable: nextAvailable,
      );
      if (_disposed) {
        return;
      }
      final latest = state;
      if (latest is ManagerMenuLoaded) {
        emit(
          latest.copyWith(
            pendingAvailabilityIds: {...latest.pendingAvailabilityIds}
              ..remove(itemId),
            message: nextAvailable
                ? '${item.name} marked available.'
                : '${item.name} marked sold out.',
          ),
        );
      }
    } on MenuRepositoryException catch (error) {
      if (_disposed) {
        return;
      }
      final latest = state;
      if (latest is ManagerMenuLoaded) {
        emit(
          latest.copyWith(
            pendingAvailabilityIds: {...latest.pendingAvailabilityIds}
              ..remove(itemId),
            message: error.reason == MenuFailureReason.permissionDenied
                ? error.message
                : 'Could not update this item. Please try again.',
          ),
        );
      }
    }
  }

  /// Clears the one-shot feedback message after it has been shown.
  void clearFeedback() {
    final current = state;
    if (current is ManagerMenuLoaded && current.message != null) {
      emit(current.copyWith(clearMessage: true));
    }
  }

  Future<void> _cancelSubscription() async {
    final subscription = _subscription;
    _subscription = null;
    if (subscription != null) {
      await subscription.cancel();
    }
  }

  @override
  Future<void> close() async {
    _disposed = true;
    await _cancelSubscription();
    await super.close();
  }
}
