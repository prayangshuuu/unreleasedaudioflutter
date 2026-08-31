import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_exception.dart';
import 'error_state.dart';
import 'loading_state.dart';

/// Standard loading/error/data handling for any `AsyncValue<T>`, so every
/// screen renders the same skeleton/error/retry UI instead of reinventing it.
class AsyncValueView<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  /// Optional: return true (and provide [emptyBuilder]) when [data] is an
  /// empty collection, to show an empty-state instead of an empty list.
  final bool Function(T data)? isEmpty;
  final WidgetBuilder? emptyBuilder;

  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
    this.isEmpty,
    this.emptyBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: value.when(
        data: (d) {
          if (isEmpty != null && emptyBuilder != null && isEmpty!(d)) {
            return KeyedSubtree(key: const ValueKey('empty'), child: emptyBuilder!(context));
          }
          return KeyedSubtree(key: const ValueKey('data'), child: data(d));
        },
        loading: () => const KeyedSubtree(key: ValueKey('loading'), child: LoadingState()),
        error: (error, stack) => KeyedSubtree(
          key: const ValueKey('error'),
          child: ErrorState(
            message: error is ApiException ? error.message : 'Something went wrong.',
            onRetry: onRetry,
          ),
        ),
      ),
    );
  }
}
