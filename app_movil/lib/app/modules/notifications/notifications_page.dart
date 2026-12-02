import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/notifications/widgets/notifications_appbar.dart';
import 'package:geo_anemia/app/modules/notifications/widgets/notifications_body.dart';

import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NotificationsController>(
      builder:
          (controller) => PopScope(
            canPop: false,
            child: Container(
              color: MyColors.instance.backgroundColor,
              child: SafeArea(
                child: Scaffold(
                  appBar: const PreferredSize(
                    preferredSize: Size.fromHeight(65),
                    child: NotificationsAppbar(),
                  ),
                  backgroundColor: MyColors.instance.white,
                  body: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    controller: ScrollController(),
                    child: NotificationsBody(),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
