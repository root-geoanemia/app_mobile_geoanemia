import 'package:geo_anemia/app/data/connections/videos_home_connections.dart';

import 'package:geo_anemia/app/util/exports.dart';

import 'package:get/get.dart';

class VideosHomeController extends GetxController {
  late VideosHomeConnections _videosHomeConnections;
  VideosHomeConnections get videosHomeConnections => _videosHomeConnections;

  VideosHomeController(VideosHomePage vhp) {
    _videosHomeConnections = VideosHomeConnections(vhp);
  }

  @override
  void onReady() async {
    super.onReady();
    await _getInfoVideos();
    //await _getAllInfo();
  }

  @override
  void dispose() {
    _videosHomeConnections.controllerVideoPlayer.dispose();
    super.dispose();
  }

  @override
  void onClose() {
    if (_videosHomeConnections.controllerVideoPlayer.value.isInitialized) {
      _videosHomeConnections.controllerVideoPlayer.pause();
      _videosHomeConnections.controllerVideoPlayer.dispose();
    }
    super.onClose();
  }

  void tapToNewMain() {
    _videosHomeConnections.goToNewMain();
    update();
  }

  Future<void> _getInfoVideos() async {
    await _videosHomeConnections.getInfoVideos();
    update();
  }
}
