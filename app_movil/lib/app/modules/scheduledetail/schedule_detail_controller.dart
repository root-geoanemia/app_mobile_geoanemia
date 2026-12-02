import 'package:geo_anemia/app/data/connections/schedule_detail_connections.dart';

import 'package:get/get.dart';

class ScheduleDetailController extends GetxController {
  late ScheduleDetailConnections _scheduleDetailConnections;
  ScheduleDetailConnections get scheduleDetailConnections =>
      _scheduleDetailConnections;

  @override
  void onInit() {
    super.onInit();
    _scheduleDetailConnections = ScheduleDetailConnections();
  }

  @override
  void onReady() async {
    super.onReady();
  }
}
