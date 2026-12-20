
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/garage_database.dart';
import '../models/vehicle.dart';

final garageProvider =
    AsyncNotifierProvider<GarageNotifier, List<Vehicle>>(
  GarageNotifier.new,
);

class GarageNotifier extends AsyncNotifier<List<Vehicle>> {
  final GarageDatabase _database = GarageDatabase.instance;

  @override
  Future<List<Vehicle>> build() async {
    return _database.getVehicles();
  }

  Future<void> addVehicle(Vehicle vehicle) async {
    await _database.insertVehicle(vehicle);
    await _reloadVehicles();
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    await _database.updateVehicle(vehicle);
    await _reloadVehicles();
  }

  Future<void> updateVehicleMetrics({
    required Vehicle vehicle,
    required int mileage,
    required int engineHours,
  }) async {
    if (vehicle.id == null) {
      throw ArgumentError('У автомобиля отсутствует ID');
    }

    if (mileage < vehicle.mileage) {
      throw ArgumentError(
        'Новый пробег не может быть меньше текущего',
      );
    }

    if (engineHours < vehicle.engineHours) {
      throw ArgumentError(
        'Новые моточасы не могут быть меньше текущих',
      );
    }

    final updatedVehicle = vehicle.copyWith(
      mileage: mileage,
      engineHours: engineHours,
    );

    await _database.updateVehicle(updatedVehicle);
    await _reloadVehicles();
  }

  Future<void> deleteVehicle(int id) async {
    await _database.deleteVehicle(id);
    await _reloadVehicles();
  }

  Future<void> setActiveVehicle(int id) async {
    await _database.setActiveVehicle(id);
    await _reloadVehicles();
  }

  Future<void> _reloadVehicles() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(
      () => _database.getVehicles(),
    );
  }
}
