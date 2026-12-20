
import 'dart:io';

import 'package:flutter/material.dart';

import '../data/vehicle_photo_service.dart';

class VehiclePhotosScreen extends StatefulWidget {
  final int vehicleId;

  const VehiclePhotosScreen({
    super.key,
    required this.vehicleId,
  });

  @override
  State<VehiclePhotosScreen> createState() =>
      _VehiclePhotosScreenState();
}

class _VehiclePhotosScreenState
    extends State<VehiclePhotosScreen> {
  final VehiclePhotoService _photoService =
      VehiclePhotoService.instance;

  List<String> _photos = [];
  bool _isLoading = true;
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    try {
      final photos = await _photoService.getPhotos(
        widget.vehicleId,
      );

      if (!mounted) return;

      setState(() {
        _photos = photos;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      _showMessage('Не удалось загрузить фотографии');
    }
  }

  Future<void> _showAddOptions() async {
    if (_photos.length >= VehiclePhotoService.maxPhotos) {
      _showMessage('Максимум 10 фотографий');
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Выбрать из галереи'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _addPhoto(fromCamera: false);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Сделать фотографию'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _addPhoto(fromCamera: true);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addPhoto({required bool fromCamera}) async {
    setState(() => _isAdding = true);

    try {
      final photoPath = fromCamera
          ? await _photoService.takePhoto(widget.vehicleId)
          : await _photoService.pickFromGallery(widget.vehicleId);

      if (photoPath != null) {
        await _loadPhotos();
        _showMessage('Фотография добавлена');
      }
    } catch (e) {
      _showMessage(
        e.toString().contains('не более')
            ? 'Можно добавить не более 10 фотографий'
            : 'Не удалось добавить фотографию',
      );
    } finally {
      if (mounted) {
        setState(() => _isAdding = false);
      }
    }
  }

  Future<void> _deletePhoto(String photoPath) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Удалить фотографию?'),
          content: const Text(
            'Фотография будет удалена из автомобиля.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await _photoService.deletePhoto(
        widget.vehicleId,
        photoPath,
      );

      await _loadPhotos();

      if (mounted) {
        _showMessage('Фотография удалена');
      }
    } catch (e) {
      _showMessage('Не удалось удалить фотографию');
    }
  }

  void _openPhoto(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _PhotoViewerScreen(
          photos: _photos,
          initialIndex: index,
        ),
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Фотографии автомобиля'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Text(
                        'Фотографии',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge,
                      ),
                      const Spacer(),
                      Text(
                        '${_photos.length}/10',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _photos.isEmpty
                      ? _buildEmptyState()
                      : _buildPhotoGrid(),
                ),
              ],
            ),
      floatingActionButton: _isLoading || _isAdding
          ? null
          : FloatingActionButton.extended(
              onPressed: _showAddOptions,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Добавить фото'),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            const Text(
              'Пока нет фотографий',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Добавьте фотографии автомобиля, '
              'чтобы они всегда были под рукой.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoGrid() {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _photos.length,
      itemBuilder: (context, index) {
        final photo = _photos[index];

        return GestureDetector(
          onTap: () => _openPhoto(index),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  File(photo),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) {
                    return const ColoredBox(
                      color: Colors.black12,
                      child: Icon(Icons.broken_image_outlined),
                    );
                  },
                ),
              ),
              if (index == 0)
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Главное фото',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              Positioned(
                right: 6,
                top: 6,
                child: IconButton.filledTonal(
                  onPressed: () => _deletePhoto(photo),
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Удалить фотографию',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PhotoViewerScreen extends StatefulWidget {
  final List<String> photos;
  final int initialIndex;

  const _PhotoViewerScreen({
    required this.photos,
    required this.initialIndex,
  });

  @override
  State<_PhotoViewerScreen> createState() =>
      _PhotoViewerScreenState();
}

class _PhotoViewerScreenState
    extends State<_PhotoViewerScreen> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();

    _currentIndex = widget.initialIndex;

    _controller = PageController(
      initialPage: widget.initialIndex,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          '${_currentIndex + 1}/${widget.photos.length}',
        ),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.photos.length,
        onPageChanged: (index) {
          setState(() => _currentIndex = index);
        },
        itemBuilder: (context, index) {
          return InteractiveViewer(
            minScale: 0.8,
            maxScale: 4,
            child: Center(
              child: Image.file(
                File(widget.photos[index]),
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      ),
    );
  }
}
