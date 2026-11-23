import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:app/presentation/theme/color.dart';

class AppDropdownField<T> extends StatefulWidget {
  final T? value;
  final String? hintText;
  final List<DropdownItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final Widget? prefixIcon;
  final String? Function(T?)? validator;
  final Color? fillColor;
  final EdgeInsetsGeometry? contentPadding;
  final double borderRadius;

  const AppDropdownField({
    super.key,
    required this.items,
    this.value,
    this.hintText,
    this.onChanged,
    this.prefixIcon,
    this.validator,
    this.fillColor,
    this.contentPadding,
    this.borderRadius = 10,
  });

  @override
  State<AppDropdownField<T>> createState() => _AppDropdownFieldState<T>();
}

class _AppDropdownFieldState<T> extends State<AppDropdownField<T>> {
  late final ValueNotifier<T?> _valueNotifier;

  @override
  void initState() {
    super.initState();
    _valueNotifier = ValueNotifier<T?>(widget.value);
  }

  @override
  void didUpdateWidget(covariant AppDropdownField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _valueNotifier.value = widget.value;
    }
  }

  @override
  void dispose() {
    _valueNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField2<T>(
      valueListenable: _valueNotifier,
      isExpanded: true,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: widget.fillColor ?? const Color(0xFFF8FAFC),
        prefixIcon: widget.prefixIcon,
        contentPadding: widget.contentPadding ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          borderSide: const BorderSide(color: AppColors.severitySevere),
        ),
      ),
      hint: widget.hintText != null
          ? Text(
              widget.hintText!,
              style: const TextStyle(fontSize: 13.5, color: AppColors.textMuted),
            )
          : null,
      items: widget.items,
      validator: widget.validator,
      onChanged: (val) {
        _valueNotifier.value = val;
        widget.onChanged?.call(val);
      },
      buttonStyleData: const FormFieldButtonStyleData(
        padding: EdgeInsets.zero,
      ),
      iconStyleData: const IconStyleData(
        icon: Icon(Icons.arrow_drop_down, color: AppColors.textSecondary, size: 24),
        iconSize: 24,
      ),
      dropdownStyleData: DropdownStyleData(
        maxHeight: 280,
        elevation: 4,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A0F172A),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        offset: const Offset(0, -4),
        scrollbarTheme: ScrollbarThemeData(
          radius: const Radius.circular(40),
          thickness: WidgetStatePropertyAll<double>(5),
          thumbVisibility: WidgetStatePropertyAll<bool>(true),
        ),
      ),
      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      ),
    );
  }
}
