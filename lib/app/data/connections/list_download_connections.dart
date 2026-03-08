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
      // Reiniciamos lista antes de llenarla
      monthYearList = [];
      // Agregamos opción por defecto
      //monthYearList.add("Periodo (mm-aa)");
      monthYearList.add("Todos");
      for (var year in listYear.reversed) {
        for (var month in listMonth) {
          monthYearList.add("${month[0]}-$year");
        }
      }
      // Para los centros de salud
      /*listHealthCenter = [];
      listHealthCenter = _monthnYearDistrictModel.general!["Centro de Salud"]!;
      listHealthCenter.insert(0, "Centro de Salud");*/
      listDistrict = [];
      listDistrict = _monthnYearDistrictModel.general!["Distrito"]!;
      //listDistrict.insert(0, "Distrito");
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
      //Get.back();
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
    /* if (selectedPeriod == "Periodo (mm-aa)") {
      selectMonth = "";
      selectYear = "";
    }
    if (selectDistrict == "Distrito") {
      selectDistrict = "";
    }*/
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
    /*if (selectedPeriod == "Periodo (mm-aa)") {
      selectMonth = "";
      selectYear = "";
    }
    if (selectDistrict == "Distrito") {
      selectDistrict = "";
    }*/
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

  /*void tapDownload(String district, int month, int year) async {
    _listDownloadPage.openDialogLoader();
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
            text: "Ocurrió un error al descargar el archivo",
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
  }*/
  void tapDownload(String district, int month, int year) async {
    _listDownloadPage.openDialogLoader();

    try {
      // 1. Intentamos hacer la descarga
      rootExcel = await GeoAnemiaServices.instance.downloadExcelDistrictPeriod(
        district,
        month,
        year,
      );

      // 2. ¡La petición terminó bien! Cerramos el loader AQUÍ.
      _listDownloadPage.closeDialogLoader();

      // 3. Evaluamos si el usuario canceló al elegir la ruta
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
      // 4. Hubo un error de API/Red. ¡Cerramos el loader primero!
      _listDownloadPage.closeDialogLoader();

      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: e.toString(), // Mensaje de error traducido
            button: MyImages.instance.buttonBack,
            onTap: () {
              Get.back();
            },
          ),
        ),
      );
    } catch (e) {
      // 5. Cierre de seguridad por si ocurre un error raro no controlado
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

  /*void tapTotalDownload(String district, String month, String year) async {
    if (month == "Todos") {
      month = "all";
    }
    if (year == "Todos") {
      year = "all";
    }
    _listDownloadPage.openDialogLoader();
    rootExcel = await GeoAnemiaServices.instance
        .downloadExcelTotalDistrictPeriod(district, month, year);
    _listDownloadPage.closeDialogLoader();
    if (rootExcel == "null") {
      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: "Ocurrió un error al descargar el archivo",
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
  }*/
  void tapTotalDownload(String district, String month, String year) async {
    // 1. Transformación de datos (Está perfecto que vaya antes del try-catch)
    if (month == "Todos") {
      month = "all";
    }
    if (year == "Todos") {
      year = "all";
    }

    // 2. Abrimos el loader
    _listDownloadPage.openDialogLoader();

    try {
      // 3. Intentamos descargar
      rootExcel = await GeoAnemiaServices.instance
          .downloadExcelTotalDistrictPeriod(district, month, year);

      // 4. ¡Éxito en la red! Cerramos el loader inmediatamente.
      _listDownloadPage.closeDialogLoader();

      // 5. Evaluamos cancelación o éxito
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
      // 6. Error controlado: Cerramos el loader y mostramos el mensaje
      _listDownloadPage.closeDialogLoader();

      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: e.toString(), // Mensaje que viene del backend/servicio
            button: MyImages.instance.buttonBack,
            onTap: () {
              Get.back();
            },
          ),
        ),
      );
    } catch (e) {
      // 7. Paracaídas de emergencia: Cerramos el loader ante errores raros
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
