import 'package:flutter/material.dart';
import 'package:geo_anemia/app/global_widgets/message_info.dart';
import 'package:geo_anemia/app/modules/main/widgets/main_sign_off.dart';

import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class PsychologicalSurveyConnections {
  late final PsychologicalSurveyPage _psychologicalSurveyPage;
  PsychologicalSurveyPage get psychologicalSurveyPage =>
      _psychologicalSurveyPage;

  final TextEditingController _dateController = TextEditingController();
  TextEditingController get dateController => _dateController;
  final TextEditingController _textController = TextEditingController();
  TextEditingController get textController => _textController;
  final TextEditingController _emailController = TextEditingController();
  TextEditingController get emailController => _emailController;

  bool _isValidDate = false;
  bool get isValidDate => _isValidDate;
  bool _isValidText = false;
  bool get isValidText => _isValidText;
  bool _isValidEmail = false;
  bool get isValidEmail => _isValidEmail;
  bool _errorData = false;
  bool get errorData => _errorData;
  bool _optionMultiple = false;
  bool get optionMultiple => _optionMultiple;
  bool _isChecked1 = false;
  bool get isChecked1 => _isChecked1;
  bool _isChecked2 = false;
  bool get isChecked2 => _isChecked2;

  FocusNode fieldDate = FocusNode();
  FocusNode fieldText = FocusNode();
  FocusNode fieldEmail = FocusNode();

  String dropDownOptionText = "";

  final scrollController = ScrollController();

  PsychologicalSurveyConnections() {
    _psychologicalSurveyPage = Get.find<PsychologicalSurveyPage>();
  }

  String? validateDate(String? date) {
    _errorData = false;
    if (date!.isEmpty) {
      _isValidDate = false;
      return "";
    } else {
      _isValidDate = true;
      return null;
    }
  }

  String? validateText(String? text) {
    _errorData = false;
    if (text!.isEmpty) {
      _isValidText = false;
      return "";
    } else {
      _isValidText = true;
      return null;
    }
  }

  String? validateEmail(String? email) {
    _errorData = false;
    RegExp emailRegex = RegExp(AppHelpers.instance.regexMail);
    final isEmailValid = emailRegex.hasMatch(email ?? '');
    if (!isEmailValid) {
      _isValidEmail = false;
      return null;
    } else {
      _isValidEmail = true;
      return null;
    }
  }

  void tapMultipleOption() {
    _optionMultiple = !_optionMultiple;
  }

  void dropDownOption(String? selectValue) async {
    if (selectValue is String) {
      dropDownOptionText = selectValue;
    }
  }

  void tapCheck1() {
    _isChecked1 = !_isChecked1;
  }

  void tapCheck2() {
    _isChecked2 = !_isChecked2;
  }

  void goToCancel() {
    Get.back();
  }

  void goToMessageInfo() {
    Get.dialog(
      barrierDismissible: false,
      Center(
        child: /*MessageInfo(
          text: "Encuesta de [DNI] guardada existosamente",
          button: MyImages.instance.buttonOk,
          onTap: () {
            Get.back();
          },
        ),*/ /*MessageInfo(
          text: "Ingrese todos los campos obligatorios marcados con (*)",
          button: MyImages.instance.buttonBack,
          onTap: () {
            Get.back();
          },
        ),*/ MessageInfo(
          text:
              "La encuesta ingresada ya se encuentra registrada. Revisar fecha de inicio",
          button: MyImages.instance.buttonBack,
          onTap: () {
            Get.back();
          },
        ),
      ),
    );
  }
}
