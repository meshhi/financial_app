import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';

class AppDivider extends StatelessWidget {
  const AppDivider({
    super.key,
    this.indent = 0,
    this.endIndent = 0,
    this.height = 1,
    this.color,
  });

  final double indent;
  final double endIndent;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height,
      thickness: 1,
      indent: indent,
      endIndent: endIndent,
      color: color ?? context.appColors.divider,
    );
  }
}
