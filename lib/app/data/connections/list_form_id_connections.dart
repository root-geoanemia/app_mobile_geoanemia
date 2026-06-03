import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';

import 'package:geo_anemia/app/data/models/list_nurses_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/global_widgets/message_info.dart';
import 'package:geo_anemia/app/global_widgets/message_info_loading.dart';

import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ListFormIdConnections {
  late final ListFormIdPage _listFormIdPage;
  ListFormIdPage get listFormIdPage => _listFormIdPage;

  bool _loading = true;
  bool get loading => _loading;

  List<ListNursesModel> _listNurses = [];
  List<ListNursesModel> get listNurses => _listNurses;

  final TextEditingController _searchIdController = TextEditingController();
  TextEditingController get searchIdController => _searchIdController;

  ListFormIdConnections() {
    _listFormIdPage = Get.find<ListFormIdPage>();
  }

  Future<void> getAllListNurse() async {
    _loading = true;

    try {
      final response = await GeoAnemiaServices.instance.getAllListNurse();
      _listNurses = response;
      _loading = false;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  void deleteAllResponseNurse() {
    Get.dialog(
      barrierDismissible: false,
      Center(
        child: MessageInfo(
          typeMessage: "TwoOptions",
          text: "¿Estás seguro de que deseas borrar todos los formularios?",
          messageOne: "Sí, deseo borrar todos los formularios.",
          messageTwo: "No, deseo conservar los formularios.",
          onTap: () {
            Get.back();
            _eraseAllAnswers();
          },
          onTap2: () {
            Get.back();
          },
        ),
      ),
    );
  }

  void _eraseAllAnswers() async {
    RxDouble progress = 0.0.obs;

    // Mostrar dialog con barra de progreso
    Get.dialog(
      barrierDismissible: false,
      Center(child: MessageInfoLoading(progress: progress)),
    );

    try {
      // Simular progreso mientras backend responde

      Future backendCall = GeoAnemiaServices.instance.deleteAllResponseNurse();
      /*Future backendCall = Future.delayed(
        const Duration(seconds: 3),
        //() => throw Exception("Simulated backend error"),
      );*/
      while (progress.value < 0.9) {
        await Future.delayed(const Duration(milliseconds: 200));
        progress.value += 0.08;
      }
      await backendCall;
      progress.value = 1.0;
      await Future.delayed(const Duration(milliseconds: 500));
      Get.back();
      Get.snackbar(
        "Éxito",
        "Todas las respuestas fueron eliminadas correctamente",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: MyColors.instance.redEA132D,
        colorText: MyColors.instance.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 3),
      );
    } on GeoAnemiaException catch (e) {
      if (e.msg ==
          "No se encontraron registros para la enfermera con ID None.") {
        Get.back();
        Get.snackbar(
          "Registros no encontrados",
          "No existen registros para eliminar",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: MyColors.instance.redEA132D,
          colorText: MyColors.instance.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 3),
        );
        return;
      }

      Get.back();
      Get.snackbar(
        "Error",
        "Ocurrió un problema al borrar las respuestas, inténtelo de nuevo",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: MyColors.instance.redEA132D,
        colorText: MyColors.instance.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      // ✅ Este catch genérico atrapa cualquier OTRO error (ej. se cayó el internet, error de formato, etc.)
      Get.back();
      Get.snackbar(
        "Error",
        "Ocurrió un error inesperado.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: MyColors.instance.redEA132D,
        colorText: MyColors.instance.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 3),
      );
    }
  }

  void deleteResponseNurse(int id) {
    Get.dialog(
      barrierDismissible: false,
      Center(
        child: MessageInfo(
          typeMessage: "TwoOptions",
          text: "¿Estás seguro de que deseas borrar los formularios?",
          messageOne: "Sí, deseo borrar todos los formularios.",
          messageTwo: "No, deseo conservar los formularios.",
          onTap: () async {
            Get.back();
            await deleteResponse(id);
          },
          onTap2: () {
            Get.back();
          },
        ),
      ),
    );
  }

  Future<void> deleteResponse(int id) async {
    _listFormIdPage.openDialogLoader(colorLoader: ColorLoader.red);
    try {
      await GeoAnemiaServices.instance.deleteResponseNurse(idNurse: id);
      _listFormIdPage.closeDialogLoader();
      Get.snackbar(
        "Éxito",
        "Todas las respuestas de esta enfermera fueron eliminadas correctamente",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: MyColors.instance.redEA132D,
        colorText: MyColors.instance.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 3),
      );
    } on GeoAnemiaException catch (e) {
      _listFormIdPage.closeDialogLoader();
      ErrorUtilPopup.popUpError(
        e.msg,
        showRawMessage: true,
        title: "No existen registros",
      );
    } catch (e) {
      _listFormIdPage.closeDialogLoader();
      ErrorUtilPopup.popUpError("Error inesperado", showRawMessage: true);
    }
  }

  Future<void> getSearchId(String search) async {
    _loading = true;
    try {
      /*final response = await GeoAnemiaServices.instance.getSearchId(search);
      _listNurses = response;
      _loading = false;*/
      Get.find<ListFormIdController>().update();
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }
}
