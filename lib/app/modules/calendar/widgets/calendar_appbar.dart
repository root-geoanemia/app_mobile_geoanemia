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
            child: Center(
              child: Text(
                "Calendar",
                style: MyStyles.instance.redEA132D_20W700,
              ),
            ),
          ),
    );
  }
}
