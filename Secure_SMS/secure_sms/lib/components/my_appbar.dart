import 'package:flutter/material.dart';

import '../common/styles/colors.dart';
import '../common/styles/dimensions.dart';

class MyAppbar extends StatelessWidget implements PreferredSizeWidget {
  const MyAppbar(
      {super.key,
      this.header,
      this.height = kToolbarHeight,
      this.elevation,
      this.autoLeading = false});

  final Widget? header;
  final double height;
  final double? elevation;
  final bool autoLeading;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: autoLeading,
      backgroundColor: ColorUtils.backgroundColor,
      toolbarHeight: MyDimensions.headerHeight,
      foregroundColor: Colors.white,
      shadowColor: Colors.white,
      surfaceTintColor: Colors.white,
      bottomOpacity: 0.0,
      titleSpacing: 0,
      elevation: 0,
      leadingWidth: autoLeading ? null : 0,
      title: header ?? const SizedBox(),
      scrolledUnderElevation: 0,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(height);
}
