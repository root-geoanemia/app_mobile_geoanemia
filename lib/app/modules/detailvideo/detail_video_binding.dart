import 'package:geo_anemia/app/modules/detailvideo/detail_video_controller.dart';

import 'package:get/get.dart';

class DetailVideoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DetailVideoController());
  }
}
