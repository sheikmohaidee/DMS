// repositories/delivery_confirmation_repository.dart
import 'package:beez_dms/core/utils/const.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/deliver_confirmation.dart';

final firestoreProvider = Provider((ref) => fireStore);

final deliveryConfirmationRepositoryProvider = Provider((ref) {
  final firestore = ref.watch(firestoreProvider);
  return DeliveryConfirmationRepository(firestore!);
});

class DeliveryConfirmationRepository {
  DeliveryConfirmationRepository(fireStore);

  CollectionReference<DeliveryConfirmation> get _confirmations =>
      fireStore!.collection(COLLECTION_DELIVERY_CONFIRMATION).withConverter(
            fromFirestore: DeliveryConfirmation.fromFirestore,
            toFirestore: (confirmation, _) => confirmation.toFirestore(),
          );

  Future<void> saveConfirmation({
    required String orderId,
    required String signatureImage,
  }) async {
    await _confirmations.add(
      DeliveryConfirmation(
        orderId: orderId,
        acknowledgement: signatureImage,
        createdAt: DateTime.now(),
      ),
    );
  }

  Stream<List<DeliveryConfirmation>> getConfirmationsByOrder(String orderId) {
    return _confirmations
        .where('orderId', isEqualTo: orderId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}
