import 'dart:convert';

ResponseMessageModel responseMessageModelFromJson(String str) =>
    ResponseMessageModel.fromJson(json.decode(str));

String responseMessageModelToJson(ResponseMessageModel data) =>
    json.encode(data.toJson());

class ResponseMessageModel {
  String? message;

  ResponseMessageModel({this.message});

  factory ResponseMessageModel.fromJson(Map<String, dynamic> json) =>
      ResponseMessageModel(message: json["message"]);

  Map<String, dynamic> toJson() => {"message": message};
}
