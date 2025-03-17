import 'package:geo_anemia/app/modules/infovideos/info_videos_controller.dart';
import 'package:get/get.dart';

class InfoVideosBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => InfoVideosController());
  }
}
