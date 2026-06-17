import 'dart:convert';
import 'package:farmer_signal/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;

import 'field_view_screen.dart';

// ─────────────────────────────────────────────
//  API Models
// ─────────────────────────────────────────────

class PlotModel {
  final int id;
  final String plotCode;
  final String farmerName;
  final String farmerPhone;
  final String cropName;
  final String varietyName;
  final String areaAcre;
  final String status;
  final String? soilName;
  final String? latitude;
  final String? longitude;
  final String? datePlanted;
  final int? farmerId;
  final int? cropId;
  final int? varietyId;
  final int? soilTypeId;

  const PlotModel({
    required this.id,
    required this.plotCode,
    required this.farmerName,
    required this.farmerPhone,
    required this.cropName,
    required this.varietyName,
    required this.areaAcre,
    required this.status,
    this.soilName,
    this.latitude,
    this.longitude,
    this.datePlanted,
    this.farmerId,
    this.cropId,
    this.varietyId,
    this.soilTypeId,
  });

  factory PlotModel.fromJson(Map<String, dynamic> json) {
    return PlotModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      plotCode: json['plot_code']?.toString() ?? '',
      farmerName: json['farmer_name']?.toString() ?? '',
      farmerPhone: json['farmer_phone']?.toString() ?? '',
      cropName: json['crop_name']?.toString() ?? '',
      varietyName: json['variety_name']?.toString() ?? '',
      areaAcre: json['area_acre']?.toString() ?? '0.00',
      status: json['status']?.toString() ?? 'Not Mapped',
      soilName: json['soil_name']?.toString(),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      datePlanted: json['date_planted']?.toString(),
      farmerId: json['farmer_id'] is int ? json['farmer_id'] as int : int.tryParse(json['farmer_id']?.toString() ?? ''),
      cropId: json['crop_id'] is int ? json['crop_id'] as int : int.tryParse(json['crop_id']?.toString() ?? ''),
      varietyId: json['variety_id'] is int ? json['variety_id'] as int : int.tryParse(json['variety_id']?.toString() ?? ''),
      soilTypeId: json['soil_type_id'] is int ? json['soil_type_id'] as int : int.tryParse(json['soil_type_id']?.toString() ?? ''),
    );
  }
}

class WorkAssignModel {
  final int id;
  final String workAssignCode;
  final String division;
  final int sectionId;
  final String sectionName;
  final int villageId;
  final String villageName;
  final String status;
  final List<PlotModel> plots;

  const WorkAssignModel({
    required this.id,
    required this.workAssignCode,
    required this.division,
    required this.sectionId,
    required this.sectionName,
    required this.villageId,
    required this.villageName,
    required this.status,
    required this.plots,
  });

  factory WorkAssignModel.fromJson(Map<String, dynamic> json) {
    final rawPlots = json['plots'] as List<dynamic>? ?? [];
    return WorkAssignModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      workAssignCode: json['work_assign_code']?.toString() ?? '',
      division: json['division']?.toString() ?? '',
      sectionId: json['section_id'] is int ? json['section_id'] as int : int.tryParse(json['section_id']?.toString() ?? '') ?? 0,
      sectionName: json['section_name']?.toString() ?? '',
      villageId: json['village_id'] is int ? json['village_id'] as int : int.tryParse(json['village_id']?.toString() ?? '') ?? 0,
      villageName: json['village_name']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      plots: rawPlots.map((p) => PlotModel.fromJson(p as Map<String, dynamic>)).toList(),
    );
  }
}

// ─────────────────────────────────────────────
//  Flat FieldModel (used by cards & view screen)
// ─────────────────────────────────────────────

class FieldModel {
  final int id;
  final String name;
  final String cropType;
  final String mappingStatus;
  final String? healthStatus;
  final String location;
  final String variety;
  final String plotId;
  final double acreage;
  final bool isNotMapped;
  final String? workAssignCode;
  final String? datePlanted;
  // Extra API fields for FieldViewScreen
  final String farmerPhone;
  final String? soilName;
  final String division;
  final String sectionName;
  final String? latitude;
  final String? longitude;
  final int? farmerId;
  final int? cropId;
  final int? varietyId;
  final int? soilTypeId;

