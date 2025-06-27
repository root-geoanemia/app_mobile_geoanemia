import 'package:geo_anemia/app/data/connections/notifications_connections.dart';

import 'package:get/get.dart';

class NotificationsController extends GetxController {
  late NotificationsConnections _notificationsConnections;
  NotificationsConnections get notificationsConnections =>
      _notificationsConnections;

  @override
  void onInit() {
    super.onInit();
    _notificationsConnections = NotificationsConnections();
  }

  @override
  void onReady() async {
    super.onReady();
  }

  void tapDetailNotification() {
    _notificationsConnections.tapDetailNotification();
    update();
  }
}
