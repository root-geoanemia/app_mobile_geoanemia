import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ChildProfileConnections {
  late final ChildProfilePage _childProfilePage;
  ChildProfilePage get childProfilePage => _childProfilePage;

  bool _loading = true;
  bool get loading => _loading;

  ChildProfileConnections(ChildProfilePage cp) {
    _childProfilePage = cp;
  }

  void goToScheduleDetail() {
    Get.toNamed(AppRoutes.instance.scheduleDetail);
  }
}
