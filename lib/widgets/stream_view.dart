import 'package:flutter/material.dart';

import '../utils/error_text.dart';

/// Shows live data with its loading and error states.
///
/// The stream is opened once and kept across rebuilds. Give the widget a [ValueKey]
/// made from the query's inputs so that it starts again when they change.
class StreamView<T> extends StatefulWidget {
  const StreamView({
    super.key,
    required this.open,
    required this.builder,
    this.loading = const Center(child: CircularProgressIndicator()),
    this.onError,
  });

  final Stream<T> Function() open;
  final Widget Function(BuildContext context, T data) builder;
  final Widget loading;

  /// Replaces the full message with a retry button, for small widgets such as counters.
  final Widget? onError;

  @override
  State<StreamView<T>> createState() => _StreamViewState<T>();
}

class _StreamViewState<T> extends State<StreamView<T>> {
  late Stream<T> _stream = widget.open();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return widget.onError ??
              ErrorNotice(
                error: snapshot.error!,
                onRetry: () => setState(() => _stream = widget.open()),
              );
        }
        if (snapshot.connectionState == ConnectionState.waiting) return widget.loading;
        return widget.builder(context, snapshot.data as T);
      },
    );
  }
}

class ErrorNotice extends StatelessWidget {
  const ErrorNotice({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorText(error), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
