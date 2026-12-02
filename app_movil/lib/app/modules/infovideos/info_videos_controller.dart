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
    await _getAllInfoVideos();
  }

  Future<void> _getAllInfoVideos() async {
    await _infoVideosConnections.getAllInfoVideos();
    update();
  }

  void tapToDetailVideo(int idDetailVideo) {
    _infoVideosConnections.goToDetailVideo(idDetailVideo);
    update();
  }
}
