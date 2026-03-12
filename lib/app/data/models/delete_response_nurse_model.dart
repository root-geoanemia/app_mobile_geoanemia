import 'dart:convert';

DeleteResponseNurseModel deleteResponseNurseModelFromJson(String str) =>
    DeleteResponseNurseModel.fromJson(json.decode(str));

String deleteResponseNurseModelToJson(DeleteResponseNurseModel data) =>
    json.encode(data.toJson());

class DeleteResponseNurseModel {
  String? message;

  DeleteResponseNurseModel({this.message});

  factory DeleteResponseNurseModel.fromJson(Map<String, dynamic> json) =>
      DeleteResponseNurseModel(message: json["message"]);

  Map<String, dynamic> toJson() => {"message": message};
}
