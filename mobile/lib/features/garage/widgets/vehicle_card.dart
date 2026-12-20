
import 'dart:io';

import 'package:flutter/material.dart';

import '../data/vehicle_photo_service.dart';
import '../models/vehicle.dart';

class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback onTap;
  final VoidCallback onSetActive;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.onTap,
    required this.onSetActive,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: vehicle.isActive
              ? colorScheme.primary
              : Colors.grey.shade200,
          width: vehicle.isActive ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMainPhoto(),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${vehicle.brand} ${vehicle.model}',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              [
                                vehicle.year.toString(),
                                if (vehicle.generation.isNotEmpty)
                                  vehicle.generation,
                              ].join(' · '),
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') onEdit();
                          if (value == 'delete') onDelete();
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text('Редактировать'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Удалить'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Icon(
                        Icons.speed,
                        size: 19,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${vehicle.mileage} км',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      if (vehicle.isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primary
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Активный',
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else
                        TextButton(
                          onPressed: onSetActive,
                          child: const Text('Сделать активным'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Нажмите, чтобы открыть автомобиль',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainPhoto() {
    if (vehicle.id == null) {
      return _photoPlaceholder();
    }

    return FutureBuilder<List<String>>(
      future: VehiclePhotoService.instance.getPhotos(vehicle.id!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _photoPlaceholder(
            child: const CircularProgressIndicator(),
          );
        }

        final photos = snapshot.data;

        if (photos == null || photos.isEmpty) {
          return _photoPlaceholder();
        }

        return SizedBox(
          width: double.infinity,
          height: 180,
          child: Image.file(
            File(photos.first),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _photoPlaceholder();
            },
          ),
        );
      },
    );
  }

  Widget _photoPlaceholder({Widget? child}) {
    return Container(
      width: double.infinity,
      height: 140,
      color: Colors.blueGrey.withValues(alpha: 0.08),
      child: child ??
          const Icon(
            Icons.directions_car_filled_outlined,
            size: 58,
            color: Colors.blueGrey,
          ),
    );
  }
}
