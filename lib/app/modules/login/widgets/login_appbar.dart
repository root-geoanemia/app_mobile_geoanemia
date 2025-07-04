import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class LoginAppbar extends StatelessWidget {
  const LoginAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal10,
            child: const BackArrow(),
          ),
    );
  }
}
