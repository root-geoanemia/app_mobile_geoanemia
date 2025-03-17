import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class InfoVideosBody extends StatelessWidget {
  const InfoVideosBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MainController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical30,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () {
                    controller.tapToWelcome();
                  },
                  child: Text(
                    "Inicio",
                    style: MyStyles.instance.redE11429_45W900,
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
