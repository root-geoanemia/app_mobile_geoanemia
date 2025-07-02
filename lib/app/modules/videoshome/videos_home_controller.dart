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
  void onInit() {
    super.onInit();
    _getAllVideosHome(); // vuelve a traer los videos
  }

  @override
  void onReady() async {
    super.onReady();
    //await _getAllVideosHome();
  }

  @override
  void dispose() {
    //_videosHomeConnections.controllerVideoPlayer.dispose();
    //disposeVideos();
    super.dispose();
  }

  @override
  void onClose() {
    disposeVideos();
    super.onClose();
  }

  void tapToNewMain() {
    _videosHomeConnections.goToNewMain();
    update();
  }

  Future<void> _getAllVideosHome() async {
    await _videosHomeConnections.getAllVideosHome();
    update();
  }

  void disposeVideos() {
    _videosHomeConnections.disposeVideos();
    update();
  }
}
