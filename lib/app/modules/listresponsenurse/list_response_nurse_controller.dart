import 'package:geo_anemia/app/data/connections/list_response_nurse_connections.dart';

import 'package:get/get.dart';

class ListResponseNurseController extends GetxController {
  late ListResponseNurseConnections _listResponseNurseConnections;
  ListResponseNurseConnections get listNursesConnections =>
      _listResponseNurseConnections;

  @override
  void onInit() {
    super.onInit();
    _listResponseNurseConnections = ListResponseNurseConnections();
  }

  @override
  void onReady() async {
    super.onReady();
    await _getAllListNurse();
  }

  Future<void> _getAllListNurse() async {
    await _listResponseNurseConnections.getAllListNurse();
    update();
  }

  void deleteResponseNurse(int id) {
    _listResponseNurseConnections.deleteResponseNurse(id);
    update();
  }
}
