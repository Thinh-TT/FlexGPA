import 'package:flexgpa/core/theme/app_typography.dart';
import 'package:flexgpa/core/widgets/screen_help_sheet.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
import 'package:material_ui/material_ui.dart';

/// Unified single-line screen header shared across tabs:
/// `[leading? + Newsreader serif title]` on the left, `[trailingAction? + Theme icon + (?) Help]` on the right.
class CompactScreenHeader extends StatelessWidget {
  const CompactScreenHeader({
    super.key,
    required this.title,
    required this.helpTopic,
    this.leading,
    this.trailingAction,
    this.titleColor,
  });

  final String title;
  final HelpTopic helpTopic;
  final Widget? leading;
  final Widget? trailingAction;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: AppTypography.headlineMd.copyWith(
              fontWeight: FontWeight.w600,
              color: titleColor ?? scheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailingAction != null) ...[
          const SizedBox(width: 8),
          trailingAction!,
        ],
        const SizedBox(width: 6),
        const ThemeTogglePill(compact: true),
        const SizedBox(width: 6),
        ScreenHelpButton(topic: helpTopic),
      ],
    );
  }
}
