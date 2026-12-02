import 'package:geo_anemia/app/modules/listresponsenurse/list_response_nurse_controller.dart';

import 'package:get/get.dart';

class ListResponseNurseBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ListResponseNurseController());
  }
}
