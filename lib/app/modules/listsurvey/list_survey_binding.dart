import 'package:geo_anemia/app/modules/listsurvey/list_survey_controller.dart';
import 'package:get/get.dart';

class ListSurveyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ListSurveyController());
  }
}
