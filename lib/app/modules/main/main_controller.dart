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

  void tapToInfoVideos() {
    _mainConnections.goToInfoVideos();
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

  void tapSignOff() {
    _mainConnections.tapSignOff();
    update();
  }
}
