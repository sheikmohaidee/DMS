import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  String documentId = 'doc-id';
  String authCode = 'auth-code';

  Future<void> setUserId(String id) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    pref.setString(documentId, id);
  }

  Future<String?> getUserId() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    var docId = pref.getString(documentId);
    return docId;
  }

  Future<void> setAuthCode(String id) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    pref.setString(authCode, id);
  }

  Future<String?> getAuthCode() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    var docId = pref.getString(authCode);
    return docId;
  }
}
