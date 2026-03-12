import 'package:flutter/material.dart' show VoidCallback;
import 'package:geo_anemia/app/data/others/dialog_error.dart';

import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:get/get.dart';

class ErrorUtilPopup {
  static void popUpError(
    String message, {
    String? title,
    String button = "Continuar",
    VoidCallback? onTapButton,
    bool hasX = true,
    bool dismissible = true,
    bool payment = false,
    bool isOnlyTap = false,
    bool showRawMessage = false,
  }) {
    Get.dialog(
      DialogOneButton(
        /*title:
            title == null
                ? ErrorUtilPopup.getErrorTitle(message)
                : ErrorUtilPopup.getErrorTitle(title),*/
        title: title ?? ErrorUtilPopup.getErrorTitle(message),
        subtitle:
            (payment || showRawMessage)
                ? message
                : ErrorUtilPopup.getErrorMessage(message),
        hasX: !message.contains('NOT_INTERNET_EXCEPTION') && hasX,
        buttonText:
            message.contains('NOT_INTERNET_EXCEPTION')
                ? "Volver a intentar"
                : (message == 'INACTIVE' || message == 'REJECTED')
                ? "Contáctanos"
                : button,
        onTap: () {
          if (message == 'UNAUTHORIZED') {
            Get.offAllNamed(AppRoutes.instance.splash);
          } else if (onTapButton != null) {
            onTapButton();
          } else {
            Get.back();
          }
        },
        isOnlyTap: isOnlyTap,
      ),
      barrierDismissible: dismissible,
    );
  }

  static String getErrorTitle(String msg) {
    String value = '';

    switch (msg) {
      case 'INVALID_CREDENTIALS':
        value = "Credenciales incorrectas";
        break;
      default:
        value = "Error";
        break;
    }

    return value;
  }

  static String getErrorMessage(String msg) {
    String value = '';

    switch (msg) {
      case 'INVALID_CREDENTIALS':
        value = "Ingresaste tu correo o contraseña incorrecta.";
        break;
      default:
        value =
            msg.trim().isNotEmpty
                ? msg
                : "Ocurrió un error. Intenta nuevamente.";
        break;
    }

    return value;
  }
}
