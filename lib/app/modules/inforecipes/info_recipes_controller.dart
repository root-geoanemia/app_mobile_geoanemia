import 'package:geo_anemia/app/data/connections/info_recipes_connections.dart';
import 'package:geo_anemia/app/data/connections/info_videos_connections.dart';
import 'package:get/get.dart';

class InfoRecipesController extends GetxController {
  late InfoRecipesConnections _infoRecipesConnections;
  InfoRecipesConnections get infoRecipesConnections => _infoRecipesConnections;

  @override
  void onInit() {
    super.onInit();
    _infoRecipesConnections = InfoRecipesConnections();
  }

  @override
  void onReady() async {
    super.onReady();
    //await _getAllInfoVideos();
  }

  /*Future<void> _getAllInfoVideos() async {
    await _infoVideosConnections.getAllInfoVideos();
    update();
  }*/

  void tapToDetailVideo(int idDetailVideo) {
    _infoRecipesConnections.goToDetailVideo(idDetailVideo);
    update();
  }
}
