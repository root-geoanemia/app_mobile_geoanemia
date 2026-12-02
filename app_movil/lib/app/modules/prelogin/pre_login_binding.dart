import 'package:get/get.dart';

import 'pre_login_controller.dart';

class PreLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PreLoginController());
  }
}
