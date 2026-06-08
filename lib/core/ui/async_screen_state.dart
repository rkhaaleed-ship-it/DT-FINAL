import 'package:flutter/material.dart';

/// Standard loading / error / empty / retry wrapper for clinical screens.
class AsyncScreenState<T> extends StatelessWidget {
  const AsyncScreenState({
    super.key,
    required this.loading,
    this.error,
    this.isEmpty = false,
    required this.onRetry,
    required this.builder,
    this.loadingBuilder,
    this.emptyMessage = 'No data available.',
  });

  final bool loading;
  final String? error;
  final bool isEmpty;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context) builder;
  final Widget Function(BuildContext context)? loadingBuilder;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return loadingBuilder?.call(context) ??
          const Center(child: CircularProgressIndicator());
    }
    if (error != null && error!.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 40, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 12),
              Text(error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (isEmpty) {
      return Center(
        child: Text(emptyMessage, textAlign: TextAlign.center),
      );
    }
    return builder(context);
  }
}
