import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';

import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/global_widgets/message_info.dart';

import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ListFormIdConnections {
  late final ListFormIdPage _listFormIdPage;
  ListFormIdPage get listFormIdPage => _listFormIdPage;

  bool _loading = true;
  bool get loading => _loading;

  final TextEditingController _idDeleteController = TextEditingController();
  TextEditingController get idDeleteController => _idDeleteController;

  ListFormIdConnections() {
    _listFormIdPage = Get.find<ListFormIdPage>();
  }

  void deleteIdForms(String idsString) {
    if (idsString.trim().isEmpty) {
      ErrorUtilPopup.popUpError("Por favor ingresa al menos un ID.");
      return;
    }

    Get.dialog(
      barrierDismissible: false,
      Center(
        child: MessageInfo(
          typeMessage: "TwoOptions",
          text: "¿Estás seguro de que deseas borrar el(los) formulario(s)?",
          messageOne: "Sí, deseo borrar el(los) formulario(s).",
          messageTwo: "No, deseo conservar el(los) formulario(s).",
          onTap: () async {
            Get.back();
            await deleteIds(idsString);
          },
          onTap2: () {
            Get.back();
          },
        ),
      ),
    );
  }

  Future<void> deleteIds(String idsString) async {
    List<int> idsList = [];
    try {
      idsList =
          idsString
              .split(',')
              .where(
                (e) => e.trim().isNotEmpty,
              ) // Filtra si hay comas seguidas (ej: "16,,17")
              .map((e) => int.parse(e.trim()))
              .toList();
    } catch (e) {
      ErrorUtilPopup.popUpError("Formato de IDs inválido.");
      return;
    }

    // Si después de limpiar quedó vacío, detenemos la ejecución
    if (idsList.isEmpty) return;

    _listFormIdPage.openDialogLoader(colorLoader: ColorLoader.red);
    try {
      final response = await GeoAnemiaServices.instance.postAdminDelete(
        idsToDelete: idsList,
      );
      _listFormIdPage.closeDialogLoader();
      /*Get.snackbar(
        "Éxito",
        "${response.detail} con los id ${response.deletedFormResponses}",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: MyColors.instance.redEA132D,
        colorText: MyColors.instance.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 3),
      );*/
      // 2. Evaluamos qué nos respondió el backend
      final bool hasDeleted =
          response.deletedFormResponses != null &&
          response.deletedFormResponses!.isNotEmpty;
      final bool hasNotFound =
          response.notFound != null && response.notFound!.isNotEmpty;

      // Caso A: No borró NADA porque los IDs no existen
      if (!hasDeleted && hasNotFound) {
        ErrorUtilPopup.popUpError(
          "No se encontró ningún formulario para borrar con los IDs: ${response.notFound!.join(', ')}.",
          showRawMessage: true,
          title: "Formularios no encontrados",
        );
        return; // Terminamos la ejecución aquí
      }

      // Caso B: Borró todo o al menos borró una parte (éxito parcial)
      String mensajeResultado = "";
      if (hasDeleted) {
        mensajeResultado +=
            "Borrado(s): ${response.deletedFormResponses!.join(', ')}.\n";

        _idDeleteController.clear();
      }
      if (hasNotFound) {
        mensajeResultado += "No encontrados: ${response.notFound!.join(', ')}.";
      }

      // 3. Mostramos el resultado
      Get.snackbar(
        hasNotFound ? "Éxito Parcial" : "Éxito",
        mensajeResultado.trim(),
        snackPosition: SnackPosition.BOTTOM,
        // Si hubo no encontrados, podríamos cambiar el color a uno de advertencia (opcional)
        backgroundColor: MyColors.instance.redEA132D,
        colorText: MyColors.instance.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(
          seconds: 4,
        ), // Le damos 1 segundo más para leer si el texto es largo
      );
    } on GeoAnemiaException catch (e) {
      _listFormIdPage.closeDialogLoader();
      ErrorUtilPopup.popUpError(
        e.msg,
        showRawMessage: true,
        title: "Error al borrar formularios.",
      );
    } catch (e) {
      _listFormIdPage.closeDialogLoader();
      ErrorUtilPopup.popUpError("Error inesperado", showRawMessage: true);
    }
  }
}
