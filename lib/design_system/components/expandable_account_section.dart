import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import 'app_section_header.dart';

/// Раскрывающаяся секция счетов с плавной анимацией.
class ExpandableAccountSection extends StatelessWidget {
  const ExpandableAccountSection({
    super.key,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.child,
    this.expandedKey,
  });

  final String title;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;
  final Key? expandedKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      expanded: expanded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(
            title: title,
            onTap: onToggle,
            trailing: AnimatedRotation(
              turns: expanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 22,
                color: colors.textSecondary,
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: expanded
                ? Padding(
                    key: expandedKey,
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: child,
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
