import 'dart:convert';

QuestionsFormModel questionsFormModelFromJson(String str) =>
    QuestionsFormModel.fromJson(json.decode(str));

String questionsFormModelToJson(QuestionsFormModel data) =>
    json.encode(data.toJson());

class QuestionsFormModel {
  int? id;
  String? name;
  String? description;
  bool? isActive;
  int? order;
  List<Question>? questions;

  QuestionsFormModel({
    this.id,
    this.name,
    this.description,
    this.isActive,
    this.order,
    this.questions,
  });

  factory QuestionsFormModel.fromJson(Map<String, dynamic> json) =>
      QuestionsFormModel(
        id: json["id"],
        name: json["name"],
        description: json["description"],
        isActive: json["is_active"],
        order: json["order"],
        questions:
            json["questions"] == null
                ? []
                : List<Question>.from(
                  json["questions"]!.map((x) => Question.fromJson(x)),
                ),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "description": description,
    "is_active": isActive,
    "order": order,
    "questions":
        questions == null
            ? []
            : List<dynamic>.from(questions!.map((x) => x.toJson())),
  };
}

class Question {
  int? id;
  String? questionText;
  bool? isRequired;
  Category? category;
  String? typeQuestion;
  //int? sizeNumberType;
  //int? sizeTextType;
  int? minLength;
  int? maxLength;
  String? minValue;
  String? maxValue;
  dynamic regexValidation;
  dynamic regexErrorMessage;
  int? dependsOnQuestion;
  dynamic visibleIfOption;
  bool? isShortText;
  bool? isInteger;
  dynamic isDecimal;
  bool? isActive;
  int? order;
  List<Option>? options;

  Question({
    this.id,
    this.questionText,
    this.isRequired,
    this.category,
    this.typeQuestion,
    this.minLength,
    this.maxLength,
    this.minValue,
    this.maxValue,
    this.regexValidation,
    this.regexErrorMessage,
    this.dependsOnQuestion,
    this.visibleIfOption,
    this.isShortText,
    this.isInteger,
    this.isDecimal,
    this.isActive,
    this.order,
    this.options,
  });

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    id: json["id"],
    questionText: json["question_text"],
    isRequired: json["is_required"],
    category: categoryValues.map[json["category"]]!,
    typeQuestion: json["type_question"],
    minLength: json["min_length"],
    maxLength: json["max_length"],
    minValue: json["min_value"],
    maxValue: json["max_value"],
    regexValidation: json["regex_validation"],
    regexErrorMessage: json["regex_error_message"],
    dependsOnQuestion: json["depends_on_question"],
    visibleIfOption: json["visible_if_option"],
    isShortText: json["is_short_text"],
    isInteger: json["is_integer"],
    isDecimal: json["is_decimal"],
    isActive: json["is_active"],
    order: json["order"],
    options:
        json["options"] == null
            ? []
            : List<Option>.from(
              json["options"]!.map((x) => Option.fromJson(x)),
            ),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "question_text": questionText,
    "is_required": isRequired,
    "category": categoryValues.reverse[category],
    "type_question": typeQuestion,
    "min_length": minLength,
    "max_length": maxLength,
    "min_value": minValue,
    "max_value": maxValue,
    "regex_validation": regexValidation,
    "regex_error_message": regexErrorMessage,
    "depends_on_question": dependsOnQuestion,
    "visible_if_option": visibleIfOption,
    "is_short_text": isShortText,
    "is_integer": isInteger,
    "is_decimal": isDecimal,
    "is_active": isActive,
    "order": order,
    "options":
        options == null
            ? []
            : List<dynamic>.from(options!.map((x) => x.toJson())),
  };
}

enum Category { datosPersonales, localizacion, diagnostico }

final categoryValues = EnumValues({
  "Datos personales": Category.datosPersonales,
  "Localización": Category.localizacion,
  "Diagnóstico": Category.diagnostico,
});

class Option {
  int? id;
  String? optionText;
  dynamic value;
  bool? isDefault;
  bool? isActive;
  int? order;

  Option({
    this.id,
    this.optionText,
    this.value,
    this.isDefault,
    this.isActive,
    this.order,
  });

  factory Option.fromJson(Map<String, dynamic> json) => Option(
    id: json["id"],
    optionText: json["option_text"],
    value: json["value"],
    isDefault: json["is_default"],
    isActive: json["is_active"],
    order: json["order"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "option_text": optionText,
    "value": value,
    "is_default": isDefault,
    "is_active": isActive,
    "order": order,
  };
}

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
