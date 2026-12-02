import 'dart:convert';

List<ListFilesDownloadsModel> listFilesDownloadsModelFromJson(String str) =>
    List<ListFilesDownloadsModel>.from(
      json.decode(str).map((x) => ListFilesDownloadsModel.fromJson(x)),
    );

String listFilesDownloadsModelToJson(List<ListFilesDownloadsModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ListFilesDownloadsModel {
  int? id;
  int? form;
  String? formName;
  String? uploaderName;
  String? originalFilename;
  String? originalFile;
  String? errorFile;
  Status? status;
  String? statusDisplay;
  int? totalRows;
  int? successfulRows;
  int? failedRows;
  String? errorMessage;
  DateTime? created;
  DateTime? modified;

  ListFilesDownloadsModel({
    this.id,
    this.form,
    this.formName,
    this.uploaderName,
    this.originalFilename,
    this.originalFile,
    this.errorFile,
    this.status,
    this.statusDisplay,
    this.totalRows,
    this.successfulRows,
    this.failedRows,
    this.errorMessage,
    this.created,
    this.modified,
  });

  factory ListFilesDownloadsModel.fromJson(Map<String, dynamic> json) =>
      ListFilesDownloadsModel(
        id: json["id"],
        form: json["form"],
        formName: json["form_name"],
        uploaderName: json["uploader_name"],
        originalFilename: json["original_filename"],
        originalFile: json["original_file"],
        errorFile: json["error_file"],
        status: statusValues.map[json["status"]]!,
        statusDisplay: json["status_display"],
        totalRows: json["total_rows"],
        successfulRows: json["successful_rows"],
        failedRows: json["failed_rows"],
        errorMessage: json["error_message"],
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
        modified:
            json["modified"] == null ? null : DateTime.parse(json["modified"]),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "form": form,
    "form_name": formName,
    "uploader_name": uploaderName,
    "original_filename": originalFilename,
    "original_file": originalFile,
    "error_file": errorFile,
    "status": statusValues.reverse[status],
    "status_display": statusDisplay,
    "total_rows": totalRows,
    "successful_rows": successfulRows,
    "failed_rows": failedRows,
    "error_message": errorMessage,
    "created": created?.toIso8601String(),
    "modified": modified?.toIso8601String(),
  };
}

enum Status { FAILED, PARTIAL_SUCCESS, SUCCESS }

final statusValues = EnumValues({
  "FAILED": Status.FAILED,
  "PARTIAL_SUCCESS": Status.PARTIAL_SUCCESS,
  "SUCCESS": Status.SUCCESS,
});

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
