import 'package:flutter/material.dart';
import 'package:flutter_initials/flutter_initials.dart';
import 'package:fluttertoast/fluttertoast.dart';

class Utility {
  static String getInitials(String name) {
    String initials = FlutterInitials.getInitials(name);
    initials = initials.replaceAll('Rs', '₹');

    return initials;
  }
}

void showSuccessToast(String message) {
  Fluttertoast.showToast(
    msg: message,
    toastLength: Toast.LENGTH_LONG,
    gravity: ToastGravity.BOTTOM,
    backgroundColor: Colors.green,
    textColor: Colors.white,
  );
}

void showErrorToast(String message) {
  Fluttertoast.showToast(
    msg: message,
    toastLength: Toast.LENGTH_LONG,
    gravity: ToastGravity.BOTTOM,
    backgroundColor: Colors.red,
    textColor: Colors.white,
  );
}
