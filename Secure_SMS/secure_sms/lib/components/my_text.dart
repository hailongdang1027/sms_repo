import 'package:flutter/material.dart';
import '../common/constants/constants.dart';
import '../common/styles/colors.dart';
import '../common/styles/dimensions.dart';

class MyText extends StatelessWidget {
  const MyText(
      {super.key,
        required this.content,
        this.color,
        this.size,
        this.weight,
        this.align,
        this.letterSpacing,
        this.textDecoration,
        this.fontFamily,
        this.maxLines});

  final String? content;
  final Color? color;
  final double? size;
  final int? maxLines;
  final double? letterSpacing;
  final FontWeight? weight;
  final TextAlign? align;
  final String? fontFamily;
  final TextDecoration? textDecoration;

  @override
  Widget build(BuildContext context) {
    return Text(
      content ?? '',
      textAlign: align ?? TextAlign.left,
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : null,
      style: TextStyle(
          decoration: textDecoration ?? TextDecoration.none,
          decorationColor: ColorUtils.hintGrayColor,
          letterSpacing: letterSpacing ?? 0.0,
          color: color ?? ColorUtils.textColor,
          fontSize: size ?? MyDimensions.normalSizeText,
          fontWeight: weight ?? FontWeight.normal,
          fontFamily: fontFamily ?? MyConstants.fontFamily),
    );
  }
}
