
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/vehicle.dart';
import '../providers/garage_provider.dart';
import '../widgets/vehicle_card.dart';
import 'add_vehicle_screen.dart';
import 'vehicle_details_screen.dart';

class GarageScreen extends ConsumerWidget {
  const GarageScreen({super.key});

  Future<void> _openAddVehicle(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const AddVehicleScreen(),
      ),
    );
  }

  Future<void> _openEditVehicle(
    BuildContext context,
    Vehicle vehicle,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddVehicleScreen(vehicle: vehicle),
      ),
    );
  }

  Future<void> _openVehicleDetails(
    BuildContext context,
    WidgetRef ref,
    Vehicle vehicle,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VehicleDetailsScreen(vehicle: vehicle),
      ),
    );

    ref.invalidate(garageProvider);
  }

  Future<void> _setActiveVehicle(
    BuildContext context,
    WidgetRef ref,
    int id,
  ) async {
    try {
      await ref.read(garageProvider.notifier).setActiveVehicle(id);
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось выбрать автомобиль: $error'),
        ),
      );
    }
  }

  Future<void> _deleteVehicle(
    BuildContext context,
    WidgetRef ref,
    int id,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить автомобиль?'),
        content: const Text(
          'Все данные этого автомобиля будут удалены из гаража.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(garageProvider.notifier).deleteVehicle(id);
      } catch (error) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Не удалось удалить автомобиль: $error'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garageState = ref.watch(garageProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      body: SafeArea(
        child: garageState.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  const Text('Не удалось загрузить гараж'),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      ref.invalidate(garageProvider);
                    },
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            ),
          ),
          data: (vehicles) {
            if (vehicles.isEmpty) {
              return _EmptyGarage(
                onAdd: () => _openAddVehicle(context),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Мой гараж',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Все ваши автомобили в одном месте',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filled(
                        onPressed: () => _openAddVehicle(context),
                        icon: const Icon(Icons.add),
                        tooltip: 'Добавить автомобиль',
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Автомобилей: ${vehicles.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: vehicles.length,
                    itemBuilder: (context, index) {
                      final vehicle = vehicles[index];

                      return VehicleCard(
                        vehicle: vehicle,
                        onTap: () {
                          _openVehicleDetails(
                            context,
                            ref,
                            vehicle,
                          );
                        },
                        onSetActive: () {
                          if (vehicle.id != null) {
                            _setActiveVehicle(
                              context,
                              ref,
                              vehicle.id!,
                            );
                          }
                        },
                        onEdit: () {
                          _openEditVehicle(context, vehicle);
                        },
                        onDelete: () {
                          if (vehicle.id != null) {
                            _deleteVehicle(
                              context,
                              ref,
                              vehicle.id!,
                            );
                          }
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () => _openAddVehicle(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Добавить автомобиль'),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EmptyGarage extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyGarage({
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.directions_car_outlined,
                size: 58,
                color: primary,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Ваш гараж пока пуст',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Добавьте свой автомобиль, чтобы вести историю обслуживания и контролировать пробег.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Добавить автомобиль'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
