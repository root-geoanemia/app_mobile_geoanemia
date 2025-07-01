import 'dart:convert';

List<AllInformationModel> allInformationModelFromJson(String str) => List<AllInformationModel>.from(json.decode(str).map((x) => AllInformationModel.fromJson(x)));

String allInformationModelToJson(List<AllInformationModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class AllInformationModel {
    int? id;
    DateTime? created;
    DateTime? modified;
    bool? isActive;
    int? order;
    String? title;
    String? description;
    String? content;
    String? file;

    AllInformationModel({
        this.id,
        this.created,
        this.modified,
        this.isActive,
        this.order,
        this.title,
        this.description,
        this.content,
        this.file,
    });

    factory AllInformationModel.fromJson(Map<String, dynamic> json) => AllInformationModel(
        id: json["id"],
        created: json["created"] == null ? null : DateTime.parse(json["created"]),
        modified: json["modified"] == null ? null : DateTime.parse(json["modified"]),
        isActive: json["is_active"],
        order: json["order"],
        title: json["title"],
        description: json["description"],
        content: json["content"],
        file: json["file"],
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
    };
}
