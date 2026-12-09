import 'dart:ui';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class LiquidGlassSegmentedControl<T> extends StatefulWidget {
  final List<T> values;
  final T currentValue;
  final String Function(T value) labelBuilder;
  final ValueChanged<T> onChanged;
  final double borderRadius;
  final Color? thumbBorderColor;

  const LiquidGlassSegmentedControl({
    super.key,
    required this.values,
    required this.currentValue,
    required this.labelBuilder,
    required this.onChanged,
    this.borderRadius = 16,
    this.thumbBorderColor,
  });

  @override
  State<LiquidGlassSegmentedControl<T>> createState() =>
      _LiquidGlassSegmentedControlState<T>();
}

class _LiquidGlassSegmentedControlState<T>
    extends State<LiquidGlassSegmentedControl<T>>
    with SingleTickerProviderStateMixin {
  static const _spring = SpringDescription(
    mass: 1.0,
    stiffness: 420.0,
    damping: 28.0,
  );

  late final AnimationController _controller;
  bool _isDragging = false;
  int _lastHapticIndex = 0;

  double get _maxIndex => (widget.values.length - 1).toDouble();

  int _indexOf(T value) {
    final idx = widget.values.indexOf(value);
    return idx < 0 ? 0 : idx;
  }

  @override
  void initState() {
    super.initState();
    final initial = _indexOf(widget.currentValue);
    _lastHapticIndex = initial;
    _controller = AnimationController.unbounded(
      vsync: this,
      value: initial.toDouble(),
    );
  }

  @override
  void didUpdateWidget(covariant LiquidGlassSegmentedControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentValue != widget.currentValue && !_isDragging) {
      _animateTo(_indexOf(widget.currentValue));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(int targetIndex, {double velocity = 0.0}) {
    final simulation = SpringSimulation(
      _spring,
      _controller.value,
      targetIndex.toDouble(),
      velocity,
    );
    _controller.animateWith(simulation);
  }

  void _selectIndex(int index, {double velocity = 0.0}) {
    final clamped = index.clamp(0, widget.values.length - 1);
    _animateTo(clamped, velocity: velocity);
    final nextValue = widget.values[clamped];
    if (nextValue != widget.currentValue) {
      HapticFeedback.selectionClick();
      widget.onChanged(nextValue);
    }
  }

  void _handleDragStart(DragStartDetails details, double tabWidth) {
    _controller.stop();
    final tapped = (details.localPosition.dx / tabWidth).floor().clamp(
      0,
      widget.values.length - 1,
    );
    // If drag starts outside the active thumb, bring the thumb to the pointer.
    if ((tapped - _controller.value).abs() > 0.6) {
      _controller.value = ((details.localPosition.dx / tabWidth) - 0.5).clamp(
        0.0,
        _maxIndex,
      );
    }
    _lastHapticIndex = _controller.value.round().clamp(
      0,
      widget.values.length - 1,
    );
    setState(() => _isDragging = true);
  }

  void _handleDragUpdate(DragUpdateDetails details, double tabWidth) {
    final next = (_controller.value + details.delta.dx / tabWidth).clamp(
      0.0,
      _maxIndex,
    );
    _controller.value = next;

    final hovered = next.round().clamp(0, widget.values.length - 1);
    if (hovered != _lastHapticIndex) {
      _lastHapticIndex = hovered;
      HapticFeedback.selectionClick();
    }
  }

  void _handleDragEnd(DragEndDetails details, double tabWidth) {
    final velocityPx = details.primaryVelocity ?? 0.0;
    final velocityIndex = velocityPx / tabWidth;

    int target = _controller.value.round();
    if (velocityPx.abs() > 300) {
      target = velocityPx > 0
          ? _controller.value.ceil()
          : _controller.value.floor();
    }
    setState(() => _isDragging = false);
    _selectIndex(target, velocity: velocityIndex.clamp(-8.0, 8.0));
  }

  void _handleDragCancel() {
    setState(() => _isDragging = false);
    _animateTo(_indexOf(widget.currentValue));
  }

  @override
  Widget build(BuildContext context) {
    final innerRadius = (widget.borderRadius - 4).clamp(6.0, double.infinity);

    return MouseRegion(
      cursor: _isDragging
          ? SystemMouseCursors.grabbing
          : SystemMouseCursors.click,
      child: Container(
        width: double.infinity,
        height: 48,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tabWidth = constraints.maxWidth / widget.values.length;

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) {
                final index = (details.localPosition.dx / tabWidth).floor();
                _selectIndex(index);
              },
              onHorizontalDragStart: (d) => _handleDragStart(d, tabWidth),
              onHorizontalDragUpdate: (d) => _handleDragUpdate(d, tabWidth),
              onHorizontalDragEnd: (d) => _handleDragEnd(d, tabWidth),
              onHorizontalDragCancel: _handleDragCancel,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final position = _controller.value.clamp(0.0, _maxIndex);
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: position * tabWidth,
                        top: 0,
                        bottom: 0,
                        width: tabWidth,
                        child: AnimatedScale(
                          scale: _isDragging ? 1.05 : 1.0,
                          duration: const Duration(milliseconds: 160),
                          curve: Curves.easeOutCubic,
                          child: _LiquidGlassThumb(
                            isDragging: _isDragging,
                            borderRadius: innerRadius,
                            borderColor: widget.thumbBorderColor,
                          ),
                        ),
                      ),
                      Row(
                        children: List.generate(widget.values.length, (i) {
                          final proximity = (1.0 - (position - i).abs()).clamp(
                            0.0,
                            1.0,
                          );
                          final color = Color.lerp(
                            const Color(0xFF64748B),
                            const Color(0xFF0F172A),
                            proximity,
                          );
                          return Expanded(
                            child: Center(
                              child: Text(
                                widget.labelBuilder(widget.values[i]),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: proximity > 0.5
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LiquidGlassThumb extends StatelessWidget {
  final bool isDragging;
  final double borderRadius;
  final Color? borderColor;

  const _LiquidGlassThumb({
    required this.isDragging,
    required this.borderRadius,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBorderColor = borderColor != null
        ? borderColor!.withValues(alpha: isDragging ? 0.9 : 0.85)
        : Colors.white.withValues(alpha: isDragging ? 0.95 : 0.85);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDragging ? 0.12 : 0.06),
            blurRadius: isDragging ? 14 : 6,
            offset: Offset(0, isDragging ? 4 : 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: isDragging ? 14 : 8,
            sigmaY: isDragging ? 14 : 8,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: isDragging ? 0.78 : 0.96),
                  Colors.white.withValues(alpha: isDragging ? 0.48 : 0.84),
                ],
              ),
              border: Border.all(
                color: effectiveBorderColor,
                width: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
