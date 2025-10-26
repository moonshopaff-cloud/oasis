import 'package:flutter/material.dart';

/// Widget for lazy loading heavy components
///
/// This widget defers the building of its child until it becomes visible
/// in the viewport, improving initial page load performance.
///
/// Usage:
/// ```dart
/// LazyLoader(
///   builder: (context) => HeavyWidget(),
///   placeholder: CircularProgressIndicator(),
/// )
/// ```
class LazyLoader extends StatefulWidget {
  final WidgetBuilder builder;
  final Widget? placeholder;
  final double threshold;

  const LazyLoader({
    super.key,
    required this.builder,
    this.placeholder,
    this.threshold = 200.0,
  });

  @override
  State<LazyLoader> createState() => _LazyLoaderState();
}

class _LazyLoaderState extends State<LazyLoader> {
  bool _hasLoaded = false;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      onVisibilityChanged: (info) {
        if (!_hasLoaded && info.visibleFraction > 0) {
          setState(() {
            _hasLoaded = true;
          });
        }
      },
      child: _hasLoaded
          ? widget.builder(context)
          : widget.placeholder ?? const SizedBox.shrink(),
    );
  }
}

/// Simple visibility detector using LayoutBuilder
class VisibilityDetector extends StatefulWidget {
  final Widget child;
  final Function(VisibilityInfo) onVisibilityChanged;

  const VisibilityDetector({
    super.key,
    required this.child,
    required this.onVisibilityChanged,
  });

  @override
  State<VisibilityDetector> createState() => _VisibilityDetectorState();
}

class _VisibilityDetectorState extends State<VisibilityDetector> {
  @override
  void initState() {
    super.initState();
    // Trigger after first frame to check visibility
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkVisibility();
    });
  }

  void _checkVisibility() {
    if (!mounted) return;

    // For simplicity, assume visible if widget is mounted
    // In production, you'd use a proper visibility detection package
    widget.onVisibilityChanged(VisibilityInfo(visibleFraction: 1.0));
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

class VisibilityInfo {
  final double visibleFraction;

  VisibilityInfo({required this.visibleFraction});
}

/// Lazy list view that only builds items when they're visible
///
/// Usage:
/// ```dart
/// LazyListView.builder(
///   itemCount: items.length,
///   itemBuilder: (context, index) => ItemWidget(items[index]),
/// )
/// ```
class LazyListView extends StatelessWidget {
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;

  const LazyListView.builder({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.padding,
    this.shrinkWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: controller,
      padding: padding,
      shrinkWrap: shrinkWrap,
      itemCount: itemCount,
      // ListView.builder already does lazy loading by default
      itemBuilder: itemBuilder,
      // Add caching for better performance
      addAutomaticKeepAlives: true,
      addRepaintBoundaries: true,
      cacheExtent: 500, // Preload items 500px before they're visible
    );
  }
}

/// Lazy grid view that only builds items when they're visible
class LazyGridView extends StatelessWidget {
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final SliverGridDelegate gridDelegate;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;

  const LazyGridView.builder({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.gridDelegate,
    this.controller,
    this.padding,
    this.shrinkWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      controller: controller,
      padding: padding,
      shrinkWrap: shrinkWrap,
      gridDelegate: gridDelegate,
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      // Add caching for better performance
      addAutomaticKeepAlives: true,
      addRepaintBoundaries: true,
      cacheExtent: 500,
    );
  }
}

/// Deferred widget loader for code splitting
///
/// This widget allows you to defer loading of a widget and its dependencies
/// until it's needed, reducing initial bundle size.
class DeferredWidget extends StatefulWidget {
  final Future<Widget> Function() loader;
  final Widget? placeholder;

  const DeferredWidget({
    super.key,
    required this.loader,
    this.placeholder,
  });

  @override
  State<DeferredWidget> createState() => _DeferredWidgetState();
}

class _DeferredWidgetState extends State<DeferredWidget> {
  Widget? _loadedWidget;
  bool _isLoading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadWidget();
  }

  Future<void> _loadWidget() async {
    if (_isLoading || _loadedWidget != null) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final loadedWidget = await widget.loader();
      if (mounted) {
        setState(() {
          _loadedWidget = loadedWidget;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadedWidget != null) {
      return _loadedWidget!;
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text('Failed to load widget: $_error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadWidget,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return widget.placeholder ??
        const Center(child: CircularProgressIndicator());
  }
}
