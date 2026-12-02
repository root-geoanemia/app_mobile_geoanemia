import 'dart:convert';

List<ListDownloadModel> listDownloadModelFromJson(String str) =>
    List<ListDownloadModel>.from(
      json.decode(str).map((x) => ListDownloadModel.fromJson(x)),
    );

String listDownloadModelToJson(List<ListDownloadModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ListDownloadModel {
  String? district;
  int? month;
  int? year;
  int? children;
  String? period;

  ListDownloadModel({
    this.district,
    this.month,
    this.year,
    this.children,
    this.period,
  });

  factory ListDownloadModel.fromJson(Map<String, dynamic> json) =>
      ListDownloadModel(
        district: json["district"],
        month: json["month"],
        year: json["year"],
        children: json["children"],
        period: json["period"],
      );

  Map<String, dynamic> toJson() => {
    "district": district,
    "month": month,
    "year": year,
    "children": children,
    "period": period,
  };
}
