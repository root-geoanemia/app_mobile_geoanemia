import 'package:flutter/widgets.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/models/all_videos_home_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';

import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/error_util.dart';

import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class VideosHomeConnections {
  late final VideosHomePage _videosHomePage;
  VideosHomePage get videosHomePage => _videosHomePage;

  bool get loading => _loadingData || _initializingVideos;
  bool _initializingVideos = false;
  bool get initializingVideos => _initializingVideos;
  bool _loadingData = true;
  bool get loadingData => _loadingData;

  List<VideoPlayerController> _controllersVideos = [];
  List<VideoPlayerController> get controllersVideos => _controllersVideos;

  ScrollController scrollController = ScrollController();

  List<AllVideosHomeModel> _listVideos = [];
  List<AllVideosHomeModel> get listVideos => _listVideos;

  VideosHomeConnections(VideosHomePage vhc) {
    _videosHomePage = vhc;
  }

  void goToNewMain() {
    Get.until((route) => Get.currentRoute == AppRoutes.instance.newWelcome);
  }

  Future<void> getAllVideosHome() async {
    _loadingData = true;
    _initializingVideos = true;
    try {
      final response = await GeoAnemiaServices.instance.getAllVideosHome();
      _listVideos = response;
      await initVideos();
      _loadingData = false;
      _initializingVideos = false;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  Future<void> initVideos() async {
    _initializingVideos = true;
    _controllersVideos.clear();
    try {
      for (var video in _listVideos) {
        final initVideo = VideoPlayerController.networkUrl(
          Uri.parse(
            video.url ??
                "https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4",
          ),
        );
        await initVideo.initialize(); // Espera a que cada uno se inicialice

        _controllersVideos.add(initVideo);
      }
    } catch (e) {
      print("Este es el error: $e");
      ErrorUtilPopup.popUpError("Error al cargar los videos");
    }
    _initializingVideos = false;
  }

  void disposeVideos() {
    for (var controller in _controllersVideos) {
      if (controller.value.isInitialized) {
        controller.pause(); // detenerlo primero
      }
      controller.dispose(); // liberar recursos
    }
    _controllersVideos.clear();
  }
}
