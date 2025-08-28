import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/models/all_surveys_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ListDownloadConnections {
  late final ListDownloadPage _listDownloadPage;
  ListDownloadPage get listDownloadPage => _listDownloadPage;

  bool _loading = true;
  bool get loading => _loading;

  List<AllSurveysModel> _listDownload = [];
  List<AllSurveysModel> get listDownload => _listDownload;

  final TextEditingController _searchDateController = TextEditingController();
  TextEditingController get searchDateController => _searchDateController;

  ListDownloadConnections() {
    _listDownloadPage = Get.find<ListDownloadPage>();
  }

  Future<void> getAllDownload() async {
    _loading = true;
    try {
      final response = await GeoAnemiaServices.instance.getAllSurveys();
      _listDownload = response;
      _loading = false;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  Future<void> getSearchDate(String search) async {
    _loading = true;
    try {
      /*final response = await GeoAnemiaServices.instance.getSearchCalendar(
        search: search,
      );
      _listSurveys = response;*/
      _searchDateController.clear();
      _loading = false;
      Get.find<ListDownloadController>().update();
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  void tapDownload(int idDetailSurvey) {}
}
