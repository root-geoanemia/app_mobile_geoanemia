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
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    "Calendar",
                    style: MyStyles.instance.redEA132D_20W700,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: () {
                      controller.tapToNewMain();
                    },
                    child: Icon(
                      Icons.home_outlined,
                      color: MyColors.instance.redEA132D,
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
