import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

Future<String> generateSequentialBillNo(FirebaseFirestore firestore) async {
  final todayId = DateFormat('yyyy-MM-dd').format(DateTime.now());
  final docRef = firestore.collection('bill_counters').doc(todayId);

  return firestore.runTransaction((transaction) async {
    final snapshot = await transaction.get(docRef);

    int nextBillNo = 1;

    if (snapshot.exists) {
      final current = snapshot.get('lastBillNo') as int;
      nextBillNo = current + 1;
    }

    transaction.set(docRef, {
      'lastBillNo': nextBillNo,
      'updatedAt': Timestamp.now(),
    });

    print('Generated Bill No: $nextBillNo at Timestamp: ${Timestamp.now()}');

    // format → 01, 02, 03
    return nextBillNo.toString().padLeft(2, '0');
  });
}
