
import 'dart:developer';

import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/util/exports.dart';

import 'package:get/get.dart';

class ProfileConnections {
  late final ProfilePage _profilePage;
  ProfilePage get profilePage => _profilePage;

  bool _loading = true;
  bool get loading => _loading;
  String _email = "admin@geoanemia.com";
  String get email => _email;


  ProfileConnections() {
    _profilePage = Get.find<ProfilePage>();
  }

  Future<void> getProfile() async {
    _loading = true;
    try {
      final response = await GeoAnemiaServices.instance.getProfile();
      _loading = false;
      _email = response.email!;
    } on GeoAnemiaException catch (e) {
      log("$e");
    }
  }
}
