import 'package:geo_anemia/app/data/connections/detail_survey_connections.dart';
import 'package:get/get.dart';

class DetailSurveyController extends GetxController {
  late DetailSurveyConnections _detailSurveyConnections;
  DetailSurveyConnections get detailSurveyConnections =>
      _detailSurveyConnections;

  @override
  void onInit() {
    super.onInit();
    _detailSurveyConnections = DetailSurveyConnections();
    _initVariables();
  }

  @override
  void onReady() async {
    super.onReady();
    await _getDetailSurvey();
  }

  void _initVariables() {
    _detailSurveyConnections.initVariables();
    update();
  }

  Future<void> _getDetailSurvey() async {
    await _detailSurveyConnections.getDetailSurvey();
    update();
  }
}
