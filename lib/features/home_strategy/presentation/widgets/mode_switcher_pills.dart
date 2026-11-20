import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Quick 3-scenario horizontal navigation pills matching Tab 1 -> Tab 2 shortcuts.
class ModeSwitcherPills extends StatelessWidget {
  const ModeSwitcherPills({
    super.key,
    required this.weightRatioLabel,
    required this.onTapHotCalc,
    required this.onTapRetake,
  });

  final String? weightRatioLabel;
  final VoidCallback onTapHotCalc;
  final VoidCallback onTapRetake;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    final String hotLabel = weightRatioLabel != null
        ? '⚡ Tính nhanh ($weightRatioLabel)'
        : '⚡ Tính nhanh kỳ này';

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              boxShadow: [
                BoxShadow(
                  color: flex.neonGlowColor,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              '🎯 Chiến lược kỳ tới',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _ActionPill(
            label: hotLabel,
            onTap: onTapHotCalc,
          ),
          const SizedBox(width: 8),
          _ActionPill(
            label: '🔁 Cải thiện (D/D+)',
            onTap: onTapRetake,
          ),
        ],
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: flex.cardSurface,
            borderRadius: BorderRadius.circular(AppConstants.radiusFull),
            border: Border.all(color: flex.cardBorder),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
