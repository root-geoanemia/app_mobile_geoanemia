import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/notifications/widgets/notifications_dialog.dart';
import 'package:geo_anemia/app/util/exports.dart';

import 'package:get/get.dart';

class NotificationsConnections {
  late final NotificationsPage _notificationsPage;
  NotificationsPage get notificationsPage => _notificationsPage;

  bool _loading = false;
  bool get loading => _loading;

  NotificationsConnections() {
    _notificationsPage = Get.find<NotificationsPage>();
  }

  void tapDetailNotification() {
    Get.dialog(barrierDismissible: false, Center(child: NotificationsDialog()));
  }
}
