import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class WelcomeBottom extends StatelessWidget {
  const WelcomeBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WelcomeController>(
      builder:
          (controller) => Image.asset(
            MyImages.instance.logoCerroVerdeNaranja,
            width: MediaQuery.of(context).size.width,
          ),
    );
  }
}
