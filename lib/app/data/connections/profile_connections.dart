import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ProfileConnections {
  late final ProfilePage _profilePage;
  ProfilePage get profilePage => _profilePage;

  ProfileConnections() {
    _profilePage = Get.find<ProfilePage>();
  }
}
