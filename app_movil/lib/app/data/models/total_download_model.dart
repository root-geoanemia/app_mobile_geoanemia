import 'dart:convert';

List<TotalDownloadModel> totalDownloadModelFromJson(String str) =>
    List<TotalDownloadModel>.from(
      json.decode(str).map((x) => TotalDownloadModel.fromJson(x)),
    );

String totalDownloadModelToJson(List<TotalDownloadModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class TotalDownloadModel {
  String? district;
  String? month;
  String? year;
  int? children;
  String? period;

  TotalDownloadModel({
    this.district,
    this.month,
    this.year,
    this.children,
    this.period,
  });

  factory TotalDownloadModel.fromJson(Map<String, dynamic> json) =>
      TotalDownloadModel(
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
