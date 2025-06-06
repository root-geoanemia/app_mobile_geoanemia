import 'package:geo_anemia/app/data/connections/search_child_connections.dart';
import 'package:geo_anemia/app/util/exports.dart';

import 'package:get/get.dart';

class SearchChildController extends GetxController {
  late SearchChildConnections _searchChildConnections;
  SearchChildConnections get searchChildConnections => _searchChildConnections;

  SearchChildController(SearchChildPage scp) {
    _searchChildConnections = SearchChildConnections(scp);
  }

  @override
  void onReady() async {
    super.onReady();
  }

  void sendSearchText(String value) {
    _searchChildConnections.sendSearchText(value);
    update();
  }
}
