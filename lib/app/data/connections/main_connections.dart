import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/global_widgets/message_info.dart';
import 'package:geo_anemia/app/global_widgets/message_info_loading.dart';
import 'package:geo_anemia/app/modules/main/widgets/main_sign_off.dart';
import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class MainConnections {
  late final MainPage _mainPage;
  MainPage get mainPage => _mainPage;

  String typeAccess = Get.arguments;
  String rootExcel = "";

  MainConnections() {
    _mainPage = Get.find<MainPage>();
  }

  void goToWelcome() {
    Get.until((route) => Get.currentRoute == AppRoutes.instance.preLogin);
  }

  //Metodos invitado
  void goToAllInfoVideos() {
    Get.toNamed(AppRoutes.instance.infoVideos);
  }

  void goToCalendar() {
    Get.toNamed(AppRoutes.instance.calendar);
  }

  void goToRecipes() {
    Get.toNamed(AppRoutes.instance.infoRecipes);
  }

  void goToProfile() {
    Get.toNamed(AppRoutes.instance.profile);
  }

  //Metodos nurse

  void goToPsychologicalSurvey() {
    Get.toNamed(AppRoutes.instance.phychologicalSurvival);
  }

  void goToListSurveys() {
    Get.toNamed(AppRoutes.instance.listSurveys);
  }

  void goToDownload() {
    Get.toNamed(AppRoutes.instance.listDownload);
  }

  //Metodos Admin

  void goToUploadFiles() {
    Get.toNamed(AppRoutes.instance.uploadFiles);
  }

  void tapToEraseResponseNurses() {
    Get.toNamed(AppRoutes.instance.listResponseNurse);
  }

  void tapEraseAllAnswers() {
    Get.dialog(
      barrierDismissible: false,
      Center(
        child: MessageInfo(
          typeMessage: "TwoOptions",
          text: "¿Estás seguro de que deseas borrar todas las respuestas?",
          messageOne: "Sí, deseo borrar todas las respuestas.",
          messageTwo: "No, deseo conservar las respuestas.",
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

      Future backendCall = GeoAnemiaServices.instance.deleteAllResponseForms();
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
    } catch (e) {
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
    }
  }

  /*void tapDownloadTemplate() async {
    _mainPage.openDialogLoader();
    rootExcel = await GeoAnemiaServices.instance.downloadTemplateExcel();
    _mainPage.closeDialogLoader();
    if (rootExcel == "null") {
      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text:
                "Ocurrió un error al descargar la plantilla, inténtelo de nuevo",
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
        "La plantilla se descargó exitosamente",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: MyColors.instance.redEA132D,
        colorText: MyColors.instance.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 3),
      );
    }
  }*/
  void tapDownloadTemplate() async {
    _mainPage.openDialogLoader();

    try {
      rootExcel = await GeoAnemiaServices.instance.downloadTemplateExcel();

      // 3. ¡La petición terminó! Cerramos el loader inmediatamente.
      _mainPage.closeDialogLoader();

      // 4. Evaluamos si se guardó el archivo o si el usuario canceló
      if (rootExcel == "null") {
        Get.dialog(
          barrierDismissible: false,
          Center(
            child: MessageInfo(
              // Sugerencia: Actualicé un poco el texto porque el "null"
              // suele significar que el usuario canceló la ventana de guardado.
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
          "La plantilla se descargó exitosamente",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: MyColors.instance.redEA132D,
          colorText: MyColors.instance.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 3),
        );
      }
    } on GeoAnemiaException catch (e) {
      // 5. Error controlado (falla en red, backend, etc): Cerramos el loader primero
      _mainPage.closeDialogLoader();

      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: e.toString(), // Muestra el mensaje de error real
            button: MyImages.instance.buttonBack,
            onTap: () {
              Get.back();
            },
          ),
        ),
      );
    } catch (e) {
      // 6. Paracaídas de emergencia: Cerramos loader para errores no previstos
      _mainPage.closeDialogLoader();

      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: "Ocurrió un error inesperado al descargar la plantilla.",
            button: MyImages.instance.buttonBack,
            onTap: () {
              Get.back();
            },
          ),
        ),
      );
    }
  }

  //Metodos generales
  void goToSignOffDialog() {
    Get.dialog(barrierDismissible: false, const Center(child: MainSignOff()));
  }

  void tapSignOff() async {
    //Prefs.remove(AppHelpers.instance.rememberMe);
    Get.offAllNamed(AppRoutes.instance.splash);
  }
}
