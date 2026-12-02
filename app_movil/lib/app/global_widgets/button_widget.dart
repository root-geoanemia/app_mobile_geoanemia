import 'package:flutter/material.dart';

import '../util/exports.dart';

class ButtonWidget extends StatelessWidget {
  final String? text;
  final double? width;
  final double? height;
  final String? image;
  final bool? isRed;
  final bool? isRectangular;
  final bool? isGray;
  final bool? isTextStyle;
  final TextStyle? textStyle;
  final void Function() onTap;

  const ButtonWidget({
    super.key,
    this.text,
    this.width,
    this.height = 60,
    this.image,
    this.isRed,
    this.isRectangular,
    this.isGray,
    this.isTextStyle,
    this.textStyle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: height,
        width: width,
        padding: MyMargins.instance.marginHorizontal20,
        decoration: BoxDecoration(
          border:
              (isGray ?? false)
                  ? Border.all(width: 0, color: MyColors.instance.greyD9D9D9)
                  : Border.all(width: 2, color: MyColors.instance.redEA132D),
          color:
              (isRed ?? false)
                  ? MyColors.instance.redEA132D
                  : (isGray ?? false)
                  ? MyColors.instance.greyD9D9D9
                  : MyColors.instance.white,
          borderRadius:
              (isRectangular ?? false)
                  ? BorderRadius.circular(10)
                  : BorderRadius.circular(50),
        ),
        child: Center(
          child: Text(
            text ?? '',
            style:
                (isTextStyle ?? false)
                    ? textStyle
                    : (isRed ?? false)
                    ? MyStyles.instance.white_20W500
                    : (isGray ?? false)
                    ? MyStyles.instance.black_20W700
                    : MyStyles.instance.redEA132D_20W500,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
