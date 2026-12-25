// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// flutter_bloc integration: calm loading / error / empty rendering for
// Bloc/Cubit states, a guarded async Cubit base, and a Sukoon-styled
// BlocObserver. Riverpod (sukoon_providers.dart) and Bloc are both
// first-class in sukoon_data — pick per app, they coexist fine.

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_island_feedback.dart';

/// مرحلة حالة غير متزامنة — the phase of an async Bloc/Cubit state.
enum SukoonBlocPhase { initial, loading, success, empty, failure }

/// حالة هادئة جاهزة — a ready-made async state for Cubits/Blocs.
///
/// Use it directly (`Cubit<SukoonBlocState<List<Order>>>`) or map your
/// own state onto [SukoonBlocPhase] with the predicate form of
/// [SukoonBlocBuilder].
@immutable
class SukoonBlocState<T> {
  const SukoonBlocState._(this.phase, {this.data, this.errorMessage});

  const SukoonBlocState.initial() : this._(SukoonBlocPhase.initial);
  const SukoonBlocState.loading({T? data})
    : this._(SukoonBlocPhase.loading, data: data);
  const SukoonBlocState.success(T data)
    : this._(SukoonBlocPhase.success, data: data);
  const SukoonBlocState.empty() : this._(SukoonBlocPhase.empty);
  const SukoonBlocState.failure(String message, {T? data})
    : this._(SukoonBlocPhase.failure, data: data, errorMessage: message);

  final SukoonBlocPhase phase;
  final T? data;

  /// Arabic, user-safe message (never a raw exception string).
  final String? errorMessage;

  bool get isLoading =>
      phase == SukoonBlocPhase.loading || phase == SukoonBlocPhase.initial;
  bool get isEmpty => phase == SukoonBlocPhase.empty;
  bool get isFailure => phase == SukoonBlocPhase.failure;
  bool get hasData => data != null;

  @override
  bool operator ==(Object other) =>
      other is SukoonBlocState<T> &&
      other.phase == phase &&
      other.data == data &&
      other.errorMessage == errorMessage;

  @override
  int get hashCode => Object.hash(phase, data, errorMessage);

  @override
  String toString() => 'SukoonBlocState($phase, data: $data)';
}

/// Cubit أساسي آمن — guarded async Cubit base.
///
/// [run] never throws into the UI: loading → success/empty, and any
/// error becomes a calm Arabic [SukoonBlocState.failure]. Override
/// [errorMessageFor] to map your exceptions.
abstract class SukoonCubit<T> extends Cubit<SukoonBlocState<T>> {
  SukoonCubit() : super(SukoonBlocState<T>.initial());

  /// Map an error to an Arabic user-safe message.
  String errorMessageFor(Object error) => 'حدث خطأ بهدوء، حاول مرة أخرى';

  /// Run [task], emitting loading then success/empty/failure.
  /// [isEmpty] decides the empty phase (default: null / empty Iterable).
  Future<void> run(
    Future<T> Function() task, {
    bool Function(T data)? isEmpty,
    bool keepPreviousData = true,
  }) async {
    if (isClosed) return;
    emit(
      SukoonBlocState<T>.loading(data: keepPreviousData ? state.data : null),
    );
    try {
      final T result = await task();
      if (isClosed) return;
      final bool empty =
          isEmpty?.call(result) ??
          (result is Iterable && result.isEmpty) ||
              (result is Map && result.isEmpty);
      emit(
        empty ? SukoonBlocState<T>.empty() : SukoonBlocState<T>.success(result),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        SukoonBlocState<T>.failure(
          errorMessageFor(error),
          data: keepPreviousData ? state.data : null,
        ),
      );
    }
  }
}

/// بانٍ هادئ لحالات Bloc — calm BlocBuilder with Sukoon defaults.
///
/// Predicate form works with any state type:
///
/// ```dart
/// SukoonBlocBuilder<OrdersCubit, OrdersState>(
///   isLoading: (s) => s.loading,
///   isEmpty: (s) => s.orders.isEmpty,
///   errorOf: (s) => s.error,          // null = no error
///   onRetry: () => context.read<OrdersCubit>().load(),
///   builder: (context, state) => OrdersList(state.orders),
/// )
/// ```
///
/// Defaults: skeleton list while loading, [SukoonEmptyState] when empty,
/// calm error seed + retry on failure. Override any of them.
class SukoonBlocBuilder<B extends StateStreamable<S>, S>
    extends StatelessWidget {
  const SukoonBlocBuilder({
    super.key,
    required this.builder,
    this.isLoading,
    this.isEmpty,
    this.errorOf,
    this.onRetry,
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.emptyTitle = 'لا شيء هنا بعد',
    this.emptyMessage = 'ستظهر العناصر هنا بهدوء عندما تصل',
    this.emptyIcon = Icons.spa_outlined,
    this.retryLabel = 'حاول مرة أخرى',
    this.buildWhen,
    this.bloc,
  });

  final Widget Function(BuildContext context, S state) builder;
  final bool Function(S state)? isLoading;
  final bool Function(S state)? isEmpty;

  /// Return a user-safe message for the error phase, or null.
  final String? Function(S state)? errorOf;
  final VoidCallback? onRetry;
  final Widget Function(BuildContext context, S state)? loadingBuilder;
  final Widget Function(BuildContext context, S state)? emptyBuilder;
  final Widget Function(BuildContext context, S state, String message)?
  errorBuilder;
  final String emptyTitle;
  final String emptyMessage;
  final IconData emptyIcon;
  final String retryLabel;
  final bool Function(S previous, S current)? buildWhen;
  final B? bloc;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<B, S>(
      bloc: bloc,
      buildWhen: buildWhen,
      builder: (BuildContext context, S state) {
        final String? error = errorOf?.call(state);
        if (error != null) {
          return errorBuilder?.call(context, state, error) ??
              SukoonEmptyState(
                title: 'تعذّر التحميل بهدوء',
                message: error,
                icon: Icons.cloud_off_rounded,
                actionLabel: onRetry == null ? null : retryLabel,
                onAction: onRetry,
              );
        }
        if (isLoading?.call(state) ?? false) {
          return loadingBuilder?.call(context, state) ??
              const SukoonSkeletonList(count: 4);
        }
        if (isEmpty?.call(state) ?? false) {
          return emptyBuilder?.call(context, state) ??
              SukoonEmptyState(
                title: emptyTitle,
                message: emptyMessage,
                icon: emptyIcon,
                actionLabel: onRetry == null ? null : retryLabel,
                onAction: onRetry,
              );
        }
        return builder(context, state);
      },
    );
  }
}

