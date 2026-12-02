import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';

import 'package:geo_anemia/app/data/models/all_info_videos_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class InfoRecipesConnections {
  late final InfoRecipesPage _infoRecipesPage;
  InfoRecipesPage get infoRecipesPage => _infoRecipesPage;

  bool _loading = false;
  bool get loading => _loading;

  List<dynamic> listRecipes = [];

  InfoRecipesConnections() {
    _infoRecipesPage = Get.find<InfoRecipesPage>();
  }

  Future<void> goToDownloadPdf(int idPdf) async {
    String url;

    switch (idPdf) {
      case 1:
        url =
            'https://drive.google.com/file/d/1WcwPur2_tJAqKVUWbY86e4hggH77jafq/view?usp=sharing';
        break;
      case 2:
        url =
            'https://drive.google.com/file/d/1rlZ61xPk1ljcKqCEb6XEaXe-9TGS1PpQ/view?usp=sharing';
        break;
      case 3:
        url =
            'https://drive.google.com/file/d/1GYCO3BeLDZbrVTAZHDDqQ0BG0_IyBKt7/view?usp=sharing';
        break;
      default:
        return;
    }

    final uri = Uri.parse(url);

    if (!await launchUrl(
      uri,
      mode: LaunchMode.externalApplication, // abre navegador
    )) {
      throw 'No se pudo abrir el PDF';
    }
  }

  void goToPopImage(int idImage) {
    String imagePath;

    switch (idImage) {
      case 1:
        imagePath = MyImages.instance.alimentos;
        break;
      case 2:
        imagePath = MyImages.instance.trataAnemia;
        break;
      case 3:
        imagePath = MyImages.instance.porciones;
        break;
      case 4:
        imagePath = MyImages.instance.queAnemia;
        break;
      default:
        return;
    }

    Get.dialog(
      Dialog(
        insetPadding: const EdgeInsets.all(15),
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.asset(imagePath, fit: BoxFit.contain),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Get.back(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
