import 'package:geo_anemia/app/data/connections/main_connections.dart';
import 'package:get/get.dart';

class MainController extends GetxController {
  late MainConnections _mainConnections;
  MainConnections get mainConnections => _mainConnections;

  @override
  void onInit() {
    super.onInit();
    _mainConnections = MainConnections();
  }

  void tapToWelcome() {
    _mainConnections.goToWelcome();
    update();
  }

  void tapToAllInfoVideos() {
    _mainConnections.goToAllInfoVideos();
    update();
  }

  void tapToCalendar() {
    _mainConnections.goToCalendar();
    update();
  }

  void tapToRecipes() {
    _mainConnections.goToRecipes();
    update();
  }

  void tapToProfile() {
    _mainConnections.goToProfile();
    update();
  }

  void tapToSignOffDialog() {
    _mainConnections.goToSignOffDialog();
    update();
  }

  void tapToPsychologicalSurvey() {
    _mainConnections.goToPsychologicalSurvey();
    update();
  }

  void tapToListSurveys() {
    _mainConnections.goToListSurveys();
    update();
  }

  void tapToDownload() {
    _mainConnections.goToDownload();
    update();
  }

  void tapSignOff() {
    _mainConnections.tapSignOff();
    update();
  }

  void tapToUploadFiles() {
    _mainConnections.goToUploadFiles();
    update();
  }

  void tapToEraseResponseNurses() {
    _mainConnections.tapToEraseResponseNurses();
    update();
  }

  void tapEraseAllAnswers() {
    _mainConnections.tapEraseAllAnswers();
    update();
  }

  void tapDownloadTemplate() {
    _mainConnections.tapDownloadTemplate();
    update();
  }

  void goToDeleteForm() {
    _mainConnections.goToDeleteForm();
    update();
  }
}
