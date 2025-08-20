import 'dart:convert';

List<AllSurveysModel> allSurveysModelFromJson(String str) =>
    List<AllSurveysModel>.from(
      json.decode(str).map((x) => AllSurveysModel.fromJson(x)),
    );

String allSurveysModelToJson(List<AllSurveysModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class AllSurveysModel {
  int? id;
  int? user;
  String? userEmail;
  int? form;
  String? formName;
  dynamic identifier;
  String? status;
  DateTime? created;
  DateTime? modified;

  AllSurveysModel({
    this.id,
    this.user,
    this.userEmail,
    this.form,
    this.formName,
    this.identifier,
    this.status,
    this.created,
    this.modified,
  });

  factory AllSurveysModel.fromJson(Map<String, dynamic> json) =>
      AllSurveysModel(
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
  };
}
