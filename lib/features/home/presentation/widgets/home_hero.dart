import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/formatters/money_formatter.dart';
import '../../domain/home_money_summary.dart';
import '../../domain/home_period.dart';
import 'hero_background.dart';

class HomeHero extends StatefulWidget {
  const HomeHero({
    super.key,
    required this.summary,
    required this.period,
    required this.now,
    required this.onPeriodSelected,
    required this.onAvatarTap,
    required this.onNotificationsTap,
    required this.onRetry,
  });

  final AsyncValue<HomeMoneySummary> summary;
  final HomePeriod period;
  final DateTime now;
  final ValueChanged<HomePeriod> onPeriodSelected;
  final VoidCallback onAvatarTap;
  final VoidCallback onNotificationsTap;
  final VoidCallback onRetry;

  @override
  State<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends State<HomeHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Offset _parallax = Offset.zero;
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced == _reducedMotion) return;
    _reducedMotion = reduced;
    if (reduced) {
      _controller.stop();
      _controller.value = 0.38;
    } else {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (_reducedMotion) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final size = box.size;
    final next = Offset(
      ((event.localPosition.dx / size.width) - 0.5) * 2,
      ((event.localPosition.dy / size.height) - 0.5) * 2,
    );
    final clamped = Offset(next.dx.clamp(-1.0, 1.0), next.dy.clamp(-1.0, 1.0));
    if ((clamped - _parallax).distance < 0.03) return;
    setState(() => _parallax = clamped);
  }

  void _resetParallax() {
    if (_parallax == Offset.zero) return;
    setState(() => _parallax = Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    final summary = widget.summary;
    final data = summary.value;
    final isLoading = summary.isLoading && !summary.hasValue;
    final error = summary.hasError && !summary.hasValue
        ? l10n.homeBalanceError
        : null;

    final amount = data == null
        ? null
        : formatMinor(
            data.totalBalanceMinor,
            data.currencyCode,
            data.decimalDigits,
            locale: l10n.localeName,
          );

    final delta = data == null ? null : _deltaLabel(data, l10n);
    final warning = data != null && data.hasConversionGaps
        ? l10n.homeUnconvertedWarning(
            data.unconvertedAccountCount + data.unconvertedTransactionCount,
          )
        : null;

    return Listener(
      onPointerMove: _handlePointerMove,
      onPointerUp: (_) => _resetParallax(),
      onPointerCancel: (_) => _resetParallax(),
      child: SizedBox(
        height: 300,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => HeroBackground(
                  progress: _controller.value,
                  parallax: _parallax,
                ),
              ),
            ),
            Positioned.fill(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _Avatar(onTap: widget.onAvatarTap),
                          Expanded(
                            child: Center(
                              child: AppPeriodSelector<HomePeriod>(
                                label: widget.period.label(
                                  widget.now,
                                  locale: l10n.localeName,
                                ),
                                selected: widget.period,
                                onHero: true,
                                options: HomePeriod.values
                                    .map(
                                      (period) => AppPeriodOption(
                                        value: period,
                                        label: period.label(
                                          widget.now,
                                          locale: l10n.localeName,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onSelected: widget.onPeriodSelected,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 44,
                            child: AppIconButton(
                              icon: Icons.notifications_rounded,
                              onPressed: widget.onNotificationsTap,
                              tooltip: l10n.homeNotificationsTooltip,
                              size: 40,
                              iconSize: 20,
                              color: colors.onPrimary,
                              backgroundColor: colors.onPrimary.withValues(
                                alpha: 0.14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      BalanceHeader(
                        label: l10n.homeCurrentBalance,
                        amount: amount,
                        delta: delta,
                        warning: warning,
                        isLoading: isLoading,
                        error: error,
                        onRetry: widget.onRetry,
                        onDark: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _deltaLabel(HomeMoneySummary data, AppLocalizations l10n) {
    final net = data.netFlowMinor;
    final sign = net.isNegative
        ? '−'
        : net > BigInt.zero
        ? '+'
        : '';
    final amount = formatMinor(
      net.abs(),
      data.currencyCode,
      data.decimalDigits,
      locale: l10n.localeName,
    );
    return l10n.homeDeltaForPeriod('$sign$amount');
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).homeProfileSemantic,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.onPrimary.withValues(alpha: 0.18),
            border: Border.all(
              color: colors.onPrimary.withValues(alpha: 0.55),
              width: 1.5,
            ),
          ),
          child: Icon(Icons.person_rounded, size: 23, color: colors.onPrimary),
        ),
      ),
    );
  }
}