  const FieldModel({
    required this.id,
    required this.name,
    required this.cropType,
    required this.mappingStatus,
    this.healthStatus,
    required this.location,
    required this.variety,
    required this.plotId,
    required this.acreage,
    required this.isNotMapped,
    this.workAssignCode,
    this.datePlanted,
    required this.farmerPhone,
    this.soilName,
    required this.division,
    required this.sectionName,
    this.latitude,
    this.longitude,
    this.farmerId,
    this.cropId,
    this.varietyId,
    this.soilTypeId,
  });

  /// Build a FieldModel from the API PlotModel + its parent WorkAssignModel
  factory FieldModel.fromApi(PlotModel plot, WorkAssignModel assign) {
    final bool notMapped = plot.status.toLowerCase() == 'not mapped';
    return FieldModel(
      id: plot.id,
      name: plot.farmerName,
      cropType: plot.cropName,
      mappingStatus: plot.status,
      healthStatus: null, // Not provided by API — set when available
      location: assign.villageName,
      variety: plot.varietyName,
      plotId: plot.plotCode,
      acreage: double.tryParse(plot.areaAcre) ?? 0.0,
      isNotMapped: notMapped,
      workAssignCode: assign.workAssignCode,
      datePlanted: plot.datePlanted,
      farmerPhone: plot.farmerPhone,
      soilName: plot.soilName,
      division: assign.division,
      sectionName: assign.sectionName,
      latitude: plot.latitude,
      longitude: plot.longitude,
      farmerId: plot.farmerId,
      cropId: plot.cropId,
      varietyId: plot.varietyId,
      soilTypeId: plot.soilTypeId,
    );
  }
}

// ─────────────────────────────────────────────
//  FieldScreen
// ─────────────────────────────────────────────

class FieldScreen extends StatefulWidget {
  const FieldScreen({super.key});

  @override
  State<FieldScreen> createState() => _FieldScreenState();
}

