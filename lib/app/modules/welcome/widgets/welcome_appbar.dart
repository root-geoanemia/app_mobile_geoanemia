import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class WelcomeAppbar extends StatelessWidget {
  const WelcomeAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WelcomeController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal25,
            child: const BackArrow(),
          ),
    );
  }
}
