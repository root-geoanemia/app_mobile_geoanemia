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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const BackArrow(),
                InkWell(
                  onTap: () {
                    controller.tapToNewMain();
                  },
                  child: Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: MyColors.instance.redEA132D,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.arrow_forward_ios,
                        size: 25,
                        color: MyColors.instance.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
