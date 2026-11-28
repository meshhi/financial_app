import 'package:material_ui/material_ui.dart';

import '../../../core/domain/transaction_kind.dart';
import '../../../l10n/app_localizations.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'app_card.dart';
import 'app_icon_container.dart';

/// Строка последней операции.
class TransactionListItem extends StatelessWidget {
  const TransactionListItem({
    super.key,
    required this.title,
    required this.icon,
    required this.accentColor,
    this.subtitle,
    this.amount,
    this.amountColor,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;
  final String? amount;
  final Color? amountColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: AppRadii.medium,
      shadows: const [],
      onTap: onTap,
      child: Row(
        children: [
          AppIconContainer(
            icon: icon,
            color: accentColor,
            size: 40,
            iconSize: 20,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                    fontSize: 14,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: colors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              amount ?? l10n.commonEmptyValue,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: AppTypography.amount.copyWith(
                color: amountColor ?? colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Иконка категории с устойчивым выбором цвета и символа.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({
    super.key,
    required this.name,
    required this.kind,
    this.size = 40,
  });

  final String? name;
  final TransactionKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final palette = <Color>[
      colors.blue,
      colors.orange,
      colors.income,
      colors.primary,
      colors.expense,
    ];
    final normalized = (name ?? '').toLowerCase();
    final icon = _iconFor(normalized, kind);
    final color = palette[normalized.hashCode.abs() % palette.length];
    return AppIconContainer(
      icon: icon,
      color: color,
      size: size,
      iconSize: size * 0.5,
    );
  }

  IconData _iconFor(String value, TransactionKind kind) {
    if (value.contains('кафе') ||
        value.contains('ресторан') ||
        value.contains('ед') ||
        value.contains('продукт') ||
        value.contains('cafe') ||
        value.contains('restaurant') ||
        value.contains('food') ||
        value.contains('grocery')) {
      return Icons.restaurant_rounded;
    }
    if (value.contains('такси') ||
        value.contains('транспорт') ||
        value.contains('авто') ||
        value.contains('бензин') ||
        value.contains('taxi') ||
        value.contains('transport') ||
        value.contains('car') ||
        value.contains('auto') ||
        value.contains('gas') ||
        value.contains('fuel')) {
      return Icons.directions_car_rounded;
    }
    if (value.contains('дом') ||
        value.contains('аренд') ||
        value.contains('home') ||
        value.contains('rent')) {
      return Icons.home_rounded;
    }
    if (value.contains('здоров') ||
        value.contains('аптек') ||
        value.contains('врач') ||
        value.contains('health') ||
        value.contains('pharmacy') ||
        value.contains('doctor')) {
      return Icons.medical_services_rounded;
    }
    if (value.contains('одежд') ||
        value.contains('обув') ||
        value.contains('clothes') ||
        value.contains('clothing') ||
        value.contains('shoes')) {
      return Icons.checkroom_rounded;
    }
    if (value.contains('развлеч') ||
        value.contains('кино') ||
        value.contains('entertainment') ||
        value.contains('cinema') ||
        value.contains('movie')) {
      return Icons.movie_rounded;
    }
    if (value.contains('зарплат') ||
        value.contains('доход') ||
        value.contains('salary') ||
        value.contains('income')) {
      return Icons.payments_rounded;
    }
    if (value.contains('связ') ||
        value.contains('интернет') ||
        value.contains('communication') ||
        value.contains('internet')) {
      return Icons.wifi_rounded;
    }
    return switch (kind) {
      TransactionKind.income => Icons.south_west_rounded,
      TransactionKind.expense => Icons.north_east_rounded,
      TransactionKind.transfer => Icons.swap_horiz_rounded,
    };
  }
}
