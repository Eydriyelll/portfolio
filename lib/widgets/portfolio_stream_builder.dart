import 'package:flutter/material.dart';

/// Retains the stream for this widget's lifetime; parent rebuilds do not
/// restart the Firestore listener. StreamBuilder still handles cancellation.
class PortfolioStreamBuilder<T> extends StatefulWidget {
  const PortfolioStreamBuilder({
    super.key,
    required this.streamFactory,
    required this.builder,
    this.initialData,
  });

  final Stream<T> Function() streamFactory;
  final AsyncWidgetBuilder<T> builder;
  final T? initialData;

  @override
  State<PortfolioStreamBuilder<T>> createState() =>
      _PortfolioStreamBuilderState<T>();
}

class _PortfolioStreamBuilderState<T> extends State<PortfolioStreamBuilder<T>> {
  late Stream<T> _stream;

  @override
  void initState() {
    super.initState();
    _stream = widget.streamFactory();
  }

  @override
  void didUpdateWidget(covariant PortfolioStreamBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.streamFactory != widget.streamFactory) {
      _stream = widget.streamFactory();
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<T>(
        stream: _stream,
        initialData: widget.initialData,
        builder: widget.builder,
      );
}
