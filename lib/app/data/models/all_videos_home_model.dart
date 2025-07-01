import 'dart:convert';

List<AllVideosHomeModel> allVideosHomeModelFromJson(String str) =>
    List<AllVideosHomeModel>.from(
      json.decode(str).map((x) => AllVideosHomeModel.fromJson(x)),
    );

String allVideosHomeModelToJson(List<AllVideosHomeModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class AllVideosHomeModel {
  int? id;
  DateTime? created;
  DateTime? modified;
  bool? isActive;
  int? order;
  String? title;
  String? description;
  dynamic content;
  dynamic file;
  String? url;

  AllVideosHomeModel({
    this.id,
    this.created,
    this.modified,
    this.isActive,
    this.order,
    this.title,
    this.description,
    this.content,
    this.file,
    this.url,
  });

  factory AllVideosHomeModel.fromJson(Map<String, dynamic> json) =>
      AllVideosHomeModel(
        id: json["id"],
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
        modified:
            json["modified"] == null ? null : DateTime.parse(json["modified"]),
        isActive: json["is_active"],
        order: json["order"],
        title: json["title"],
        description: json["description"],
        content: json["content"],
        file: json["file"],
        url: json["url"],
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "created": created?.toIso8601String(),
    "modified": modified?.toIso8601String(),
    "is_active": isActive,
    "order": order,
    "title": title,
    "description": description,
    "content": content,
    "file": file,
    "url": url,
  };
}
