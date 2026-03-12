import 'dart:convert';

List<ListNursesModel> listNursesModelFromJson(String str) =>
    List<ListNursesModel>.from(
      json.decode(str).map((x) => ListNursesModel.fromJson(x)),
    );

String listNursesModelToJson(List<ListNursesModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ListNursesModel {
  int? id;
  String? username;
  String? fullName;
  String? email;

  ListNursesModel({this.id, this.username, this.fullName, this.email});

  factory ListNursesModel.fromJson(Map<String, dynamic> json) =>
      ListNursesModel(
        id: json["id"],
        username: json["username"],
        fullName: json["full_name"],
        email: json["email"],
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "username": username,
    "full_name": fullName,
    "email": email,
  };
}
