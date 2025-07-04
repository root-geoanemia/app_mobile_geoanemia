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
          ),*/ Image.asset(MyImages.instance.logoCerroVerdeNaranja),
    );
  }
}
