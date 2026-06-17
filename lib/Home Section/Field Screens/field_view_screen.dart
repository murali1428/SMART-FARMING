import 'dart:convert';
import 'dart:io';
import 'package:farmer_signal/Home%20Section/capture_field_boundary_screen.dart';
import 'package:farmer_signal/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';

import 'field_screen.dart';

class FieldViewScreen extends StatefulWidget {
  final FieldModel field;

  const FieldViewScreen({super.key, required this.field});

  @override
  State<FieldViewScreen> createState() => _FieldViewScreenState();
}

class _FieldViewScreenState extends State<FieldViewScreen> {
  List<List<LatLng>> _savedBoundaryPolygons = [];

  @override
  void initState() {
    super.initState();
    _loadLocalBoundary();
  }

  Future<void> _loadLocalBoundary() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File(
        '${directory.path}/${widget.field.plotId}_boundary.json',
      );
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = jsonDecode(content) as Map<String, dynamic>;
        final features = data['features'] as List<dynamic>;
        if (features.isNotEmpty) {
          final geometry = features[0]['geometry'] as Map<String, dynamic>;
          final type = geometry['type'] as String;
          final List<List<LatLng>> polygonsList = [];

          if (type == 'Polygon') {
            final coordinatesList = geometry['coordinates'] as List<dynamic>;
            if (coordinatesList.isNotEmpty) {
              final ring = coordinatesList[0] as List<dynamic>;
              final List<LatLng> pts = ring.map((coord) {
                final lng = coord[0] is num
                    ? (coord[0] as num).toDouble()
                    : double.parse(coord[0].toString());
                final lat = coord[1] is num
                    ? (coord[1] as num).toDouble()
                    : double.parse(coord[1].toString());
                return LatLng(lat, lng);
              }).toList();
              polygonsList.add(pts);
            }
          } else if (type == 'MultiPolygon') {
            final coordinatesList = geometry['coordinates'] as List<dynamic>;
            for (final polyCoords in coordinatesList) {
              if (polyCoords is List && polyCoords.isNotEmpty) {
                final ring = polyCoords[0] as List<dynamic>;
                final List<LatLng> pts = ring.map((coord) {
                  final lng = coord[0] is num
                      ? (coord[0] as num).toDouble()
                      : double.parse(coord[0].toString());
                  final lat = coord[1] is num
                      ? (coord[1] as num).toDouble()
                      : double.parse(coord[1].toString());
                  return LatLng(lat, lng);
                }).toList();
                polygonsList.add(pts);
              }
            }
          }

          if (mounted) {
            setState(() {
              _savedBoundaryPolygons = polygonsList;
            });
          }
          return;
        }
      }
    } catch (e) {
      debugPrint('Error loading local boundary map: $e');
    }
    if (mounted) {
      setState(() {
        _savedBoundaryPolygons = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double maxContentWidth = size.width > 600 ? 500 : size.width;
    final String farmerPhone = widget.field.farmerPhone.isNotEmpty
        ? '+${widget.field.farmerPhone}'
        : 'N/A';
    final String soilType = widget.field.soilName ?? 'N/A';
    final String division = widget.field.division.isNotEmpty
        ? widget.field.division
        : 'N/A';
    final String sectionName = widget.field.sectionName.isNotEmpty
        ? widget.field.sectionName
        : 'N/A';
    final String datePlanted =
        (widget.field.datePlanted != null &&
            widget.field.datePlanted!.isNotEmpty)
        ? widget.field.datePlanted!
        : 'N/A';

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBF9),
      appBar: AppBar(
        backgroundColor: AppConstants.primaryGreenDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Field Preview',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${widget.field.plotId} · ${widget.field.location}',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Card Header
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF1F8E9),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.field.name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppConstants.textDarkNavy,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.field.plotId,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppConstants.primaryGreenDark,
                                    ),
                                  ),
                                ],
                              ),
                              // Status badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (_savedBoundaryPolygons.isNotEmpty ||
                                          !widget.field.isNotMapped)
                                      ? const Color(0xFF088C29)
                                      : const Color(0xFFAA0A0A),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  _savedBoundaryPolygons.isNotEmpty
                                      ? 'Mapped'
                                      : widget.field.mappingStatus,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Mini Map Preview Card
                        if (_savedBoundaryPolygons.isNotEmpty)
                          Container(
                            height: 200,
                            margin: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: Stack(
                                children: [
                                  FlutterMap(
                                    options: MapOptions(
                                      initialCenter:
                                          _savedBoundaryPolygons.first.first,
                                      initialZoom: 17.5,
                                      interactionOptions:
                                          const InteractionOptions(
                                            flags: InteractiveFlag.none,
                                          ),
                                    ),
                                    children: [
                                      TileLayer(
                                        urlTemplate:
                                            'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}',
                                        userAgentPackageName:
                                            'com.smartfarmer.app',
                                      ),
                                      PolygonLayer(
                                        polygons: _savedBoundaryPolygons.map((
                                          polyPoints,
                                        ) {
                                          return Polygon(
                                            points: polyPoints,
                                            color: AppConstants
                                                .primaryGreenLight
                                                .withValues(alpha: 0.3),
                                            borderColor:
                                                AppConstants.primaryGreenDark,
                                            borderStrokeWidth: 3,
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                  Positioned(
                                    bottom: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.6,
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(
                                            Icons.map,
                                            color: Colors.white,
                                            size: 12,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Boundary Preview',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        // Grid info rows
                        _buildGridRow([
                          _buildGridCell('VILLAGE', widget.field.location),
                          _buildGridCell(
                            'AREA (ACRES)',
                            '${widget.field.acreage} Acres',
                          ),
                        ]),
                        _buildGridRow([
                          _buildGridCell('VARIETY', widget.field.variety),
                          _buildGridCell('PLANT TYPE', widget.field.cropType),
                        ]),
                        _buildGridRow([
                          _buildGridCell('DATE PLANTED', datePlanted),
                          _buildGridCell('SOIL TYPE', soilType),
                        ]),
                        _buildFullWidthCell(
                          'SECTION',
                          sectionName,
                          isBlue: true,
                        ),
                        _buildFullWidthCell('DIVISION', division, isBlue: true),
                        _buildFullWidthCell(
                          'FARMER MOBILE',
                          farmerPhone,
                          isBlue: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Bottom GeoTagging button
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 20.0,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryGreenDark,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CaptureFieldBoundaryScreen(field: widget.field),
                        ),
                      );
                      _loadLocalBoundary();
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _savedBoundaryPolygons.isNotEmpty
                              ? Icons.edit_location_alt_outlined
                              : Icons.add_location_alt_outlined,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _savedBoundaryPolygons.isNotEmpty
                              ? 'Re-Tag Field Boundary'
                              : 'Start GeoTagging This Plot',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridRow(List<Widget> cells) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1.0),
        ),
      ),
      child: Row(children: cells.map((cell) => Expanded(child: cell)).toList()),
    );
  }

  Widget _buildGridCell(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: Colors.grey.shade100, width: 1.0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade500,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppConstants.textDarkNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullWidthCell(
    String label,
    String value, {
    bool isBlue = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1.0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade500,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isBlue
                  ? const Color(0xFF0D47A1)
                  : AppConstants.textDarkNavy,
            ),
          ),
        ],
      ),
    );
  }
}
