import 'package:geo_anemia/app/modules/inforecipes/info_recipes_controller.dart';
import 'package:get/get.dart';

class InfoRecipesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => InfoRecipesController());
  }
}
