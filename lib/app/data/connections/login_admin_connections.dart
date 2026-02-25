import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:geo_anemia/app/util/preferences.dart';
import 'package:get/get.dart';

class LoginAdminConnections {
  late final LoginAdminPage _loginAdminPage;
  LoginAdminPage get loginAdminPage => _loginAdminPage;

  final TextEditingController _passwordController = TextEditingController();
  TextEditingController get passwordController => _passwordController;

  final TextEditingController _nameController = TextEditingController();
  TextEditingController get nameController => _nameController;

  bool _isValidName = false;
  bool get isValidName => _isValidName;
  bool _isValidPassword = false;
  bool get isValidPassword => _isValidPassword;
  bool isVisiblePass = true;
  bool _errorData = false;
  bool get errorData => _errorData;

  FocusNode fieldName = FocusNode();
  FocusNode fieldPassword = FocusNode();

  String token = "";
  String refresh = "";
  String typeAccess = "";

  LoginAdminConnections() {
    _loginAdminPage = Get.find<LoginAdminPage>();
  }

  void tapVisiblePass() {
    isVisiblePass = !isVisiblePass;
  }

  String? validateName(String? nameUser) {
    _errorData = false;
    if (nameUser!.isEmpty) {
      _isValidName = false;
      return "";
    } else {
      _isValidName = true;
      return null;
    }
  }

  String? validatePassword(String? password) {
    if (password!.length < 8) {
      _isValidPassword = false;
      return null;
    } else {
      _isValidPassword = true;
      return null;
    }
  }

  void goToWelcome() {
    Get.toNamed(AppRoutes.instance.welcome, arguments: typeAccess);
  }

  void setLoginAdmin() async {
    _loginAdminPage.openDialogLoader(colorLoader: ColorLoader.red);
    /*try {
      final setLogin = await GeoAnemiaServices.instance.setLoginAdmin(
        email: _nameController.text,
        password: _passwordController.text,
      );
      refresh = setLogin.refresh!;
      token = setLogin.access!;
      typeAccess = setLogin.userType!;
      await Prefs.setString(AppHelpers.instance.tokenKeyPrefs, token);
      _nameController.text = "";
      _passwordController.text = "";
      _loginAdminPage.closeDialogLoader();
      goToWelcome();
    } catch (e) {
      _loginAdminPage.closeDialogLoader();
      ErrorUtilPopup.popUpError("INVALID_CREDENTIALS");
      log("Error en el setLogin connections");
    }
  }*/
    goToWelcome();
    _loginAdminPage.closeDialogLoader();
  }
}
