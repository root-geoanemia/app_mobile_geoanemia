import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class InfoVideosAppbar extends StatelessWidget {
  const InfoVideosAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InfoVideosController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal25,
            child: Row(
              children: [
                const BackArrow(),
                const SizedBox(width: 10),
                Text("Videos", style: MyStyles.instance.redEA132D_45W500),
                Spacer(),
                InkWell(
                    onTap: () {
                      Get.back();
                    },
                    child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: MyColors.instance.redEA132D,
                          ),
                          child: Icon(Icons.menu, size: 30),
                        ),
                  ),
              ],
            ),
          ),
    );
  }
}
