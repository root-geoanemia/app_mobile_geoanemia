import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/models/questions_form_model.dart';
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

  bool _loading = true;
  bool get loading => _loading;

  final Map<int, TextEditingController> textControllers = {};
  final Map<int, String?> dropDownValues = {};
  final Map<int, FocusNode> focusNodes = {};
  final Map<int, bool> validationStates = {};
  final Map<int, TextEditingController> dateControllers = {};
  final Map<int, bool> calendarVisibility = {};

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
  bool isValidForm = false;

  bool _visibilityCalendar = false;
  bool get visibilityCalendar => _visibilityCalendar;

  FocusNode fieldDate = FocusNode();
  FocusNode fieldText = FocusNode();
  FocusNode fieldEmail = FocusNode();

  String dropDownDistrict = "1";
  String dropDownHealthCenter = "1";
  String dropDownTypePatient = "1";

  final scrollController = ScrollController();

  DateTime datenow = DateTime.now();

  PsychologicalSurveyConnections() {
    _psychologicalSurveyPage = Get.find<PsychologicalSurveyPage>();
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
        validationStates[id] = false; // o false si quieres que inicie inválido
      }
      if (!dateControllers.containsKey(id)) {
        dateControllers[id] = TextEditingController();
      }
      if (!calendarVisibility.containsKey(id)) {
        calendarVisibility[id] = false;
      }
    }
  }

  void validateField(int id, String value, {bool isRequired = true}) {
    if (!isRequired) {
      validationStates[id] = true;
      return;
    }
    validationStates[id] = value.trim().isNotEmpty;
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
    }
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
    Get.until((route) => Get.currentRoute == AppRoutes.instance.main);
  }

  void goToCancel() {
    Get.dialog(
      barrierDismissible: false,
      Center(
        child: MessageInfo(
          text: "¿Estas seguro que quieres cancelar la encuesta?",
          button: MyImages.instance.buttonBack,
          onTap: () {
            cancelSurvey();
          },
          typeMessage: "TwoOptions",
        ),
      ),
    );
  }

  void validAnswers() {
    isValidForm = true; // Comenzamos asumiendo que todo está bien
    for (var question in _questionsFormModel.questions ?? []) {
      final id = question.id!;
      final required = question.isRequired ?? false;

      if (!required) continue;

      switch (question.typeQuestion) {
        case 'text':
        case 'number':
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

        case 'calculated':
          // Puedes decidir si validas o no los calculados
          break;

        default:
          // Otros tipos si existen
          break;
      }
    }
  }

  void goToMessageInfo() async {
    validAnswers();
    if (isValidForm == false) {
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
        await GeoAnemiaServices.instance.sendSurveyAnswers(
          formId: _questionsFormModel.id ?? 1, // Usa el ID real del form
          answers: answers,
        );
        Get.dialog(
          barrierDismissible: false,
          Center(
            child: MessageInfo(
              text: "Encuesta de [DNI] guardada existosamente",
              button: MyImages.instance.buttonOk,
              onTap: () {
                Get.back();
                cancelSurvey();
              },
            ),
          ),
        );
      } on GeoAnemiaException catch (e) {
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

  //Aqui lo cambio

  void onSelectionChanged(DateRangePickerSelectionChangedArgs args) async {
    if (args.value is DateTime) {
      _dateController.text = DateFormat('dd/MM/yy').format(args.value);
      _visibilityCalendar = false;
    }
  }

  void tapVisibleCalendar() {
    _visibilityCalendar = !_visibilityCalendar;
  }

  void notVisibleCalendar() {
    _visibilityCalendar = false;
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

  void dropDownOptionDistrict(String? selectValue) async {
    if (selectValue is String) {
      dropDownDistrict = selectValue;
    }
  }

  void dropDownOptionHealthCenter(String? selectValue) async {
    if (selectValue is String) {
      dropDownHealthCenter = selectValue;
    }
  }

  void dropDownOptionTypePatient(String? selectValue) async {
    if (selectValue is String) {
      dropDownTypePatient = selectValue;
    }
  }

  void tapCheck1() {
    _isChecked1 = !_isChecked1;
  }

  void tapCheck2() {
    _isChecked2 = !_isChecked2;
  }

  void validAnswersAntiguo() {
    isValidForm = _isValidDate && _isValidText && _isValidEmail;
  }
}
