import 'package:flutter/widgets.dart';
import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class VideosHomeConnections {
  late final VideosHomePage _videosHomePage;
  VideosHomePage get videosHomePage => _videosHomePage;

  bool _loading = true;
  bool get loading => _loading;

  late VideoPlayerController controllerVideoPlayer;

  ScrollController scrollController = ScrollController();

  VideosHomeConnections(VideosHomePage vhc) {
    _videosHomePage = vhc;
  }

  Future<void> getInfoVideos() async {
    _loading = true;
    controllerVideoPlayer = VideoPlayerController.networkUrl(
      Uri.parse(
        "https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4",
      ),
    );
    controllerVideoPlayer.addListener(() {
      Get.find<VideosHomeController>().update();
    });
    controllerVideoPlayer.initialize();
    _loading = false;
  }

  void goToNewMain() {
    Get.until((route) => Get.currentRoute == AppRoutes.instance.newWelcome);
  }
}
