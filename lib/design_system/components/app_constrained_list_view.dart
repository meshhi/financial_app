import 'package:material_ui/material_ui.dart';

import '../tokens/app_spacing.dart';

/// Ограничивает ширину списка 760 dp и центрирует его на широких экранах.
class AppConstrainedListView extends StatelessWidget {
  const AppConstrainedListView({
    super.key,
    required this.children,
    this.topPadding = AppSpacing.screen,
    this.bottomPadding = 112,
    this.maxWidth = 760,
  });

  final List<Widget> children;
  final double topPadding;
  final double bottomPadding;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 600
            ? AppSpacing.xxl
            : AppSpacing.screen;
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                horizontal,
                topPadding,
                horizontal,
                bottomPadding,
              ),
              children: children,
            ),
          ),
        );
      },
    );
  }
}
