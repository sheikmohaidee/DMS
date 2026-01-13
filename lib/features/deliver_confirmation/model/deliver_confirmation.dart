// models/delivery_confirmation.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class DeliveryConfirmation {
  final String? id;
  final String orderId;
  final String acknowledgement; // base64 image
  final DateTime createdAt;

  DeliveryConfirmation({
    this.id,
    required this.orderId,
    required this.acknowledgement,
    required this.createdAt,
  });

  factory DeliveryConfirmation.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data()!;
    return DeliveryConfirmation(
      id: snapshot.id,
      orderId: data['orderId'],
      acknowledgement: data['acknowledgement'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'orderId': orderId,
      'acknowledgement': acknowledgement,
      'createdAt': createdAt,
    };
  }
}
