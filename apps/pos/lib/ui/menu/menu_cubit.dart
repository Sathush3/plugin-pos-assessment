import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plugin_core/plugin_core.dart';

/// State of the live menu stream in the POS.
sealed class MenuState {
  const MenuState();
}

/// The initial state before the first stream event arrives.
class MenuInitial extends MenuState {
  const MenuInitial();
}

/// The menu stream is loading its first snapshot.
class MenuLoading extends MenuState {
  const MenuLoading();
}

/// A complete menu snapshot (possibly empty) is available.
class MenuLoaded extends MenuState {
  const MenuLoaded(this.items);

  final List<MenuItem> items;

  bool get isEmpty => items.isEmpty;
}

/// The menu stream failed. [message] is a safe, user-facing description and
/// never contains Firebase SDK exception text.
class MenuFailure extends MenuState {
  const MenuFailure(this.message);

  final String message;
}

/// Subscribes to [MenuRepository.watchMenu] and exposes loading, loaded
/// (including empty), and safe failure states.
///
/// The repository is provided by the composition root; this cubit never
/// touches Firestore directly. The stream subscription is owned here and
/// cancelled in [close].
class MenuCubit extends Cubit<MenuState> {
  MenuCubit(MenuRepository repository)
    : _repository = repository,
      super(const MenuInitial()) {
    _subscribe();
  }

  final MenuRepository _repository;
  StreamSubscription<List<MenuItem>>? _subscription;
  bool _disposed = false;

  /// Whether a (re)subscription is already in flight, to avoid duplicates.
  bool _subscribing = false;

  void _subscribe() {
    if (_disposed || _subscribing) {
      return;
    }
    _subscribing = true;
    emit(const MenuLoading());
    // The subscription is owned by this cubit for its whole lifetime and is
    // cancelled in _cancelSubscription (called by retry and close).
    // ignore: cancel_subscriptions
    final subscription = _repository.watchMenu().listen(
      (items) {
        if (_disposed) {
          return;
        }
        _subscribing = false;
        emit(MenuLoaded(items));
      },
      onError: (Object error) {
        if (_disposed) {
          return;
        }
        _subscribing = false;
        emit(const MenuFailure('Unable to load the menu. Please try again.'));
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
