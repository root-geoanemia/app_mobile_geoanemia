import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class NotificationsAppbar extends StatelessWidget {
  const NotificationsAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NotificationsController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal25,
            child: Row(
              children: [
                const BackArrow(),
                SizedBox(width: MediaQuery.of(context).size.width * 0.2),
                Text(
                  "Notificaciones",
                  style: MyStyles.instance.redEA132D_20W700,
                ),
              ],
            ),
          ),
    );
  }
}
