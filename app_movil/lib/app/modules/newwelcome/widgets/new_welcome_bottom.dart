import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class NewWelcomeBottom extends StatelessWidget {
  const NewWelcomeBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NewWelcomeController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical20,
            child: Text(
              "By continuing, you agree to our Terms of Service and Privacy Policy.",
              style: MyStyles.instance.redEA132D_16W500,
              textAlign: TextAlign.center,
            ),
          ),
    );
  }
}
