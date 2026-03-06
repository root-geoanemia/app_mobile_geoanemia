import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/models/upload_file_model.dart';
import 'package:geo_anemia/app/global_widgets/message_info.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class UploadFilesConnections {
  late final UploadFilesPage _uploadFilesPage;
  UploadFilesPage get uploadFilesPage => _uploadFilesPage;

  bool _loading = true;
  bool get loading => _loading;

  String rootExcel = "";

  double _sizeKbs = 0;
  final int maxSizeKbs = 1048576;
  File? fileDocument;

  bool _isValidDocument = false;
  bool get isValidDocument => _isValidDocument;
  bool _isFile = false;
  bool get isFile => _isFile;

  UploadFileModel uploadFileModel = UploadFileModel();

  UploadFilesConnections() {
    _uploadFilesPage = Get.find<UploadFilesPage>();
  }

  void downloadFile() async {
    _uploadFilesPage.openDialogLoader();
    rootExcel = await GeoAnemiaServices.instance.downloadExcel(218);
    _uploadFilesPage.closeDialogLoader();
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
  }

  void uploadFile() async {
    _uploadFilesPage.openDialogLoader();

    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xlsx'],
    );

    _uploadFilesPage.closeDialogLoader();

    if (result != null && result.files.single.path != null) {
      final size = result.files.first.size;
      _sizeKbs = size / 1024;
      if (_sizeKbs > maxSizeKbs) {
        Get.back();
        Get.dialog(
          barrierDismissible: false,
          Center(
            child: MessageInfo(
              text:
                  "Tu archivo pesa mas de 5mb, por favor selecciona un archivo más ligero.",
              button: MyImages.instance.buttonBack,
              onTap: () {
                Get.back();
              },
            ),
          ),
        );
      } else {
        fileDocument = File(result.files.single.path!);
        PlatformFile file = result.files.first;
        _isValidDocument = true;
        _isFile = true;
        sendUploadedFile(fileDocument!);
      }
    } else {
      _isValidDocument = false;
      _isFile = false;
      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: "Ocurrió un error al subir el archivo",
            button: MyImages.instance.buttonBack,
            onTap: () {
              Get.back();
            },
          ),
        ),
      );
    }
  }

  void sendUploadedFile(File file) async {
    if (fileDocument == null) {
      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: "Debe seleccionar un archivo para subir",
            button: MyImages.instance.buttonBack,
            onTap: () {
              Get.back();
            },
          ),
        ),
      );
      return;
    }
    try {
      uploadFileModel = await GeoAnemiaServices.instance.uploadFile(file: file);
      if (uploadFileModel.message != "FAILED") {
        Get.snackbar(
          "Subida completada",
          "Archivo recibido. La importación ha comenzado.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: MyColors.instance.redEA132D,
          colorText: MyColors.instance.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.back();
        Get.dialog(
          barrierDismissible: false,
          Center(
            child: MessageInfo(
              text: "Ocurrió un error al subir el archivo",
              button: MyImages.instance.buttonBack,
              onTap: () {
                Get.back();
              },
            ),
          ),
        );
      }
    } on DioException catch (e) {
      // 🕵️‍♂️ AQUÍ ATRAPAMOS EL ERROR 500
      print("🔥 DioException atrapada en UI: ${e.response?.statusCode}");
      print("🔥 Mensaje del backend: ${e.response?.data}");

      /*_mostrarDialogoError(
        "Error del servidor (${e.response?.statusCode}). Revisa que el archivo tenga el formato correcto.",
      );*/
    } catch (e) {
      // 🛡️ AQUÍ ATRAPAMOS CUALQUIER OTRO ERROR (ej. no hay internet, error de mapeo, etc)
      print("🔥 Otro error atrapado: $e");
      //_mostrarDialogoError("Ocurrió un error inesperado al subir el archivo");
    }
  }
}
