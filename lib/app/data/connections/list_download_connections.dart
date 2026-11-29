import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';

import 'package:geo_anemia/app/data/models/list_download_model.dart';
import 'package:geo_anemia/app/data/models/month_year_district_model.dart';
import 'package:geo_anemia/app/data/models/total_download_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/global_widgets/message_info.dart';
import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ListDownloadConnections {
  late final ListDownloadPage _listDownloadPage;
  ListDownloadPage get listDownloadPage => _listDownloadPage;

  bool _loading = true;
  bool get loading => _loading;

  List<ListDownloadModel> _listDownload = [];
  List<ListDownloadModel> get listDownload => _listDownload;
  List<TotalDownloadModel> _listTotalDownload = [];
  List<TotalDownloadModel> get listTotalDownload => _listTotalDownload;

  MonthnYearDistrictModel _monthnYearDistrictModel = MonthnYearDistrictModel();
  MonthnYearDistrictModel get monthnYearDistrictModel =>
      _monthnYearDistrictModel;

  List listMonth = [];
  List listYear = [];
  List listHealthCenter = [];
  List listDistrict = [];
  List<String> monthYearList = [];

  String selectDistrict = "";
  String selectMonth = "";
  String selectYear = "";
  String selectedPeriod = "";

  String rootExcel = "";

  ListDownloadConnections() {
    _listDownloadPage = Get.find<ListDownloadPage>();
  }

  Map<String, int>? parseMonthYear(String? value) {
    if (value == null || value == "Periodo (mm-aa)") return null;

    final parts = value.split("-");
    if (parts.length != 2) return null;

    final month = int.tryParse(parts[0]) ?? 0;
    final year = int.tryParse(parts[1]) ?? 0;

    return {"month": month, "year": year};
  }

  /// Métodos para manejar los dropdowns
  void setPeriod(String? value) {
    selectedPeriod = value!;
    getAllDownloadFilter();
    getDownloadTotalFilter();
  }

  void setDistrict(String? value) {
    selectDistrict = value!;
    getAllDownloadFilter();
    getDownloadTotalFilter();
  }

  Future<void> getPeriodDistrict() async {
    _loading = true;
    try {
      final response = await GeoAnemiaServices.instance.getPeriodDistrict();
      _monthnYearDistrictModel = response;
      listMonth = _monthnYearDistrictModel.months!;
      listYear = _monthnYearDistrictModel.years!;

      monthYearList = [];

      monthYearList.add("Todos");
      for (var year in listYear.reversed) {
        for (var month in listMonth) {
          monthYearList.add("${month[0]}-$year");
        }
      }

      listDistrict = [];
      listDistrict = _monthnYearDistrictModel.general!["Distrito"]!;

      listDistrict.insert(0, "Todos");

      _loading = false;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  Future<void> getDownloadTotal() async {
    _loading = true;
    try {
      final response = await GeoAnemiaServices.instance.getDownloadTotal();
      _listTotalDownload = response;
      _loading = false;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  Future<void> getDownloadTotalFilter() async {
    _listDownloadPage.openDialogLoader();
    final selected = selectedPeriod;
    final parsed = parseMonthYear(selected);
    if (parsed != null) {
      selectMonth = parsed["month"].toString();
      selectYear = parsed["year"].toString();
    }

    if (selectedPeriod == "Todos") {
      selectMonth = "";
      selectYear = "";
    }
    if (selectDistrict == "Todos") {
      selectDistrict = "";
    }
    try {
      final response = await GeoAnemiaServices.instance.getDownloadTotalFilter(
        selectMonth,
        selectYear,
        selectDistrict,
      );
      _listTotalDownload = response;
      _listDownloadPage.closeDialogLoader();
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    } finally {
      Get.find<ListDownloadController>().update();
      _listDownloadPage.closeDialogLoader();
    }
  }

  Future<void> getAllDownload() async {
    _loading = true;
    try {
      final response = await GeoAnemiaServices.instance.getAllDownload();
      _listDownload = response;
      _loading = false;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  Future<void> getAllDownloadFilter() async {
    _listDownloadPage.openDialogLoader();
    final selected = selectedPeriod; // ej: "03-2025"
    final parsed = parseMonthYear(selected);
    if (parsed != null) {
      selectMonth = parsed["month"].toString();
      selectYear = parsed["year"].toString();
    }

    if (selectedPeriod == "Todos") {
      selectMonth = "";
      selectYear = "";
    }
    if (selectDistrict == "Todos") {
      selectDistrict = "";
    }
    try {
      final response = await GeoAnemiaServices.instance.getAllDownloadFilter(
        selectMonth,
        selectYear,
        selectDistrict,
      );
      _listDownload = response;
      _listDownloadPage.closeDialogLoader();
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    } finally {
      Get.find<ListDownloadController>().update();
      _listDownloadPage.closeDialogLoader();
    }
  }

  void tapDownload(String district, int month, int year) async {
    _listDownloadPage.openDialogLoader();

    try {
      rootExcel = await GeoAnemiaServices.instance.downloadExcelDistrictPeriod(
        district,
        month,
        year,
      );

      _listDownloadPage.closeDialogLoader();

      if (rootExcel == "null") {
        Get.dialog(
          barrierDismissible: false,
          Center(
            child: MessageInfo(
              text: "No se seleccionó ninguna ruta o se canceló la descarga",
              button: MyImages.instance.buttonBack,
              onTap: () {
                Get.back();
              },
            ),
          ),
        );
      } else {
        Get.snackbar(
          "Descarga completada",
          "El archivo se descargó exitosamente",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: MyColors.instance.redEA132D,
          colorText: MyColors.instance.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 3),
        );
      }
    } on GeoAnemiaException catch (e) {
      _listDownloadPage.closeDialogLoader();

      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: e.toString(),
            button: MyImages.instance.buttonBack,
            onTap: () {
              Get.back();
            },
          ),
        ),
      );
    } catch (e) {
      _listDownloadPage.closeDialogLoader();

      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: "Ocurrió un error inesperado al descargar el archivo.",
            button: MyImages.instance.buttonBack,
            onTap: () {
              Get.back();
            },
          ),
        ),
      );
    }
  }

  void tapTotalDownload(String district, String month, String year) async {
    if (month == "Todos") {
      month = "all";
    }
    if (year == "Todos") {
      year = "all";
    }

    _listDownloadPage.openDialogLoader();

    try {
      rootExcel = await GeoAnemiaServices.instance
          .downloadExcelTotalDistrictPeriod(district, month, year);

      _listDownloadPage.closeDialogLoader();

      if (rootExcel == "null") {
        Get.dialog(
          barrierDismissible: false,
          Center(
            child: MessageInfo(
              text: "No se seleccionó ninguna ruta o se canceló la descarga",
              button: MyImages.instance.buttonBack,
              onTap: () {
                Get.back();
              },
            ),
          ),
        );
      } else {
        Get.snackbar(
          "Descarga completada",
          "El archivo se descargó exitosamente",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: MyColors.instance.redEA132D,
          colorText: MyColors.instance.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 3),
        );
      }
    } on GeoAnemiaException catch (e) {
      _listDownloadPage.closeDialogLoader();

      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: e.toString(),
            button: MyImages.instance.buttonBack,
            onTap: () {
              Get.back();
            },
          ),
        ),
      );
    } catch (e) {
      _listDownloadPage.closeDialogLoader();

      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: "Ocurrió un error inesperado al descargar el archivo.",
            button: MyImages.instance.buttonBack,
            onTap: () {
              Get.back();
            },
          ),
        ),
      );
    }
  }
}
