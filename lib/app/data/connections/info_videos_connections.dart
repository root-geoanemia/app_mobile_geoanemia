import 'package:flutter/material.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class InfoVideosConnections {
  late final InfoVideosPage _infoVideosPage;
  InfoVideosPage get infoVideosPage => _infoVideosPage;

  late VideoPlayerController controllerVideoPlayer;

  bool _loading = true;
  bool get loading => _loading;

  ScrollController scrollController = ScrollController();

  InfoVideosConnections() {
    _infoVideosPage = Get.find<InfoVideosPage>();
  }

  Future<void> getInfoVideos() async {
    _loading = true;
    controllerVideoPlayer = VideoPlayerController.networkUrl(
      Uri.parse(
        "https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4",
      ),
    );
    controllerVideoPlayer.addListener(() {
      Get.find<InfoVideosController>().update();
    });
    controllerVideoPlayer.initialize();
    _loading = false;
  }
}
