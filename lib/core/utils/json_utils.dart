// An extension on Map to add reusable parsing methods.
import 'package:cloud_firestore/cloud_firestore.dart';

extension JsonUtils on Map<String, dynamic> {
  // A generic helper method to safely parse a list.
  List<T> parseList<T>(
    String key,
    T Function(dynamic json) parser,
  ) {
    final dynamic value = this[key];
    if (value is List) {
      // If the key exists and is a List, map over it and parse.
      return List<T>.from(value.map((x) => parser(x)));
    }
    // Return an empty list if the key is missing or the value is not a list.
    return [];
  }

  // A generic helper method to safely parse a single object.
  T parseObject<T>(
    String key,
    T Function(Map<String, dynamic> json) parser,
    T defaultValue,
  ) {
    final dynamic value = this[key];
    if (value is Map<String, dynamic>) {
      // If the key exists and is a Map, parse it.
      return parser(value);
    }
    // Return the default value if the key is missing or the value is not a map.
    return defaultValue;
  }

  // A generic helper method to safely parse any primitive value.
  T parseValue<T>(
    String key,
    T defaultValue,
  ) {
    final dynamic value = this[key];

    // Special handling for Firestore timestamps
    if (T == Timestamp && value is Timestamp) {
      return value as T;
    }

    if (value is T) {
      // If the key exists and the type matches, return the value.
      return value;
    }
    // Otherwise, return the specified default value.
    return defaultValue;
  }
}
