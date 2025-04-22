import 'package:flutter/material.dart';
import 'package:geo_anemia/app/global_widgets/dialog_loader.dart';
import 'package:get/get.dart';


import '../../util/exports.dart';

abstract mixin class DialogApi {
  void openDialogLoader({ColorLoader? colorLoader}) {
    //log('OPEN DIALOG LOADER');
    Color? color;

    switch (colorLoader) {
      case ColorLoader.white:
        color = Colors.white;
        break;
      case ColorLoader.blue:
        color = MyColors.instance.redEA132D;
        break;
      default:
    }

    if (!Get.isSnackbarOpen) {
      Get.dialog(DialogLoader(color: color),
          barrierColor: Colors.black12, barrierDismissible: false);
    }
  }

  void closeDialogLoader({bool closeOverlays = false}) {
    if (Get.isDialogOpen ?? false) {
      Get.back(closeOverlays: closeOverlays);
    }
  }
}
