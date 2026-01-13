// ignore_for_file: must_be_immutable

import 'package:beez_dms/features/cart/ui/cart_icon.dart';
import 'package:beez_dms/theme/app_theme.dart';
import 'package:flutter/material.dart';

class AppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  AppBarWidget(
      {super.key,
      this.isVisibleBackArrow = true,
      this.isVisibleAddButton = false,
      required this.title,
      this.onAddPressed,
      this.onBackPressed,
      this.actions,
      this.trailing = false});

  bool? isVisibleBackArrow;
  bool? isVisibleAddButton;
  VoidCallback? onAddPressed;
  List<Widget>? actions;
  VoidCallback? onBackPressed;

  String title;
  bool? trailing;
  @override
  Size get preferredSize => const Size.fromHeight(55);
  @override
  Widget build(BuildContext context) {
    return AppBar(
      flexibleSpace: Container(decoration: AppTheme.appBarDecoration),
      centerTitle: true,
      title: Text(title,
          style: TextStyle(
              color: AppTheme.appBarTextColor,
              fontWeight: FontWeight.w500,
              fontSize: 20)),
      elevation: 1,
      automaticallyImplyLeading: false,
      leading: isVisibleBackArrow == true
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              iconSize: 20,
              color: AppTheme.appBarTextColor,
              onPressed: () {
                if (onBackPressed != null) {
                  onBackPressed!();
                } else {
                  Navigator.of(context).pop();
                }
              },
              hoverColor: Colors.grey.shade700,
            )
          : null,
      actions: [
        if (isVisibleAddButton == true && onAddPressed != null)
          IconButton(
            icon: const Icon(Icons.add),
            iconSize: 20,
            color: AppTheme.appBarTextColor,
            onPressed: onAddPressed,
            hoverColor: Colors.grey.shade700,
          ),
        if (trailing == true) CartIcon(color: AppTheme.appBarTextColor),
        if (actions != null) ...actions!,
      ],
    );
  }
}
