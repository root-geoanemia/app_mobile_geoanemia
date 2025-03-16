import 'package:flutter/material.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class BackArrow extends StatelessWidget {
  final void Function()? onTap;
  const BackArrow({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Align(
        alignment: Alignment.centerLeft,
        child: GestureDetector(
          onTap: (onTap != null) ? onTap : Get.back,
          child: Icon(
            Icons.arrow_back_ios,
            size: 30,
            color: MyColors.instance.redE11429,
          ),
        ),
      ),
    );
  }
}
