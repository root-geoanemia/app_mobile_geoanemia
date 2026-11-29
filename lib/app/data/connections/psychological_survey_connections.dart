import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/models/questions_form_model.dart';
import 'package:geo_anemia/app/data/models/response_survey_form_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/global_widgets/message_info.dart';
import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/error_util.dart';

import 'package:geo_anemia/app/util/exports.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class PsychologicalSurveyConnections {
  late final PsychologicalSurveyPage _psychologicalSurveyPage;
  PsychologicalSurveyPage get psychologicalSurveyPage =>
      _psychologicalSurveyPage;

  QuestionsFormModel _questionsFormModel = QuestionsFormModel();
  QuestionsFormModel get questionsFormModel => _questionsFormModel;
  List<QuestionsFormModel> _listQuestionsFormModel = [];
  List<QuestionsFormModel> get listQuestionsFormModel =>
      _listQuestionsFormModel;
  ResponseSurveyForm _responseSurveyForm = ResponseSurveyForm();
  ResponseSurveyForm get responseSurveyForm => _responseSurveyForm;

  bool _loading = true;
  bool get loading => _loading;
  bool isValidForm = false;

  Future<String>? _coordinatesFuture;

  final Map<int, TextEditingController> textControllers = {};
  final Map<int, String?> dropDownValues = {};
  final Map<int, FocusNode> focusNodes = {};
  final Map<int, bool> validationStates = {};
  final Map<int, TextEditingController> dateControllers = {};
  final Map<int, bool> calendarVisibility = {};
  final Map<int, bool> enabledStates = {};

  final scrollController = ScrollController();

  DateTime datenow = DateTime.now();

  String rootExcel = "";

  List<Option> allHealthCenters = [];
  List<Option> filteredHealthCenters = [];
  int districtQuestionId = 1;
  int healthCenterQuestionId = 2;
  int typeDocument = 50;

  bool _hasShownLocationDialog = false;

  StreamSubscription<ServiceStatus>? _gpsStreamSubscription;

  PsychologicalSurveyConnections() {
    _psychologicalSurveyPage = Get.find<PsychologicalSurveyPage>();
  }

  Future<void> getAllQuestionsForm() async {
    _loading = true;

    try {
      final response =
          await GeoAnemiaServices.instance.getAllQuestionsFormFirst();
      _questionsFormModel = response;

      final questions = _questionsFormModel.questions ?? [];
      initDynamicControllers(questions);
      _loading = false;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  void initDynamicControllers(List<Question> questions) {
    for (var question in questions) {
      final id = question.id!;
      if (!textControllers.containsKey(id)) {
        textControllers[id] = TextEditingController();
      }
      if (!focusNodes.containsKey(id)) {
        focusNodes[id] = FocusNode();
      }
      if (!validationStates.containsKey(id)) {
        validationStates[id] = false;
      }
      if (!dateControllers.containsKey(id)) {
        dateControllers[id] = TextEditingController();
      }
      if (!calendarVisibility.containsKey(id)) {
        calendarVisibility[id] = false;
      }
      enabledStates[id] = question.dependsOnQuestion == null;
    }
  }

  void validateField(int id, String value, {bool isRequired = true}) {
    // 🔹 Buscar la pregunta
    final question = _questionsFormModel.questions!.firstWhere(
      (q) => q.id == id,
    );

    if (!isRequired) {
      validationStates[id] = true;
      Get.find<PsychologicalSurveyController>().update();
      return;
    }

    if (question.minLength != null || question.maxLength != null) {
      final len = value.trim().length;
      final min = question.minLength ?? 0;
      final max = question.maxLength ?? 9999;

      validationStates[id] = len >= min && len <= max;

      Get.find<PsychologicalSurveyController>().update();
      return;
    }

    validationStates[id] = value.trim().isNotEmpty;

    Get.find<UpdateSurveyController>().update();
  }

  void toggleCalendarVisibility(int id) {
    calendarVisibility[id] = !calendarVisibility[id]!;
  }

  void selectDate(int id, DateRangePickerSelectionChangedArgs args) {
    if (args.value is DateTime) {
      final selectedDate = args.value as DateTime;
      final formatted = DateFormat('yyyy-MM-dd').format(selectedDate);
      dateControllers[id]?.text = formatted;
      validationStates[id] = true;
      calendarVisibility[id] = false;

      if (id == 10) {
        _calculateAgeInMonths(selectedDate);
      }
    }
  }

  Future<void> fetchLocationAndUpdate(
    TextEditingController urlController,
  ) async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      if (!_hasShownLocationDialog) {
        dialogTurnOnLocation();
        _hasShownLocationDialog = true;
      }

      urlController.text = '';

      _gpsStreamSubscription ??= Geolocator.getServiceStatusStream().listen((
        ServiceStatus status,
      ) {
        if (status == ServiceStatus.enabled) {
          _gpsStreamSubscription?.cancel();
          _gpsStreamSubscription = null;
          fetchLocationAndUpdate(urlController);
        }
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        urlController.text = 'Permiso denegado';
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      urlController.text = 'https://www.google.com/maps';
      return;
    }

    urlController.text = 'Obteniendo coordenadas...';

    Position position = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(accuracy: LocationAccuracy.best),
    );

    urlController.text =
        'https://www.google.com/maps?q=${position.latitude},${position.longitude}';
  }

  void disposeConnections() {
    _gpsStreamSubscription?.cancel();

    textControllers.forEach((key, controller) => controller.dispose());
    dateControllers.forEach((key, controller) => controller.dispose());
    focusNodes.forEach((key, node) => node.dispose());
  }

  void cancelSurvey() {
    Get.until((route) => Get.currentRoute == AppRoutes.instance.main);
  }

  void goToCancel() {
    Get.dialog(
      barrierDismissible: false,
      Center(
        child: MessageInfo(
          text: "¿Estás seguro que quieres cancelar la encuesta?",
          button: MyImages.instance.buttonBack,
          onTap: () {
            cancelSurvey();
          },
          onTap2: () {
            Get.back();
          },
          typeMessage: "TwoOptions",
        ),
      ),
    );
  }

  void validAnswers() {
    isValidForm = true;

    for (var question in _questionsFormModel.questions ?? []) {
      final id = question.id!;
      final required = question.isRequired ?? false;

      if (enabledStates[id] == false) {
        validationStates[id] = true;
        continue;
      }

      String value = '';

      switch (question.typeQuestion) {
        case 'text':
        case 'number':
        case 'url':
          value = textControllers[id]?.text.trim() ?? '';
          break;

        case 'date':
          value = dateControllers[id]?.text.trim() ?? '';
          break;

        case 'list':
          value = dropDownValues[id] ?? '';
          break;

        case 'calculated':
          value = textControllers[id]?.text.trim() ?? '';
          break;
      }

      if (question.typeQuestion == 'list') {
        validationStates[id] = !required || value.isNotEmpty;
        if (!validationStates[id]!) {
          isValidForm = false;
        }
        continue;
      }

      validateField(id, value, isRequired: required);

      if (validationStates[id] == false) {
        isValidForm = false;
      }
    }
  }

  void goToMessageInfo(BuildContext context) async {
    _psychologicalSurveyPage.openDialogLoader(colorLoader: ColorLoader.red);
    validAnswers();
    if (isValidForm == false) {
      _psychologicalSurveyPage.closeDialogLoader();
      Get.dialog(
        barrierDismissible: false,
        Center(
          child: MessageInfo(
            text: "Ingrese todos los campos obligatorios marcados con (*)",
            button: MyImages.instance.buttonBack,
            onTap: () {
              Get.back();
            },
          ),
        ),
      );
    } else {
      // Construir respuestas
      final answers = buildAnswers();
      try {
        _responseSurveyForm = await GeoAnemiaServices.instance
            .sendSurveyAnswers(
              formId: _questionsFormModel.id ?? 1, // Usa el ID real del form
              answers: answers,
            );
        _psychologicalSurveyPage.closeDialogLoader();
        Get.dialog(
          barrierDismissible: false,
          Center(
            child: MessageInfo(
              text: "Encuesta guardada existosamente",
              button: MyImages.instance.buttonOk,
              button2: MyImages.instance.buttonDownload,
              typeMessage: "TwoOptions",
              isButtonSvg: true,
              onTap: () {
                Get.back();
                cancelSurvey();
              },

              onTap2: () async {
                try {
                  _psychologicalSurveyPage.openDialogLoader(
                    colorLoader: ColorLoader.red,
                  );
                  rootExcel = await GeoAnemiaServices.instance.downloadExcel(
                    _responseSurveyForm.id!,
                  );

                  _psychologicalSurveyPage.closeDialogLoader();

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
                    Get.back();
                    Get.snackbar(
                      "Descarga completada",
                      "El archivo se descargó exitosamente",
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: MyColors.instance.redEA132D,
                      colorText: MyColors.instance.white,
                      margin: const EdgeInsets.all(10),
                      duration: const Duration(seconds: 3),
                    );
                    cancelSurvey();
                  }
                } on GeoAnemiaException catch (e) {
                  _psychologicalSurveyPage.closeDialogLoader();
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
                }
              },
            ),
          ),
        );
      } on GeoAnemiaException catch (e) {
        _psychologicalSurveyPage.closeDialogLoader();
        if (e.code != 400) {
          Get.dialog(
            barrierDismissible: false,
            Center(
              child: MessageInfo(
                text: "Ocurrió un error al enviar la encuesta",
                button: MyImages.instance.buttonBack,
                onTap: () {
                  Get.back();
                },
              ),
            ),
          );
        } else {
          String messageShow = "";
          for (var question in _questionsFormModel.questions!) {
            if (question.id! == e.idQuestion) {
              messageShow =
                  "Error en la pregunta: ${question.questionText} - ${e.questionError}";
            }
          }
          Get.dialog(
            barrierDismissible: false,
            Center(
              child: MessageInfo(
                text: messageShow,
                button: MyImages.instance.buttonBack,
                onTap: () {
                  Get.back();
                },
              ),
            ),
          );
        }
      } catch (e) {
        _psychologicalSurveyPage.closeDialogLoader();
        Get.dialog(
          barrierDismissible: false,
          Center(
            child: MessageInfo(
              text: "Ocurrió un error al enviar la encuesta",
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

  void focusNextField(BuildContext context, int currentId) {
    final questions = _questionsFormModel.questions ?? [];

    for (int i = 0; i < questions.length; i++) {
      if (questions[i].id == currentId) {
        if (i == questions.length - 1) {
          FocusScope.of(context).unfocus();
          return;
        }

        final nextQuestion = questions[i + 1];
        final nextId = nextQuestion.id!;

        if (nextQuestion.typeQuestion == 'text' ||
            nextQuestion.typeQuestion == 'number') {
          final nextFocusNode = focusNodes[nextId];
          if (nextFocusNode != null) {
            FocusScope.of(context).requestFocus(nextFocusNode);
          } else {
            FocusScope.of(context).unfocus();
          }
        } else {
          FocusScope.of(context).unfocus();
        }

        return;
      }
    }

    FocusScope.of(context).unfocus();
  }

  List<Map<String, dynamic>> buildAnswers() {
    final answers = <Map<String, dynamic>>[];
    for (var question in _questionsFormModel.questions ?? []) {
      final id = question.id!;
      String? value;

      switch (question.typeQuestion) {
        case 'text':
        case 'number':
        case 'url':
          value = textControllers[id]?.text.trim();
          break;
        case 'list':
          value = dropDownValues[id];
          break;
        case 'date':
          value = dateControllers[id]?.text.trim();
          break;
        default:
          value = null;
          break;
      }

      if (value != null && value.isNotEmpty) {
        answers.add({'question_id': id, 'value': value});
      }
    }
    return answers;
  }

  void _calculateAgeInMonths(DateTime birthDate) {
    final now = DateTime.now();
    int months = (now.year - birthDate.year) * 12 + now.month - birthDate.month;

    if (now.day < birthDate.day) {
      months -= 1;
    }

    // Busca la pregunta calculated
    for (var question in _questionsFormModel.questions ?? []) {
      if (question.typeQuestion == 'calculated') {
        final id = question.id!;
        textControllers[id]?.text = '$months';
      }
    }
  }

  final Map<String, List<String>> districtHealthCenterMap = {
    "Tiabaya": ["Centro Salud Tiabaya"],
    "Yarabamba": ["Puesto de Salud Yarabamba"],
    "Matarani": ["Centro de Salud Matarani"],
    "Uchumayo": [
      "Centro de Salud Cerro Verde",
      "Centro de Salud Uchumayo",
      "Centro de Salud Congata",
    ],
  };

  void filterHealthCenters(String district) {
    dropDownValues[healthCenterQuestionId] = null;
    validationStates[healthCenterQuestionId] = false;
    filteredHealthCenters = [];

    if (district == "La Joya") {
      filteredHealthCenters =
          allHealthCenters.where((c) {
            final name = c.optionText;
            return name != "Centro Salud Tiabaya" &&
                name != "Puesto de Salud Yarabamba" &&
                name != "Centro de Salud Matarani" &&
                name != "Centro de Salud Cerro Verde" &&
                name != "Centro de Salud Uchumayo" &&
                name != "Centro de Salud Congata";
          }).toList();
    } else {
      final allowed = districtHealthCenterMap[district] ?? [];

      filteredHealthCenters =
          allHealthCenters
              .where((c) => allowed.contains(c.optionText))
              .toList();
    }

    Get.find<PsychologicalSurveyController>().update();
  }

  void dialogTurnOnLocation() {
    Get.dialog(
      barrierDismissible: false,
      Center(
        child: MessageInfo(
          text:
              "No te olvides de encender tu GPS para que podamos registrar tu ubicación en la encuesta.",
          button: MyImages.instance.buttonOk,
          onTap: () {
            Get.back();
          },
        ),
      ),
    );
  }

  void evaluateDocumentTypeDependency(String value) {
    for (final q in _questionsFormModel.questions ?? []) {
      if (q.dependsOnQuestion == typeDocument) {
        enabledStates[q.id!] = value.isNotEmpty;

        if (value.isEmpty) {
          textControllers[q.id!]?.clear();
          validationStates[q.id!] = false;
        }
      }
    }

    try {
      final dependent = _questionsFormModel.questions!.firstWhere(
        (q) => q.dependsOnQuestion == typeDocument,
      );

      if (value == "DNI") {
        dependent.maxValue = 8;
      } else if (value == "CE") {
        dependent.maxValue = 9;
      } else {
        dependent.maxValue = 50;
      }
    } catch (e) {
      // Ignorar si no encuentra la pregunta dependiente
    }
  }
}
