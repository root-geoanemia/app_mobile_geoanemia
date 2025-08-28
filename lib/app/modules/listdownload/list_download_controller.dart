import 'package:geo_anemia/app/data/connections/list_download_connections.dart';

import 'package:get/get.dart';

class ListDownloadController extends GetxController {
  late ListDownloadConnections _listDownloadConnections;
  ListDownloadConnections get listDownloadConnections =>
      _listDownloadConnections;

  @override
  void onInit() {
    super.onInit();
    _listDownloadConnections = ListDownloadConnections();
  }

  @override
  void onReady() async {
    super.onReady();
    await _getAllDownload();
  }

  Future<void> _getAllDownload() async {
    await _listDownloadConnections.getAllDownload();
    update();
  }

  void getSearchDate(String value) {
    _listDownloadConnections.getSearchDate(value);
    update();
  }

  void tapDownload(int idDownload) {
    _listDownloadConnections.tapDownload(idDownload);
    update();
  }
}
