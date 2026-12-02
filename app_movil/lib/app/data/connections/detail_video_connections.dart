import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/models/detail_video_model.dart';

import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';

import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class DetailVideoConnections {
  late final DetailVideoPage _detailVideoPage;
  DetailVideoPage get detailVideoPage => _detailVideoPage;

  bool get loading => _loadingData || _initializingVideos;
  bool _initializingVideos = false;
  bool get initializingVideos => _initializingVideos;
  bool _loadingData = true;
  bool get loadingData => _loadingData;
  int idDetailVideo = 0;

  late VideoPlayerController _controllerVideo;
  VideoPlayerController get controllerVideo => _controllerVideo;

  DetailVideoModel _detailVideoModel = DetailVideoModel();
  DetailVideoModel get detailVideoModel => _detailVideoModel;

  DetailVideoConnections() {
    _detailVideoPage = Get.find<DetailVideoPage>();
  }

  void initVariables() {
    idDetailVideo = Get.arguments;
  }

  Future<void> getDetailVideo() async {
    _loadingData = true;
    _initializingVideos = true;
    try {
      final response = await GeoAnemiaServices.instance.getDetailVideo(
        idDetailVideo: idDetailVideo,
      );
      _detailVideoModel = response;

      _loadingData = false;
      Get.find<DetailVideoController>().update();
      await initVideos();

      _initializingVideos = false;
    } on GeoAnemiaException catch (e) {
      _loadingData = false;
      Get.find<DetailVideoController>().update();
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  Future<void> initVideos() async {
    _initializingVideos = true;
    Get.find<DetailVideoController>().update();
    try {
      _controllerVideo = VideoPlayerController.networkUrl(
        Uri.parse(
          _detailVideoModel.url ??
              "https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4",
        ),
      );
      await _controllerVideo
          .initialize(); // Espera a que cada uno se inicialice
    } catch (e) {
      ErrorUtilPopup.popUpError("Error al cargar los videos: $e");
    }
    _initializingVideos = false;
    Get.find<DetailVideoController>().update();
  }

  void disposeVideos() {
    if (_controllerVideo.value.isInitialized) {
      _controllerVideo.pause(); // detenerlo primero
    }
    _controllerVideo.dispose(); // liberar recursos
  }
}
