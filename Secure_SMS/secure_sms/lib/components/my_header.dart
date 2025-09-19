import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:secure_sms/components/svg_icon.dart';
import '../common/styles/colors.dart';
import '../common/styles/dimensions.dart';
import 'my_text.dart';

class MyHeader extends StatelessWidget {
  const MyHeader(
      {super.key,
      this.name,
      this.size,
      this.hasBorderBottom,
      required this.hasBackLeftPosition,
      required this.hasBackRightPosition,
      this.leftWidget,
      this.rightWidget,
      this.onRightClick,
      this.onLeftClick});

  final double? size;
  final String? name;
  final bool hasBackLeftPosition;
  final bool hasBackRightPosition;
  final bool? hasBorderBottom;
  final VoidCallback? onLeftClick;
  final VoidCallback? onRightClick;

  final Widget? leftWidget;
  final Widget? rightWidget;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: EdgeInsets.only(
          left: leftWidget != null ? 0 : 0,
          right: rightWidget != null ? 0 : 0),
      decoration: BoxDecoration(
        color: ColorUtils.backgroundColor,
        border: hasBorderBottom == true
            ? const Border(
                bottom: BorderSide(
                  color: ColorUtils.tabGrayColor,
                  width: 1.0,
                ),
              )
            : null,
      ),
      child: Row(
        children: [
          Expanded(
              flex: 1,
              child: hasBackLeftPosition == true
                  ? leftWidget != null
                      ? InkWell(
                          onTap: onLeftClick ??
                              () {
                                context.router.maybePop();
                              },
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: leftWidget,
                          ))
                      : Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            icon: const SvgIcon(
                              icon: 'arrow_left',
                              size: 20,
                              color: Colors.black,
                            ),
                            onPressed: onLeftClick ??
                                () {
                                  // context.router.maybePop();
                                  Navigator.pop(context);
                                },
                            splashRadius: 20,
                          ),
                        )
                  : const SizedBox()),
          Flexible(
            flex: 4,
            fit: FlexFit.tight,
            child: MyText(
              content: name ?? '',
              size: size ?? MyDimensions.normalSizeText,
              align: TextAlign.left,
              // weight: FontWeight.w600,
            ),
          ),
          Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerRight,
                child: hasBackRightPosition == true
                    ? rightWidget != null
                        ? InkWell(
                            // style: buttonStyle,
                            onTap: onRightClick,
                            child: rightWidget)
                        : IconButton(
                            icon: const Icon(Icons.clear,
                                color: ColorUtils.blackColor, size: 24.0),
                            onPressed: onRightClick,
                            splashRadius: 20 // null disables the button
                            )
                    : SizedBox(
                        width: MediaQuery.of(context).size.width,
                      ),
              ))
        ],
      ),
    );
  }
}
