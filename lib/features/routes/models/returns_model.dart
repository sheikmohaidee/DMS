class ReturnsModel {
  String returnId;
  String customerId;
  DateTime dateTime;
  String reason;

  ReturnsModel({
    required this.returnId,
    required this.customerId,
    required this.dateTime,
    required this.reason,
  });

  factory ReturnsModel.fromJson(Map<String, dynamic> json) => ReturnsModel(
        returnId: json["returnId"],
        customerId: json["customerId"],
        dateTime: DateTime.parse(json["dateTime"]),
        reason: json["reason"],
      );

  Map<String, dynamic> toJson() => {
        "returnId": returnId,
        "customerId": customerId,
        "dateTime": dateTime.toIso8601String(),
        "reason": reason,
      };
}
