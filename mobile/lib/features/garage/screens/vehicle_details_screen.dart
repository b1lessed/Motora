
import 'dart:io';

import 'package:flutter/material.dart';

import '../data/vehicle_photo_service.dart';
import '../models/vehicle.dart';
import 'vehicle_photos_screen.dart';

class VehicleDetailsScreen extends StatefulWidget {
  final Vehicle vehicle;

  const VehicleDetailsScreen({
    super.key,
    required this.vehicle,
  });

  @override
  State<VehicleDetailsScreen> createState() =>
      _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState
    extends State<VehicleDetailsScreen> {
  List<String> _photos = [];
  bool _isLoadingPhotos = true;

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    final vehicleId = widget.vehicle.id;

    if (vehicleId == null) {
      setState(() => _isLoadingPhotos = false);
      return;
    }

    try {
      final photos = await VehiclePhotoService.instance
          .getPhotos(vehicleId);

      if (!mounted) return;

      setState(() {
        _photos = photos;
        _isLoadingPhotos = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingPhotos = false);
    }
  }

  Future<void> _openGallery() async {
    final vehicleId = widget.vehicle.id;

    if (vehicleId == null) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VehiclePhotosScreen(
          vehicleId: vehicleId,
        ),
      ),
    );

    if (!mounted) return;

    setState(() => _isLoadingPhotos = true);
    await _loadPhotos();
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = widget.vehicle;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Автомобиль'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _buildMainPhoto(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${vehicle.brand} ${vehicle.model}',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  [
                    vehicle.year.toString(),
                    if (vehicle.generation.isNotEmpty)
                      vehicle.generation,
                  ].join(' · '),
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 20),

                _buildMileageCard(),

                const SizedBox(height: 28),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Фотографии',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _openGallery,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text('${_photos.length}/10'),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                _buildPhotoPreview(),

                const SizedBox(height: 28),

                const Text(
                  'Характеристики',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                _buildInfoCard([
                  _infoRow('Марка', vehicle.brand),
                  _infoRow('Модель', vehicle.model),
                  _infoRow('Год выпуска', vehicle.year.toString()),
                  _infoRow('Поколение', vehicle.generation),
                  _infoRow('VIN', vehicle.vin),
                  _infoRow('Госномер', vehicle.licensePlate),
                  _infoRow('Тип двигателя', vehicle.engineType),
                  _infoRow(
                    'Объём двигателя',
                    vehicle.engineVolume == 0
                        ? ''
                        : '${vehicle.engineVolume} л',
                  ),
                  _infoRow(
                    'Мощность',
                    vehicle.horsepower == 0
                        ? ''
                        : '${vehicle.horsepower} л.с.',
                  ),
                  _infoRow('Коробка передач', vehicle.transmission),
                  _infoRow('Привод', vehicle.drive),
                ]),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openGallery,
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Добавить фото'),
      ),
    );
  }

  Widget _buildMainPhoto() {
    if (_isLoadingPhotos) {
      return Container(
        height: 230,
        color: Colors.blueGrey.withValues(alpha: 0.08),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_photos.isEmpty) {
      return Container(
        height: 230,
        color: Colors.blueGrey.withValues(alpha: 0.08),
        child: const Center(
          child: Icon(
            Icons.directions_car_outlined,
            size: 90,
            color: Colors.blueGrey,
          ),
        ),
      );
    }

    return SizedBox(
      height: 230,
      width: double.infinity,
      child: Image.file(
        File(_photos.first),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Icon(Icons.broken_image_outlined, size: 60),
          );
        },
      ),
    );
  }

  Widget _buildMileageCard() {
    final vehicle = widget.vehicle;

    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer
          .withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Пробег'),
                  const SizedBox(height: 5),
                  Text(
                    '${vehicle.mileage} км',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 45,
              color: Colors.grey.shade400,
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Моточасы'),
                  const SizedBox(height: 5),
                  Text(
                    '${vehicle.engineHours} ч',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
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

  Widget _buildPhotoPreview() {
    if (_photos.isEmpty) {
      return OutlinedButton.icon(
        onPressed: _openGallery,
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Добавить первую фотографию'),
      );
    }

    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _photos.length > 4 ? 4 : _photos.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(_photos[index]),
              width: 110,
              height: 100,
              fit: BoxFit.cover,
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> rows) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: rows),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    if (value.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
