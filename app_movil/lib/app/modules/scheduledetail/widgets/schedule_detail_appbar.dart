import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class ScheduleDetailAppbar extends StatelessWidget {
  const ScheduleDetailAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ScheduleDetailController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal25,
            child: Row(
              children: [
                const BackArrow(),
                SizedBox(width: MediaQuery.of(context).size.width * 0.2),
                Text(
                  "Detalles Cita",
                  style: MyStyles.instance.redEA132D_20W700,
                ),
              ],
            ),
          ),
    );
  }
}
