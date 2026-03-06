import 'dart:convert';

UploadFileModel uploadFileModelFromJson(String str) =>
    UploadFileModel.fromJson(json.decode(str));

String uploadFileModelToJson(UploadFileModel data) =>
    json.encode(data.toJson());

class UploadFileModel {
  String? message;
  int? taskId;
  String? status;

  UploadFileModel({this.message, this.taskId, this.status});

  factory UploadFileModel.fromJson(Map<String, dynamic> json) =>
      UploadFileModel(
        message: json["message"],
        taskId: json["task_id"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
    "message": message,
    "task_id": taskId,
    "status": status,
  };
}
