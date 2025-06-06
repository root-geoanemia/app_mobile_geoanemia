import 'package:geo_anemia/app/modules/newmain/new_main_controller.dart';
import 'package:get/get.dart';

class NewMainBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => NewMainController());
  }
}
