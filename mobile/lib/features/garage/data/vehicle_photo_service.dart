
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'garage_database.dart';

class VehiclePhotoService {
  VehiclePhotoService._();

  static final VehiclePhotoService instance =
      VehiclePhotoService._();

  final ImagePicker _picker = ImagePicker();

  final GarageDatabase _database = GarageDatabase.instance;

  static const int maxPhotos = 10;

  // Получение фотографий автомобиля.
  // Первая фотография является главной.
  Future<List<String>> getPhotos(int vehicleId) async {
    return _database.getVehiclePhotos(vehicleId);
  }

  // Выбор фотографии из галереи.
  Future<String?> pickFromGallery(int vehicleId) async {
    return _pickAndSave(
      vehicleId,
      ImageSource.gallery,
    );
  }

  // Съёмка фотографии камерой.
  Future<String?> takePhoto(int vehicleId) async {
    return _pickAndSave(
      vehicleId,
      ImageSource.camera,
    );
  }

  // Выбор, копирование и сохранение фотографии.
  Future<String?> _pickAndSave(
    int vehicleId,
    ImageSource source,
  ) async {
    final currentPhotos = await getPhotos(vehicleId);

    if (currentPhotos.length >= maxPhotos) {
      throw Exception(
        'Можно добавить не более $maxPhotos фотографий',
      );
    }

    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 2000,
      maxHeight: 2000,
    );

    if (image == null) {
      return null;
    }

    final directory = await getApplicationDocumentsDirectory();

    final photosDirectory = Directory(
      path.join(
        directory.path,
        'vehicle_photos',
        vehicleId.toString(),
      ),
    );

    if (!await photosDirectory.exists()) {
      await photosDirectory.create(recursive: true);
    }

    final extension = path.extension(image.path).isNotEmpty
        ? path.extension(image.path)
        : '.jpg';

    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}$extension';

    final destinationPath = path.join(
      photosDirectory.path,
      fileName,
    );

    await File(image.path).copy(destinationPath);

    try {
      await _database.addVehiclePhoto(
        vehicleId,
        destinationPath,
      );
    } catch (_) {
      await File(destinationPath).delete();
      rethrow;
    }

    return destinationPath;
  }

  // Удаление фотографии из базы и памяти телефона.
  Future<void> deletePhoto(
    int vehicleId,
    String imagePath,
  ) async {
    await _database.deleteVehiclePhoto(
      vehicleId,
      imagePath,
    );

    final file = File(imagePath);

    if (await file.exists()) {
      await file.delete();
    }
  }

  // Проверка существования фотографии.
  Future<bool> photoExists(String imagePath) async {
    return File(imagePath).exists();
  }
}
