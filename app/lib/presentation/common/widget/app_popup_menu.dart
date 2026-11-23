import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:app/presentation/theme/color.dart';

class AppPopupMenuItem<T> {
  final T value;
  final String label;
  final IconData? icon;
  final Color? color;
  final Color? iconColor;

  const AppPopupMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.color,
    this.iconColor,
  });
}

class AppPopupMenu<T> extends StatelessWidget {
  final Widget? customButton;
  final IconData icon;
  final Color? iconColor;
  final double iconSize;
  final List<AppPopupMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final double width;
  final Offset offset;

  const AppPopupMenu({
    super.key,
    required this.items,
    required this.onSelected,
    this.customButton,
    this.icon = CupertinoIcons.ellipsis_vertical,
    this.iconColor,
    this.iconSize = 20,
    this.width = 175,
    this.offset = const Offset(0, 36),
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        popupMenuTheme: PopupMenuThemeData(
          color: Colors.white,
          elevation: 6,
          shadowColor: const Color(0x330F172A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.cardBorder),
          ),
        ),
      ),
      child: PopupMenuButton<T>(
        onSelected: (val) {
          // Defer callback to post-frame so popup route is completely dismissed
          WidgetsBinding.instance.addPostFrameCallback((_) {
            onSelected(val);
          });
        },
        offset: offset,
        tooltip: '',
        padding: EdgeInsets.zero,
        constraints: BoxConstraints(minWidth: width, maxWidth: width + 50),
        child: customButton ??
            Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(
                icon,
                size: iconSize,
                color: iconColor ?? AppColors.textSecondary,
              ),
            ),
        itemBuilder: (context) => items
            .map(
              (item) => PopupMenuItem<T>(
                value: item.value,
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    if (item.icon != null) ...[
                      Icon(
                        item.icon,
                        size: 16,
                        color: item.iconColor ?? item.color ?? AppColors.textPrimary,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: item.color ?? AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
