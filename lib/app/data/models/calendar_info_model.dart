import 'dart:convert';

List<CalendarInfoModel> calendarInfoModelFromJson(String str) =>
    List<CalendarInfoModel>.from(
      json.decode(str).map((x) => CalendarInfoModel.fromJson(x)),
    );

String calendarInfoModelToJson(List<CalendarInfoModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class CalendarInfoModel {
  int? id;
  DateTime? created;
  DateTime? modified;
  bool? isActive;
  int? order;
  String? title;
  String? description;
  dynamic file;
  DateTime? startDatetime;
  DateTime? endDatetime;
  String? location;

  CalendarInfoModel({
    this.id,
    this.created,
    this.modified,
    this.isActive,
    this.order,
    this.title,
    this.description,
    this.file,
    this.startDatetime,
    this.endDatetime,
    this.location,
  });

  factory CalendarInfoModel.fromJson(Map<String, dynamic> json) =>
      CalendarInfoModel(
        id: json["id"],
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
        modified:
            json["modified"] == null ? null : DateTime.parse(json["modified"]),
        isActive: json["is_active"],
        order: json["order"],
        title: json["title"],
        description: json["description"],
        file: json["file"],
        startDatetime:
            json["start_datetime"] == null
                ? null
                : DateTime.parse(json["start_datetime"]),
        endDatetime:
            json["end_datetime"] == null
                ? null
                : DateTime.parse(json["end_datetime"]),
        location: json["location"],
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "created": created?.toIso8601String(),
    "modified": modified?.toIso8601String(),
    "is_active": isActive,
    "order": order,
    "title": title,
    "description": description,
    "file": file,
    "start_datetime": startDatetime?.toIso8601String(),
    "end_datetime": endDatetime?.toIso8601String(),
    "location": location,
  };
}
