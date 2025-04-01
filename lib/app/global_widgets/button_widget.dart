import 'package:flutter/material.dart';

import '../util/exports.dart';

class ButtonWidget extends StatelessWidget {
  final String? text;
  final double? width;
  final double? height;
  final String? image;
  final bool? isRed;
  final void Function() onTap;

  const ButtonWidget({
    super.key,
    this.text,
    this.width,
    this.height = 60,
    this.image,
    this.isRed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: MyMargins.instance.marginHorizontal20Vertical10,
        height: height,
        width: width,
        decoration: BoxDecoration(
          border: Border.all(width: 2, color: MyColors.instance.redEA132D),
          color:
              (isRed ?? false)
                  ? MyColors.instance.redEA132D
                  : MyColors.instance.white,
          borderRadius: BorderRadius.circular(50),
        ),
        child: Center(
          child: Text(
            text ?? '',
            style:
                (isRed ?? false)
                    ? MyStyles.instance.white_20W500
                    : MyStyles.instance.redEA132D_20W500,
          ),
        ),
      ),
    );
  }
}
