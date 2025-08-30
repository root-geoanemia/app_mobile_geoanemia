import 'dart:convert';

MonthnYearDistrictModel monthnYearDistrictModelFromJson(String str) =>
    MonthnYearDistrictModel.fromJson(json.decode(str));

String monthnYearDistrictModelToJson(MonthnYearDistrictModel data) =>
    json.encode(data.toJson());

class MonthnYearDistrictModel {
  List<List<dynamic>>? months;
  List<int>? years;
  Map<String, List<String>>? general;

  MonthnYearDistrictModel({this.months, this.years, this.general});

  factory MonthnYearDistrictModel.fromJson(
    Map<String, dynamic> json,
  ) => MonthnYearDistrictModel(
    months:
        json["months"] == null
            ? []
            : List<List<dynamic>>.from(
              json["months"]!.map((x) => List<dynamic>.from(x.map((x) => x))),
            ),
    years:
        json["years"] == null
            ? []
            : List<int>.from(json["years"]!.map((x) => x)),
    general: Map.from(json["general"]!).map(
      (k, v) =>
          MapEntry<String, List<String>>(k, List<String>.from(v.map((x) => x))),
    ),
  );

  Map<String, dynamic> toJson() => {
    "months":
        months == null
            ? []
            : List<dynamic>.from(
              months!.map((x) => List<dynamic>.from(x.map((x) => x))),
            ),
    "years": years == null ? [] : List<dynamic>.from(years!.map((x) => x)),
    "general": Map.from(general!).map(
      (k, v) =>
          MapEntry<String, dynamic>(k, List<dynamic>.from(v.map((x) => x))),
    ),
  };
}
