import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/models/all_surveys_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/global_widgets/message_info.dart';
import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ListSurveysConnections {
  late final ListSurveyPage _listSurveyPage;
  ListSurveyPage get listSurveyPage => _listSurveyPage;

  bool _loading = true;
  bool get loading => _loading;

  List<AllSurveysModel> _listSurveys = [];
  List<AllSurveysModel> get listSurveys => _listSurveys;

  final TextEditingController _searchDniController = TextEditingController();
  TextEditingController get searchDniController => _searchDniController;

  String rootExcel = "";

  ListSurveysConnections() {
    _listSurveyPage = Get.find<ListSurveyPage>();
  }

  Future<void> getAllSurveys() async {
    _loading = true;

    try {
      final response = await GeoAnemiaServices.instance.getAllSurveys();
      _listSurveys = response;
      _loading = false;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  Future<void> getSearchDni(String search) async {
    _loading = true;
    try {
      final response = await GeoAnemiaServices.instance.getSearchDni(search);
      _listSurveys = response;
      //_searchDniController.clear();
      _loading = false;
      Get.find<ListSurveyController>().update();
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  /*void downloadSurvey(int idDetailSurvey) async {
    _listSurveyPage.openDialogLoader();
    rootExcel = await GeoAnemiaServices.instance.downloadExcel(idDetailSurvey);
    _listSurveyPage.closeDialogLoader();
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
  void downloadSurvey(int idDetailSurvey) async {
    _listSurveyPage.openDialogLoader();

    try {
      // 1. Intentamos hacer la descarga
      rootExcel = await GeoAnemiaServices.instance.downloadExcel(
        idDetailSurvey,
      );
      _listSurveyPage.closeDialogLoader();
      // 2. Evaluamos el resultado manual que definiste en tu servicio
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
      // 3. Atrapamos el error real del servidor o de red
      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: e.toString(), // Mostramos el mensaje de error de tu excepción
            button: MyImages.instance.buttonBack,
            onTap: () {
              Get.back();
            },
          ),
        ),
      );
    } catch (e) {
      // 5. Buena práctica: Atrapar cualquier otro error no controlado
      _listSurveyPage.closeDialogLoader();
      // Opcional: Mostrar un error genérico aquí si ocurre algo raro
    }
  }

  void goToUpdateSurvey(int idSurvey) {
    Get.toNamed(AppRoutes.instance.updateSurvey, arguments: idSurvey)?.then((
      value,
    ) {
      Get.find<ListSurveyController>().onReady();
    });
  }
}
