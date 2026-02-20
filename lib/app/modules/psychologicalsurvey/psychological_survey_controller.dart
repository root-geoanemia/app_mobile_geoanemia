import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/connections/psychological_survey_connections.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class PsychologicalSurveyController extends GetxController {
  late PsychologicalSurveyConnections _psychologicalSurveyConnections;
  PsychologicalSurveyConnections get psychologicalSurveyConnections =>
      _psychologicalSurveyConnections;

  @override
  void onInit() {
    super.onInit();
    _psychologicalSurveyConnections = PsychologicalSurveyConnections();
  }

  @override
  void onReady() async {
    super.onReady();
    await _getAllQuestionsForm();
    //dialogTurnOnLocation();
  }

  @override
  void onClose() {
    _psychologicalSurveyConnections.disposeConnections();
    super.onClose();
  }

  Future<void> _getAllQuestionsForm() async {
    await _psychologicalSurveyConnections.getAllQuestionsForm();
    update();
  }

  void toggleCalendarVisibility(int id) {
    _psychologicalSurveyConnections.toggleCalendarVisibility(id);
    update();
  }

  void selectDate(int id, DateRangePickerSelectionChangedArgs args) {
    _psychologicalSurveyConnections.selectDate(id, args);
    update();
  }

  void tapToMessageInfo(BuildContext context) {
    _psychologicalSurveyConnections.goToMessageInfo(context);
    update();
  }

  void tapToCancel() {
    _psychologicalSurveyConnections.goToCancel();
    update();
  }

  void dialogTurnOnLocation() {
    _psychologicalSurveyConnections.dialogTurnOnLocation();
    update();
  }
}
