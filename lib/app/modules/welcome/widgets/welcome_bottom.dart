import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class WelcomeBottom extends StatelessWidget {
  const WelcomeBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WelcomeController>(
      builder:
          (controller) => /*Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical10,
            child: ButtonWidget(
              onTap: () {
                controller.tapToMain();
              },
              text: "CONTINUAR",
            ),
          ),*/
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: MyColors.instance.orangeFF6900,
              image: DecorationImage(
                scale: 2,
                image: AssetImage(MyImages.instance.logoCerroVerdeNaranja),
              ),
            ),
          ),
    );
  }
}