class _FieldScreenState extends State<FieldScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedMappingFilter = 'All';

  bool _isLoading = true;
  String? _errorMessage;
  List<FieldModel> _allFields = [];

  @override
  void initState() {
    super.initState();
    _loadCachedFields();
    _fetchWorkAssigns();
  }

  void _loadCachedFields() {
    try {
      final authBox = Hive.box('authBox');
      final String? cachedJson = authBox.get('cached_fields_json') as String?;
      if (cachedJson != null) {
        final Map<String, dynamic> body = json.decode(cachedJson) as Map<String, dynamic>;
        if (body['status'] == 'success') {
          final rawData = body['data'] as List<dynamic>? ?? [];
          final List<WorkAssignModel> assigns = rawData
              .map((e) => WorkAssignModel.fromJson(e as Map<String, dynamic>))
              .toList();

          final List<FieldModel> fields = [];
          for (final assign in assigns) {
            for (final plot in assign.plots) {
              fields.add(FieldModel.fromApi(plot, assign));
            }
          }
          _allFields = fields;
          _isLoading = false;
        }
      }
    } catch (e) {
      debugPrint('Error loading cached fields: $e');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Hive helpers ──────────────────────────────

  /// Reads officer_id from the user box saved at login.
  /// The login response stores the user object; we read the `id` field.
  int _getOfficerId() {
    final userBox = Hive.box('userBox');
    final dynamic id = userBox.get('id');
    if (id == null) throw Exception('officer_id not found in Hive userBox');
    return (id is int) ? id : int.parse(id.toString());
  }

  /// Reads the last-known latitude from Hive (stored by geolocator logic at login).
  String _getLatitude() {
    final locationBox = Hive.box('locationBox');
    final dynamic lat = locationBox.get('latitude');
    if (lat == null) throw Exception('Latitude not found in Hive locationBox');
    return lat.toString();
  }

  /// Reads the last-known longitude from Hive.
  String _getLongitude() {
    final locationBox = Hive.box('locationBox');
    final dynamic lng = locationBox.get('longitude');
    if (lng == null) throw Exception('Longitude not found in Hive locationBox');
    return lng.toString();
  }

  /// Reads the device ID from Hive (stored by device_info_plus logic at login).
  String _getDeviceId() {
    final deviceBox = Hive.box('deviceBox');
    final dynamic deviceId = deviceBox.get('device_id');
    if (deviceId == null) throw Exception('device_id not found in Hive deviceBox');
    return deviceId.toString();
  }

  // ── API call ──────────────────────────────────

  Future<void> _fetchWorkAssigns() async {
    setState(() {
      _isLoading = _allFields.isEmpty;
      _errorMessage = null;
    });

    try {
      final int officerId = _getOfficerId();
      final String lt = _getLatitude();
      final String ln = _getLongitude();
      final String deviceId = _getDeviceId();

      final url = Uri.parse('https://farm-software.vercel.app/');
      final response = await http.post(
        url,
        body: {
          'officer_id': officerId.toString(),
          'lt': lt,
          'ln': ln,
          'device_id': deviceId,
        },
      ).timeout(const Duration(seconds: 30));

      debugPrint('API Response Code: ${response.statusCode}');
      debugPrint('API Response Body: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        final Map<String, dynamic> body =
            json.decode(response.body) as Map<String, dynamic>;

        if (body['status'] == 'success') {
          // Cache successful response
          final authBox = Hive.box('authBox');
          await authBox.put('cached_fields_json', response.body);

          final rawData = body['data'] as List<dynamic>? ?? [];
          final List<WorkAssignModel> assigns = rawData
              .map((e) => WorkAssignModel.fromJson(e as Map<String, dynamic>))
              .toList();

          // Flatten all plots across all work-assigns into FieldModel list
          final List<FieldModel> fields = [];
          for (final assign in assigns) {
            for (final plot in assign.plots) {
              fields.add(FieldModel.fromApi(plot, assign));
            }
          }

          setState(() {
            _allFields = fields;
            _isLoading = false;
          });
        } else {
          if (_allFields.isEmpty) {
            setState(() {
              _errorMessage =
                  body['message']?.toString() ?? 'Unexpected server response.';
              _isLoading = false;
            });
          } else {
            setState(() {
              _isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(body['message']?.toString() ?? 'Failed to update fields.'),
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }
      } else {
        if (_allFields.isEmpty) {
          setState(() {
            _errorMessage =
                'Server error ${response.statusCode}: ${response.reasonPhrase}';
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Server error (${response.statusCode}): Failed to update fields.'),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      if (_allFields.isEmpty) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connection error: Failed to update fields.'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // ── Build ─────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double maxContentWidth = size.width > 600 ? 500 : size.width;

    final filteredFields = _allFields.where((field) {
      final query = _searchQuery.toLowerCase();
      final matchesSearch =
          field.name.toLowerCase().contains(query) ||
          field.location.toLowerCase().contains(query) ||
          field.plotId.toLowerCase().contains(query) ||
          field.variety.toLowerCase().contains(query) ||
          field.cropType.toLowerCase().contains(query) ||
          (field.workAssignCode?.toLowerCase().contains(query) ?? false);

      final matchesFilter =
          _selectedMappingFilter == 'All' ||
          field.mappingStatus == _selectedMappingFilter;

      return matchesSearch && matchesFilter;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBF9),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppConstants.textDarkNavy,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search by farmer, village or plot ID...',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppConstants.primaryGreenDark,
                        size: 22,
                      ),
                      suffixIcon: PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.filter_alt_rounded,
                          color: AppConstants.primaryGreenDark,
                          size: 22,
                        ),
                        onSelected: (String value) {
                          setState(() {
                            _selectedMappingFilter = value;
                          });
                        },
                        itemBuilder: (BuildContext context) =>
                            <PopupMenuEntry<String>>[
                              const PopupMenuItem<String>(
                                value: 'All',
                                child: Row(
                                  children: [
                                    Icon(Icons.list_alt_rounded, size: 20),
                                    SizedBox(width: 8),
                                    Text('All Fields'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem<String>(
                                value: 'Mapped',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.map_rounded,
                                      color: AppConstants.statusMapped,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text('Mapped Only'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem<String>(
                                value: 'Not Mapped',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.map_outlined,
                                      color: AppConstants.statusNotMapped,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text('Not Mapped Only'),
                                  ],
                                ),
                              ),
                            ],
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey.shade200,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppConstants.primaryGreenDark,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'ALL FIELDS',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textDarkNavy,
                        letterSpacing: 0.8,
                      ),
                    ),
                    if (!_isLoading && _errorMessage == null)
                      Text(
                        '${filteredFields.length} plots',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppConstants.textMutedGrey.withOpacity(0.8),
                        ),
                      ),
                  ],
                ),
              ),
              // Body: loading / error / list
              Expanded(
                child: _isLoading
                    ? _buildLoadingState()
                    : _errorMessage != null
                        ? _buildErrorState()
                        : filteredFields.isEmpty
                            ? _buildEmptyState()
                            : RefreshIndicator(
                                onRefresh: _fetchWorkAssigns,
                                color: AppConstants.primaryGreenDark,
                                child: ListView.builder(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  itemCount: filteredFields.length,
                                  itemBuilder: (context, index) {
                                    final field = filteredFields[index];
                                    return _buildFieldCard(context, field);
                                  },
                                ),
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── State widgets ─────────────────────────────

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              AppConstants.primaryGreenDark,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Fetching field data...',
            style: TextStyle(
              fontSize: 14,
              color: AppConstants.textMutedGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_rounded, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              'Failed to Load Fields',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppConstants.textDarkNavy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Unknown error occurred.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppConstants.textMutedGrey,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _fetchWorkAssigns,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryGreenDark,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              'No Fields Found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppConstants.textDarkNavy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No results match "$_searchQuery". Try searching a different village, variety, or farmer.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppConstants.textMutedGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Field Card ────────────────────────────────

  Widget _buildFieldCard(BuildContext context, FieldModel field) {
    final Color markerBgColor = field.isNotMapped
        ? const Color(0xFFFBE9E7)
        : const Color(0xFFE8F5E9);
    final Color markerIconColor = field.isNotMapped
        ? AppConstants.statusNotMapped
        : AppConstants.primaryGreenDark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => FieldViewScreen(field: field),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: markerBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.location_on,
                      color: markerIconColor,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Center Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        field.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.textDarkNavy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _buildBadge(
                            field.cropType,
                            field.cropType.toLowerCase().contains('plant')
                                ? const Color(0xFFE8F5E9)
                                : const Color(0xFFFFF3E0),
                            field.cropType.toLowerCase().contains('plant')
                                ? AppConstants.primaryGreenDark
                                : Colors.orange.shade800,
                          ),
                          _buildBadge(
                            field.mappingStatus,
                            field.isNotMapped
                                ? const Color(0xFFAA0A0A)
                                : const Color(0xFF088C29),
                            Colors.white,
                          ),
                          if (field.healthStatus != null)
                            _buildHealthBadge(field.healthStatus!),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Row 1: village + variety
                      Row(
                        children: [
                          Icon(Icons.home_outlined, size: 16, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              field.location,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(Icons.eco_outlined, size: 16, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              field.variety,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Row 2: plotId + acreage
                      Row(
                        children: [
                          Icon(Icons.numbers_outlined, size: 16, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              field.plotId,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(Icons.straighten_outlined, size: 16, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${field.acreage} Ac',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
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
                // Right: workAssignCode + chevron
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (field.workAssignCode != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F2FD),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: const Color(0xFF90CAF9),
                            width: 0.5,
                          ),
                        ),
                        child: Text(
                          field.workAssignCode!,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D47A1),
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: Icon(
                        Icons.chevron_right,
                        color: Colors.grey.shade400,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color bg, Color textCol) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textCol,
        ),
      ),
    );
  }

  Widget _buildHealthBadge(String status) {
    final bool isOptimal = status == 'Optimal';
    final Color bg = isOptimal
        ? const Color(0xFFE8F5E9)
        : const Color(0xFFFFF3E0);
    final Color textCol = isOptimal
        ? AppConstants.healthOptimalText
        : Colors.orange.shade800;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: textCol, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: textCol,
            ),
          ),
        ],
      ),
    );
  }
}