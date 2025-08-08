import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class CalendarAppbar extends StatelessWidget {
  const CalendarAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CalendarController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal25,
            child: Row(
              children: [
                Text("Calendario", style: MyStyles.instance.redEA132D_43W500),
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
                    child: Icon(Icons.menu, size: 35),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