/// اختصار لحالة [SukoonBlocState] — typed shortcut for [SukoonCubit]s.
class SukoonAsyncBlocBuilder<B extends StateStreamable<SukoonBlocState<T>>, T>
    extends StatelessWidget {
  const SukoonAsyncBlocBuilder({
    super.key,
    required this.builder,
    this.onRetry,
    this.emptyTitle = 'لا شيء هنا بعد',
    this.emptyMessage = 'ستظهر العناصر هنا بهدوء عندما تصل',
    this.bloc,
  });

  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback? onRetry;
  final String emptyTitle;
  final String emptyMessage;
  final B? bloc;

  @override
  Widget build(BuildContext context) {
    return SukoonBlocBuilder<B, SukoonBlocState<T>>(
      bloc: bloc,
      isLoading: (SukoonBlocState<T> s) => s.isLoading && !s.hasData,
      isEmpty: (SukoonBlocState<T> s) => s.isEmpty,
      errorOf: (SukoonBlocState<T> s) => s.isFailure ? s.errorMessage : null,
      onRetry: onRetry,
      emptyTitle: emptyTitle,
      emptyMessage: emptyMessage,
      builder: (BuildContext context, SukoonBlocState<T> state) =>
          builder(context, state.data as T),
    );
  }
}

/// مستمع أخطاء للجزيرة — shows Bloc failures on the Sukoon Island.
///
/// Wrap a screen: errors (per [errorOf]) become a calm Island notice
/// instead of a snackbar. Guarded: no Island host → silent no-op.
class SukoonBlocIslandListener<B extends StateStreamable<S>, S>
    extends StatelessWidget {
  const SukoonBlocIslandListener({
    super.key,
    required this.child,
    required this.errorOf,
    this.bloc,
    this.title = 'حدث خطأ',
  });

  final Widget child;
  final String? Function(S state) errorOf;
  final B? bloc;
  final String title;

  @override
  Widget build(BuildContext context) {
    return BlocListener<B, S>(
      bloc: bloc,
      listenWhen: (S previous, S current) =>
          errorOf(current) != null && errorOf(current) != errorOf(previous),
      listener: (BuildContext context, S state) {
        final String? message = errorOf(state);
        if (message != null) {
          SukoonIslandFeedback.error(
            () => context,
            message,
            title: title,
            category: 'الحالة',
          );
        }
      },
      child: child,
    );
  }
}

/// Sink for [SukoonBlocObserver] lines (defaults to [debugPrint]).
typedef SukoonBlocLogSink = void Function(String line);

/// مراقب Bloc بأسلوب سكون — Sukoon-styled [BlocObserver] logging.
///
/// ```dart
/// void main() {
///   SukoonBlocObserver.install(); // debug builds only by default
///   runApp(...);
/// }
/// ```
///
/// Lines look like `🌿 [OrdersCubit] event: LoadOrders → success`.
/// Long states are truncated; errors are always logged.
class SukoonBlocObserver extends BlocObserver {
  SukoonBlocObserver({
    this.enabled = kDebugMode,
    this.sink,
    this.maxLength = 160,
  });

  final bool enabled;
  final SukoonBlocLogSink? sink;
  final int maxLength;

  /// Install as the global [Bloc.observer].
  static SukoonBlocObserver install({
    bool enabled = kDebugMode,
    SukoonBlocLogSink? sink,
  }) {
    final SukoonBlocObserver observer = SukoonBlocObserver(
      enabled: enabled,
      sink: sink,
    );
    Bloc.observer = observer;
    return observer;
  }

  void _log(String line) {
    if (!enabled) return;
    final String trimmed = line.length <= maxLength
        ? line
        : '${line.substring(0, maxLength)}…';
    (sink ?? debugPrint)(trimmed);
  }

  String _name(BlocBase<dynamic> bloc) => bloc.runtimeType.toString();

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    _log('🌿 [${_name(bloc)}] created');
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    _log('🌿 [${_name(bloc)}] event: $event');
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    _log('🌿 [${_name(bloc)}] ${transition.event} → ${transition.nextState}');
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    // Blocs already log via onTransition; Cubits log here.
    if (bloc is! Bloc<dynamic, dynamic>) {
      _log('🌿 [${_name(bloc)}] → ${change.nextState}');
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    _log('🌱 [${_name(bloc)}] error: $error');
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    _log('🌿 [${_name(bloc)}] closed');
  }
}
