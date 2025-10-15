import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/camera_model.dart';
import '../../../maps/utils/map_utils.dart';
import '../../data/camera_repository.dart';

final cameraRepositoryProvider = Provider<CameraRepository>((ref) {
  return CameraRepository();
});

final camerasStreamProvider = StreamProvider<List<CameraModel>>((ref) {
  return ref.watch(cameraRepositoryProvider).getCamerasStream();
});

class CameraMapView extends ConsumerStatefulWidget {
  const CameraMapView({Key? key}) : super(key: key);

  @override
  ConsumerState<CameraMapView> createState() => _CameraMapViewState();
}

class _CameraMapViewState extends ConsumerState<CameraMapView> {
  final MapController _mapController = MapController();
  List<Marker> _markers = [];
  List<CircleMarker> _circles = [];
  CameraModel? _selectedCamera;
  List<CameraModel> _cameras = [];

  @override
  Widget build(BuildContext context) {
    final camerasAsync = ref.watch(camerasStreamProvider);

    return camerasAsync.when(
      data: (cameras) {
        _cameras = cameras;
        _updateMarkers(cameras);

        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                center: LatLng(AppConstants.defaultLatitude, AppConstants.defaultLongitude),
                zoom: AppConstants.defaultZoom,
                onTap: (_, __) => setState(() => _selectedCamera = null),
              ),
              children: [
                TileLayer(urlTemplate: AppConstants.mapTileUrl, userAgentPackageName: AppConstants.mapUserAgent),
                MarkerLayer(markers: _markers),
                CircleLayer(circles: _circles),
              ],
            ),

            // top-right stats
            Positioned(
              top: 16,
              right: 16,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildStatItem('Total', cameras.length.toString(), AppColors.grey600, Icons.videocam),
                      const SizedBox(width: 12),
                      _buildStatItem('Active', cameras.where((c) => c.isActive).length.toString(), AppColors.cameraActive, Icons.check_circle),
                      const SizedBox(width: 12),
                      _buildStatItem('Offline', cameras.where((c) => c.isOffline).length.toString(), AppColors.cameraOffline, Icons.error),
                    ],
                  ),
                ),
              ),
            ),

            // add camera FAB
            Positioned(
              bottom: 16,
              right: 16,
              child: FloatingActionButton(
                onPressed: _showAddCameraDialog,
                child: const Icon(Icons.add),
              ),
            ),

            // selected camera details
            if (_selectedCamera != null)
              Positioned(
                left: 16,
                right: 16,
                top: 16,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(_selectedCamera!.name, style: AppTextStyles.h6)),
                            IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _selectedCamera = null)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildDetailRow('Status', _selectedCamera!.statusLabel),
                        _buildDetailRow('Zone', _selectedCamera!.zone ?? 'N/A'),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(onPressed: () => _deleteCamera(_selectedCamera!.id), child: const Text('Delete')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, st) => Center(child: Text('Error loading cameras: $err')),
    );
  }

  Widget _buildStatItem(String label, String value, Color color, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.h6.copyWith(color: color)),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.body2.copyWith(color: AppColors.grey600)),
          Text(value, style: AppTextStyles.subtitle2),
        ],
      ),
    );
  }

  void _updateMarkers(List<CameraModel> cameras) {
    final newMarkers = <Marker>[];
    final newCircles = <CircleMarker>[];

    for (final camera in cameras) {
      final markerColor = camera.isActive
          ? AppColors.cameraActive
          : camera.isOffline
              ? AppColors.cameraOffline
              : AppColors.cameraMaintenance;

      newMarkers.add(
        MapUtils.createMarker(
          position: camera.position,
          key: camera.id,
          color: markerColor,
          child: GestureDetector(
            onTap: () => setState(() => _selectedCamera = camera),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.videocam, color: markerColor),
                Text(camera.name, style: TextStyle(fontSize: 12, color: markerColor)),
              ],
            ),
          ),
        ),
      );

      newCircles.add(
        MapUtils.createCircle(
          center: camera.position,
          id: camera.id,
          radius: camera.detectionRadius,
          color: markerColor,
          borderColor: markerColor,
        ),
      );
    }

    setState(() {
      _markers = newMarkers;
      _circles = newCircles;
    });
  }

  void _showAddCameraDialog() {
    final nameController = TextEditingController();
    final latController = TextEditingController();
    final lngController = TextEditingController();
    final zoneController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Camera'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Camera Name')),
              TextField(controller: latController, decoration: const InputDecoration(labelText: 'Latitude'), keyboardType: TextInputType.number),
              TextField(controller: lngController, decoration: const InputDecoration(labelText: 'Longitude'), keyboardType: TextInputType.number),
              TextField(controller: zoneController, decoration: const InputDecoration(labelText: 'Zone (Optional)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isEmpty || latController.text.isEmpty || lngController.text.isEmpty) return;
              final camera = CameraModel(
                id: const Uuid().v4(),
                name: nameController.text.trim(),
                latitude: double.parse(latController.text),
                longitude: double.parse(lngController.text),
                status: AppConstants.cameraActive,
                detectionRadius: AppConstants.cameraDetectionRadius,
                zone: zoneController.text.isEmpty ? null : zoneController.text.trim(),
                installedAt: DateTime.now(),
              );
              ref.read(cameraRepositoryProvider).addCamera(camera);
              Navigator.of(context).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _deleteCamera(String id) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Camera'),
        content: const Text('Are you sure you want to delete this camera?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              ref.read(cameraRepositoryProvider).deleteCamera(id);
              setState(() => _selectedCamera = null);
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

  const CameraMapView({super.key});



  @override

  ConsumerState<CameraMapView> createState() => _CameraMapViewState();final cameraRepositoryProvider = Provider<CameraRepository>((ref) {import '../../../../core/theme/app_text_styles.dart';import '../../../../core/theme/app_text_styles.dart';

}

  return CameraRepository();

class _CameraMapViewState extends ConsumerState<CameraMapView> {

  final MapController _mapController = MapController();});import '../../../../core/constants/app_constants.dart';import '../../../../core/constants/app_constants.dart';

  final List<Marker> _markers = [];

  final List<CircleMarker> _circles = [];

  CameraModel? _selectedCamera;

  List<CameraModel> _cameras = [];final camerasStreamProvider = StreamProvider<List<CameraModel>>((ref) {import '../../../../core/models/camera_model.dart';import '../../../../core/models/camera_model.dart';



  @override  return ref.watch(cameraRepositoryProvider).getCamerasStream();

  Widget build(BuildContext context) {

    final camerasAsync = ref.watch(camerasStreamProvider);});import '../../../maps/utils/map_utils.dart';import '../../../maps/utils/map_utils.dart';



    return camerasAsync.when(

      data: (List<CameraModel> cameras) {

        _cameras = cameras;class CameraMapView extends ConsumerStatefulWidget {import '../../data/camera_repository.dart';import '../../data/camera_repository.dart';

        _updateMarkers(cameras);

        return Stack(  const CameraMapView({super.key});

          children: [

            FlutterMap(

              mapController: _mapController,

              options: MapOptions(  @override

                initialCenter: LatLng(

                  AppConstants.defaultLatitude,  ConsumerState<CameraMapView> createState() => _CameraMapViewState();final cameraRepositoryProvider = Provider<CameraRepository>((ref) {final cameraRepositoryProvider = Provider<CameraRepository>((ref) {

                  AppConstants.defaultLongitude,

                ),}

                initialZoom: AppConstants.defaultZoom,

                onTap: (_, __) => setState(() => _selectedCamera = null),  return CameraRepository();  return CameraRepository();

              ),

              children: [class _CameraMapViewState extends ConsumerState<CameraMapView> {

                TileLayer(

                  urlTemplate: AppConstants.mapTileUrl,  final MapController _mapController = MapController();});});

                  userAgentPackageName: AppConstants.mapUserAgent,

                ),  final List<Marker> _markers = [];

                MarkerLayer(markers: _markers),

                CircleLayer(circles: _circles),  final List<CircleMarker> _circles = [];

              ],

            ),  CameraModel? _selectedCamera;

            if (_selectedCamera != null)

              Positioned(final camerasStreamProvider = StreamProvider<List<CameraModel>>((ref) {final camerasStreamProvider = StreamProvider<List<CameraModel>>((ref) {

                top: 16,

                left: 16,  void _onMapTap(TapPosition tapPosition, LatLng point) {

                right: 16,

                child: Card(    setState(() {  return ref.watch(cameraRepositoryProvider).getCamerasStream();  return ref.watch(cameraRepositoryProvider).getCamerasStream();

                  child: Padding(

                    padding: const EdgeInsets.all(16),      _selectedCamera = null;

                    child: Column(

                      crossAxisAlignment: CrossAxisAlignment.start,    });});});

                      mainAxisSize: MainAxisSize.min,

                      children: [  }


        mainAxisAlignment: MainAxisAlignment.spaceBetween,                  ),                  ),

        children: [

          Text(label, style: AppTextStyles.body2.copyWith(color: AppColors.grey600)),                ),                ),

          Text(value, style: AppTextStyles.subtitle2),

        ],              ),              ),

      ),

    );            ),            ],

  }

            Positioned(

  void _updateMarkers(List<CameraModel> cameras) {

    final newMarkers = <Marker>[];            // Add Camera FAB              top: 16,

    final newCircles = <CircleMarker>[];

            Positioned(              right: 16,

    for (final camera in cameras) {

      final markerColor = camera.isActive              bottom: 16,              child: Card(

          ? AppColors.cameraActive

          : camera.isOffline              right: 16,                child: Padding(

              ? AppColors.cameraOffline

              : AppColors.cameraMaintenance;              child: FloatingActionButton.extended(                  padding: const EdgeInsets.all(16),



      final position = LatLng(camera.latitude, camera.longitude);                onPressed: _showAddCameraDialog,                  child: Row(



      newMarkers.add(                icon: const Icon(Icons.add),                    mainAxisSize: MainAxisSize.min,

        Marker(

          point: position,                label: const Text('Add Camera'),                    children: [

          width: 30,

          height: 40,              ),                      _buildStatItem(

          child: GestureDetector(

            onTap: () => setState(() => _selectedCamera = camera),            ),                        'Total',

            child: Column(

              children: [                        cameras.length.toString(),

                Icon(Icons.videocam, color: markerColor),

                Text(            // Selected Camera Details                        AppColors.grey600,

                  camera.name,

                  style: TextStyle(fontSize: 12, color: markerColor),            if (_selectedCamera != null)                        Icons.camera_alt,

                ),

              ],              Positioned(                      ),

            ),

          ),                bottom: 16,                      const SizedBox(width: 24),

        ),

      );                left: 16,                      _buildStatItem(



      newCircles.add(                right: 100,                        'Active',

        CircleMarker(

          point: position,                child: Card(                        cameras.where((c) => c.isActive).length.toString(),

          radius: camera.detectionRadius,

          useRadiusInMeter: true,                  child: Padding(                        AppColors.cameraActive,

          color: markerColor.withOpacity(0.1),

          borderColor: markerColor,                    padding: const EdgeInsets.all(16),                        Icons.check_circle,

          borderStrokeWidth: 2,

        ),                    child: Column(                      ),

      );

    }                      crossAxisAlignment: CrossAxisAlignment.start,                      const SizedBox(width: 24),



    setState(() {                      mainAxisSize: MainAxisSize.min,                      _buildStatItem(

      _markers.clear();

      _markers.addAll(newMarkers);                      children: [                        'Offline',

      _circles.clear();

      _circles.addAll(newCircles);                        Row(                        cameras.where((c) => c.isOffline).length.toString(),

    });

  }                          mainAxisAlignment: MainAxisAlignment.spaceBetween,                        AppColors.cameraOffline,



  void _showAddCameraDialog() {                          children: [                        Icons.error,

    final nameController = TextEditingController();

    final latController = TextEditingController();                            Expanded(                      ),

    final lngController = TextEditingController();

    final zoneController = TextEditingController();                              child: Text(                      const SizedBox(width: 24),



    showDialog<void>(                                _selectedCamera!.name,                      _buildStatItem(

      context: context,

      builder: (context) => AlertDialog(                                style: AppTextStyles.h6,                        'Maintenance',

        title: const Text('Add Camera'),

        content: SingleChildScrollView(                              ),                        cameras.where((c) => c.isInMaintenance).length.toString(),

          child: Column(

            mainAxisSize: MainAxisSize.min,                            ),                        AppColors.cameraMaintenance,

            children: [

              TextField(                            IconButton(                        Icons.build,

                controller: nameController,

                decoration: const InputDecoration(labelText: 'Camera Name'),                              icon: const Icon(Icons.close),                      ),

              ),

              TextField(                              onPressed: () {                    ],

                controller: latController,

                decoration: const InputDecoration(labelText: 'Latitude'),                                setState(() {                  ),

                keyboardType: const TextInputType.numberWithOptions(decimal: true),

              ),                                  _selectedCamera = null;                ),

              TextField(

                controller: lngController,                                });              ),

                decoration: const InputDecoration(labelText: 'Longitude'),

                keyboardType: const TextInputType.numberWithOptions(decimal: true),                              },            ),

              ),

              TextField(                            ),          ],

                controller: zoneController,

                decoration: const InputDecoration(labelText: 'Zone'),                          ],        );

              ),

            ],                        ),      },

          ),

        ),                        const SizedBox(height: 8),      loading: () => const Center(child: CircularProgressIndicator()),

        actions: [

          TextButton(                        _buildDetailRow('Status', _selectedCamera!.statusLabel),      error: (error, stack) => Center(

            onPressed: () => Navigator.of(context).pop(),

            child: const Text('Cancel'),                        _buildDetailRow('ID', _selectedCamera!.id),        child: Column(

          ),

          TextButton(                        if (_selectedCamera!.zone != null)          mainAxisAlignment: MainAxisAlignment.center,

            onPressed: () {

              if (nameController.text.isNotEmpty &&                          _buildDetailRow('Zone', _selectedCamera!.zone),          children: [

                  latController.text.isNotEmpty &&

                  lngController.text.isNotEmpty) {                        const SizedBox(height: 12),            const Icon(Icons.error_outline, size: 64, color: AppColors.error),

                final camera = CameraModel(

                  id: const Uuid().v4(),                        Row(            const SizedBox(height: 16),

                  name: nameController.text,

                  latitude: double.parse(latController.text),                          children: [            Text('Error loading cameras: $error'),

                  longitude: double.parse(lngController.text),

                  zone: zoneController.text.isEmpty ? null : zoneController.text,                            Expanded(          ],

                  status: 'active',

                  detectionRadius: AppConstants.defaultCameraRadius,                              child: OutlinedButton.icon(        ),

                  createdAt: DateTime.now(),

                );                                onPressed: () => _editCamera(_selectedCamera!),      ),

                ref.read(cameraRepositoryProvider).addCamera(camera);

                Navigator.of(context).pop();                                icon: const Icon(Icons.edit, size: 18),    );

              }

            },                                label: const Text('Edit'),  }

            child: const Text('Add'),

          ),                              ),

        ],

      ),                            ),  Widget _buildStatItem(String label, String value, Color color, IconData icon) {

    );

  }                            const SizedBox(width: 8),    return Column(



  void _deleteCamera(String id) {                            Expanded(      children: [

    showDialog<void>(

      context: context,                              child: ElevatedButton.icon(        Icon(icon, color: color, size: 24),

      builder: (context) => AlertDialog(

        title: const Text('Delete Camera'),                                onPressed: () => _deleteCamera(_selectedCamera!.id),        const SizedBox(height: 4),

        content: const Text('Are you sure you want to delete this camera?'),

        actions: [                                icon: const Icon(Icons.delete, size: 18),        Text(

          TextButton(

            onPressed: () => Navigator.of(context).pop(),                                label: const Text('Delete'),          value,

            child: const Text('Cancel'),

          ),                                style: ElevatedButton.styleFrom(          style: AppTextStyles.h5.copyWith(color: color),

          TextButton(

            onPressed: () {                                  backgroundColor: AppColors.error,        ),

              ref.read(cameraRepositoryProvider).deleteCamera(id);

              setState(() => _selectedCamera = null);                                ),        Text(

              Navigator.of(context).pop();

            },                              ),          label,

            child: const Text('Delete'),

          ),                            ),          style: AppTextStyles.caption,

        ],

      ),                          ],        ),

    );

  }                        ),      ],

}
                      ],    );

                    ),  }

                  ),

                ),  Widget _buildDetailRow(String label, String value) {

              ),    return Padding(

          ],      padding: const EdgeInsets.symmetric(vertical: 4),

        );      child: Row(

      },        mainAxisAlignment: MainAxisAlignment.spaceBetween,

      loading: () => const Center(child: CircularProgressIndicator()),        children: [

      error: (error, stack) => Center(          Text(label, style: AppTextStyles.body2.copyWith(color: AppColors.grey600)),

        child: Column(          Text(value, style: AppTextStyles.subtitle2),

          mainAxisAlignment: MainAxisAlignment.center,        ],

          children: [      ),

            const Icon(Icons.error_outline, size: 64, color: AppColors.error),    );

            const SizedBox(height: 16),  }

            Text('Error loading cameras: $error'),

          ],  void _updateMarkers(List<CameraModel> cameras) {

        ),    final newMarkers = <Marker>[];

      ),    final newCircles = <CircleMarker>[];

    );

  }    for (final camera in cameras) {

      final markerColor = camera.isActive

  Widget _buildStatItem(String label, String value, Color color, IconData icon) {          ? AppColors.cameraActive

    return Column(          : camera.isOffline

      children: [              ? AppColors.cameraOffline

        Icon(icon, color: color, size: 24),              : AppColors.cameraMaintenance;

        const SizedBox(height: 4),

        Text(      newMarkers.add(

          value,        MapUtils.createMarker(

          style: AppTextStyles.h5.copyWith(color: color),          position: camera.position,

        ),          key: camera.id,

        Text(          color: markerColor,

          label,          child: GestureDetector(

          style: AppTextStyles.caption,            onTap: () => setState(() => _selectedCamera = camera),

        ),            child: Column(

      ],              children: [

    );                Icon(Icons.videocam, color: markerColor),

  }                Text(

                  camera.name,

  Widget _buildDetailRow(String label, String value) {                  style: TextStyle(fontSize: 12, color: markerColor),

    return Padding(                ),

      padding: const EdgeInsets.symmetric(vertical: 4),              ],

      child: Row(            ),

        mainAxisAlignment: MainAxisAlignment.spaceBetween,          ),

        children: [        ),

          Text(label, style: AppTextStyles.body2.copyWith(color: AppColors.grey600)),      );

          Text(value, style: AppTextStyles.subtitle2),

        ],      newCircles.add(

      ),        MapUtils.createCircle(

    );          center: camera.position,

  }          id: camera.id,

          radius: camera.detectionRadius,

  void _updateMarkers(List<CameraModel> cameras) {          color: markerColor,

    final newMarkers = <Marker>[];          borderColor: markerColor,

    final newCircles = <CircleMarker>[];        ),

      );

    for (final camera in cameras) {    }

      final markerColor = camera.isActive

          ? AppColors.cameraActive    setState(() {

          : camera.isOffline      _markers = newMarkers;

              ? AppColors.cameraOffline      _circles = newCircles;

              : AppColors.cameraMaintenance;    });

  }

      newMarkers.add(

        MapUtils.createMarker(  Future<void> _showAddCameraDialog() async {

          position: camera.position,    final nameController = TextEditingController();

          key: camera.id,    final latController = TextEditingController();

          color: markerColor,    final lngController = TextEditingController();

          child: GestureDetector(    final zoneController = TextEditingController();

            onTap: () => setState(() => _selectedCamera = camera),

            child: Column(    return showDialog<void>(

              children: [      context: context,

                Icon(Icons.videocam, color: markerColor),      builder: (context) => AlertDialog(

                Text(        title: const Text('Add New Camera'),

                  camera.name,        content: Column(

                  style: TextStyle(fontSize: 12, color: markerColor),          mainAxisSize: MainAxisSize.min,

                ),          children: [

              ],            TextField(

            ),              controller: nameController,

          ),              decoration: const InputDecoration(labelText: 'Camera Name'),

        ),            ),

      );            TextField(

              controller: latController,

      newCircles.add(              decoration: const InputDecoration(labelText: 'Latitude'),

        MapUtils.createCircle(              keyboardType: TextInputType.number,

          center: camera.position,            ),

          id: camera.id,            TextField(

          radius: camera.detectionRadius,              controller: lngController,

          color: markerColor.withOpacity(0.1),              decoration: const InputDecoration(labelText: 'Longitude'),

          borderColor: markerColor,              keyboardType: TextInputType.number,

        ),            ),

      );            TextField(

    }              controller: zoneController,

              decoration: const InputDecoration(labelText: 'Zone'),

    setState(() {            ),

      _markers = newMarkers;          ],

      _circles = newCircles;        ),

    });        actions: [

  }          TextButton(

            onPressed: () => Navigator.of(context).pop(),

  void _showAddCameraDialog() {            child: const Text('Cancel'),

    final nameController = TextEditingController();          ),

    final latController = TextEditingController();          TextButton(

    final lngController = TextEditingController();            onPressed: () {

    final zoneController = TextEditingController();              final camera = CameraModel(

                id: const Uuid().v4(),

    showDialog<void>(                name: nameController.text,

      context: context,                latitude: double.parse(latController.text),

      builder: (context) => AlertDialog(                longitude: double.parse(lngController.text),

        title: const Text('Add Camera'),                zone: zoneController.text,

        content: SingleChildScrollView(                status: 'active',

          child: Column(                detectionRadius: AppConstants.cameraDetectionRadius,

            mainAxisSize: MainAxisSize.min,                lastOnline: DateTime.now(),

            children: [                createdAt: DateTime.now(),

              TextField(              );

                controller: nameController,              ref.read(cameraRepositoryProvider).addCamera(camera);

                decoration: const InputDecoration(labelText: 'Camera Name'),              Navigator.of(context).pop();

              ),            },

              TextField(            child: const Text('Add'),

                controller: latController,          ),

                decoration: const InputDecoration(labelText: 'Latitude'),        ],

                keyboardType: TextInputType.number,      ),

              ),    );

              TextField(  }

                controller: lngController,

                decoration: const InputDecoration(labelText: 'Longitude'),  Future<void> _showDeleteDialog(String id) async {

                keyboardType: TextInputType.number,    return showDialog<void>(

              ),      context: context,

              TextField(      builder: (context) => AlertDialog(

                controller: zoneController,        title: const Text('Delete Camera'),

                decoration: const InputDecoration(labelText: 'Zone'),        content: const Text('Are you sure you want to delete this camera?'),

              ),        actions: [

            ],          TextButton(

          ),            onPressed: () => Navigator.of(context).pop(),

        ),            child: const Text('Cancel'),

        actions: [          ),

          TextButton(          TextButton(

            onPressed: () => Navigator.of(context).pop(),            onPressed: () {

            child: const Text('Cancel'),              ref.read(cameraRepositoryProvider).deleteCamera(id);

          ),              setState(() {

          TextButton(                _selectedCamera = null;

            onPressed: () {              });

              if (nameController.text.isNotEmpty &&              Navigator.of(context).pop();

                  latController.text.isNotEmpty &&            },

                  lngController.text.isNotEmpty) {            child: const Text('Delete'),

                final camera = CameraModel(          ),

                  id: const Uuid().v4(),        ],

                  name: nameController.text,      ),

                  latitude: double.parse(latController.text),    );

                  longitude: double.parse(lngController.text),  }

                  zone: zoneController.text,

                  status: 'active',  @override

                  detectionRadius: AppConstants.cameraDetectionRadius,  Widget build(BuildContext context) {

                  createdAt: DateTime.now(),    final camerasAsync = ref.watch(camerasStreamProvider);

                );

                ref.read(cameraRepositoryProvider).addCamera(camera);    return camerasAsync.when(

                Navigator.of(context).pop();      data: (cameras) {

              }        _updateMarkers(cameras);

            },        return Stack(

            child: const Text('Add'),          children: [

          ),            FlutterMap(

        ],              mapController: _mapController,

      ),              options: MapOptions(

    );                initialCenter: const LatLng(20.2285, 79.3483),

  }                initialZoom: 12,

                onTap: (_, __) => setState(() => _selectedCamera = null),

  void _editCamera(CameraModel camera) {              ),

    // TODO: Implement camera editing              children: [

  }                TileLayer(

                  urlTemplate: AppConstants.mapTileUrl,

  void _deleteCamera(String id) {                  userAgentPackageName: AppConstants.mapUserAgent,

    showDialog<void>(                ),

      context: context,                MarkerLayer(markers: _markers),

      builder: (context) => AlertDialog(                CircleLayer(circles: _circles),

        title: const Text('Delete Camera'),              ],

        content: const Text('Are you sure you want to delete this camera?'),            ),

        actions: [            if (_selectedCamera != null) ...[

          TextButton(              Positioned(

            onPressed: () => Navigator.of(context).pop(),                top: 16,

            child: const Text('Cancel'),                left: 16,

          ),                right: 16,

          TextButton(                child: Card(

            onPressed: () {                  child: Padding(

              ref.read(cameraRepositoryProvider).deleteCamera(id);                    padding: const EdgeInsets.all(16),

              setState(() => _selectedCamera = null);                    child: Column(

              Navigator.of(context).pop();                      crossAxisAlignment: CrossAxisAlignment.start,

            },                      children: [

            child: const Text('Delete'),                        Row(

          ),                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

        ],                          children: [

      ),                            Text(_selectedCamera!.name, style: AppTextStyles.h6),

    );                            IconButton(

  }                              icon: const Icon(Icons.close),

}                              onPressed: () => setState(() => _selectedCamera = null),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text('Status: ${_selectedCamera!.statusLabel}'),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildDetailRow('ID:', _selectedCamera!.id),
                            _buildDetailRow('Zone:', _selectedCamera!.zone),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => _showDeleteDialog(_selectedCamera!.id),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            Positioned(
              top: 16,
              right: 16,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildStatItem(
                        'Total',
                        cameras.length.toString(),
                        AppColors.grey600,
                        Icons.camera_alt,
                      ),
                      const SizedBox(width: 24),
                      _buildStatItem(
                        'Active',
                        cameras.where((c) => c.isActive).length.toString(),
                        AppColors.cameraActive,
                        Icons.check_circle,
                      ),
                      const SizedBox(width: 24),
                      _buildStatItem(
                        'Offline',
                        cameras.where((c) => c.isOffline).length.toString(),
                        AppColors.cameraOffline,
                        Icons.error,
                      ),
                      const SizedBox(width: 24),
                      _buildStatItem(
                        'Maintenance',
                        cameras.where((c) => c.isInMaintenance).length.toString(),
                        AppColors.cameraMaintenance,
                        Icons.build,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text('Error loading cameras: $error'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.h5.copyWith(color: color),
        ),
        Text(
          label,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.body2.copyWith(color: AppColors.grey600)),
          Text(value, style: AppTextStyles.subtitle2),
        ],
      ),
    );
  }
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';
import '../../../maps/utils/map_utils.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/camera_model.dart';
import '../../../maps/presentation/widgets/base_map_view.dart';
import '../../data/camera_repository.dart';

final cameraRepositoryProvider = Provider<CameraRepository>((ref) {
  return CameraRepository();
});

final camerasStreamProvider = StreamProvider<List<CameraModel>>((ref) {
  return ref.watch(cameraRepositoryProvider).getCamerasStream();
});

class CameraMapView extends ConsumerStatefulWidget {
  const CameraMapView({super.key});

  @override
  ConsumerState<CameraMapView> createState() => _CameraMapViewState();
}

class _CameraMapViewState extends ConsumerState<CameraMapView> {
  final MapController _mapController = MapController();
  List<Marker> _markers = [];
  List<CircleMarker> _circles = [];
  CameraModel? _selectedCamera;
  List<CameraModel> _cameras = [];

  @override
  Widget build(BuildContext context) {
    final camerasAsync = ref.watch(camerasStreamProvider);

    return camerasAsync.when(
      data: (cameras) {
        _cameras = cameras;
        _updateMarkers(cameras);
        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: const LatLng(20.2285, 79.3483),
                initialZoom: 12,
                onTap: (_, point) {
                  if (_isDrawingPolygon) {
                    setState(() {
                      _currentPolygonPoints.add(point);
                      _updatePolygonMarkers();
                    });
                  } else {
                    setState(() => _selectedCamera = null);
                  }
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: AppConstants.mapTileUrl,
                  userAgentPackageName: AppConstants.mapUserAgent,
                ),
                MarkerLayer(markers: [..._markers, ..._polygonMarkers]),
                CircleLayer(circles: _circles),
                PolygonLayer(polygons: _polygons),
                if (_currentPolygonPoints.length > 1)
                  PolygonLayer(
                    polygons: [
                      MapUtils.createPolygon(
                        points: _currentPolygonPoints,
                        id: 'current',
                        color: AppColors.forestGreen,
                      ),
                    ],
                  ),
              ],
              },
              onTap: (_) {
                setState(() {
                  _selectedCamera = null;
                });
              },
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              mapToolbarEnabled: false,
              zoomControlsEnabled: false,
            ),
            
            // Camera Stats Card
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        'Total',
                        cameras.length.toString(),
                        AppColors.forestGreen,
                        Icons.videocam,
                      ),
                      _buildStatItem(
                        'Active',
                        cameras.where((c) => c.isActive).length.toString(),
                        AppColors.cameraActive,
                        Icons.check_circle,
                      ),
                      _buildStatItem(
                        'Offline',
                        cameras.where((c) => c.isOffline).length.toString(),
                        AppColors.cameraOffline,
                        Icons.cancel,
                      ),
                      _buildStatItem(
                        'Maintenance',
                        cameras.where((c) => c.isInMaintenance).length.toString(),
                        AppColors.cameraMaintenance,
                        Icons.build,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Polygon Controls
            Positioned(
              bottom: 16,
              left: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_currentPolygonPoints.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Area: ${MapUtils.formatArea(MapUtils.calculateArea(_currentPolygonPoints))}',
                              style: AppTextStyles.subtitle2,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Perimeter: ${MapUtils.formatPerimeter(MapUtils.calculatePerimeter(_currentPolygonPoints))}',
                              style: AppTextStyles.subtitle2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      FloatingActionButton(
                        heroTag: 'toggle_drawing',
                        onPressed: _toggleDrawing,
                        backgroundColor: _isDrawingPolygon ? AppColors.forestGreen : null,
                        child: Icon(_isDrawingPolygon ? Icons.stop : Icons.edit),
                      ),
                      if (_currentPolygonPoints.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        FloatingActionButton(
                          heroTag: 'clear_polygon',
                          onPressed: _clearPolygon,
                          backgroundColor: AppColors.error,
                          child: const Icon(Icons.clear),
                        ),
                        if (_currentPolygonPoints.length > 2) ...[
                          const SizedBox(width: 8),
                          FloatingActionButton(
                            heroTag: 'save_polygon',
                            onPressed: _savePolygon,
                            backgroundColor: AppColors.success,
                            child: const Icon(Icons.check),
                          ),
                        ],
                      ],
                    ],
                  ),
                ],
              ),
            ),
            
            // Add Camera FAB
            Positioned(
              bottom: 16,
              right: 16,
              child: FloatingActionButton.extended(
                onPressed: () => _showAddCameraDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Add Camera'),
              ),
            ),

            // Selected Camera Details
            if (_selectedCamera != null)
              Positioned(
                bottom: 16,
                left: 16,
                right: 100,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _selectedCamera!.name,
                                style: AppTextStyles.h6,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                setState(() {
                                  _selectedCamera = null;
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildDetailRow('Status', _selectedCamera!.statusLabel),
                        _buildDetailRow('Battery', '${_selectedCamera!.batteryLevel}%'),
                        _buildDetailRow(
                          'Accuracy',
                          '${(_selectedCamera!.detectionAccuracy * 100).toStringAsFixed(1)}%',
                        ),
                        if (_selectedCamera!.zone != null)
                          _buildDetailRow('Zone', _selectedCamera!.zone!),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _editCamera(_selectedCamera!),
                                icon: const Icon(Icons.edit, size: 18),
                                label: const Text('Edit'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _deleteCamera(_selectedCamera!.id),
                                icon: const Icon(Icons.delete, size: 18),
                                label: const Text('Delete'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text('Error loading cameras: $error'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.h5.copyWith(color: color),
        ),
        Text(
          label,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.body2.copyWith(color: AppColors.grey600)),
          Text(value, style: AppTextStyles.subtitle2),
        ],
      ),
    );
  }

  void _updateMarkers(List<CameraModel> cameras) {
    final newMarkers = <Marker>[];
    final newCircles = <CircleMarker>[];

    for (final camera in cameras) {
      final markerColor = camera.isActive
          ? AppColors.cameraActive
          : camera.isOffline
              ? AppColors.cameraOffline
              : AppColors.cameraMaintenance;

      newMarkers.add(
        MapUtils.createMarker(
          position: camera.position,
          key: camera.id,
          color: markerColor,
          child: GestureDetector(
            onTap: () => setState(() => _selectedCamera = camera),
            child: Column(
              children: [
                Icon(Icons.videocam, color: markerColor),
                Text(
                  camera.name,
                  style: TextStyle(fontSize: 12, color: markerColor),
                ),
              ],
            ),
          ),
        ),
      );

      newCircles.add(
        MapUtils.createCircle(
          center: camera.position,
          id: camera.id,
          radius: camera.detectionRadius,
          color: markerColor.withOpacity(0.1),
          borderColor: markerColor,
        ),
      );
    }

    setState(() {
      _markers = newMarkers;
      _circles = newCircles;
    });
  }

  void _showAddCameraDialog() {
    final nameController = TextEditingController();
    final latController = TextEditingController();
    final lngController = TextEditingController();
    final zoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Camera'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Camera Name'),
              ),
              TextField(
                controller: latController,
                decoration: const InputDecoration(labelText: 'Latitude'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: lngController,
                decoration: const InputDecoration(labelText: 'Longitude'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: zoneController,
                decoration: const InputDecoration(labelText: 'Zone (Optional)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final camera = CameraModel(
                id: const Uuid().v4(),
                name: nameController.text,
                latitude: double.parse(latController.text),
                longitude: double.parse(lngController.text),
                status: AppConstants.cameraActive,
                zone: zoneController.text.isEmpty ? null : zoneController.text,
                installedAt: DateTime.now(),
              );
              ref.read(cameraRepositoryProvider).addCamera(camera);
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _editCamera(CameraModel camera) {
    // Implement edit camera dialog
  }

  void _updatePolygonMarkers() {
    _polygonMarkers = _currentPolygonPoints.asMap().entries.map((entry) {
      final index = entry.key;
      final point = entry.value;
      return Marker(
        point: point,
        width: 20,
        height: 20,
        child: GestureDetector(
          onTap: () {
            if (index == 0 && _currentPolygonPoints.length > 2) {
              _savePolygon();
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: index == 0 ? AppColors.forestGreen : Colors.white,
              border: Border.all(color: AppColors.forestGreen, width: 2),
              shape: BoxShape.circle,
            ),
            child: index == 0 && _currentPolygonPoints.length > 2
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
        ),
      );
    }).toList();
  }

  void _toggleDrawing() {
    setState(() {
      _isDrawingPolygon = !_isDrawingPolygon;
      if (!_isDrawingPolygon) {
        _clearPolygon();
      }
    });
  }

  void _clearPolygon() {
    setState(() {
      _currentPolygonPoints.clear();
      _polygonMarkers.clear();
    });
  }

  void _savePolygon() {
    if (_currentPolygonPoints.length > 2) {
      setState(() {
        _polygons.add(
          MapUtils.createPolygon(
            points: List.from(_currentPolygonPoints),
            id: DateTime.now().toIso8601String(),
            color: AppColors.forestGreen,
          ),
        );
        _clearPolygon();
        _isDrawingPolygon = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Geofence area saved successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _deleteCamera(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Camera'),
        content: const Text('Are you sure you want to delete this camera?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(cameraRepositoryProvider).deleteCamera(id);
              setState(() {
                _selectedCamera = null;
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
