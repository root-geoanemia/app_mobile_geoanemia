import 'package:geo_anemia/app/modules/listdownload/list_download_controller.dart';
import 'package:get/get.dart';

class ListDownloadBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ListDownloadController());
  }
}
