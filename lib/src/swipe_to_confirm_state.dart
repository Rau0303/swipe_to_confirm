part of 'swipe_to_confirm.dart';

class _SwipeToConfirmState extends State<SwipeToConfirm>
    with TickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(vsync: this);
  late final AnimationController _shimmer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  SwipeToConfirmStatus _status = SwipeToConfirmStatus.idle;
  double _maxDrag = 0;
  bool _passedThreshold = false;
  bool _showFocus = false;

  FocusNode? _internalFocusNode;
  FocusNode get _focusNode =>
      widget.focusNode ??
      (_internalFocusNode ??= FocusNode(debugLabel: 'SwipeToConfirm'));

  late final Map<Type, Action<Intent>> _actions = {
    ActivateIntent:
        CallbackAction<ActivateIntent>(onInvoke: (_) => _activate()),
    ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
      onInvoke: (_) => _activate(),
    ),
  };

  /// Increases on every confirm or reset, so results of an outdated
  /// [SwipeToConfirm.onConfirm] call are ignored.
  int _generation = 0;

  bool get _enabled => widget.onConfirm != null;

  bool get _isRtl => Directionality.of(context) == TextDirection.rtl;

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(this);
    _syncShimmer();
  }

  @override
  void didUpdateWidget(SwipeToConfirm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(this);
      widget.controller
        ?.._attach(this)
        .._setStatus(_status);
    }
    if (!_enabled && _status == SwipeToConfirmStatus.dragging) {
      _reset();
    }
    _syncShimmer();
  }

  @override
  void dispose() {
    widget.controller?._detach(this);
    _internalFocusNode?.dispose();
    _progress.dispose();
    _shimmer.dispose();
    super.dispose();
  }

  void _setStatus(SwipeToConfirmStatus status) {
    if (_status == status) return;
    setState(() => _status = status);
    widget.controller?._setStatus(status);
    widget.onStatusChanged?.call(status);
    _syncShimmer();
  }

  void _syncShimmer() {
    final shouldRun =
        widget.shimmer && _enabled && _status == SwipeToConfirmStatus.idle;
    if (shouldRun && !_shimmer.isAnimating) {
      _shimmer.repeat();
    } else if (!shouldRun && _shimmer.isAnimating) {
      _shimmer
        ..stop()
        ..value = 0;
    }
  }

  void _haptic(Future<void> Function() feedback) {
    if (widget.enableHaptics) unawaited(feedback());
  }

  // ---------------------------------------------------------------------------
  // Gestures
  // ---------------------------------------------------------------------------

  void _onDragStart(DragStartDetails details) {
    if (!_enabled || _status != SwipeToConfirmStatus.idle) return;
    _progress.stop();
    _passedThreshold = _progress.value >= widget.threshold;
    _setStatus(SwipeToConfirmStatus.dragging);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_status != SwipeToConfirmStatus.dragging || _maxDrag <= 0) return;
    final dx = _isRtl ? -details.delta.dx : details.delta.dx;
    _progress.value = (_progress.value + dx / _maxDrag).clamp(0.0, 1.0);

    final passed = _progress.value >= widget.threshold;
    if (passed != _passedThreshold) {
      _passedThreshold = passed;
      if (passed) _haptic(HapticFeedback.selectionClick);
    }
  }

  void _onDragEnd([DragEndDetails? details]) {
    if (_status != SwipeToConfirmStatus.dragging) return;
    if (_progress.value >= widget.threshold) {
      unawaited(_runConfirm());
    } else {
      _reset();
    }
  }

  void _onTap() {
    if (!widget.tapHint ||
        !_enabled ||
        _status != SwipeToConfirmStatus.idle ||
        _maxDrag <= 0 ||
        _progress.isAnimating) {
      return;
    }
    _haptic(HapticFeedback.selectionClick);
    final nudge = math.min(32, _maxDrag * 0.25) / _maxDrag;
    // An animation that is stopped (by a drag, reset or confirm) never
    // completes, so the way back does not fight it.
    _progress
        .animateTo(
      nudge,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
    )
        .then((_) {
      if (!mounted || _status != SwipeToConfirmStatus.idle) return;
      _progress.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.bounceOut,
      );
    });
  }

  void _activate() {
    if (_status == SwipeToConfirmStatus.idle) unawaited(_runConfirm());
  }

  // ---------------------------------------------------------------------------
  // Confirm flow
  // ---------------------------------------------------------------------------

  Future<void> _runConfirm() async {
    final onConfirm = widget.onConfirm;
    if (onConfirm == null ||
        _status == SwipeToConfirmStatus.loading ||
        _status == SwipeToConfirmStatus.success ||
        _status == SwipeToConfirmStatus.failure) {
      return;
    }

    final generation = ++_generation;
    _setStatus(SwipeToConfirmStatus.loading);
    unawaited(
      _progress.animateTo(
        1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
      ),
    );

    var ok = true;
    try {
      await onConfirm();
    } catch (error, stack) {
      ok = false;
      if (mounted && generation == _generation && widget.onError != null) {
        widget.onError!(error, stack);
      } else {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'swipe_to_confirm',
            context: ErrorDescription('while running SwipeToConfirm.onConfirm'),
          ),
        );
      }
    }

    if (!mounted || generation != _generation) return;

    if (ok) {
      _haptic(HapticFeedback.mediumImpact);
      _setStatus(SwipeToConfirmStatus.success);
      final delay = widget.resetAfterSuccess;
      if (delay == null) return;
      await Future<void>.delayed(delay);
    } else {
      _haptic(HapticFeedback.heavyImpact);
      _setStatus(SwipeToConfirmStatus.failure);
      await Future<void>.delayed(widget.failureDuration);
    }

    if (mounted && generation == _generation) _reset();
  }

  void _reset() {
    _generation++;
    _passedThreshold = false;
    _setStatus(SwipeToConfirmStatus.idle);
    _progress.animateTo(
      0,
      duration: widget.resetDuration,
      curve: Curves.easeOutCubic,
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final style = SwipeToConfirmStyle.resolve(
      context,
      widget: widget,
      status: _status,
      adaptive: widget._adaptive,
    );

    return Semantics(
      container: true,
      button: true,
      enabled: _enabled,
      focusable: _enabled,
      focused: _focusNode.hasFocus,
      label: widget.semanticLabel ?? widget.text,
      onTap: _enabled && _status == SwipeToConfirmStatus.idle
          ? () => unawaited(_runConfirm())
          : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        includeFocusSemantics: false,
        actions: _actions,
        onShowFocusHighlight: (value) => setState(() => _showFocus = value),
        child: GestureDetector(
          onTap: _onTap,
          child: AnimatedOpacity(
            opacity: _enabled ? 1 : 0.5,
            duration: const Duration(milliseconds: 200),
            child: _buildTrack(style),
          ),
        ),
      ),
    );
  }

  Widget _buildTrack(SwipeToConfirmStyle style) {
    final padding = style.thumbPadding;
    final thumbSize = style.thumbSize;

    return SizedBox(
      height: style.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : thumbSize * 5 + padding * 2;
          _maxDrag = math.max(0, width - thumbSize - padding * 2);

          return AnimatedBuilder(
            animation: _progress,
            builder: (context, _) {
              final progress = _progress.value;
              final offset = progress * _maxDrag;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  if (_showFocus)
                    FocusRing(
                      radius: style.trackRadius,
                      color: style.focusColor,
                    ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: style.trackColor,
                        borderRadius: style.trackRadius,
                      ),
                    ),
                  ),
                  // The fill that follows the thumb.
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: offset + thumbSize + padding * 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: style.progressColor,
                        borderRadius: style.trackRadius,
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: padding + thumbSize,
                    end: padding,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Opacity(
                        opacity: (1 - progress * 1.6).clamp(0.0, 1.0),
                        child: SwipeLabel(
                          text: widget.text,
                          style: style.textStyle,
                          shimmer: widget.shimmer ? _shimmer : null,
                          shimmerColor: style.shimmerColor,
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: padding + offset,
                    top: padding,
                    width: thumbSize,
                    height: thumbSize,
                    child: _buildThumb(style, progress),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildThumb(SwipeToConfirmStyle style, double progress) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // The thumb follows the finger from the touch, not from the point
      // where the drag is recognized: otherwise the slop is lost and a
      // swipe to the very end falls short of a high threshold.
      dragStartBehavior: DragStartBehavior.down,
      onHorizontalDragStart: _onDragStart,
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      onHorizontalDragCancel: _onDragEnd,
      child: MouseRegion(
        cursor: !_enabled
            ? SystemMouseCursors.basic
            : _status == SwipeToConfirmStatus.dragging
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab,
        child: widget.thumbBuilder?.call(context, _status, progress) ??
            SwipeThumb(
              status: _status,
              style: style,
              icon: widget.icon,
              loadingIndicator: widget.loadingIndicator,
              successIcon: widget.successIcon,
              failureIcon: widget.failureIcon,
            ),
      ),
    );
  }
}
