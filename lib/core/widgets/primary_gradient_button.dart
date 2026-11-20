import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Full-rounded gradient CTA button with tactile scale(0.97) press feedback.
class PrimaryGradientButton extends StatefulWidget {
  const PrimaryGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.gradient,
    this.isLoading = false,
    this.expand = true,
    this.minHeight = 48,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final Gradient? gradient;
  final bool isLoading;
  final bool expand;
  final double minHeight;
  final EdgeInsetsGeometry padding;

  @override
  State<PrimaryGradientButton> createState() => _PrimaryGradientButtonState();
}

class _PrimaryGradientButtonState extends State<PrimaryGradientButton> {
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading;

  void _setPressed(bool value) {
    if (!_isEnabled || _isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final FlexThemeExtension flex = context.flexTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Gradient activeGradient = widget.gradient ?? flex.ctaGradient;
    final Color foregroundColor = _isEnabled
        ? Colors.white
        : scheme.onSurfaceVariant;

    final Widget content = AnimatedScale(
      scale: _isPressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Opacity(
        opacity: _isEnabled ? 1.0 : 0.72,
        child: Container(
          constraints: BoxConstraints(minHeight: widget.minHeight),
          width: widget.expand ? double.infinity : null,
          decoration: BoxDecoration(
            gradient: _isEnabled ? activeGradient : null,
            color: _isEnabled ? null : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppConstants.radiusFull),
            boxShadow: _isEnabled
                ? [
                    BoxShadow(
                      color: flex.neonGlowColor,
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _isEnabled
                  ? () {
                      HapticFeedback.lightImpact();
                      widget.onPressed?.call();
                    }
                  : null,
              onTapDown: (_) => _setPressed(true),
              onTapUp: (_) => _setPressed(false),
              onTapCancel: () => _setPressed(false),
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              child: Padding(
                padding: widget.padding,
                child: Row(
                  mainAxisSize: widget.expand
                      ? MainAxisSize.max
                      : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.isLoading) ...[
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            foregroundColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ] else if (widget.leadingIcon != null) ...[
                      Icon(
                        widget.leadingIcon,
                        size: 18,
                        color: foregroundColor,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: foregroundColor,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    if (widget.trailingIcon != null && !widget.isLoading) ...[
                      const SizedBox(width: 8),
                      Icon(
                        widget.trailingIcon,
                        size: 18,
                        color: foregroundColor,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: widget.label,
      child: content,
    );
  }
}
