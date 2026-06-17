import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../core/app_colors.dart';
import '../core/permission_helper.dart';

class FollowUpScoutScreen extends StatefulWidget {
  final String farmerName;
  final String plotId;

  const FollowUpScoutScreen({
    super.key,
    required this.farmerName,
    required this.plotId,
  });

  @override
  State<FollowUpScoutScreen> createState() => _FollowUpScoutScreenState();
}

class _FollowUpScoutScreenState extends State<FollowUpScoutScreen> {
  bool? _recommendationAdopted;
  String _currentStatus = 'Moderate';
  String _cropStatus = 'Same';
  bool? _seekExpertHelp;
  final List<String> _selectedImages = [];

  // Track selection for visual feedback
  final List<String> _statusOptions = [
    'Low',
    'Moderate',
    'Severe',
    'V. Severe',
  ];
  final List<String> _cropOptions = ['Improved', 'Same', 'Still Worst'];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 700;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBF9),
      appBar: AppBar(
        backgroundColor: AppConstants
            .primaryGreenDark, // Dark blue header as shown in reference
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Follow-up Scout',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              '${widget.farmerName} · ${widget.plotId}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isTablet)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildPreviousScoutCard()),
                    const SizedBox(width: 16),
                    Expanded(child: _buildNDVIComparisonCard()),
                  ],
                )
              else ...[
                _buildPreviousScoutCard(),
                const SizedBox(height: 16),
                _buildNDVIComparisonCard(),
              ],
              const SizedBox(height: 20),

              // Section 2: Photo uploaders
              _buildPhotoUploadSection(isTablet),
              const SizedBox(height: 20),

              // Section 3: Interactive Survey Questions
              _buildSurveyQuestions(isTablet),
              const SizedBox(height: 24),

              // Section 4: Action buttons
              ElevatedButton.icon(
                icon: const Icon(Icons.send_rounded),
                label: const Text('Submit Follow-up Report'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                onPressed: _submitReport,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppConstants.textDarkNavy,
                  side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviousScoutCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.history_toggle_off,
                color: Colors.blueAccent,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'PREVIOUS SCOUT — 25 APR 2026',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppConstants.textDarkNavy,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _buildScoutInfoBlock('Category', 'Pest')),
              const SizedBox(width: 12),
              Expanded(
                child: _buildScoutInfoBlock('Sub Category', 'Woolly Aphid'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildScoutInfoBlock(
                  'Intensity',
                  'Severe',
                  isAlert: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildScoutInfoBlock('Recommendation', 'Given \u2713'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildScoutInfoBlock(
            'Remarks',
            'Spray recommended. Left side severely affected.',
            isFullWidth: true,
          ),
        ],
      ),
    );
  }

  Widget _buildScoutInfoBlock(
    String title,
    String value, {
    bool isAlert = false,
    bool isFullWidth = false,
  }) {
    return Container(
      width: isFullWidth ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: AppConstants.textMutedGrey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isAlert
                  ? const Color(0xFFD84315)
                  : AppConstants.textDarkNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNDVIComparisonCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.satellite_alt_outlined,
                color: Colors.blueAccent,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'SATELLITE NDVI COMPARISON',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppConstants.textDarkNavy,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildNDVIPictureCard(
                  '27 Apr 2026',
                  'NDVI 0.45',
                  'Cloud: 8%',
                  [Colors.orange, Colors.yellow, Colors.green],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildNDVIPictureCard(
                  '08 May 2026 — Now',
                  'NDVI 0.51',
                  'Cloud: 6%',
                  [Colors.orange, Colors.green],
                  hasBorder: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF81C784), width: 1.2),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'NDVI Change',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                Text(
                  '\u25B2 +0.06 Improving',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNDVIPictureCard(
    String date,
    String ndvi,
    String cloud,
    List<Color> gradient, {
    bool hasBorder = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasBorder ? const Color(0xFF1565C0) : Colors.grey.shade200,
          width: hasBorder ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              date,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppConstants.textDarkNavy,
              ),
            ),
          ),
          Container(
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradient,
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
            ),
            padding: const EdgeInsets.all(8),
            alignment: Alignment.bottomLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                ndvi,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              cloud,
              style: const TextStyle(
                fontSize: 10,
                color: AppConstants.textMutedGrey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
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

  Widget _buildPhotoUploadSection(bool isTablet) {
    return Container(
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
              const Icon(
                Icons.camera_alt_outlined,
                color: AppConstants.textDarkNavy,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Current Field Photos(Minimum 3 photos required)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textDarkNavy,
                ),
              ),
            ],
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
                              color: Colors.black.withValues(alpha: 0.08),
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
        ],
      ),
    );
  }

  Widget _buildSurveyQuestions(bool isTablet) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recommendation Adopted
          _buildQuestionTitle(
            Icons.done_all,
            'RECOMMENDATION ADOPTED BY FARMER?',
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildChoiceBtn(
                  'Yes',
                  Icons.thumb_up_alt_outlined,
                  _recommendationAdopted == true,
                  () => setState(() => _recommendationAdopted = true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildChoiceBtn(
                  'No',
                  Icons.thumb_down_alt_outlined,
                  _recommendationAdopted == false,
                  () => setState(() => _recommendationAdopted = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Current Status of Problem
          _buildQuestionTitle(
            Icons.coronavirus_outlined,
            'CURRENT STATUS OF PROBLEM',
          ),
          const SizedBox(height: 10),
          _buildSegmentedSelector(
            _statusOptions,
            _currentStatus,
            (val) => setState(() => _currentStatus = val),
          ),
          const SizedBox(height: 20),

          // Current Crop Status
          _buildQuestionTitle(Icons.eco_outlined, 'CURRENT CROP STATUS'),
          const SizedBox(height: 10),
          _buildSegmentedSelector(
            _cropOptions,
            _cropStatus,
            (val) => setState(() => _cropStatus = val),
          ),
          const SizedBox(height: 20),

          // Seek Help
          _buildQuestionTitle(
            Icons.contact_support_outlined,
            'SEEK HELP FROM EXPERT?',
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildChoiceBtn(
                  'Yes',
                  Icons.person_search_outlined,
                  _seekExpertHelp == true,
                  () => setState(() => _seekExpertHelp = true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildChoiceBtn(
                  'No',
                  Icons.person_off_outlined,
                  _seekExpertHelp == false,
                  () => setState(() => _seekExpertHelp = false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionTitle(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppConstants.textDarkNavy),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
            color: AppConstants.textDarkNavy,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildChoiceBtn(
    String label,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return OutlinedButton.icon(
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: isSelected ? Colors.white : AppConstants.textDarkNavy,
        backgroundColor: isSelected
            ? const Color(0xFF1565C0)
            : const Color(0xFFF5F5F5),
        side: BorderSide(
          color: isSelected ? Colors.transparent : Colors.grey.shade300,
          width: 1.2,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      onPressed: onTap,
    );
  }

  Widget _buildSegmentedSelector(
    List<String> options,
    String currentSelection,
    Function(String) onSelect,
  ) {
    return Row(
      children: options.map((opt) {
        final isSelected = opt == currentSelection;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: isSelected
                    ? Colors.white
                    : AppConstants.textDarkNavy,
                backgroundColor: isSelected
                    ? const Color(0xFF1565C0)
                    : const Color(0xFFF5F5F5),
                side: BorderSide(
                  color: isSelected ? Colors.transparent : Colors.grey.shade300,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 4,
                ),
              ),
              onPressed: () => onSelect(opt),
              child: Text(
                opt,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _submitReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Scouting Follow-up report submitted and synced successfully!',
              ),
            ),
          ],
        ),
        backgroundColor: AppConstants.primaryGreenDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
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
