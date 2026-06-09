import 'dart:convert';

DeleteFormIdModel deleteFormIdModelFromJson(String str) =>
    DeleteFormIdModel.fromJson(json.decode(str));

String deleteFormIdModelToJson(DeleteFormIdModel data) =>
    json.encode(data.toJson());

class DeleteFormIdModel {
  String? detail;
  List<int>? deletedFormResponses;
  List<int>? notFound;

  DeleteFormIdModel({this.detail, this.deletedFormResponses, this.notFound});

  factory DeleteFormIdModel.fromJson(Map<String, dynamic> json) =>
      DeleteFormIdModel(
        detail: json["detail"],
        // Validamos si viene null, si no, mapeamos la lista a enteros
        deletedFormResponses:
            json["deleted_form_responses"] == null
                ? []
                : List<int>.from(json["deleted_form_responses"].map((x) => x)),
        notFound:
            json["not_found"] == null
                ? []
                : List<int>.from(json["not_found"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
    "detail": detail,
    "deleted_form_responses":
        deletedFormResponses == null
            ? []
            : List<dynamic>.from(deletedFormResponses!.map((x) => x)),
    "not_found":
        notFound == null ? [] : List<dynamic>.from(notFound!.map((x) => x)),
  };
}
