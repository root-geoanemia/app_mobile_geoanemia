import 'package:geo_anemia/app/modules/uploadfiles/upload_files_controller.dart';
import 'package:get/get.dart';

class UploadFilesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => UploadFilesController());
  }
}
