import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';

/// Статичный skeleton-блок. Повторяет геометрию реального контента.
///
/// Анимация мерцания намеренно не используется: она отвлекает и расходует
/// батарею. Геометрия и контраст достаточны, чтобы показать загрузку.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key,
    this.width,
    this.height = 14,
    this.radius = 8,
    this.shape = BoxShape.rectangle,
    this.color,
  });

  final double? width;
  final double height;
  final double radius;
  final BoxShape shape;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? colors.surfaceMuted,
        shape: shape,
        borderRadius: shape == BoxShape.circle
            ? null
            : BorderRadius.circular(radius),
      ),
    );
  }
}

class AppSkeletonLine extends StatelessWidget {
  const AppSkeletonLine({
    super.key,
    this.width,
    this.height = 12,
    this.radius = 6,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(width: width, height: height, radius: radius);
  }
}
