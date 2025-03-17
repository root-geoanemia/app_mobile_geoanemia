import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class ProfileAppbar extends StatelessWidget {
  const ProfileAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal25,
            child: const BackArrow(),
          ),
    );
  }
}
