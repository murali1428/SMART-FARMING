import 'dart:io';
import 'dart:ui';
import 'package:farmer_signal/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/permission_helper.dart';

class CropReportCropDamage extends StatefulWidget {
  const CropReportCropDamage({super.key});

  @override
  State<CropReportCropDamage> createState() => _CropReportCropDamageState();
}

class _CropReportCropDamageState extends State<CropReportCropDamage> {
  final _formKey = GlobalKey<FormState>();

  // Form Fields State
  String? _selectedField;
  DateTime? _selectedDate;
  final List<String> _selectedCategories = ['Pest Attack'];
  String _selectedSeverity = 'Severe';

  final TextEditingController _damagedAreaController = TextEditingController();
  final TextEditingController _expectedYieldController =
      TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  final TextEditingController _customCategoryController =
      TextEditingController();

  double _calculatedPercent = 0.0;
  double _calculatedLoss = 0.0;

  final List<String> _fields = [
    'Ramu S - Plot A (2.5 Ac)',
    'Annamalai S - Plot B (2.0 Ac)',
    'Karthik R - Plot C (4.0 Ac)',
  ];

  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'Drought',
      'icon': Icons.wb_sunny_outlined,
      'color': Color(0xFFF57C00),
    },
    {
      'name': 'Pest Attack',
      'icon': Icons.bug_report_outlined,
      'color': Color(0xFFD32F2F),
    },
    {
      'name': 'Disease',
      'icon': Icons.coronavirus_outlined,
      'color': Color(0xFF7B1FA2),
    },
    {'name': 'Flood', 'icon': Icons.water_outlined, 'color': Color(0xFF1976D2)},
    {
      'name': 'Waterlogging',
      'icon': Icons.opacity_outlined,
      'color': Color(0xFF0097A7),
    },
    {
      'name': 'Hailstorm',
      'icon': Icons.ac_unit_outlined,
      'color': Color(0xFF455A64),
    },
    {
      'name': 'Fire',
      'icon': Icons.local_fire_department_outlined,
      'color': Color(0xFFE64A19),
    },
    {
      'name': 'Animal Damage',
      'icon': Icons.pets_outlined,
      'color': Color(0xFF388E3C),
    },
    {
      'name': 'Other',
      'icon': Icons.more_horiz_outlined,
      'color': Color(0xFF616161),
    },
  ];

  final List<Map<String, String>> _severities = [
    {'name': 'Mild', 'range': '< 25% loss', 'color': '0xFFFBC02D'},
    {'name': 'Moderate', 'range': '25–50% loss', 'color': '0xFFF57C00'},
    {'name': 'Severe', 'range': '50–75% loss', 'color': '0xFFD32F2F'},
    {'name': 'Total Loss', 'range': '> 75% loss', 'color': '0xFFC2185B'},
  ];

  final List<String> _selectedImages = [];

  @override
  void initState() {
    super.initState();
    _damagedAreaController.addListener(_calculateMetrics);
    _expectedYieldController.addListener(_calculateMetrics);
  }

  @override
  void dispose() {
    _damagedAreaController.dispose();
    _expectedYieldController.dispose();
    _remarksController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  void _calculateMetrics() {
    final areaVal = double.tryParse(_damagedAreaController.text) ?? 0.0;
    final yieldVal = double.tryParse(_expectedYieldController.text) ?? 0.0;

    // Assuming total field size of 3.0 Ac for calculation demonstration
    double totalFieldSize = 3.0;
    if (_selectedField != null) {
      if (_selectedField!.contains('2.5')) totalFieldSize = 2.5;
      if (_selectedField!.contains('2.0')) totalFieldSize = 2.0;
      if (_selectedField!.contains('4.0')) totalFieldSize = 4.0;
    }

    setState(() {
      _calculatedPercent = areaVal > 0 && totalFieldSize > 0
          ? (areaVal / totalFieldSize * 100).clamp(0, 100)
          : 0.0;
      _calculatedLoss = areaVal * yieldVal;
    });
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF881B1B),
              onPrimary: Colors.white,
              onSurface: AppConstants.textDarkNavy,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: AppConstants.primaryGreenDark,
                ),
                title: const Text('Upload from Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final List<XFile> images = await picker.pickMultiImage(
                    imageQuality: 85,
                  );
                  if (images.isNotEmpty) {
                    setState(() {
                      _selectedImages.addAll(images.map((e) => e.path));
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt,
                  color: AppConstants.primaryGreenDark,
                ),
                title: const Text('Capture from Camera'),
                onTap: () async {
                  Navigator.pop(context);
                  final hasPermission = await PermissionHelper.requestCameraPermission();
                  final isPermanentlyDenied = await PermissionHelper.isCameraPermissionPermanentlyDenied();
                  if (!context.mounted) return;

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

                  final XFile? image = await picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 85,
                    maxWidth: 1080,
                    maxHeight: 1080,
                  );
                  if (image != null) {
                    setState(() {
                      _selectedImages.add(image.path);
                    });
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isTablet = size.width > 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppConstants.primaryGreenDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Report Crop Damage',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Select field below',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? size.width * 0.15 : 16.0,
            vertical: 20.0,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SECTION: Field Dropdown
                _buildSectionHeader(Icons.grid_view_rounded, 'FIELD'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedField,
                  hint: const Text('Select mapped field...'),
                  decoration: _getInputDecoration(),
                  items: _fields.map((field) {
                    return DropdownMenuItem(value: field, child: Text(field));
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedField = val;
                    });
                    _calculateMetrics();
                  },
                ),
                const SizedBox(height: 20),

                // SECTION: Date of Damage
                _buildSectionHeader(
                  Icons.calendar_today_rounded,
                  'DATE OF DAMAGE',
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _pickDate(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: Colors.grey.shade200,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedDate == null
                              ? 'dd-mm-yyyy'
                              : '${_selectedDate!.day.toString().padLeft(2, '0')}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.year}',
                          style: TextStyle(
                            color: _selectedDate == null
                                ? Colors.grey.shade400
                                : AppConstants.textDarkNavy,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Icon(
                          Icons.calendar_month_rounded,
                          color: Colors.grey.shade600,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // SECTION: Damage Category
                _buildSectionHeader(
                  Icons.warning_amber_rounded,
                  'DAMAGE CATEGORY',
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: _categories.map((cat) {
                    final isSelected = _selectedCategories.contains(
                      cat['name'],
                    );
                    final color = cat['color'] as Color;
                    return ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            cat['icon'] as IconData,
                            size: 14,
                            color: isSelected ? Colors.white : color,
                          ),
                          const SizedBox(width: 6),
                          Text(cat['name']),
                        ],
                      ),
                      selected: isSelected,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : AppConstants.textDarkNavy,
                      ),
                      selectedColor: color,
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected
                              ? Colors.transparent
                              : Colors.grey.shade200,
                          width: 1.2,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _selectedCategories.add(cat['name']);
                          } else {
                            _selectedCategories.remove(cat['name']);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                if (_selectedCategories.contains('Other')) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'SPECIFY OTHER DAMAGE TYPE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textMutedGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _customCategoryController,
                    decoration: _getInputDecoration(
                      hint: 'Enter  Damage Reason',
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            _customCategoryController.clear();
                            _selectedCategories.remove('Other');
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (_selectedCategories.contains('Other') &&
                          (value == null || value.trim().isEmpty)) {
                        return 'Please enter the custom damage type';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 20),

                // SECTION: Area Affected
                _buildSectionHeader(Icons.straighten_rounded, 'AREA AFFECTED'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade200, width: 1.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Damaged Area (Acres)',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.textMutedGrey,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _damagedAreaController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: _getInputDecoration(
                                    hint: 'e.g. 1.5',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '% of Total Field',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.textMutedGrey,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFEBEE),
                                    border: Border.all(
                                      color: const Color(0xFFFFCDD2),
                                      width: 1.2,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _calculatedPercent > 0
                                        ? '${_calculatedPercent.toStringAsFixed(0)}%'
                                        : '-',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFFC62828),
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Damage extent',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppConstants.textMutedGrey,
                            ),
                          ),
                          Text(
                            _calculatedPercent > 0
                                ? '${_calculatedPercent.toStringAsFixed(1)}%'
                                : '-',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppConstants.textDarkNavy,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _calculatedPercent / 100.0,
                          minHeight: 6,
                          backgroundColor: Colors.grey.shade100,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFC62828),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // SECTION: Severity / Crop Loss Selection
                _buildSectionHeader(
                  Icons.local_fire_department_rounded,
                  'SEVERITY / CROP LOSS',
                ),
                const SizedBox(height: 10),
                isTablet
                    ? Row(
                        children: _severities
                            .map(
                              (sev) => Expanded(child: _buildSeverityCard(sev)),
                            )
                            .toList(),
                      )
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              mainAxisExtent: 64,
                            ),
                        itemCount: _severities.length,
                        itemBuilder: (context, index) {
                          return _buildSeverityCard(_severities[index]);
                        },
                      ),
                const SizedBox(height: 20),

                // SECTION: Estimated Crop Loss
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade200, width: 1.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(
                            Icons.calculate_outlined,
                            color: Colors.grey,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Estimated Crop Loss',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: AppConstants.textDarkNavy,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Expected Yield (t/acre)',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.textMutedGrey,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _expectedYieldController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: _getInputDecoration(
                                    hint: 'e.g. 35',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Est. Loss (tonnes)',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.textMutedGrey,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFEBEE),
                                    border: Border.all(
                                      color: const Color(0xFFFFCDD2),
                                      width: 1.2,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _calculatedLoss > 0
                                        ? '${_calculatedLoss.toStringAsFixed(1)} t'
                                        : '-',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFFC62828),
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // SECTION: GPS boundary
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD),
                    border: Border.all(
                      color: const Color(0xFF90CAF9),
                      width: 1.2,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: Color(0xFF1565C0),
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF0D47A1),
                              height: 1.3,
                            ),
                            children: [
                              TextSpan(
                                text:
                                    'GPS boundary of damaged area will be recorded from your walk-around within the field. Tap ',
                              ),
                              TextSpan(
                                text: 'Capture Boundary',
                                style: TextStyle(fontWeight: FontWeight.w900),
                              ),
                              TextSpan(text: ' after selecting the field.'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1565C0),
                    side: const BorderSide(
                      color: Color(0xFF90CAF9),
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size.fromHeight(50),
                  ),
                  icon: const Icon(Icons.share_location_outlined),
                  label: const Text(
                    'Capture Damage Boundary (optional)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {},
                ),
                const SizedBox(height: 24),

                // SECTION: Satellite NDVI cross check
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade200, width: 1.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(
                            Icons.satellite_alt_outlined,
                            color: Colors.green,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Satellite NDVI Cross-check',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: AppConstants.textDarkNavy,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _buildNDVICard(
                              'Before · 27 Apr',
                              'NDVI 0.68',
                              'Healthy',
                              [Colors.green.shade600, Colors.green.shade400],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildNDVICard(
                              'After · 08 May',
                              'NDVI 0.31',
                              '▼ Drop confirmed',
                              [Colors.orange.shade700, Colors.orange.shade400],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: const [
                            Text(
                              'NDVI drop of',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFC62828),
                              ),
                            ),
                            SizedBox(width: 6),
                            Text(
                              '0.37',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFC62828),
                              ),
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'detected in this area — damage claim validated by satellite.',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFC62828),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // SECTION: Photos Uploader
                _buildSectionHeader(
                  Icons.camera_alt_outlined,
                  'DAMAGE PHOTOS (3–5 REQUIRED)',
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: _pickImage,
                  child: CustomPaint(
                    painter: DashedBorderPainter(
                      color: Colors.grey.shade300,
                      strokeWidth: 1.5,
                      borderRadius: 12.0,
                      gap: 5.0,
                      dashLength: 5.0,
                    ),
                    child: Container(
                      width: double.infinity,
                      height: 130,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.camera_alt,
                              color: Colors.grey.shade600,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Tap to add photos',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.textDarkNavy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'JPG/PNG Upto',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_selectedImages.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 90,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _selectedImages.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final path = _selectedImages[index];
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.file(File(path), fit: BoxFit.cover),
                            ),
                            Positioned(
                              top: -6,
                              right: -6,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedImages.removeAt(index);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.black,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                // SECTION: Remarks
                _buildSectionHeader(
                  Icons.chat_bubble_outline_rounded,
                  'REMARKS (optional)',
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _remarksController,
                  maxLines: 3,
                  decoration: _getInputDecoration(
                    hint: 'Additional observations about the damage...',
                  ),
                ),
                const SizedBox(height: 32),

                // Submit Button
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryGreenDark,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(54),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.send_rounded),
                  label: const Text(
                    'Submit Damage Report',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Damage report submitted successfully!',
                          ),
                        ),
                      );
                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppConstants.textDarkNavy),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: AppConstants.textDarkNavy,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSeverityCard(Map<String, String> sev) {
    final isSelected = _selectedSeverity == sev['name'];
    final color = Color(int.parse(sev['color']!));

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSeverity = sev['name']!;
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          border: Border.all(
            color: isSelected ? Colors.transparent : color.withOpacity(0.3),
            width: 1.2,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              sev['name']!,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: isSelected ? Colors.white : color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sev['range']!,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white70 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNDVICard(
    String dateLabel,
    String ndviValue,
    String statusText,
    List<Color> colors,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              dateLabel,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: AppConstants.textDarkNavy,
              ),
            ),
          ),
          Container(
            height: 58,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
            ),
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                ndviValue,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              statusText,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: statusText.startsWith('▼')
                    ? Colors.red.shade700
                    : Colors.green.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _getInputDecoration({String? hint, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13.5),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF881B1B), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
      ),
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double dashLength;
  final double borderRadius;

  DashedBorderPainter({
    this.color = Colors.grey,
    this.strokeWidth = 1.0,
    this.gap = 4.0,
    this.dashLength = 6.0,
    this.borderRadius = 12.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );

    final Path path = Path()..addRRect(rrect);
    final Path dashedPath = Path();

    double distance = 0.0;
    for (final PathMetric measurePath in path.computeMetrics()) {
      while (distance < measurePath.length) {
        dashedPath.addPath(
          measurePath.extractPath(distance, distance + dashLength),
          Offset.zero,
        );
        distance += dashLength + gap;
      }
      distance = 0.0;
    }

    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.gap != gap ||
        oldDelegate.dashLength != dashLength ||
        oldDelegate.borderRadius != borderRadius;
  }
}
