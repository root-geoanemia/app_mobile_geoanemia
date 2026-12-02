import 'package:flutter/material.dart';

import '../themes/my_colors.dart';

class Loader extends StatelessWidget {
  final double width;
  final double height;
  final double strokeWidth;
  final Color? color;

  const Loader(
      {super.key,
      this.width = 50.0,
      this.height = 50.0,
      this.color,
      this.strokeWidth = 4});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
          width: width,
          height: height,
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
                color ?? MyColors.instance.redEA132D),
            strokeWidth: strokeWidth,
          )),
    );
  }
}
