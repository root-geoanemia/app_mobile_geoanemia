import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/connections/upload_files_connections.dart';

import 'package:get/get.dart';

class UploadFilesController extends GetxController {
  late UploadFilesConnections _uploadFilesConnections;
  UploadFilesConnections get uploadFilesConnections => _uploadFilesConnections;

  bool _isShowingProcessingSnackbar = false;

  @override
  void onInit() {
    super.onInit();
    _uploadFilesConnections = UploadFilesConnections();
  }

  @override
  void onReady() async {
    super.onReady();
    _listFilesDownloads(showLoader: true);
  }

  Future<void> refreshData({bool showLoader = false}) async {
    await _listFilesDownloads(showLoader: showLoader);
  }

  Future<void> _listFilesDownloads({bool showLoader = true}) async {
    await uploadFilesConnections.listFilesDownloads(showLoader: showLoader);
    update();
  }

  void uploadFiles() {
    uploadFilesConnections.uploadFile();
    update();
  }

  void downloadFile(String urlFile) {
    uploadFilesConnections.downloadFile(urlFile);
    update();
  }

  void deleteAllFiles() {
    uploadFilesConnections.deleteAllFiles();
    update();
  }

  void deleteFile(int idFiles) {
    uploadFilesConnections.deleteFile(idFiles);
    update();
  }

  Future<void> handleSafeRefresh() async {
    // Verificamos el candado que creamos en el paso anterior
    if (uploadFilesConnections.isProcessingUpload) {
      if (_isShowingProcessingSnackbar) return;

      _isShowingProcessingSnackbar = true;

      // Si hay OTRO snackbar abierto (como el de "Subida completada"), lo cerramos a la fuerza
      if (Get.isSnackbarOpen) {
        Get.closeAllSnackbars();
        await Future.delayed(const Duration(milliseconds: 150));
      }
      Get.snackbar(
        "Procesando...",
        "El archivo se está procesando en el servidor. Por favor, espera un momento.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
        snackbarStatus: (status) {
          if (status == SnackbarStatus.CLOSED || status == null) {
            _isShowingProcessingSnackbar = false;
          }
        },
      );
      return; // Detenemos la ejecución
    }

    // Si no está procesando, actualizamos la tabla con normalidad
    await refreshData(showLoader: true);
  }
}
