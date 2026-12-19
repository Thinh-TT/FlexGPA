import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Matte editorial CTA button (Ink Navy by default, or Terracotta via [useActionAccent]).
class PrimaryGradientButton extends StatefulWidget {
  const PrimaryGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.gradient,
    this.useActionAccent = false,
    this.isLoading = false,
    this.expand = true,
    this.minHeight = 46,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final Gradient? gradient;
  final bool useActionAccent;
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
    final Color fillColor = widget.useActionAccent
        ? flex.actionColor
        : scheme.primary;
    final Color activeForeground = widget.gradient != null
        ? Colors.white
        : (widget.useActionAccent ? flex.onActionColor : scheme.onPrimary);
    final Color foregroundColor = _isEnabled
        ? activeForeground
        : scheme.onSurfaceVariant;
    final BorderRadius buttonRadius = BorderRadius.circular(
      AppConstants.radiusDefault,
    );

    final Widget content = AnimatedScale(
      scale: _isPressed ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Opacity(
        opacity: _isEnabled ? 1.0 : 0.48,
        child: Container(
          constraints: BoxConstraints(minHeight: widget.minHeight),
          width: widget.expand ? double.infinity : null,
          decoration: BoxDecoration(
            gradient: _isEnabled ? widget.gradient : null,
            color: _isEnabled
                ? (widget.gradient == null ? fillColor : null)
                : scheme.surfaceContainerHighest,
            borderRadius: buttonRadius,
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
              borderRadius: buttonRadius,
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
