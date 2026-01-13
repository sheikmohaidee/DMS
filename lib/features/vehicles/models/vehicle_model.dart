class Vehicle {
  final String vehicleModel;
  final String type;
  final String plateNumber;
  final int capacity;

  Vehicle({
    required this.vehicleModel,
    required this.type,
    required this.plateNumber,
    required this.capacity,
  });

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      vehicleModel: map['vehicleModel'] as String,
      type: map['type'] as String,
      plateNumber: map['plateNumber'] as String,
      capacity: map['capacity'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vehicleModel': vehicleModel,
      'type': type,
      'plateNumber': plateNumber,
      'capacity': capacity,
    };
  }
}
