// To parse this JSON data, do
//
//     final responseSurveyForm = responseSurveyFormFromJson(jsonString);

import 'dart:convert';

ResponseSurveyForm responseSurveyFormFromJson(String str) =>
    ResponseSurveyForm.fromJson(json.decode(str));

String responseSurveyFormToJson(ResponseSurveyForm data) =>
    json.encode(data.toJson());

class ResponseSurveyForm {
  int? id;
  dynamic identifier;
  int? form;
  String? status;
  int? user;
  bool? isActive;
  int? order;
  DateTime? created;
  DateTime? modified;

  ResponseSurveyForm({
    this.id,
    this.identifier,
    this.form,
    this.status,
    this.user,
    this.isActive,
    this.order,
    this.created,
    this.modified,
  });

  factory ResponseSurveyForm.fromJson(Map<String, dynamic> json) =>
      ResponseSurveyForm(
        id: json["id"],
        identifier: json["identifier"],
        form: json["form"],
        status: json["status"],
        user: json["user"],
        isActive: json["is_active"],
        order: json["order"],
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
        modified:
            json["modified"] == null ? null : DateTime.parse(json["modified"]),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "identifier": identifier,
    "form": form,
    "status": status,
    "user": user,
    "is_active": isActive,
    "order": order,
    "created": created?.toIso8601String(),
    "modified": modified?.toIso8601String(),
  };
}
