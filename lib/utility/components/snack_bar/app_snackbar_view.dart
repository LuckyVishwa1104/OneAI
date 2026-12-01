import 'dart:async';
import 'package:flutter/material.dart';
import 'package:one_ai/model/enums/snackbar_type.dart';
import 'package:one_ai/utility/constants/constant.dart';

class AppSnackbarView extends StatefulWidget {
  final String message;
  final String? title;
  final SnackbarType type;
  final Duration duration;
  final Color? backgroundColor;
  final BorderSide? border;
  final double? borderRadius;
  final TextStyle? textStyle;
  final TextStyle? titleStyle;
  final VoidCallback onClosed;

  const AppSnackbarView({
    super.key,
    required this.message,
    required this.type,
    required this.duration,
    required this.onClosed,
    this.title,
    this.backgroundColor,
    this.border,
    this.borderRadius,
    this.textStyle,
    this.titleStyle,
  });

  @override
  State<AppSnackbarView> createState() => AppSnackbarViewState();
}

class AppSnackbarViewState extends State<AppSnackbarView>
    with SingleTickerProviderStateMixin {
  static const Color _successColor = Color(0xFF22C55E);
  static const Color _errorColor = Color(0xFFEF4444);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
    reverseDuration: const Duration(milliseconds: 200),
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, -0.4),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  Timer? _timer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(widget.duration, dismiss);
  }

  Future<void> dismiss() async {
    if (_closing || !mounted) return;
    _closing = true;
    _timer?.cancel();
    await _controller.reverse();
    widget.onClosed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    late final Color background;
    late final Color borderColor;
    Color iconColor = theme.colorScheme.onSurfaceVariant;
    Color? textColor;
    IconData? icon;

    switch (widget.type) {
      case SnackbarType.success:
        background = _successColor.withValues(alpha: 0.85);
        borderColor = _successColor;
        textColor = AppColors.appWhite;
        iconColor = AppColors.appWhite;
        icon = Icons.check_circle_outline_rounded;
        break;
      case SnackbarType.error:
        background = _errorColor.withValues(alpha: 0.80);
        borderColor = _errorColor;
        textColor = AppColors.appWhite;
        iconColor = AppColors.appWhite;
        icon = Icons.cancel_outlined;
        break;
      case SnackbarType.normal:
        background = theme.colorScheme.surface;
        borderColor = theme.dividerColor;
        icon = Icons.info_outline_rounded;
        break;
    }

    final titleStyle =
        widget.titleStyle ??
        AppTextStyles.heading(context).copyWith(fontSize: 16, color: textColor);
    final messageStyle =
        widget.textStyle ??
        AppTextStyles.subHeading(context).copyWith(color: textColor);

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: FadeTransition(
            opacity: _controller,
            child: SlideTransition(
              position: _slide,
              child: GestureDetector(
                onVerticalDragEnd: (d) {
                  if ((d.primaryVelocity ?? 0) < -150) dismiss();
                },
                onTap: dismiss,
                child: Semantics(
                  liveRegion: true,
                  label: [
                    widget.title,
                    widget.message,
                  ].whereType<String>().join('. '),
                  child: Material(
                    color: widget.backgroundColor ?? background,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        widget.borderRadius ?? AppConstant.lg,
                      ),
                      side:
                          widget.border ??
                          BorderSide(color: borderColor, width: 1.2),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.2),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Icon(icon, color: iconColor, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (widget.title != null) ...[
                                  Text(
                                    widget.title!,
                                    style: titleStyle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  AppSpacing.h4,
                                ],
                                Text(
                                  widget.message,
                                  style: messageStyle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
