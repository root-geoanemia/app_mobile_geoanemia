import 'package:geo_anemia/app/modules/listformid/list_form_id_controller.dart';

import 'package:get/get.dart';

class ListFormIdBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ListFormIdController());
  }
}
