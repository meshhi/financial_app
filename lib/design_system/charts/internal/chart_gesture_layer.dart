import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Выбранный индекс точки, столбца или сектора.
///
/// Живёт внутри графика и сбрасывается при смене данных, типа и состояния.
class ChartSelectionController extends ValueNotifier<int?> {
  ChartSelectionController([super.value]);
}

/// Слой жестов графика.
///
/// Регистрирует только нажатие и горизонтальное перетаскивание. Pan-
/// распознавателя нет, поэтому вертикальное движение выигрывает арену у
/// родительского `Scrollable` и прокручивает экран.
class ChartGestureLayer extends StatelessWidget {
  const ChartGestureLayer({
    super.key,
    required this.child,
    required this.enabled,
    required this.enableDrag,
    required this.onTap,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onDragCancel,
  });

  final Widget child;
  final bool enabled;
  final bool enableDrag;
  final ValueChanged<Offset> onTap;
  final ValueChanged<Offset> onDragUpdate;
  final VoidCallback onDragEnd;
  final VoidCallback onDragCancel;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: <Type, GestureRecognizerFactory>{
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
              TapGestureRecognizer.new,
              (instance) {
                instance.onTapUp = (details) => onTap(details.localPosition);
              },
            ),
        if (enableDrag)
          HorizontalDragGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<
                HorizontalDragGestureRecognizer
              >(HorizontalDragGestureRecognizer.new, (instance) {
                instance.onStart = (details) {
                  onDragUpdate(details.localPosition);
                };
                instance.onUpdate = (details) {
                  onDragUpdate(details.localPosition);
                };
                instance.onEnd = (_) {
                  onDragEnd();
                };
                instance.onCancel = onDragCancel;
              }),
      },
      child: child,
    );
  }
}
