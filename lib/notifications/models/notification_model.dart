import 'dart:convert';

NotificationModel notificationModelFromJson(String str) =>
    NotificationModel.fromJson(json.decode(str));

String notificationModelToJson(NotificationModel data) =>
    json.encode(data.toJson());

class NotificationModel {
  String? id;
  int? type;
  String? title;
  String? text;
  DateTime? date;

  NotificationModel({this.id, this.type, this.title, this.date, this.text});

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        id: json["id"],
        type: json["type"],
        title: json["title"],
        text: json["text"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "type": type,
    "title": title,
    "text": text,
    "date": date?.toIso8601String(),
  };
}
