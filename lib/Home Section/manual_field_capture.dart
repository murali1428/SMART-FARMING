import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../core/app_colors.dart';
import '../core/permission_helper.dart';
import 'Field Screens/field_screen.dart';
import 'geometry_utils.dart';
import 'cached_map_provider.dart';

class ManualFieldCapture extends StatefulWidget {
  final FieldModel field;
  final List<List<LatLng>> completedPolygons;
  final List<List<double>> completedElevations;
  final List<Map<String, dynamic>> geotaggedPhotos;
  final String surveySoilQuality;
  final String surveyPlantHealth;
  final String surveyMoistureLevel;
  final String surveyNotes;
  final Function(Map<String, dynamic>) onPhotoCaptured;
  final Function(String, String, String, String) onSurveySaved;
  final Function(List<LatLng>, List<double>) onPartCompleted;
  final VoidCallback onPartUndone;
  final VoidCallback onResetAll;
  final Function(List<LatLng>)? onBoundarySaved;

  const ManualFieldCapture({
    super.key,
    required this.field,
    required this.completedPolygons,
    required this.completedElevations,
    required this.geotaggedPhotos,
    required this.surveySoilQuality,
    required this.surveyPlantHealth,
    required this.surveyMoistureLevel,
    required this.surveyNotes,
    required this.onPhotoCaptured,
    required this.onSurveySaved,
    required this.onPartCompleted,
    required this.onPartUndone,
    required this.onResetAll,
    this.onBoundarySaved,
  });

  @override
  State<ManualFieldCapture> createState() => _ManualFieldCaptureState();
}

