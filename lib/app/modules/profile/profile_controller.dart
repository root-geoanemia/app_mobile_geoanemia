import 'package:geo_anemia/app/data/connections/profile_connections.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  late ProfileConnections _profileConnections;
  ProfileConnections get profileConnections => _profileConnections;

  @override
  void onInit() {
    super.onInit();
    _profileConnections = ProfileConnections();
  }
}
