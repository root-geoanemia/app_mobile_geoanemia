import 'package:geo_anemia/app/modules/scheduledetail/schedule_detail_controller.dart';
import 'package:get/get.dart';

class ScheduleDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ScheduleDetailController());
  }
}