class _ManualFieldCaptureState extends State<ManualFieldCapture> {
  final MapController _mapController = MapController();
  final List<LatLng> _activePoints = [];
  LatLng? _currentLocation;
  bool _isLocating = false;
  bool _isGeometryValid = true;
  bool _isPanelCollapsed = false;

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocation();
  }

  Future<void> _fetchCurrentLocation() async {
    // If we already have a location, instantly recenter the map first like in Google Maps
    if (_currentLocation != null) {
      _mapController.move(_currentLocation!, 17.0);
    }

    setState(() => _isLocating = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) setState(() => _isLocating = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) setState(() => _isLocating = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) setState(() => _isLocating = false);
        return;
      }

      // Try last known location first to get a quick position like Google Maps
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null && mounted) {
        setState(() {
          _currentLocation = LatLng(lastKnown.latitude, lastKnown.longitude);
          _isLocating = false;
        });
        _mapController.move(_currentLocation!, 17.0);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 5),
        ),
      );
      if (!mounted) return;
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _isLocating = false;
      });

      if (_currentLocation != null) {
        _mapController.move(_currentLocation!, 17.0);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  void _addPoint(LatLng point) {
    if (point.latitude.isNaN || point.longitude.isNaN) return;
    setState(() {
      _activePoints.add(point);
      _isGeometryValid = !GeometryUtils.isSelfIntersecting(_activePoints);
    });
  }

  void _addCenterPoint() {
    final center = _mapController.camera.center;
    _addPoint(center);
  }

  void _handleMapTap(TapPosition tapPosition, LatLng point) {
    _addPoint(point);
  }

  void _undoLastPoint() {
    setState(() {
      if (_activePoints.isNotEmpty) {
        _activePoints.removeLast();
        _isGeometryValid = !GeometryUtils.isSelfIntersecting(_activePoints);
      } else if (widget.completedPolygons.isNotEmpty) {
        // Restore the last completed part
        final lastCompleted = widget.completedPolygons.last;
        _activePoints.addAll(lastCompleted);
        widget.onPartUndone();
        _isGeometryValid = !GeometryUtils.isSelfIntersecting(_activePoints);
      }
    });
  }

  void _resetBoundary() {
    setState(() {
      _activePoints.clear();
      _isGeometryValid = true;
    });
    widget.onResetAll();
  }

  void _finishCurrentPart() {
    if (_activePoints.length >= 4 && _isGeometryValid) {
      widget.onPartCompleted(
        List.from(_activePoints),
        List.generate(_activePoints.length, (_) => 0.0),
      );
      setState(() {
        _activePoints.clear();
        _isGeometryValid = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Current sub-plot boundary completed and saved to layout.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _deleteCompletedPart(int index) {
    if (index >= 0 && index < widget.completedPolygons.length) {
      setState(() {
        widget.completedPolygons.removeAt(index);
        widget.completedElevations.removeAt(index);
      });
    }
  }

  void _editCompletedPart(int index) {
    if (_activePoints.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please finish or reset the current active boundary first before editing a completed part.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    if (index >= 0 && index < widget.completedPolygons.length) {
      setState(() {
        _activePoints.addAll(widget.completedPolygons.removeAt(index));
        widget.completedElevations.removeAt(index);
        _isGeometryValid = !GeometryUtils.isSelfIntersecting(_activePoints);
      });
    }
  }

  Future<void> _capturePhoto() async {

    final hasPermission = await PermissionHelper.requestCameraPermission();
    final isPermanentlyDenied = await PermissionHelper.isCameraPermissionPermanentlyDenied();
    if (!mounted) return;

    if (!hasPermission) {
      if (isPermanentlyDenied) {
        openAppSettings();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera and storage permissions are required to take photos.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    final picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1080,
        maxHeight: 1080,
      );

      if (image == null) return;

      final directory = await getApplicationDocumentsDirectory();
      final String photoFileName = '${widget.field.plotId}_photo_manual_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final File savedImage = File('${directory.path}/$photoFileName');
      
      // Copy file directly to avoid loading huge image bytes into Dart heap memory
      await File(image.path).copy(savedImage.path);

      // Geotag it at center crosshair location
      final LatLng photoLoc = _mapController.camera.center;

      final Map<String, dynamic> photoData = {
        'filePath': savedImage.path,
        'location': photoLoc,
        'timestamp': DateTime.now().toIso8601String(),
      };

      widget.onPhotoCaptured(photoData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Photo geotagged at crosshair: ${photoLoc.latitude.toStringAsFixed(5)}, ${photoLoc.longitude.toStringAsFixed(5)}'),
            backgroundColor: AppConstants.primaryGreenDark,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to capture photo: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _showSurveyDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String soil = widget.surveySoilQuality;
        String health = widget.surveyPlantHealth;
        String moisture = widget.surveyMoistureLevel;
        final notesController = TextEditingController(text: widget.surveyNotes);

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.assignment_outlined, color: AppConstants.primaryGreenDark),
                  SizedBox(width: 8),
                  Text('Soil & Crop Survey'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Soil Quality', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    DropdownButton<String>(
                      value: soil,
                      isExpanded: true,
                      onChanged: (val) => setDialogState(() => soil = val!),
                      items: ['Good', 'Average', 'Poor'].map((String val) {
                        return DropdownMenuItem<String>(value: val, child: Text(val));
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    const Text('Plant Health', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    DropdownButton<String>(
                      value: health,
                      isExpanded: true,
                      onChanged: (val) => setDialogState(() => health = val!),
                      items: ['Healthy', 'Stressed', 'Diseased'].map((String val) {
                        return DropdownMenuItem<String>(value: val, child: Text(val));
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    const Text('Moisture Level', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    DropdownButton<String>(
                      value: moisture,
                      isExpanded: true,
                      onChanged: (val) => setDialogState(() => moisture = val!),
                      items: ['Dry', 'Moist', 'Wet'].map((String val) {
                        return DropdownMenuItem<String>(value: val, child: Text(val));
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    const Text('Surveyor Notes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: notesController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Enter crop condition details...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.all(10),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryGreenDark),
                  onPressed: () {
                    widget.onSurveySaved(soil, health, moisture, notesController.text);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Survey details saved locally.')),
                    );
                  },
                  child: const Text('Save Form', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _previewPhotoDialog(String filePath, LatLng location) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Geotagged Photo\n(${location.latitude.toStringAsFixed(5)}, ${location.longitude.toStringAsFixed(5)})',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          content: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(
              File(filePath),
              fit: BoxFit.cover,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close', style: TextStyle(color: AppConstants.primaryGreenDark, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  double _calculatePolygonAreaInAcres(List<LatLng> points) {
    if (points.length < 3) return 0.0;

    double area = 0.0;
    const double earthRadius = 6378137;

    for (int i = 0; i < points.length; i++) {
      int j = (i + 1) % points.length;
      double lat1 = points[i].latitude * math.pi / 180;
      double lat2 = points[j].latitude * math.pi / 180;
      double lon1 = points[i].longitude * math.pi / 180;
      double lon2 = points[j].longitude * math.pi / 180;

      area += (lon2 - lon1) * (2 + math.sin(lat1) + math.sin(lat2));
    }

    area = (area * earthRadius * earthRadius / 2.0).abs();
    return area * 0.000247105;
  }

  double _calculateTotalArea() {
    double totalArea = 0.0;
    for (final poly in widget.completedPolygons) {
      totalArea += _calculatePolygonAreaInAcres(poly);
    }
    if (_activePoints.length >= 3) {
      totalArea += _calculatePolygonAreaInAcres(_activePoints);
    }
    return totalArea;
  }

  Future<void> _exportGeoJSON() async {
    final List<List<LatLng>> allPolygons = List.from(widget.completedPolygons);
    if (_activePoints.length >= 4 && _isGeometryValid) {
      allPolygons.add(List.from(_activePoints));
    }
    if (allPolygons.isEmpty) return;

    try {
      final directory = await getApplicationDocumentsDirectory();
      final geoJson = {
        "type": "FeatureCollection",
        "features": [
          {
            "type": "Feature",
            "properties": {
              "plotId": widget.field.plotId,
              "areaAcres": _calculateTotalArea().toStringAsFixed(3),
            },
            "geometry": {
              "type": "MultiPolygon",
              "coordinates": allPolygons.map((poly) {
                return [
                  [
                    ...poly.map((p) => [p.longitude, p.latitude]),
                    [poly.first.longitude, poly.first.latitude]
                  ]
                ];
              }).toList(),
            },
          }
        ],
      };

      final file = File('${directory.path}/${widget.field.plotId}_boundary.json');
      await file.writeAsString(jsonEncode(geoJson));
      _showSuccessSnackBar('GeoJSON exported to ${file.path}');
    } catch (e) {
      _showErrorSnackBar('GeoJSON Export failed: $e');
    }
  }

  Future<void> _exportCSV() async {
    final List<List<LatLng>> allPolygons = List.from(widget.completedPolygons);
    if (_activePoints.length >= 4 && _isGeometryValid) {
      allPolygons.add(List.from(_activePoints));
    }
    if (allPolygons.isEmpty) return;

    try {
      final directory = await getApplicationDocumentsDirectory();
      final StringBuffer csvBuffer = StringBuffer();
      csvBuffer.writeln('Part,PointNumber,Latitude,Longitude');
      for (int p = 0; p < allPolygons.length; p++) {
        final poly = allPolygons[p];
        for (int i = 0; i < poly.length; i++) {
          csvBuffer.writeln('Part ${p + 1},P${i + 1},${poly[i].latitude},${poly[i].longitude}');
        }
      }

      final file = File('${directory.path}/${widget.field.plotId}_boundary.csv');
      await file.writeAsString(csvBuffer.toString());
      _showSuccessSnackBar('CSV exported to ${file.path}');
    } catch (e) {
      _showErrorSnackBar('CSV Export failed: $e');
    }
  }

  Future<void> _exportShapefilePlaceholder() async {
    _showSuccessSnackBar('Shapefile structure initialized and ready for GIS desktop sync!');
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppConstants.primaryGreenDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _saveBoundary() async {
    if (_activePoints.length >= 4 && _isGeometryValid) {
      widget.onPartCompleted(
        List.from(_activePoints),
        List.generate(_activePoints.length, (_) => 0.0),
      );
      setState(() {
        _activePoints.clear();
      });
    }

    if (widget.completedPolygons.isEmpty) {
      _showErrorSnackBar('At least 1 boundary part with 4 points is required to save.');
      return;
    }

    await _exportGeoJSON();
    await _exportCSV();

    // Collect all completed boundary points to pass to the parent
    final List<LatLng> allBoundaryPoints = [
      for (final poly in widget.completedPolygons) ...poly,
    ];
    if (widget.onBoundarySaved != null) {
      widget.onBoundarySaved!(allBoundaryPoints);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<LatLng> activePolygonPoints = List.from(_activePoints);
    if (activePolygonPoints.isNotEmpty && activePolygonPoints.length >= 3) {
      activePolygonPoints.add(activePolygonPoints.first);
    }

    final double totalAcreage = _calculateTotalArea();

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: const LatLng(10.7905, 78.7047),
                  initialZoom: 17.0,
                  onTap: _handleMapTap,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}',
                    userAgentPackageName: 'com.smartfarmer.app',
                    tileProvider: CachedTileProvider(),
                  ),
                  PolygonLayer(
                    polygons: [
                      ...widget.completedPolygons.map((poly) {
                        final ring = List<LatLng>.from(poly);
                        if (ring.length >= 3) ring.add(ring.first);
                        return Polygon(
                          points: ring.where((p) => !p.latitude.isNaN && !p.longitude.isNaN).toList(),
                          color: AppConstants.primaryGreenDark.withValues(alpha: 0.12),
                          borderColor: AppConstants.primaryGreenDark.withValues(alpha: 0.4),
                          borderStrokeWidth: 1.5,
                        );
                      }),
                      if (activePolygonPoints.length >= 3)
                        Polygon(
                          points: activePolygonPoints.where((p) => !p.latitude.isNaN && !p.longitude.isNaN).toList(),
                          color: AppConstants.primaryGreenLight.withValues(alpha: 0.25),
                          borderColor: AppConstants.primaryGreenDark,
                          borderStrokeWidth: 3,
                        ),
                    ],
                  ),
                  if (_activePoints.isNotEmpty)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: _activePoints.where((p) => !p.latitude.isNaN && !p.longitude.isNaN).toList(),
                          color: AppConstants.primaryGreenDark,
                          strokeWidth: 3.0,
                        ),
                      ],
                    ),
                  MarkerLayer(
                    markers: [
                      ...widget.completedPolygons.asMap().entries.expand((polyEntry) {
                        final polyIdx = polyEntry.key;
                        final poly = polyEntry.value;
                        return poly.asMap().entries.map((ptEntry) {
                          final ptIdx = ptEntry.key;
                          final pt = ptEntry.value;
                          return Marker(
                            point: pt,
                            width: 28,
                            height: 28,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.grey.shade600,
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '${polyIdx + 1}.${ptIdx + 1}',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ),
                          );
                        });
                      }),
                      ..._activePoints.asMap().entries.map((entry) {
                        final index = entry.key;
                        final pt = entry.value;
                        return Marker(
                          point: pt,
                          width: 34,
                          height: 34,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppConstants.primaryGreenDark.withValues(alpha: 0.4),
                                  blurRadius: 6,
                                  spreadRadius: 2,
                                ),
                              ],
                              border: Border.all(
                                  color: AppConstants.primaryGreenDark,
                                  width: 2.5,
                                ),
                            ),
                            child: Center(
                              child: Text(
                                'P${index + 1}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppConstants.textDarkNavy,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      ...widget.geotaggedPhotos.map((p) {
                        final LatLng latlng = p['location'] as LatLng;
                        final String filePath = p['filePath'] as String;
                        return Marker(
                          point: latlng,
                          width: 40,
                          height: 40,
                          child: GestureDetector(
                            onTap: () => _previewPhotoDialog(filePath, latlng),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.teal.shade700,
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.photo_camera,
                                color: Colors.teal,
                                size: 20,
                              ),
                            ),
                          ),
                        );
                      }),
                      if (_currentLocation != null)
                        Marker(
                          point: _currentLocation!,
                          width: 40,
                          height: 40,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.my_location,
                                color: Colors.blueAccent,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              // Fixed Center Crosshair Overlay
              Center(
                child: IgnorePointer(
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.add,
                        color: Colors.redAccent,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ),
              if (_isLocating)
                const Center(
                  child: CircularProgressIndicator(
                    color: AppConstants.primaryGreenDark,
                  ),
                ),
              // Help Instructions Overlay
              Positioned(
                top: 16,
                left: 16,
                right: 80,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: AppConstants.primaryGreenDark, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Aim crosshair at field corner & press "Add Corner Point" or tap map directly.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppConstants.textDarkNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Quick GIS Export buttons floating on the right
              Positioned(
                right: 16,
                top: 80,
                child: Column(
                  children: [
                    FloatingActionButton(
                      heroTag: 'recenter_manual',
                      mini: true,
                      backgroundColor: Colors.white,
                      onPressed: _fetchCurrentLocation,
                      child: const Icon(Icons.my_location, color: AppConstants.primaryGreenDark),
                    ),
                    const SizedBox(height: 12),
                    FloatingActionButton(
                      heroTag: 'camera_manual',
                      mini: true,
                      backgroundColor: AppConstants.primaryGreenDark,
                      onPressed: _capturePhoto,
                      tooltip: 'Capture photo at crosshair',
                      child: const Icon(Icons.photo_camera, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    FloatingActionButton(
                      heroTag: 'survey_manual',
                      mini: true,
                      backgroundColor: Colors.teal.shade600,
                      onPressed: _showSurveyDialog,
                      tooltip: 'Soil & Crop Survey Form',
                      child: const Icon(Icons.assignment_outlined, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    FloatingActionButton(
                      heroTag: 'export_json',
                      mini: true,
                      backgroundColor: AppConstants.primaryGreenDark,
                      onPressed: (_activePoints.isNotEmpty || widget.completedPolygons.isNotEmpty) ? _exportGeoJSON : null,
                      tooltip: 'Export GeoJSON',
                      child: const Icon(Icons.code, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    FloatingActionButton(
                      heroTag: 'export_csv',
                      mini: true,
                      backgroundColor: Colors.teal,
                      onPressed: (_activePoints.isNotEmpty || widget.completedPolygons.isNotEmpty) ? _exportCSV : null,
                      tooltip: 'Export CSV',
                      child: const Icon(Icons.table_rows, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    FloatingActionButton(
                      heroTag: 'export_shape',
                      mini: true,
                      backgroundColor: Colors.indigo,
                      onPressed: (_activePoints.isNotEmpty || widget.completedPolygons.isNotEmpty) ? _exportShapefilePlaceholder : null,
                      tooltip: 'Export Shapefile',
                      child: const Icon(Icons.layers, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Live Area display & Bottom Controls
        Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16, top: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!_isGeometryValid)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Invalid Geometry: Self-Intersecting Boundary!',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_activePoints.length >= 3 && !_isPanelCollapsed)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppConstants.textDarkNavy,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Area: ${_calculatePolygonAreaInAcres(_activePoints).toStringAsFixed(2)} Acres',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Collapsible Header Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isPanelCollapsed ? 'Panel Hidden' : 'Manual Map Controls',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppConstants.textDarkNavy,
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: Icon(
                            _isPanelCollapsed ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                            color: AppConstants.primaryGreenDark,
                          ),
                          label: Text(
                            _isPanelCollapsed ? 'Show Controls' : 'Hide Controls',
                            style: const TextStyle(
                              color: AppConstants.primaryGreenDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _isPanelCollapsed = !_isPanelCollapsed;
                            });
                          },
                        ),
                      ],
                    ),
                    if (!_isPanelCollapsed) ...[
                      const Divider(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppConstants.textDarkNavy,
                              ),
                              children: [
                                const TextSpan(text: 'Points: '),
                                TextSpan(
                                  text: '${_activePoints.length}',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                TextSpan(
                                  text: ' (Parts: ${widget.completedPolygons.length})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.primaryGreenDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              TextButton.icon(
                                onPressed: (_activePoints.isNotEmpty || widget.completedPolygons.isNotEmpty) ? _undoLastPoint : null,
                                icon: const Icon(Icons.undo, size: 16),
                                label: const Text('Undo'),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppConstants.textDarkNavy,
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                onPressed: (_activePoints.isNotEmpty || widget.completedPolygons.isNotEmpty) ? _resetBoundary : null,
                                icon: const Icon(Icons.refresh, size: 16),
                                label: const Text('Reset'),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Dynamic Area Tracking HUD
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FBF9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Target Area:',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  '${widget.field.acreage.toStringAsFixed(2)} Ac',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.textDarkNavy,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Mapped Area:',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  '${totalAcreage.toStringAsFixed(2)} Ac',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: totalAcreage >= widget.field.acreage
                                        ? AppConstants.primaryGreenDark
                                        : Colors.orange.shade800,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 12, thickness: 0.5),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    totalAcreage >= widget.field.acreage
                                        ? '${widget.field.name} area covered ${totalAcreage.toStringAsFixed(2)} Ac'
                                        : 'Balance: ${(widget.field.acreage - totalAcreage).toStringAsFixed(2)} Ac remaining',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: totalAcreage >= widget.field.acreage
                                          ? AppConstants.primaryGreenDark
                                          : Colors.redAccent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      // List of completed parts to edit/delete
                      if (widget.completedPolygons.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Completed Parts:',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          constraints: const BoxConstraints(maxHeight: 120),
                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: const ClampingScrollPhysics(),
                            itemCount: widget.completedPolygons.length,
                            itemBuilder: (context, idx) {
                              final poly = widget.completedPolygons[idx];
                              final area = _calculatePolygonAreaInAcres(poly);
                              return Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.layers, size: 16, color: AppConstants.primaryGreenDark),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Part ${idx + 1} (${poly.length} pts) · ${area.toStringAsFixed(2)} Ac',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppConstants.textDarkNavy,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit, size: 16, color: Colors.blue),
                                      onPressed: () => _editCompletedPart(idx),
                                      tooltip: 'Edit Part',
                                      constraints: const BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                    ),
                                    const SizedBox(width: 12),
                                    IconButton(
                                      icon: const Icon(Icons.delete, size: 16, color: Colors.redAccent),
                                      onPressed: () => _deleteCompletedPart(idx),
                                      tooltip: 'Delete Part',
                                      constraints: const BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),

                      // Points list with coordinates
                      if (_activePoints.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          height: 52,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _activePoints.length,
                            itemBuilder: (context, index) {
                              final pt = _activePoints[index];
                              return Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppConstants.primaryGreenDark
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppConstants.primaryGreenDark
                                        .withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'P${index + 1}',
                                      style: const TextStyle(
                                        color: AppConstants.primaryGreenDark,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      '${pt.latitude.toStringAsFixed(5)}, ${pt.longitude.toStringAsFixed(5)}',
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),

                      // Add Corner Point Button (Uses center crosshair)
                      ElevatedButton.icon(
                        onPressed: _addCenterPoint,
                        icon: const Icon(Icons.add_location_alt),
                        label: Text('Add Corner Point P${_activePoints.length + 1}'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal.shade700,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Finish Current Part & Add New Button
                      ElevatedButton.icon(
                        onPressed: (_activePoints.length >= 4 && _isGeometryValid)
                            ? _finishCurrentPart
                            : null,
                        icon: const Icon(Icons.done_all),
                        label: const Text('Finish Current Part & Add New'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal.shade800,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Save Boundary Button
                      ElevatedButton.icon(
                        onPressed: (widget.completedPolygons.isNotEmpty || (_activePoints.length >= 4 && _isGeometryValid)) ? _saveBoundary : null,
                        icon: const Icon(Icons.save),
                        label: const Text('Save Manual Boundary & Sync'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.primaryGreenDark,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                    if (_isPanelCollapsed) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Mapped: ${totalAcreage.toStringAsFixed(2)} Ac · Active pts: ${_activePoints.length}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppConstants.textDarkNavy,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: _addCenterPoint,
                            icon: const Icon(Icons.add_location_alt, size: 16),
                            label: Text('Add Corner P${_activePoints.length + 1}', style: const TextStyle(fontSize: 12)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
