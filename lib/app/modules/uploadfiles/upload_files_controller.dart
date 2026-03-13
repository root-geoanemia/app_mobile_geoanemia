import 'package:geo_anemia/app/data/connections/upload_files_connections.dart';

import 'package:get/get.dart';

class UploadFilesController extends GetxController {
  late UploadFilesConnections _uploadFilesConnections;
  UploadFilesConnections get uploadFilesConnections => _uploadFilesConnections;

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

  Future<void> refreshData() async {
    await _listFilesDownloads(showLoader: false);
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
}
