import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/connections/psychological_survey_connections.dart';
import 'package:geo_anemia/app/data/connections/update_survey_connections.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class UpdateSurveyController extends GetxController {
  late UpdateSurveyConnections _updateSurveyConnections;
  UpdateSurveyConnections get updateSurveyConnections =>
      _updateSurveyConnections;

  @override
  void onInit() {
    super.onInit();
    _updateSurveyConnections = UpdateSurveyConnections();
    _initVariables();
  }

  @override
  void onReady() async {
    super.onReady();
    await _getAllQuestionsForm();
    await _getAnswers();
  }

  void _initVariables() {
    _updateSurveyConnections.initVariables();
    update();
  }

  Future<void> _getAllQuestionsForm() async {
    await _updateSurveyConnections.getAllQuestionsForm();
    update();
  }

  Future<void> _getAnswers() async {
    await _updateSurveyConnections.getAnswers();
    update();
  }

  void toggleCalendarVisibility(int id) {
    _updateSurveyConnections.toggleCalendarVisibility(id);
    update();
  }

  void selectDate(int id, DateRangePickerSelectionChangedArgs args) {
    _updateSurveyConnections.selectDate(id, args);
    update();
  }

  void tapToMessageInfo(BuildContext context) {
    _updateSurveyConnections.goToMessageInfo(context);
    update();
  }

  void tapToCancel() {
    _updateSurveyConnections.goToCancel();
    update();
  }
}
