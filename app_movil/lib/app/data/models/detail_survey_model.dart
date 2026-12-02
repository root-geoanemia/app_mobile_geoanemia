import 'dart:convert';

DetailSurveyModel detailSurveyModelFromJson(String str) =>
    DetailSurveyModel.fromJson(json.decode(str));

String detailSurveyModelToJson(DetailSurveyModel data) =>
    json.encode(data.toJson());

class DetailSurveyModel {
  int? id;
  int? user;
  String? userEmail;
  int? form;
  String? formName;
  dynamic identifier;
  String? status;
  DateTime? created;
  DateTime? modified;
  List<Answer>? answers;

  DetailSurveyModel({
    this.id,
    this.user,
    this.userEmail,
    this.form,
    this.formName,
    this.identifier,
    this.status,
    this.created,
    this.modified,
    this.answers,
  });

  factory DetailSurveyModel.fromJson(Map<String, dynamic> json) =>
      DetailSurveyModel(
        id: json["id"],
        user: json["user"],
        userEmail: json["user_email"],
        form: json["form"],
        formName: json["form_name"],
        identifier: json["identifier"],
        status: json["status"],
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
        modified:
            json["modified"] == null ? null : DateTime.parse(json["modified"]),
        answers:
            json["answers"] == null
                ? []
                : List<Answer>.from(
                  json["answers"]!.map((x) => Answer.fromJson(x)),
                ),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user": user,
    "user_email": userEmail,
    "form": form,
    "form_name": formName,
    "identifier": identifier,
    "status": status,
    "created": created?.toIso8601String(),
    "modified": modified?.toIso8601String(),
    "answers":
        answers == null
            ? []
            : List<dynamic>.from(answers!.map((x) => x.toJson())),
  };
}

class Answer {
  int? id;
  int? question;
  String? questionText;
  String? questionType;
  String? value;
  DateTime? created;
  DateTime? modified;

  Answer({
    this.id,
    this.question,
    this.questionText,
    this.questionType,
    this.value,
    this.created,
    this.modified,
  });

  factory Answer.fromJson(Map<String, dynamic> json) => Answer(
    id: json["id"],
    question: json["question"],
    questionText: json["question_text"],
    questionType: json["question_type"],
    value: json["value"],
    created: json["created"] == null ? null : DateTime.parse(json["created"]),
    modified:
        json["modified"] == null ? null : DateTime.parse(json["modified"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "question": question,
    "question_text": questionText,
    "question_type": questionType,
    "value": value,
    "created": created?.toIso8601String(),
    "modified": modified?.toIso8601String(),
  };
}
