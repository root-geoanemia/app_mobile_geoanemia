import 'package:geo_anemia/app/data/connections/detail_video_connections.dart';

import 'package:get/get.dart';

class DetailVideoController extends GetxController {
  late DetailVideoConnections _detailVideoConnections;
  DetailVideoConnections get detailVideoConnections => _detailVideoConnections;

  @override
  void onInit() {
    super.onInit();
    _detailVideoConnections = DetailVideoConnections();
    _initVariables();
  }

  @override
  void onReady() async {
    super.onReady();
    await _getDetailVideo();
  }

  @override
  void onClose() {
    disposeVideos();
    super.onClose();
  }

  void _initVariables() {
    _detailVideoConnections.initVariables();
    update();
  }

  Future<void> _getDetailVideo() async {
    await _detailVideoConnections.getDetailVideo();
    update();
  }

  void disposeVideos() {
    _detailVideoConnections.disposeVideos();
  }
}
