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
  }

  void uploadFiles() {
    uploadFilesConnections.uploadFile();
    update();
  }

  void downloadFile() {
    uploadFilesConnections.downloadFile();
    update();
  }
}
