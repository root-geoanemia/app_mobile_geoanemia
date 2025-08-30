import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/connections/list_surveys_connections.dart';
import 'package:geo_anemia/app/global_widgets/message_info.dart';
import 'package:geo_anemia/app/routes/app_routes.dart' show AppRoutes;
import 'package:get/get.dart';

import '../../util/exports.dart';

class ListSurveyController extends GetxController {
  late ListSurveysConnections _listSurveysConnections;
  ListSurveysConnections get listSurveysConnections => _listSurveysConnections;

  @override
  void onInit() {
    super.onInit();
    _listSurveysConnections = ListSurveysConnections();
  }

  @override
  void onReady() async {
    super.onReady();
    await _getAllSurveys();
  }

  Future<void> _getAllSurveys() async {
    await _listSurveysConnections.getAllSurveys();
    update();
  }

  void tapToDetailSurvey(int idDetailSurveys) {
    _listSurveysConnections.goToDetailSurvey(idDetailSurveys);
    update();
  }

  void tapDownloadSurvey(int idDetailSurveys) {
    _listSurveysConnections.downloadSurvey(idDetailSurveys);
    update();
  }

  void getSearchDni(String value) {
    _listSurveysConnections.getSearchDni(value);
    update();
  }
}
