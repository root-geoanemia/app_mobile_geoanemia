import 'package:geo_anemia/app/modules/calendar/calendar_controller.dart';

import 'package:get/get.dart';

class CalendarBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CalendarController());
  }
}
