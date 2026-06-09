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
  }

  void deleteIdForms(String ids) {
    _listFormIdConnections.deleteIdForms(ids);
    update();
  }
}
