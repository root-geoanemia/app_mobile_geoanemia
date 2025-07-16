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
  }

  Future<void> _getAllQuestionsForm() async {
    await _psychologicalSurveyConnections.getAllQuestionsForm();
    update();
  }

  void validateDate(String value) {
    _psychologicalSurveyConnections.validateDate(value);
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

  void tapToMessageInfo() {
    _psychologicalSurveyConnections.goToMessageInfo();
    update();
  }

  void tapToCancel() {
    _psychologicalSurveyConnections.goToCancel();
    update();
  }

  void selectionChangedCalendar(DateRangePickerSelectionChangedArgs args) {
    _psychologicalSurveyConnections.onSelectionChanged(args);
    update();
  }

  void tapVisibleCalendar() {
    _psychologicalSurveyConnections.tapVisibleCalendar();
    update();
  }

  void tapNotVisibleCalendar() {
    _psychologicalSurveyConnections.notVisibleCalendar();
    update();
  }

  void validateText(String value) {
    _psychologicalSurveyConnections.validateText(value);
    update();
  }

  void validateEmail(String value) {
    _psychologicalSurveyConnections.validateEmail(value);
    update();
  }

  void tapMultipleOption() {
    _psychologicalSurveyConnections.tapMultipleOption();
    update();
  }

  void dropDownOptionDistrict(String selectValue) {
    _psychologicalSurveyConnections.dropDownOptionDistrict(selectValue);
    update();
  }

  void dropDownOptionHealthCenter(String selectValue) {
    _psychologicalSurveyConnections.dropDownOptionHealthCenter(selectValue);
    update();
  }

  void dropDownOptionTypePatient(String selectValue) {
    _psychologicalSurveyConnections.dropDownOptionTypePatient(selectValue);
    update();
  }

  void tapCheck1() {
    _psychologicalSurveyConnections.tapCheck1();
    update();
  }

  void tapCheck2() {
    _psychologicalSurveyConnections.tapCheck2();
    update();
  }
}
