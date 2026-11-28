import 'package:finance_app/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Поле ввода для модальной шторки, которое само освобождает контроллер.
///
/// Контроллер нельзя освобождать сразу после `Navigator.pop()`: в этот момент
/// шторка ещё завершает teardown и продолжает читать `controller.text`.
class SheetTextField extends StatefulWidget {
  const SheetTextField({
    super.key,
    required this.controller,
    required this.label,
    this.autofocus = false,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final bool autofocus;
  final TextInputType? keyboardType;

  @override
  State<SheetTextField> createState() => _SheetTextFieldState();
}

class _SheetTextFieldState extends State<SheetTextField> {
  @override
  void dispose() {
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      autofocus: widget.autofocus,
      decoration: InputDecoration(
        labelText: widget.label,
        border: const OutlineInputBorder(borderRadius: appControlRadius),
      ),
    );
  }
}
