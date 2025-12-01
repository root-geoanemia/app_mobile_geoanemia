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
    await _getPeriodDistrict();
    await _getDownloadTotal();
    await _getAllDownload();
  }

  Future<void> _getPeriodDistrict() async {
    await _listDownloadConnections.getPeriodDistrict();
    update();
  }

  Future<void> _getAllDownload() async {
    await _listDownloadConnections.getAllDownload();
    update();
  }

  Future<void> _getDownloadTotal() async {
    await _listDownloadConnections.getDownloadTotal();
    update();
  }

  void tapDownload(String district, int month, int year) {
    _listDownloadConnections.tapDownload(district, month, year);
    update();
  }

  void tapTotalDownload(String district, String month, String year) {
    _listDownloadConnections.tapTotalDownload(district, month, year);
    update();
  }
}
