
class Vehicle {
  final int? id;
  final String brand;
  final String model;
  final int year;
  final String generation;
  final String vin;
  final String licensePlate;
  final String engineType;
  final double engineVolume;
  final int horsepower;
  final String transmission;
  final String drive;
  final int mileage;
  final int engineHours;
  final bool isActive;

  const Vehicle({
    this.id,
    required this.brand,
    required this.model,
    required this.year,
    this.generation = '',
    this.vin = '',
    this.licensePlate = '',
    this.engineType = '',
    this.engineVolume = 0,
    this.horsepower = 0,
    this.transmission = '',
    this.drive = '',
    this.mileage = 0,
    this.engineHours = 0,
    this.isActive = false,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'brand': brand,
      'model': model,
      'year': year,
      'generation': generation,
      'vin': vin,
      'licensePlate': licensePlate,
      'engineType': engineType,
      'engineVolume': engineVolume,
      'horsepower': horsepower,
      'transmission': transmission,
      'drive': drive,
      'mileage': mileage,
      'engineHours': engineHours,
      'isActive': isActive ? 1 : 0,
    };
  }

  factory Vehicle.fromMap(Map<String, Object?> map) {
    return Vehicle(
      id: map['id'] as int?,
      brand: map['brand'] as String,
      model: map['model'] as String,
      year: map['year'] as int,
      generation: map['generation'] as String? ?? '',
      vin: map['vin'] as String? ?? '',
      licensePlate: map['licensePlate'] as String? ?? '',
      engineType: map['engineType'] as String? ?? '',
      engineVolume: (map['engineVolume'] as num?)?.toDouble() ?? 0,
      horsepower: map['horsepower'] as int? ?? 0,
      transmission: map['transmission'] as String? ?? '',
      drive: map['drive'] as String? ?? '',
      mileage: map['mileage'] as int? ?? 0,
      engineHours: map['engineHours'] as int? ?? 0,
      isActive: (map['isActive'] as int? ?? 0) == 1,
    );
  }

  Vehicle copyWith({
    int? id,
    String? brand,
    String? model,
    int? year,
    String? generation,
    String? vin,
    String? licensePlate,
    String? engineType,
    double? engineVolume,
    int? horsepower,
    String? transmission,
    String? drive,
    int? mileage,
    int? engineHours,
    bool? isActive,
  }) {
    return Vehicle(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      generation: generation ?? this.generation,
      vin: vin ?? this.vin,
      licensePlate: licensePlate ?? this.licensePlate,
      engineType: engineType ?? this.engineType,
      engineVolume: engineVolume ?? this.engineVolume,
      horsepower: horsepower ?? this.horsepower,
      transmission: transmission ?? this.transmission,
      drive: drive ?? this.drive,
      mileage: mileage ?? this.mileage,
      engineHours: engineHours ?? this.engineHours,
      isActive: isActive ?? this.isActive,
    );
  }
}
