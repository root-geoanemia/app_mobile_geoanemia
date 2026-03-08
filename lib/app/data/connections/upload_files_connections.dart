import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/models/list_files_download_model.dart';
import 'package:geo_anemia/app/data/models/upload_file_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/global_widgets/message_info.dart';
import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

class UploadFilesConnections {
  late final UploadFilesPage _uploadFilesPage;
  UploadFilesPage get uploadFilesPage => _uploadFilesPage;

  bool _loading = true;
  bool get loading => _loading;

  String rootExcel = "";

  double _sizeKbs = 0;
  final int maxSizeKbs = 20240;
  File? fileDocument;

  bool _isValidDocument = false;
  bool get isValidDocument => _isValidDocument;
  bool _isFile = false;
  bool get isFile => _isFile;

  List<ListFilesDownloadsModel> listFilesDownloadsModel =
      <ListFilesDownloadsModel>[];

  UploadFileModel uploadFileModel = UploadFileModel();

  UploadFilesConnections() {
    _uploadFilesPage = Get.find<UploadFilesPage>();
  }

  Future<void> listFilesDownloads({bool showLoader = true}) async {
    if (showLoader) _uploadFilesPage.openDialogLoader();
    try {
      final response = await GeoAnemiaServices.instance.getListFilesDownloads();
      listFilesDownloadsModel = response;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    } finally {
      if (showLoader) _uploadFilesPage.closeDialogLoader();
    }
  }

  void downloadFile(String urlFile) async {
    _uploadFilesPage.openDialogLoader();

    try {
      // 1. Extraemos el nombre y extensión desde la URL
      String fileName = urlFile.split('/').last;
      bool isCsv = fileName.toLowerCase().endsWith('.csv');

      // 2. Descargamos los bytes del archivo (usando Dio directo ya que es una URL absoluta de media)
      final response = await Dio().get(
        urlFile,
        options: Options(responseType: ResponseType.bytes),
      );
      final Uint8List fileBytes = response.data;

      // 3. Preparamos los parámetros del diálogo de guardado
      final params = SaveFileDialogParams(
        data: fileBytes,
        // Filtramos el MIME type dinámicamente según sea CSV o Excel
        mimeTypesFilter: [
          isCsv
              ? "text/csv"
              : "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        ],
        fileName: fileName,
      );

      // 4. Abrimos el diálogo nativo para guardar
      final filePath = await FlutterFileDialog.saveFile(params: params);

      // Cerramos el loader en cuanto el usuario termine (o cancele) el diálogo
      _uploadFilesPage.closeDialogLoader();

      // 5. Validamos el resultado
      if (filePath == null || filePath == "null") {
        // El usuario canceló el cuadro de diálogo
        Get.dialog(
          barrierDismissible: false,
          Center(
            child: MessageInfo(
              text: "Descarga cancelada o no se guardó el archivo",
              button: MyImages.instance.buttonBack,
              onTap: () {
                Get.back();
              },
            ),
          ),
        );
      } else {
        // Guardado exitoso
        Get.snackbar(
          "Descarga completada",
          "El archivo se descargó exitosamente",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor:
              MyColors.instance.redEA132D, // O puedes usar un color verde aquí
          colorText: MyColors.instance.white,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      // Manejo de errores (red, lectura de bytes, etc.)
      _uploadFilesPage.closeDialogLoader();
      log("Error al descargar el archivo: $e");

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
    }
  }

  void uploadFile() async {
    //_uploadFilesPage.openDialogLoader();

    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xlsx'],
    );

    //_uploadFilesPage.closeDialogLoader();

    if (result != null && result.files.single.path != null) {
      final size = result.files.first.size;
      _sizeKbs = size / 1024;
      if (_sizeKbs > maxSizeKbs) {
        //Get.back();
        Get.dialog(
          barrierDismissible: false,
          Center(
            child: MessageInfo(
              text:
                  "Tu archivo pesa mas de 20mb, por favor selecciona un archivo más ligero.",
              button: MyImages.instance.buttonBack,
              onTap: () {
                Get.back();
              },
            ),
          ),
        );
      } else {
        fileDocument = File(result.files.single.path!);
        //PlatformFile file = result.files.first;
        _isValidDocument = true;
        _isFile = true;
        sendUploadedFile(fileDocument!);
      }
    } else {
      _isValidDocument = false;
      _isFile = false;
      log("El usuario canceló el FilePicker");
    }
  }

  /*void sendUploadedFile(File file) async {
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
      log("🔥 DioException atrapada en UI: ${e.response?.statusCode}");
      log("🔥 Mensaje del backend: ${e.response?.data}");
      /*_mostrarDialogoError(
        "Error del servidor (${e.response?.statusCode}). Revisa que el archivo tenga el formato correcto.",
      );*/
    } catch (e) {
      // 🛡️ AQUÍ ATRAPAMOS CUALQUIER OTRO ERROR (ej. no hay internet, error de mapeo, etc)
      log("🔥 Otro error atrapado: $e");
      //_mostrarDialogoError("Ocurrió un error inesperado al subir el archivo");
    }
  }*/

  void sendUploadedFile(File file) async {
    // Validamos que exista el archivo en memoria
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

    _uploadFilesPage.openDialogLoader();

    try {
      // 2. Intentamos la subida
      uploadFileModel = await GeoAnemiaServices.instance.uploadFile(file: file);

      // 3. ¡Terminó la petición de red! Cerramos loader.
      _uploadFilesPage.closeDialogLoader();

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
        await Future.delayed(const Duration(seconds: 2));
        Get.find<UploadFilesController>().refreshData();
      } else {
        Get.dialog(
          barrierDismissible: false,
          Center(
            child: MessageInfo(
              text: "Ocurrió un error al procesar el archivo en el servidor",
              button: MyImages.instance.buttonBack,
              onTap: () {
                Get.back();
              },
            ),
          ),
        );
      }
    } on GeoAnemiaException catch (e) {
      // 4. Error traducido por tu servicio (ej. error de red, token, 500)
      _uploadFilesPage.closeDialogLoader();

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
      // 5. Error inesperado de la aplicación
      _uploadFilesPage.closeDialogLoader();
      log("Otro error atrapado en subida: $e");

      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: "Ocurrió un error inesperado al subir el archivo.",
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
