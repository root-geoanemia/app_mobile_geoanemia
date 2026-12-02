import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/models/detail_survey_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class DetailSurveyConnections {
  late final DetailSurveyPage _detailSurveyPage;
  DetailSurveyPage get detailSurveyPage => _detailSurveyPage;

  bool _loading = true;
  bool get loading => _loading;
  int idDetailSurvey = 0;

  DetailSurveyModel _detailSurveyModel = DetailSurveyModel();
  DetailSurveyModel get detailSurveyModel => _detailSurveyModel;

  DetailSurveyConnections() {
    _detailSurveyPage = Get.find<DetailSurveyPage>();
  }

  void initVariables() {
    idDetailSurvey = Get.arguments;
  }

  Future<void> getDetailSurvey() async {
    _loading = true;

    try {
      final response = await GeoAnemiaServices.instance.getDetailSurvey(
        idSurvey: idDetailSurvey,
      );
      _detailSurveyModel = response;
      _loading = false;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }
}
