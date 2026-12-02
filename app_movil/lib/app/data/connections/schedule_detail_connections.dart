import 'package:geo_anemia/app/util/exports.dart';

import 'package:get/get.dart';

class ScheduleDetailConnections {
  late final ScheduleDetailPage _scheduleDetailPage;
  ScheduleDetailPage get scheduleDetailPage => _scheduleDetailPage;

  bool _loading = true;
  bool get loading => _loading;

  ScheduleDetailConnections() {
    _scheduleDetailPage = Get.find<ScheduleDetailPage>();
  }
}
