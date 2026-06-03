import 'package:geo_anemia/app/data/connections/list_form_id_connections.dart';
import 'package:get/get.dart';

class ListFormIdController extends GetxController {
  late ListFormIdConnections _listFormIdConnections;
  ListFormIdConnections get listFormIdConnections => _listFormIdConnections;

  @override
  void onInit() {
    super.onInit();
    _listFormIdConnections = ListFormIdConnections();
  }

  @override
  void onReady() async {
    super.onReady();
    await _getAllListNurse();
  }

  Future<void> _getAllListNurse() async {
    await _listFormIdConnections.getAllListNurse();
    update();
  }

  void deleteResponseNurse(int id) {
    _listFormIdConnections.deleteResponseNurse(id);
    update();
  }

  void getSearchId(String value) {
    _listFormIdConnections.getSearchId(value);
    update();
  }
}
