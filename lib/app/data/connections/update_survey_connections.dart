import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/models/answers_model.dart';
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

class UpdateSurveyConnections {
  late final UpdateSurveyPage _updateSurveyPage;
  UpdateSurveyPage get updateSurveyPage => _updateSurveyPage;

  QuestionsFormModel _questionsFormModel = QuestionsFormModel();
  QuestionsFormModel get questionsFormModel => _questionsFormModel;
  AnswersModel _answersModel = AnswersModel();
  AnswersModel get answersModel => _answersModel;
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

  int idSurvey = 0;

  DateTime datenow = DateTime.now();

  String rootExcel = "";

  int districtQuestionId = 1;
  int healthCenterQuestionId = 2;
  int typeDocument = 50;
  List<Option> allHealthCenters = [];
  List<Option> filteredHealthCenters = [];

  UpdateSurveyConnections() {
    _updateSurveyPage = Get.find<UpdateSurveyPage>();
  }

  void initVariables() {
    idSurvey = Get.arguments;
  }

  Future<void> getAllQuestionsForm() async {
    _loading = true;

    try {
      final response = await GeoAnemiaServices.instance.getAllQuestionsForm();
      _questionsFormModel = response;
      // ⚠️ Asegúrate de que no sea null
      final questions = _questionsFormModel.questions ?? [];
      initDynamicControllers(questions);
      _loading = false;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  Future<void> getAnswers() async {
    _loading = true;
    try {
      final response = await GeoAnemiaServices.instance.getAnswers(idSurvey);
      _answersModel = response;
      // ⚠️ Asegúrate de que no sea null
      final answers = _answersModel.answers ?? [];
      // Recorremos todas las respuestas y las asignamos
      for (var answer in answers) {
        final id = answer.questionId;
        final value = answer.value;

        if (id == null || value == null) continue;

        // 1. Text / Number / Calculated
        if (textControllers.containsKey(id)) {
          textControllers[id]!.text = value;
        }

        // 2. Dropdown (list)
        if (dropDownValues.containsKey(id)) {
          dropDownValues[id] = value;
        }

        // 3. Date
        if (dateControllers.containsKey(id)) {
          dateControllers[id]!.text =
              value; // asume que backend devuelve "yyyy-MM-dd"
        }
        // LIST (Dropdown)
        if (answer.questionType == "list") {
          // Si hay valor guardado lo usamos, sino tomamos la primera opción
          dropDownValues[id] = answer.value;
          // 🔥 NUEVO: Si la respuesta que cargamos es el Tipo de Documento, ejecutamos la lógica para habilitar su campo de texto
          if (id == typeDocument && answer.value != null) {
            evaluateDocumentTypeDependency(answer.value!);
          }
        }

        // URL
        if (answer.questionType == "url") {
          textControllers[id] = TextEditingController(
            text: answer.value ?? "", // Si ya hay una respuesta guardada
          );
          // Si no hay respuesta, más adelante tu FutureBuilder llenará la URL
        }

        // CALCULATED

        /*if (answer.questionType == "date" &&
            answer.questionText == "Fecha de Nacimiento") {
          for (int i = 0; i < _answersModel.answers!.length; i++) {
            if (_questionsFormModel.questions![i].id == 11) {
              _calculateAgeInMonths(DateTime.parse(answer.value!));
            }
          }
        }*/
        // DATE → Fecha de nacimiento
        if (answer.questionType == "date" && answer.questionId == 10) {
          final birthDate = DateTime.parse(answer.value!);

          // llenar el campo fecha
          dateControllers[10]?.text = answer.value!;

          // ✅ calcular edad automáticamente
          _calculateAgeInMonths(birthDate);
        }
      }

      _loading = false;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  // ejemplo de función para calculados

  void initDynamicControllers(List<Question> questions) {
    for (var question in questions) {
      if (question.id == null) continue;
      final id = question.id!;
      if (!textControllers.containsKey(id)) {
        textControllers[id] = TextEditingController();
      }
      if (!focusNodes.containsKey(id)) {
        focusNodes[id] = FocusNode();
      }
      if (!validationStates.containsKey(id)) {
        validationStates[id] = false; // o false si quieres que inicie inválido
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

  /*void validateField(int id, String value, {bool isRequired = true}) {
    const minTwoLettersIds = [5, 6, 7];

    // ID que requiere mínimo 8 y máximo 9 dígitos
    const phoneId = 4;

    if (!isRequired) {
      validationStates[id] = true;
      return;
    }

    // 🔹 Validación especial
    if (minTwoLettersIds.contains(id)) {
      validationStates[id] = value.trim().length >= 2;
      return;
    }

    // 🔹 Validación especial número (id 4)
    if (id == phoneId) {
      final length = value.trim().length;
      validationStates[id] = length >= 8 && length <= 9;
      return;
    }

    validationStates[id] = value.trim().isNotEmpty;
  }*/

  void validateField(int id, String value, {bool isRequired = true}) {
    // 🔹 Buscar la pregunta
    final question = _questionsFormModel.questions!.firstWhere(
      (q) => q.id == id,
    );

    // 🔹 Si no es obligatorio → válido
    if (!isRequired) {
      validationStates[id] = true;
      Get.find<UpdateSurveyController>().update();
      return;
    }

    // 🔹 Validación dinámica backend
    if (question.minLength != null || question.maxLength != null) {
      final len = value.trim().length;
      final min = question.minLength ?? 0;
      final max = question.maxLength ?? 9999;

      validationStates[id] = len >= min && len <= max;

      Get.find<UpdateSurveyController>().update();
      return;
    }

    // 🔹 Validación por defecto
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
      validationStates[id] = true; // Puedes validar aquí si es obligatorio
      calendarVisibility[id] = false;

      // ✅ Calcula edad en meses si hay una pregunta calculated
      if (id == 10) {
        _calculateAgeInMonths(selectedDate);
      }
    }
  }

  Future<String> getCurrentCoordinatesOnce() {
    _coordinatesFuture ??= getCurrentCoordinates();
    return _coordinatesFuture!;
  }

  Future<String> getCurrentCoordinates() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return 'GPS desactivado';
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return 'Permiso denegado';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return 'Permiso denegado permanentemente';
    }

    Position position = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(accuracy: LocationAccuracy.best),
    );

    return '${position.latitude},${position.longitude}';
  }

  void cancelSurvey() {
    Get.until((route) => Get.currentRoute == AppRoutes.instance.listSurveys);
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

  /*void validAnswers() {
    isValidForm = true; // Comenzamos asumiendo que todo está bien
    for (var question in _questionsFormModel.questions ?? []) {
      final id = question.id!;
      final required = question.isRequired ?? false;

      if (!required) continue;

      switch (question.typeQuestion) {
        case 'text':
          final value = textControllers[id]?.text.trim() ?? '';

          // 🔹 Validación especial: mínimo 2 letras
          if ([5, 6, 7].contains(id)) {
            if (value.length < 2) {
              isValidForm = false;
              validationStates[id] = false;
            } else {
              validationStates[id] = true;
            }
            break;
          }

          // 🔹 Validación normal
          if (value.isEmpty) {
            isValidForm = false;
            validationStates[id] = false;
          } else {
            validationStates[id] = true;
          }
          break;
        case 'number':
          final value = textControllers[id]?.text.trim() ?? '';

          // 🔹 Validación especial id 4
          if (id == 4) {
            if (value.length < 8 || value.length > 9) {
              isValidForm = false;
              validationStates[id] = false;
            } else {
              validationStates[id] = true;
            }
            break;
          }

          // 🔹 Validación normal
          if (value.isEmpty) {
            isValidForm = false;
            validationStates[id] = false;
          } else {
            validationStates[id] = true;
          }
          break;
        case 'calculated':
        case 'url':
          final value = textControllers[id]?.text.trim() ?? '';
          if (value.isEmpty) {
            isValidForm = false;
            validationStates[id] = false;
          } else {
            validationStates[id] = true;
          }
          break;

        case 'list':
          final value = dropDownValues[id];
          if (value == null || value.isEmpty) {
            isValidForm = false;
          }
          break;

        case 'date':
          final value = dateControllers[id]?.text.trim() ?? '';
          if (value.isEmpty) {
            isValidForm = false;
            validationStates[id] = false;
          } else {
            validationStates[id] = true;
          }
          break;

        /*case 'calculated':
          // Puedes decidir si validas o no los calculados
          break;*/

        default:
          // Otros tipos si existen
          break;
      }
    }
  }*/
  void validAnswers() {
    isValidForm = true;

    for (var question in _questionsFormModel.questions ?? []) {
      final id = question.id!;
      final required = question.isRequired ?? false;

      // 🔹 Si está deshabilitada por dependencia → inválida
      /*if (enabledStates[id] == false) {
        isValidForm = false;
        validationStates[id] = false;
        continue;
      }*/
      if (enabledStates[id] == false) {
        validationStates[id] = true; // se considera válida
        continue; // se ignora completamente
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

      // ✅ VALIDACIÓN EXCLUSIVA PARA LIST
      if (question.typeQuestion == 'list') {
        validationStates[id] = !required || value.isNotEmpty;
        if (!validationStates[id]!) {
          isValidForm = false;
        }
        continue; // ⛔ no pasa a validateField
      }
      // 👇 UNA sola validación
      validateField(id, value, isRequired: required);

      if (validationStates[id] == false) {
        isValidForm = false;
      }
    }
  }

  void goToMessageInfo(BuildContext context) async {
    _updateSurveyPage.openDialogLoader(colorLoader: ColorLoader.red);
    validAnswers();
    if (isValidForm == false) {
      _updateSurveyPage.closeDialogLoader();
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
            .sendSurveyAnswersUpdate(
              formId: _questionsFormModel.id ?? 1, // Usa el ID real del form
              answers: answers,
              idSurvey: idSurvey,
            );
        _updateSurveyPage.closeDialogLoader();
        Get.dialog(
          barrierDismissible: false,
          Center(
            child: MessageInfo(
              text: "Encuesta guardada existosamente",
              button: MyImages.instance.buttonOk,
              button2: MyImages.instance.buttonDownload,
              isButtonSvg: true,
              onTap: () {
                Get.back();
                cancelSurvey();
              },
            ),
          ),
        );
      } on GeoAnemiaException catch (e) {
        debugPrint("Entró al catch");
        debugPrint("Código error: ${e.code}");
        if (e.code != 400) {
          Get.dialog(
            barrierDismissible: false,
            Center(
              child: MessageInfo(
                text: "Ocurrió un error al enviar la encuesta",
                button: MyImages.instance.buttonBack,
                onTap: () {
                  Get.back();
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
                  Get.back();
                },
              ),
            ),
          );
        }
      } catch (e) {
        _updateSurveyPage.closeDialogLoader();
        Get.dialog(
          barrierDismissible: false,
          Center(
            child: MessageInfo(
              text: "Ocurrió un error al enviar la encuesta",
              button: MyImages.instance.buttonBack,
              onTap: () {
                Get.back();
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
        // Si es el último, simplemente unfocus
        if (i == questions.length - 1) {
          FocusScope.of(context).unfocus();
          return;
        }

        final nextQuestion = questions[i + 1];
        final nextId = nextQuestion.id!;

        // Si el siguiente es text o number, hacemos focus
        if (nextQuestion.typeQuestion == 'text' ||
            nextQuestion.typeQuestion == 'number') {
          final nextFocusNode = focusNodes[nextId];
          if (nextFocusNode != null) {
            FocusScope.of(context).requestFocus(nextFocusNode);
          } else {
            FocusScope.of(context).unfocus();
          }
        } else {
          // Si el siguiente no es de tipo text/number, hacemos unfocus
          FocusScope.of(context).unfocus();
        }

        return;
      }
    }
    // Si no encontró el id, por seguridad hacemos unfocus
    FocusScope.of(context).unfocus();
  }

  List<Map<String, dynamic>> buildAnswers() {
    final answers = <Map<String, dynamic>>[];

    for (var question in _questionsFormModel.questions ?? []) {
      final id = question.id!;
      String? currentValue;

      // Obtenemos el valor actual
      switch (question.typeQuestion) {
        case 'text':
        case 'number':
        case 'url':
          currentValue = textControllers[id]?.text.trim();
          break;
        case 'list':
          currentValue = dropDownValues[id];
          break;
        case 'date':
          currentValue = dateControllers[id]?.text.trim();
          break;
        default:
          currentValue = null;
          break;
      }

      // Obtenemos el valor original (lo que vino de la BD/API)
      final originalAnswer =
          _answersModel.answers
              ?.firstWhere(
                (a) => a.questionId == id,
                orElse: () => Answer(questionId: id, value: null),
              )
              .value;

      // Solo agregamos si realmente cambió
      if (currentValue != null &&
          currentValue.isNotEmpty &&
          currentValue != originalAnswer) {
        answers.add({'question_id': id, 'value': currentValue});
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
      if (question.typeQuestion == 'calculated' &&
          question.questionText == "Edad en meses") {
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

  void filterHealthCenters(String district, {bool fromInit = false}) {
    // Aseguramos que exista la lista base
    if (allHealthCenters.isEmpty) return;

    // 🔹 Lógica especial: LA JOYA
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

    final currentValue = dropDownValues[healthCenterQuestionId];

    // 🔥 Si NO es init o el valor ya no existe → limpiar
    if (!fromInit ||
        !filteredHealthCenters.any((e) => e.optionText == currentValue)) {
      dropDownValues[healthCenterQuestionId] = null;
      validationStates[healthCenterQuestionId] = false;
    }

    Get.find<UpdateSurveyController>().update();
  }

  void evaluateDocumentTypeDependency(String value) {
    for (final q in _questionsFormModel.questions ?? []) {
      if (q.dependsOnQuestion == typeDocument) {
        // 1. Habilita o deshabilita el input
        enabledStates[q.id!] = value.isNotEmpty;

        // 2. Si se vació, limpiamos el campo
        if (value.isEmpty) {
          textControllers[q.id!]?.clear();
          validationStates[q.id!] = false;
        }
      }
    }

    // 3. Configuramos el tamaño máximo (8 para DNI, 9 para CE)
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
      // Ignorar si por alguna razón no existe la pregunta dependiente
    }
  }
}
