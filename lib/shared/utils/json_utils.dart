import 'package:test/test.dart';

// An extension on Map to add reusable parsing methods.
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
    if (value is T) {
      // If the key exists and the type matches, return the value.
      return value;
    }
    // Otherwise, return the specified default value.
    return defaultValue;
  }
}

void main() {
  group('JsonUtils Extension', () {
    // Mock data for testing
    const validJson = {
      'listKey': [1, 2, 3],
      'objectKey': {'id': 101, 'name': 'Test'},
      'primitiveString': 'hello',
      'primitiveInt': 42,
      'primitiveBool': true,
    };

    const invalidJson = {
      'listKey': 'not a list',
      'objectKey': 'not an object',
      'primitiveString': 123,
      'primitiveInt': 'not an int',
      'primitiveBool': 0,
    };

    // Explicitly type the empty map to match the extension's signature.
    const emptyJson = <String, dynamic>{};

    // Tests for parseList
    group('parseList', () {
      test('should parse a list correctly when key exists and is a List', () {
        final list = validJson.parseList<int>('listKey', (json) => json as int);
        expect(list, [1, 2, 3]);
      });

      test('should return an empty list when key is missing', () {
        final list = emptyJson.parseList<int>('listKey', (json) => json as int);
        expect(list, isEmpty);
      });

      test('should return an empty list when data type is incorrect', () {
        final list =
            invalidJson.parseList<int>('listKey', (json) => json as int);
        expect(list, isEmpty);
      });
    });

    // Tests for parseObject
    group('parseObject', () {
      test('should parse an object correctly when key exists and is a Map', () {
        final obj = validJson.parseObject<MockObject>(
            'objectKey', MockObject.fromJson, MockObject(id: 0, name: ''));
        expect(obj.id, 101);
        expect(obj.name, 'Test');
      });

      test('should return default value when key is missing', () {
        final obj = emptyJson.parseObject<MockObject>(
            'objectKey', MockObject.fromJson, MockObject(id: 0, name: ''));
        expect(obj.id, 0);
        expect(obj.name, '');
      });

      test('should return default value when data type is incorrect', () {
        final obj = invalidJson.parseObject<MockObject>(
            'objectKey', MockObject.fromJson, MockObject(id: 0, name: ''));
        expect(obj.id, 0);
        expect(obj.name, '');
      });
    });

    // Tests for parseValue
    group('parseValue', () {
      test('should parse a string correctly', () {
        final value = validJson.parseValue<String>('primitiveString', '');
        expect(value, 'hello');
      });

      test('should parse an int correctly', () {
        final value = validJson.parseValue<int>('primitiveInt', 0);
        expect(value, 42);
      });

      test('should parse a bool correctly', () {
        final value = validJson.parseValue<bool>('primitiveBool', false);
        expect(value, true);
      });

      test('should return default value when key is missing', () {
        final value =
            emptyJson.parseValue<String>('primitiveString', 'default');
        expect(value, 'default');
      });

      test('should return default value when data type is incorrect', () {
        final value =
            invalidJson.parseValue<String>('primitiveString', 'default');
        expect(value, 'default');
      });
    });

    // Tests for the MockObject class itself.
    group('MockObject', () {
      test('should parse a valid JSON map correctly', () {
        final json = {'id': 123, 'name': 'Sample'};
        final mockObject = MockObject.fromJson(json);
        expect(mockObject.id, 123);
        expect(mockObject.name, 'Sample');
      });

      test('should throw a TypeError for invalid data types', () {
        final json = {'id': '123', 'name': 456};
        expect(() => MockObject.fromJson(json), throwsA(isA<TypeError>()));
      });

      test('should throw a TypeError if a required key is missing', () {
        final json = {'id': 123};
        expect(() => MockObject.fromJson(json), throwsA(isA<TypeError>()));
      });
    });
  });
}

class MockObject {
  final int id;
  final String name;

  MockObject({required this.id, required this.name});

  factory MockObject.fromJson(Map<String, dynamic> json) {
    return MockObject(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}
