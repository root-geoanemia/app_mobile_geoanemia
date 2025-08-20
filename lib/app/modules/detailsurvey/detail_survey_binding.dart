import 'package:geo_anemia/app/modules/detailsurvey/detail_survey_controller.dart';
import 'package:get/get.dart';

class DetailSurveyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DetailSurveyController());
  }
}
