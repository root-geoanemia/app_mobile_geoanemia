import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';

import 'package:geo_anemia/app/data/models/all_info_videos_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class InfoRecipesConnections {
  late final InfoRecipesPage _infoRecipesPage;
  InfoRecipesPage get infoRecipesPage => _infoRecipesPage;

  bool _loading = false;
  bool get loading => _loading;

  List<dynamic> listRecipes = [];

  InfoRecipesConnections() {
    _infoRecipesPage = Get.find<InfoRecipesPage>();
  }

  /*Future<void> getAllInfoVideos() async {
    _loading = true;

    try {
      final response = await GeoAnemiaServices.instance.getAllInfoVideos();
      _listVideos = response;
      _loading = false;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }
  */

  void goToDetailVideo(int idDetailVideo) {
    Get.toNamed(AppRoutes.instance.detailVideo, arguments: idDetailVideo);
  }
}
