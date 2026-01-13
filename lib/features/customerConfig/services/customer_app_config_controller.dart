import 'package:beez_dms/features/customerConfig/model/customer_app_config_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

String collectionName = 'CustomerAppConfig';

class CustomerAppController {
  final _db = FirebaseFirestore.instance.collection('CustomerAppConfig');

  Future<List<CustomerAppConfig>> getCustomerAppConfig() async {
    QuerySnapshot<Map<String, dynamic>> snapshot = await _db.get();
    return snapshot.docs
        .map((docSnapshot) => CustomerAppConfig.fromSnapshot(docSnapshot))
        .toList();
  }
}
