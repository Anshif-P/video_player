import 'dart:async';

import 'package:flutter/material.dart';

import '../../design/app_colors.dart';

class SlidePillAction extends StatefulWidget {
  const SlidePillAction({
    super.key,
    required this.label,
    required this.onSubmit,
    this.enabled = true,
  });

  final String label;
  final FutureOr<void> Function() onSubmit;
  final bool enabled;

  @override
  State<SlidePillAction> createState() => _SlidePillActionState();
}

class _SlidePillActionState extends State<SlidePillAction> {
  static const double _height = 50;
  static const double _innerPadding = 6;
  static const double _knobSize = 38;

  double _dx = _innerPadding; // left offset of the knob
  bool _submitting = false;

  double _maxX(double width) => width - _knobSize - _innerPadding;

  void _animateTo(double target) {
    setState(() => _dx = target.clamp(_innerPadding, _maxX(_lastWidth)));
  }

  double _lastWidth = 0;

  Future<void> _handleEnd(double width) async {
    if (!mounted) return;
    final max = _maxX(width);
    final progressed = (_dx - _innerPadding) / (max - _innerPadding);
    if (progressed >= 0.88 && widget.enabled && !_submitting) {
      setState(() {
        _dx = max;
        _submitting = true;
      });
      try {
        await widget.onSubmit();
      } finally {
        if (mounted) {
          // Reset after submit completes (regardless of outcome)
          setState(() {
            _dx = _innerPadding;
            _submitting = false;
          });
        }
      }
    } else {
      // Snap back
      setState(() => _dx = _innerPadding);
    }
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.enabled && !_submitting ? AppColors.border : AppColors.borderSoft;
    final textColor = widget.enabled && !_submitting ? Colors.white : AppColors.textSecondary;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        _lastWidth = width;
        final max = _maxX(width);

        return SizedBox(
          height: _height,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Pill border and label
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  shape: StadiumBorder(side: BorderSide(color: borderColor)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(widget.label, style: TextStyle(color: textColor)),
                    ),
                  ),
                ),
              ),
              // Knob
              AnimatedPositioned(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                left: _dx,
                top: (_height - _knobSize) / 2,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    if (!widget.enabled || _submitting) return;
                    final next = _dx + details.delta.dx;
                    setState(() {
                      _dx = next.clamp(_innerPadding, max);
                    });
                  },
                  onHorizontalDragEnd: (_) => _handleEnd(width),
                  onHorizontalDragCancel: () => _handleEnd(width),
                  child: Container(
                    width: _knobSize,
                    height: _knobSize,
                    decoration: const BoxDecoration(
                      color: AppColors.accentRed,
                      shape: BoxShape.circle,
                    ),
                    child: _submitting
                        ? const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              strokeWidth: 2.6,
                            ),
                          )
                        : const Icon(Icons.chevron_right, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

