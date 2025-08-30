import 'package:geo_anemia/app/util/modules.dart';
import 'package:get/get.dart';

class UpdateSurveyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => UpdateSurveyController());
  }
}
