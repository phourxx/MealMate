import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../meals/app_error.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final appError = error is AppError
        ? error as AppError
        : const AppError(AppErrorKind.server);
    final icon = appError.kind == AppErrorKind.noConnection
        ? Icons.wifi_off
        : Icons.error_outline;
    return _CenteredMessage(
      icon: icon,
      message: appError.message,
      action: FilledButton(onPressed: onRetry, child: const Text('Retry')),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.message,
    this.icon = Icons.search_off,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      _CenteredMessage(icon: icon, message: message);
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

extension AsyncValueView<T> on AsyncValue<T> {
  /// Like [AsyncValue.when], but shows [loading] whenever new data is on its
  /// way (first load, retry after an error, or a changed search or category).
  /// Only a pull-to-refresh keeps showing the current data.
  Widget view({
    required Widget loading,
    required Widget Function(Object error) error,
    required Widget Function(T data) data,
  }) {
    if (isLoading && (hasError || !hasValue || isReloading)) return loading;
    if (hasError) return error(this.error!);
    return data(requireValue);
  }
}
