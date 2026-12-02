import 'dart:convert';

LoginModel loginModelFromJson(String str) =>
    LoginModel.fromJson(json.decode(str));

String loginModelToJson(LoginModel data) => json.encode(data.toJson());

class LoginModel {
  String? refresh;
  String? access;
  String? userType;

  LoginModel({this.refresh, this.access, this.userType});

  factory LoginModel.fromJson(Map<String, dynamic> json) => LoginModel(
    refresh: json["refresh"],
    access: json["access"],
    userType: json["user_type"],
  );

  Map<String, dynamic> toJson() => {
    "refresh": refresh,
    "access": access,
    "user_type": userType,
  };
}
