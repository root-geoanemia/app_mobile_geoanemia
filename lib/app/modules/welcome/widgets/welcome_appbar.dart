import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const BackArrow(),
                InkWell(
                  onTap: () {
                    controller.tapToMain();
                  },
                  child: Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: MyColors.instance.redEA132D,
                    ),
                    child: Center(
                      child: SvgPicture.asset(MyImages.instance.hamburgerMenu),
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
