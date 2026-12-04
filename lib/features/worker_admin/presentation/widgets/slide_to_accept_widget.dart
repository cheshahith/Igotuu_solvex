import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// High-polish glassmorphic "Slide to Accept" slider button.
/// The worker drags the glowing thumb from left to right to confirm action.
class SlideToAcceptWidget extends StatefulWidget {
  final String label;
  final String completedLabel;
  final VoidCallback onSlideComplete;
  final Color activeColor;
  final Color trackColor;
  final IconData thumbIcon;
  final double height;

  const SlideToAcceptWidget({
    super.key,
    this.label = 'Slide to Accept Work',
    this.completedLabel = 'Accepted!',
    required this.onSlideComplete,
    this.activeColor = AppColors.sageDark,
    this.trackColor = const Color(0x353F5A3E),
    this.thumbIcon = Icons.arrow_forward_rounded,
    this.height = 56.0,
  });

  @override
  State<SlideToAcceptWidget> createState() => _SlideToAcceptWidgetState();
}

class _SlideToAcceptWidgetState extends State<SlideToAcceptWidget>
    with SingleTickerProviderStateMixin {
  double _dragPosition = 0.0;
  bool _isCompleted = false;

  late final AnimationController _resetController;
  Animation<double>? _resetAnimation;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details, double maxDrag) {
    if (_isCompleted) return;
    setState(() {
      _dragPosition = (_dragPosition + details.delta.dx).clamp(0.0, maxDrag);
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details, double maxDrag) {
    if (_isCompleted) return;

    // Threshold is 80% of track
    if (_dragPosition >= maxDrag * 0.80) {
      // Trigger completion
      setState(() {
        _dragPosition = maxDrag;
        _isCompleted = true;
      });
      HapticFeedback.mediumImpact();
      widget.onSlideComplete();
    } else {
      // Snap back to 0 smoothly
      _resetAnimation = Tween<double>(
        begin: _dragPosition,
        end: 0.0,
      ).animate(CurvedAnimation(
        parent: _resetController,
        curve: Curves.easeOutCubic,
      ))..addListener(() {
          setState(() {
            _dragPosition = _resetAnimation!.value;
          });
        });
      _resetController.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final thumbSize = widget.height - 8;
        final maxDrag = totalWidth - thumbSize - 8;
        final progress = maxDrag > 0 ? (_dragPosition / maxDrag).clamp(0.0, 1.0) : 0.0;

        return Container(
          height: widget.height,
          width: totalWidth,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(widget.height / 2),
            border: Border.all(
              color: widget.activeColor.withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.activeColor.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // 1. Fill highlight expanding behind the thumb
              Container(
                width: _dragPosition + thumbSize + 4,
                height: widget.height,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      widget.activeColor.withValues(alpha: 0.18 + (progress * 0.35)),
                      widget.activeColor.withValues(alpha: 0.28 + (progress * 0.50)),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(widget.height / 2),
                ),
              ),

              // 2. Center Text Label (Fades out as thumb slides over)
              Center(
                child: Opacity(
                  opacity: (1.0 - (progress * 1.4)).clamp(0.0, 1.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _isCompleted ? widget.completedLabel : widget.label,
                        style: AppTypography.headingSmall(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: widget.activeColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: widget.activeColor.withValues(alpha: 0.7),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: widget.activeColor.withValues(alpha: 0.4),
                      ),
                    ],
                  ),
                ),
              ),

              // 3. Draggable Glowing Thumb
              Positioned(
                left: 4 + _dragPosition,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) =>
                      _onHorizontalDragUpdate(details, maxDrag),
                  onHorizontalDragEnd: (details) =>
                      _onHorizontalDragEnd(details, maxDrag),
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          widget.activeColor,
                          Color.lerp(widget.activeColor, Colors.black, 0.2)!,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.activeColor.withValues(alpha: 0.45),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: AnimatedRotation(
                        duration: const Duration(milliseconds: 200),
                        turns: progress * 0.25,
                        child: Icon(
                          _isCompleted ? Icons.check_rounded : widget.thumbIcon,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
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
