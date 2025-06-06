import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class NewWelcomeAppbar extends StatelessWidget {
  const NewWelcomeAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NewWelcomeController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal25,
            child: const BackArrow(),
          ),
    );
  }
}
