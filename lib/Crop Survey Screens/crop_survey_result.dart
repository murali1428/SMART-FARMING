import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../core/permission_helper.dart';
import '../core/app_colors.dart';

class CropSurveyResult extends StatefulWidget {
  final Map<String, dynamic>? fieldData;
  final Map<String, dynamic>? stageData;

  const CropSurveyResult({
    super.key,
    this.fieldData,
    this.stageData,
  });

  @override
  State<CropSurveyResult> createState() => _CropSurveyResultState();
}

class _CropSurveyResultState extends State<CropSurveyResult> {
  final _formKey = GlobalKey<FormState>();

  // Questions Selected values
  String _weedInfestation = 'Clean';
  String _tilleringVigour = 'Good';
  String _pestIncidence = 'Nil';
  String _diseaseIncidence = 'Nil';
  String _irrigationStatus = 'Adequate';
  String _nutritionStatus = 'Good';

  final List<String> _selectedImages = [];
  final TextEditingController _remarksController = TextEditingController();

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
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

    final farmerName = widget.fieldData?['farmerName'] ?? 'Kannan T';
    final id = widget.fieldData?['id'] ?? 'RSCL-TRY-0102';
    final village = widget.fieldData?['village'] ?? 'Pudur';
    final variety = widget.fieldData?['variety'] ?? 'Co 86032';
    final age = widget.fieldData?['age'] ?? 112;
    final stageName = widget.stageData?['name'] ?? 'Early Tillering Stage';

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
          children: [
            const Text(
              'Crop Survey',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 2),
            Text(
              '$stageName · $id',
              style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? size.width * 0.12 : 16.0,
            vertical: 20.0,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Profile Info Card
                _buildProfileCard(farmerName, id, village, variety, age, stageName),
                const SizedBox(height: 20),

                // SECTION: Survey Questions
                _buildSurveyQuestion(
                  icon: Icons.grass_outlined,
                  title: 'Weed Infestation',
                  options: ['Clean', 'Moderate', 'Heavy'],
                  selectedValue: _weedInfestation,
                  onChanged: (val) => setState(() => _weedInfestation = val),
                ),
                _buildSurveyQuestion(
                  icon: Icons.waves_outlined,
                  title: 'Tillering Vigour',
                  options: ['Good', 'Fair', 'Poor'],
                  selectedValue: _tilleringVigour,
                  onChanged: (val) => setState(() => _tilleringVigour = val),
                ),
                _buildSurveyQuestion(
                  icon: Icons.bug_report_outlined,
                  title: 'Pest Incidence',
                  options: ['Nil', 'Low', 'High'],
                  selectedValue: _pestIncidence,
                  onChanged: (val) => setState(() => _pestIncidence = val),
                ),
                _buildSurveyQuestion(
                  icon: Icons.coronavirus_outlined,
                  title: 'Disease Incidence',
                  options: ['Nil', 'Low', 'High'],
                  selectedValue: _diseaseIncidence,
                  onChanged: (val) => setState(() => _diseaseIncidence = val),
                ),
                _buildSurveyQuestion(
                  icon: Icons.water_drop_outlined,
                  title: 'Irrigation Status',
                  options: ['Adequate', 'Deficit', 'Excess'],
                  selectedValue: _irrigationStatus,
                  onChanged: (val) => setState(() => _irrigationStatus = val),
                ),
                _buildSurveyQuestion(
                  icon: Icons.eco_outlined,
                  title: 'Nutrition Status',
                  options: ['Good', 'Mild Deficiency', 'Severe Deficiency'],
                  selectedValue: _nutritionStatus,
                  onChanged: (val) => setState(() => _nutritionStatus = val),
                ),

                const SizedBox(height: 10),

                // SECTION: Photos Uploader
                _buildSectionHeader(Icons.camera_alt_outlined, 'FIELD PHOTOS (3 REQUIRED)'),
                const SizedBox(height: 12),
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
                      height: 120,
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
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tap to add field photos',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.textDarkNavy,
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
                      separatorBuilder: (context, index) => const SizedBox(width: 12),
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
                _buildSectionHeader(Icons.chat_bubble_outline_rounded, 'REMARKS (optional)'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _remarksController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Additional field observations...',
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13.5),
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
                      borderSide: const BorderSide(color: AppConstants.primaryGreenDark, width: 1.5),
                    ),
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Submit Survey', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  onPressed: () {
                    if (_selectedImages.length < 3) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('At least 3 field photos are required!'),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Survey submitted successfully!'),
                        backgroundColor: AppConstants.primaryGreenDark,
                      ),
                    );
                    Navigator.pop(context, true); // Return success state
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

  Widget _buildProfileCard(String farmerName, String id, String village, String variety, int age, String stageName) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 8,
            offset: const Offset(0, 3),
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
                      farmerName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppConstants.textDarkNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$id · Manachanallur',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  stageName.replaceAll(' Stage', ''),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1565C0),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey.shade100),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildMetricItem('Village', village)),
              Expanded(child: _buildMetricItem('Variety', variety)),
              Expanded(child: _buildMetricItem('Area', '3.5 Ac')),
              Expanded(child: _buildMetricItem('Crop Age', '$age days', isHighlighted: true)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(String title, String value, {bool isHighlighted = false}) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: AppConstants.textMutedGrey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            color: isHighlighted ? AppConstants.primaryGreenDark : AppConstants.textDarkNavy,
          ),
        ),
      ],
    );
  }

  Widget _buildSurveyQuestion({
    required IconData icon,
    required String title,
    required List<String> options,
    required String selectedValue,
    required Function(String) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppConstants.textDarkNavy),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppConstants.textDarkNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: options.map((opt) {
              final isSelected = opt == selectedValue;

              Color selectedBg = const Color(0xFFE8F5E9);
              Color selectedText = const Color(0xFF2E7D32);
              Color borderCol = Colors.green.shade200;

              if (opt == 'Moderate' || opt == 'Fair' || opt == 'Low' || opt == 'Deficit' || opt == 'Mild Deficiency') {
                selectedBg = const Color(0xFFFFF3E0);
                selectedText = const Color(0xFFE65100);
                borderCol = Colors.orange.shade200;
              } else if (opt == 'Heavy' || opt == 'Poor' || opt == 'High' || opt == 'Excess' || opt == 'Severe Deficiency') {
                selectedBg = const Color(0xFFFFEBEE);
                selectedText = const Color(0xFFC62828);
                borderCol = Colors.red.shade200;
              }

              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isSelected ? selectedText : AppConstants.textDarkNavy,
                      backgroundColor: isSelected ? selectedBg : const Color(0xFFF8FAFC),
                      side: BorderSide(
                        color: isSelected ? borderCol : Colors.grey.shade200,
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => onChanged(opt),
                    child: Text(
                      opt,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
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
