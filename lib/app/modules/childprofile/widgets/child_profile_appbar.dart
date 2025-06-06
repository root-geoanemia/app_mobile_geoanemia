import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class ChildProfileAppbar extends StatelessWidget {
  const ChildProfileAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChildProfileController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal25,
            child: Center(
              child: Text(
                "Detalles del Niño",
                style: MyStyles.instance.redEA132D_20W700,
              ),
            ),
          ),
    );
  }
}
