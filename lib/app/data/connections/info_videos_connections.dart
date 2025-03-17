import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class InfoVideosConnections {
  late final InfoVideosPage _infoVideosPage;
  InfoVideosPage get infoVideosPage => _infoVideosPage;

  InfoVideosConnections() {
    _infoVideosPage = Get.find<InfoVideosPage>();
  }
}
