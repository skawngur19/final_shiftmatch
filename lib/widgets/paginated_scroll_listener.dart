import 'package:flutter/widgets.dart';

class PaginatedScrollListener extends StatefulWidget {
  const PaginatedScrollListener({
    super.key,
    required this.hasMore,
    required this.onLoadMore,
    required this.child,
    this.threshold = 300,
  });

  final bool hasMore;
  final VoidCallback onLoadMore;
  final Widget child;
  final double threshold;

  @override
  State<PaginatedScrollListener> createState() =>
      _PaginatedScrollListenerState();
}

class _PaginatedScrollListenerState extends State<PaginatedScrollListener> {
  bool _scheduled = false;

  bool _handle(ScrollMetrics metrics, int depth) {
    if (depth != 0) return false;
    if (metrics.axis != Axis.vertical) return false;
    if (!widget.hasMore || _scheduled) return false;
    if (metrics.extentAfter > widget.threshold) return false;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted && widget.hasMore) {
        widget.onLoadMore();
      }
    });
    WidgetsBinding.instance.scheduleFrame();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _handle(n.metrics, n.depth),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) => _handle(n.metrics, n.depth),
        child: widget.child,
      ),
    );
  }
}
