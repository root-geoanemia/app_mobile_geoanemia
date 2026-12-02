import 'package:geo_anemia/app/data/connections/child_profile_connections.dart';
import 'package:geo_anemia/app/util/exports.dart';

import 'package:get/get.dart';

class ChildProfileController extends GetxController {
  late ChildProfileConnections _childProfileConnections;
  ChildProfileConnections get childProfileConnections =>
      _childProfileConnections;

  ChildProfileController(ChildProfilePage cp) {
    _childProfileConnections = ChildProfileConnections(cp);
  }

  @override
  void onReady() async {
    super.onReady();
  }

  void tapToScheduleDetail() async {
    _childProfileConnections.goToScheduleDetail();
    update();
  }
}
