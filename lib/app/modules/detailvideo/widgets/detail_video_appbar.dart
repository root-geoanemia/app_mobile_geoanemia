import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class DetailVideoAppbar extends StatelessWidget {
  const DetailVideoAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DetailVideoController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal25,
            child: Row(
              children: [
                Text("Videos", style: MyStyles.instance.redEA132D_43W500),
                Spacer(),
                InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: MyColors.instance.redEA132D,
                    ),
                    child: Icon(Icons.arrow_back, size: 30),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
