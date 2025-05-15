import 'package:geo_anemia/app/data/connections/info_videos_connections.dart';
import 'package:get/get.dart';

class InfoVideosController extends GetxController {
  late InfoVideosConnections _infoVideosConnections;
  InfoVideosConnections get infoVideosConnections => _infoVideosConnections;

  @override
  void onInit() {
    super.onInit();
    _infoVideosConnections = InfoVideosConnections();
  }

  @override
  void onReady() async {
    super.onReady();
    await _getInfoVideos();
    //await _getAllInfo();
  }

  @override
  void dispose() {
    _infoVideosConnections.controllerVideoPlayer.dispose();
    super.dispose();
  }

  @override
  void onClose() {
    super.onClose();
    _infoVideosConnections.controllerVideoPlayer.dispose();
  }

  Future<void> _getInfoVideos() async {
    await _infoVideosConnections.getInfoVideos();
    update();
  }

  Future<void> _getAllInfo() async {
    await _infoVideosConnections.getAllInfo();
    update();
  }
}
