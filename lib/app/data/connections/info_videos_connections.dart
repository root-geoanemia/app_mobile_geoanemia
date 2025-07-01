import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/models/all_information_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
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

  List<AllInformationModel> _allInformationModel = [];
  List<AllInformationModel> get allInformationModel => _allInformationModel;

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

  Future<void> getAllInfo() async {
    _loading = true;
    try {
      final response = await GeoAnemiaServices.instance.getAllInformation();
      _loading = false;
      print("Esta es la respuesta:$response");
      _allInformationModel = response;
    } on GeoAnemiaException catch (e) {
      log("$e");
    }
  }
}
