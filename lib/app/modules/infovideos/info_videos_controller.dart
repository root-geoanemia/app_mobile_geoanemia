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
}
