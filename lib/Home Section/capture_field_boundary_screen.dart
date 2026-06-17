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
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import '../core/app_colors.dart';
import '../core/permission_helper.dart';
import 'manual_field_capture.dart';
import 'plot_mapped_success_screen.dart';
import 'Field Screens/field_screen.dart';
import 'geometry_utils.dart';
import 'cached_map_provider.dart';

class CaptureFieldBoundaryScreen extends StatefulWidget {
  final FieldModel field;

  const CaptureFieldBoundaryScreen({super.key, required this.field});

  @override
  State<CaptureFieldBoundaryScreen> createState() =>
      _CaptureFieldBoundaryScreenState();
}

class _CaptureFieldBoundaryScreenState extends State<CaptureFieldBoundaryScreen>
    with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();
  final List<LatLng> _activePoints = [];
  final List<double> _activeElevations = [];
  final List<List<LatLng>> _completedPolygons = [];
  final List<List<double>> _completedElevations = [];
  LatLng? _currentLocation;
  bool _isLocating = false;
  double _gpsAccuracy = 0.0;
  double _currentAltitude = 0.0;
  bool _isGeometryValid = true;
  bool _isManualMode = false; // true for Tap Map, false for GPS Point
  bool _isPanelCollapsed = false;

  final List<Map<String, dynamic>> _geotaggedPhotos = [];
  String _surveySoilQuality = 'Good';
  String _surveyPlantHealth = 'Healthy';
  String _surveyMoistureLevel = 'Moist';
  String _surveyNotes = '';

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    CachedTileProvider.initialize();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _isManualMode = _tabController.index == 1;
      });
    });
    _checkLocationPermissionAndFetch();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _checkLocationPermissionAndFetch() async {
    // If we already have a location, instantly recenter the map first like in Google Maps
    if (_currentLocation != null) {
      _mapController.move(_currentLocation!, 18.0);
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
        _mapController.move(_currentLocation!, 18.0);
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
        _gpsAccuracy = position.accuracy;
        _currentAltitude = position.altitude;
        _isLocating = false;
      });

      if (_currentLocation != null) {
        _mapController.move(_currentLocation!, 18.0);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  void _addPoint(LatLng point) {
    setState(() {
      _activePoints.add(point);
      _activeElevations.add(_currentAltitude);
      _isGeometryValid = !GeometryUtils.isSelfIntersecting(_activePoints);
    });
  }

  void _handleMapTap(TapPosition tapPosition, LatLng point) {
    if (_isManualMode) {
      _addPoint(point);
    }
  }

  void _undoLastPoint() {
    setState(() {
      if (_activePoints.isNotEmpty) {
        _activePoints.removeLast();
        if (_activeElevations.isNotEmpty) {
          _activeElevations.removeLast();
        }
        _isGeometryValid = !GeometryUtils.isSelfIntersecting(_activePoints);
      } else if (_completedPolygons.isNotEmpty) {
        // Restore the last completed part
        _activePoints.addAll(_completedPolygons.removeLast());
        _activeElevations.addAll(_completedElevations.removeLast());
        _isGeometryValid = !GeometryUtils.isSelfIntersecting(_activePoints);
      }
    });
  }

  void _resetBoundary() {
    setState(() {
      _activePoints.clear();
      _activeElevations.clear();
      _completedPolygons.clear();
      _completedElevations.clear();
      _isGeometryValid = true;
    });
  }

  void _finishCurrentPart() {
    if (_activePoints.length >= 4 && _isGeometryValid) {
      setState(() {
        _completedPolygons.add(List.from(_activePoints));
        _completedElevations.add(List.from(_activeElevations));
        _activePoints.clear();
        _activeElevations.clear();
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
    setState(() {
      if (index >= 0 && index < _completedPolygons.length) {
        _completedPolygons.removeAt(index);
        _completedElevations.removeAt(index);
      }
    });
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
    setState(() {
      if (index >= 0 && index < _completedPolygons.length) {
        _activePoints.addAll(_completedPolygons.removeAt(index));
        _activeElevations.addAll(_completedElevations.removeAt(index));
        _isGeometryValid = !GeometryUtils.isSelfIntersecting(_activePoints);
      }
    });
  }

  void _showSurveyDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        String soil = _surveySoilQuality;
        String health = _surveyPlantHealth;
        String moisture = _surveyMoistureLevel;
        final notesController = TextEditingController(text: _surveyNotes);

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
                    setState(() {
                      _surveySoilQuality = soil;
                      _surveyPlantHealth = health;
                      _surveyMoistureLevel = moisture;
                      _surveyNotes = notesController.text;
                    });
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
      final String photoFileName = '${widget.field.plotId}_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final File savedImage = File('${directory.path}/$photoFileName');
      
      // Copy file directly to avoid loading huge image bytes into Dart heap memory
      await File(image.path).copy(savedImage.path);

      // Geotag it at current location (or default if current is null)
      final LatLng photoLoc = _currentLocation ?? const LatLng(10.7905, 78.7047);

      setState(() {
        _geotaggedPhotos.add({
          'filePath': savedImage.path,
          'location': photoLoc,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Photo geotagged at: ${photoLoc.latitude.toStringAsFixed(5)}, ${photoLoc.longitude.toStringAsFixed(5)}'),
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
    for (final poly in _completedPolygons) {
      totalArea += _calculatePolygonAreaInAcres(poly);
    }
    if (_activePoints.length >= 3) {
      totalArea += _calculatePolygonAreaInAcres(_activePoints);
    }
    return totalArea;
  }

  Future<void> _saveBoundary() async {
    final List<List<LatLng>> allPolygons = List.from(_completedPolygons);
    final List<List<double>> allElevations = List.from(_completedElevations);

    if (_activePoints.length >= 4 && _isGeometryValid) {
      allPolygons.add(List.from(_activePoints));
      allElevations.add(List.from(_activeElevations));
    }

    if (allPolygons.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('At least 1 boundary part with 4 points is required to save.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Show progress dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(
            color: AppConstants.primaryGreenDark,
          ),
        );
      },
    );

    try {
      final directory = await getApplicationDocumentsDirectory();

      // Save as CSV including altitude, grouped by parts locally
      final StringBuffer csvBuffer = StringBuffer();
      csvBuffer.writeln('Part,Point,Latitude,Longitude,Elevation');
      for (int p = 0; p < allPolygons.length; p++) {
        final poly = allPolygons[p];
        final elevs = allElevations[p];
        for (int i = 0; i < poly.length; i++) {
          final double elev = (i < elevs.length) ? elevs[i] : _currentAltitude;
          csvBuffer.writeln(
            'Part ${p + 1},P${i + 1},${poly[i].latitude},${poly[i].longitude},${elev.toStringAsFixed(1)}m',
          );
        }
      }
      final String csvString = csvBuffer.toString();
      final File csvFile = File(
        '${directory.path}/${widget.field.plotId}_boundary.csv',
      );
      await csvFile.writeAsString(csvString);

      // Save as GeoJSON incorporating survey results, geotagged photos, and elevations locally
      final geoJson = {
        "type": "FeatureCollection",
        "features": [
          {
            "type": "Feature",
            "properties": {
              "plotId": widget.field.plotId,
              "farmerName": widget.field.name,
              "villageName": widget.field.location,
              "targetAreaAcres": widget.field.acreage,
              "calculatedAreaAcres": _calculateTotalArea(),
              "survey": {
                "soilQuality": _surveySoilQuality,
                "plantHealth": _surveyPlantHealth,
                "moistureLevel": _surveyMoistureLevel,
                "notes": _surveyNotes,
              },
              "photos": _geotaggedPhotos.map((p) => {
                "filePath": p['filePath'],
                "latitude": p['location'].latitude,
                "longitude": p['location'].longitude,
                "timestamp": p['timestamp'],
              }).toList(),
              "elevations": allElevations,
            },
            "geometry": {
              "type": "MultiPolygon",
              "coordinates": List.generate(allPolygons.length, (polyIdx) {
                final poly = allPolygons[polyIdx];
                final elevs = allElevations[polyIdx];
                return [
                  [
                    ...List.generate(poly.length, (ptIdx) {
                      final pt = poly[ptIdx];
                      final double elev = ptIdx < elevs.length ? elevs[ptIdx] : 0.0;
                      return [pt.longitude, pt.latitude, elev];
                    }),
                    [
                      poly.first.longitude,
                      poly.first.latitude,
                      elevs.isNotEmpty ? elevs.first : 0.0
                    ]
                  ]
                ];
              }),
            },
          },
        ],
      };
      final File jsonFile = File(
        '${directory.path}/${widget.field.plotId}_boundary.json',
      );
      await jsonFile.writeAsString(jsonEncode(geoJson));

      // Calculate Center Location
      double centerLat = 12.9716;
      double centerLng = 77.5946;
      int pointCount = 0;
      double sumLat = 0;
      double sumLng = 0;
      for (final poly in allPolygons) {
        for (final pt in poly) {
          sumLat += pt.latitude;
          sumLng += pt.longitude;
          pointCount++;
        }
      }
      if (pointCount > 0) {
        centerLat = sumLat / pointCount;
        centerLng = sumLng / pointCount;
      } else if (_currentLocation != null) {
        centerLat = _currentLocation!.latitude;
        centerLng = _currentLocation!.longitude;
      }
      final String centerJson = jsonEncode([centerLat, centerLng]);

      // Format boundary points with point1 and pont2 spelling for server
      final List<Map<String, double>> boundaryPoints = [];
      for (final poly in allPolygons) {
        for (final pt in poly) {
          boundaryPoints.add({
            "point1": pt.latitude,
            "pont2": pt.longitude,
          });
        }
      }
      final String boundariesJson = jsonEncode(boundaryPoints);

      // Hive values
      final authBox = Hive.box('authBox');
      final userBox = Hive.box('userBox');
      final deviceBox = Hive.box('deviceBox');

      int officerId = 22;
      final dynamic rawOfficerId = userBox.get('id') ?? authBox.get('id');
      if (rawOfficerId != null) {
        if (rawOfficerId is int) {
          officerId = rawOfficerId;
        } else {
          officerId = int.tryParse(rawOfficerId.toString()) ?? 22;
        }
      }

      final String deviceId = deviceBox.get('device_id')?.toString() ??
          authBox.get('device_id')?.toString() ??
          '12345';

      // Send HTTP POST multipart request to backend API
      final url = Uri.parse('https://farm-software.vercel.app/');
      final request = http.MultipartRequest('POST', url);

      request.fields['officer_id'] = officerId.toString();
      request.fields['farmer_name'] = (widget.field.farmerId ?? 4).toString();
      request.fields['crop_id'] = (widget.field.cropId ?? 5).toString();
      request.fields['variety_id'] = (widget.field.varietyId ?? 2).toString();
      request.fields['area_acre'] = widget.field.acreage.toString();
      request.fields['planting_date'] = (widget.field.datePlanted != null && widget.field.datePlanted!.isNotEmpty)
          ? widget.field.datePlanted!
          : "2026-04-10";
      request.fields['status'] = "Mapped";
      request.fields['soil_type_id'] = (widget.field.soilTypeId ?? 1).toString();
      request.fields['lt'] = (_currentLocation?.latitude ?? double.tryParse(widget.field.latitude ?? '') ?? 12.9716).toString();
      request.fields['ln'] = (_currentLocation?.longitude ?? double.tryParse(widget.field.longitude ?? '') ?? 77.5946).toString();
      request.fields['device_id'] = deviceId;
      request.fields['gps_area'] = _calculateTotalArea().toStringAsFixed(2);
      request.fields['planting_season'] = "Kuruvai";
      request.fields['crushing_season'] = "2023-24";
      request.fields['plot_type'] = "Main";
      request.fields['irrigation_type'] = "Drip";
      request.fields['water_source'] = "Well";
      request.fields['seed_type'] = "Sett";
      request.fields['spacing_ft'] = "2.5";
      request.fields['harvest_date'] = "2026-10-15";
      request.fields['production_t'] = "50.5";
      request.fields['yield_ton_acre'] = "4.8";
      request.fields['plot_id'] = widget.field.id.toString();
      request.fields['center_lt_ln'] = centerJson;
      request.fields['boundaries'] = boundariesJson;

      // Add boundary images
      for (final photo in _geotaggedPhotos) {
        final String filePath = photo['filePath'] as String;
        final file = File(filePath);
        if (await file.exists()) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'boundary_image',
              filePath,
            ),
          );
        }
      }

      final streamedResponse = await request.send().timeout(const Duration(seconds: 45));
      final response = await http.Response.fromStream(streamedResponse);

      // Pop the loading dialog safely
      if (mounted) {
        Navigator.pop(context);
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint("this is mapped response :${response.body}");
        final decodedResponse = jsonDecode(response.body) as Map<String, dynamic>;
        if (decodedResponse['status'] == 'success') {
          if (mounted) {
            final double totalAcreage = _calculateTotalArea();
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => PlotMappedSuccessScreen(
                  plotId: widget.field.plotId,
                  gpsPointsCount: allPolygons.fold<int>(0, (sum, p) => sum + p.length),
                  calculatedAreaAcres: totalAcreage,
                ),
              ),
            );
          }
        } else {
          final String errorMsg = decodedResponse['message']?.toString() ?? 'Server error occurred.';
          throw Exception(errorMsg);
        }
      } else {
        throw Exception('HTTP error code ${response.statusCode}');
      }
    } catch (e) {
      // Pop loading dialog if it's still showing (we can use Navigator.of(context).pop() or check mounted)
      if (mounted) {
        // Since the dialog was pushed, we try to pop it safely if there's an error. We can pop only if there is a loading context.
        // But to be completely safe, we can wrap the pop in a try-catch or ensure the context pops.
        // A simple way to check if dialog is showing: we can keep a reference or just catch the exception if pop fails.
        try {
          Navigator.of(context).pop();
        } catch (_) {}

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving boundary: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<LatLng> activePolygonPoints = List.from(_activePoints);
    if (activePolygonPoints.isNotEmpty && activePolygonPoints.length >= 3) {
      activePolygonPoints.add(activePolygonPoints.first);
    }

    final double totalAcreage = _calculateTotalArea();

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBF9),
      appBar: AppBar(
        backgroundColor: AppConstants.primaryGreenDark,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Capture Field Boundary',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              'Plot ${widget.field.plotId}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
          tabs: const [
            Tab(text: 'GPS Point'),
            Tab(text: 'Tap Map (Manual)'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics:
            const NeverScrollableScrollPhysics(), // Prevent swipe conflict with map gestures
        children: [
          // Tab 1: GPS Point Mode
          Column(
            children: [
              // Map Area
              Expanded(
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: const LatLng(
                          10.7905,
                          78.7047,
                        ), // Default Trichy
                        initialZoom: 18.0,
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
                            ..._completedPolygons.map((poly) {
                              final ring = List<LatLng>.from(poly);
                              if (ring.length >= 3) ring.add(ring.first);
                              return Polygon(
                                points: ring,
                                color: AppConstants.primaryGreenDark.withValues(alpha: 0.12),
                                borderColor: AppConstants.primaryGreenDark.withValues(alpha: 0.4),
                                borderStrokeWidth: 1.5,
                              );
                            }),
                            if (activePolygonPoints.length >= 3)
                              Polygon(
                                points: activePolygonPoints,
                                color: AppConstants.primaryGreenDark.withValues(
                                  alpha: 0.3,
                                ),
                                borderColor: AppConstants.primaryGreenDark,
                                borderStrokeWidth: 2,
                              ),
                          ],
                        ),
                        if (_activePoints.isNotEmpty)
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: _activePoints,
                                color: AppConstants.primaryGreenDark,
                                strokeWidth: 3.0,
                              ),
                            ],
                          ),
                        MarkerLayer(
                          markers: [
                            ..._completedPolygons.asMap().entries.expand((polyEntry) {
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
                              return Marker(
                                point: entry.value,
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
                                      'P${entry.key + 1}',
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
                            ..._geotaggedPhotos.map((p) {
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
                            if (_currentLocation != null && !_isManualMode)
                              Marker(
                                point: _currentLocation!,
                                width: 40,
                                height: 40,
                                child: const Icon(
                                  Icons.my_location,
                                  color: Colors.blueAccent,
                                  size: 28,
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
                    if (!_isGeometryValid)
                      Positioned(
                        top: 100,
                        left: 16,
                        right: 80, // Leave room for floating buttons column
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Invalid Geometry: Self-Intersecting Boundary!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Floating Plot Info HUD Banner at the top of the map
                    Positioned(
                      top: 16,
                      left: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.field.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppConstants.textDarkNavy,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'PLOT: ${widget.field.plotId} · ${widget.field.variety}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: AppConstants.primaryGreenDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppConstants.primaryGreenLight.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${widget.field.acreage} Ac Target',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppConstants.primaryGreenDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 12, thickness: 0.5),
                            Row(
                              children: [
                                const Icon(Icons.location_on, color: Colors.redAccent, size: 14),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${widget.field.location} · ${widget.field.sectionName} Section · ${widget.field.division} Division',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Floating Area Widget
                    if (_completedPolygons.isNotEmpty || _activePoints.length >= 3)
                      Positioned(
                        bottom: 16,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppConstants.textDarkNavy,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Text(
                            'Calculated Area ≈ ${totalAcreage.toStringAsFixed(2)} Ac',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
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
                    Positioned(
                      right: 16,
                      top: 100, // Shift down to avoid overlapping the Plot Info HUD
                      child: Column(
                        children: [
                          FloatingActionButton(
                            heroTag: 'recenter_gps',
                            backgroundColor: Colors.white,
                            mini: true,
                            onPressed: _checkLocationPermissionAndFetch,
                            child: const Icon(
                              Icons.my_location,
                              color: AppConstants.textDarkNavy,
                            ),
                          ),
                          const SizedBox(height: 12),
                          FloatingActionButton(
                            heroTag: 'camera_gps',
                            backgroundColor: AppConstants.primaryGreenDark,
                            mini: true,
                            onPressed: _capturePhoto,
                            tooltip: 'Capture Geotagged Photo',
                            child: const Icon(
                              Icons.photo_camera,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          FloatingActionButton(
                            heroTag: 'survey_gps',
                            backgroundColor: Colors.teal.shade600,
                            mini: true,
                            onPressed: _showSurveyDialog,
                            tooltip: 'Soil & Crop Survey Form',
                            child: const Icon(
                              Icons.assignment_outlined,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Bottom Controls Sheet
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Collapsible Header Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _isPanelCollapsed ? 'Panel Hidden' : 'GPS Boundary Controls',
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
                        // GPS Accuracy Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.satellite_alt_outlined,
                                  color: _gpsAccuracy <= 10
                                      ? AppConstants.primaryGreenDark
                                      : Colors.orange,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'GPS Details',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.textDarkNavy,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'Acc: ${_gpsAccuracy.toStringAsFixed(1)} m · Elev: ${_currentAltitude.toStringAsFixed(1)} m',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _gpsAccuracy <= 10
                                    ? AppConstants.primaryGreenDark
                                    : Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Accuracy Progress Bar
                        LinearProgressIndicator(
                          value: (_gpsAccuracy > 0)
                              ? (10 / _gpsAccuracy).clamp(0.0, 1.0)
                              : 0,
                          backgroundColor: Colors.grey.shade200,
                          color: _gpsAccuracy <= 10
                              ? AppConstants.primaryGreenDark
                              : Colors.orange,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Capture allowed when accuracy ≤ 10 m. Move to open sky if poor.',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),

                        // Points Captured Info
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppConstants.textDarkNavy,
                            ),
                            children: [
                              const TextSpan(text: 'Active Part Points: '),
                              TextSpan(
                                text: '${_activePoints.length}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(
                                text: '   ·   Completed Parts: ${_completedPolygons.length}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppConstants.primaryGreenDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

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
                                    'Total Mapped Area:',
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
                        if (_completedPolygons.isNotEmpty) ...[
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
                              itemCount: _completedPolygons.length,
                              itemBuilder: (context, idx) {
                                final poly = _completedPolygons[idx];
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

                        // Points Chips Row showing live coordinates
                        if (_activePoints.isNotEmpty)
                          SizedBox(
                            height: 54,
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
                        const SizedBox(height: 16),

                        // Delete / Reset Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: (_activePoints.isNotEmpty || _completedPolygons.isNotEmpty)
                                    ? _undoLastPoint
                                    : null,
                                icon: const Icon(Icons.undo, size: 18),
                                label: const Text('Delete Last'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppConstants.textDarkNavy,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: (_activePoints.isNotEmpty || _completedPolygons.isNotEmpty)
                                    ? _resetBoundary
                                    : null,
                                icon: const Icon(Icons.refresh, size: 18),
                                label: const Text('Reset All'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.orange,
                                  side: const BorderSide(color: Colors.orange),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Capture Point Button
                        ElevatedButton.icon(
                          onPressed:
                              (_currentLocation != null && _gpsAccuracy <= 10)
                              ? () => _addPoint(_currentLocation!)
                              : null,
                          icon: const Icon(Icons.add_location_alt),
                          label: Text(
                            'Capture Point P${_activePoints.length + 1}',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.primaryGreenDark,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Finish Current Part Button
                        ElevatedButton.icon(
                          onPressed: (_activePoints.length >= 4 && _isGeometryValid)
                              ? _finishCurrentPart
                              : null,
                          icon: const Icon(Icons.done_all),
                          label: const Text('Finish Current Part & Add New'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Save Boundary Button
                        ElevatedButton(
                          onPressed: (_completedPolygons.isNotEmpty || (_activePoints.length >= 4 && _isGeometryValid))
                              ? _saveBoundary
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(
                              0xFFF0F2EB,
                            ), // Light greyish green
                            foregroundColor: AppConstants.textDarkNavy,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(color: Colors.grey.shade300),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.check, size: 18),
                              SizedBox(width: 8),
                              Text('Save Boundary & Add Photos →'),
                            ],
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
                              onPressed: (_currentLocation != null && _gpsAccuracy <= 10)
                                  ? () => _addPoint(_currentLocation!)
                                  : null,
                              icon: const Icon(Icons.add_location_alt, size: 16),
                              label: Text('Capture P${_activePoints.length + 1}', style: const TextStyle(fontSize: 12)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppConstants.primaryGreenDark,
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
              ),
            ],
          ),
          // Tab 2: Tap Map (Manual) Mode using ManualFieldCapture
          ManualFieldCapture(
            field: widget.field,
            completedPolygons: _completedPolygons,
            completedElevations: _completedElevations,
            geotaggedPhotos: _geotaggedPhotos,
            surveySoilQuality: _surveySoilQuality,
            surveyPlantHealth: _surveyPlantHealth,
            surveyMoistureLevel: _surveyMoistureLevel,
            surveyNotes: _surveyNotes,
            onPhotoCaptured: (photo) {
              setState(() {
                _geotaggedPhotos.add(photo);
              });
            },
            onSurveySaved: (soil, health, moisture, notes) {
              setState(() {
                _surveySoilQuality = soil;
                _surveyPlantHealth = health;
                _surveyMoistureLevel = moisture;
                _surveyNotes = notes;
              });
            },
            onPartCompleted: (points, elevations) {
              setState(() {
                _completedPolygons.add(points);
                _completedElevations.add(elevations);
              });
            },
            onPartUndone: () {
              setState(() {
                if (_completedPolygons.isNotEmpty) {
                  _completedPolygons.removeLast();
                  _completedElevations.removeLast();
                }
              });
            },
            onResetAll: () {
              setState(() {
                _completedPolygons.clear();
                _completedElevations.clear();
                _activePoints.clear();
                _activeElevations.clear();
                _isGeometryValid = true;
              });
            },
            onBoundarySaved: (_) {
              // _completedPolygons already contains all boundary parts via onPartCompleted.
              // Just invoke _saveBoundary() which reads directly from _completedPolygons.
              _saveBoundary();
            },
          ),
        ],
      ),
    );
  }
}
