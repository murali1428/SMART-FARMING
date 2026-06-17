import 'package:farmer_signal/Home%20Section/Crop%20Damage%20Report%20Screens/report_crop_damage.dart';
import 'package:farmer_signal/core/app_colors.dart';
import 'package:flutter/material.dart';

class CropDamageReport extends StatefulWidget {
  const CropDamageReport({super.key});

  @override
  State<CropDamageReport> createState() => _CropDamageReportState();
}

class _CropDamageReportState extends State<CropDamageReport> {
  String _selectedFilter = 'All';
  String _searchQuery = '';

  // Mock data for crop damage reports mimicking the project's styling and structure
  final List<Map<String, dynamic>> _reports = [
    {
      'farmerName': 'Ramu S',
      'id': 'RSCL-TRY-0127',
      'village': 'Thulasipatti',
      'totalArea': 1.9,
      'damagedArea': 1.2,
      'damagedPercent': 63,
      'estLoss': 31.5,
      'damageType': 'Pest Attack',
      'severity': 'Severe',
      'date': '20 Apr 2026',
      'photosCount': 3,
      'gpsPoints': 5,
      'status': 'Verified',
      'isNDVIValidated': true,
    },
    {
      'farmerName': 'Annamalai S',
      'id': 'RSCL-TRY-0071',
      'village': 'Kolianur',
      'totalArea': 2.0,
      'damagedArea': 0.8,
      'damagedPercent': 40,
      'estLoss': 14.0,
      'damageType': 'Waterlogging',
      'severity': 'Moderate',
      'date': '02 May 2026',
      'photosCount': 3,
      'gpsPoints': 4,
      'status': 'Reported',
      'isNDVIValidated': true,
    },
    {
      'farmerName': 'Karthik R',
      'id': 'RSCL-TRY-0095',
      'village': 'Valadi',
      'totalArea': 3.5,
      'damagedArea': 2.5,
      'damagedPercent': 71,
      'estLoss': 58.0,
      'damageType': 'Drought',
      'severity': 'Severe',
      'date': '15 May 2026',
      'photosCount': 5,
      'gpsPoints': 6,
      'status': 'Submitted',
      'isNDVIValidated': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isTablet = size.width > 600;

    // Filter and search reports
    final filteredReports = _reports.where((report) {
      final matchesFilter =
          _selectedFilter == 'All' || report['status'] == _selectedFilter;
      final matchesSearch =
          report['farmerName'].toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          report['village'].toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          report['id'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          report['damageType'].toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );
      return matchesFilter && matchesSearch;
    }).toList();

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
              'Crop Damage Assessment',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Drought · Pest · Flood · Disease · Other',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.18),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: Colors.white38),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              icon: const Icon(
                Icons.add_rounded,
                size: 18,
                color: Colors.white,
              ),
              label: const Text(
                'New',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CropReportCropDamage(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Stat Cards Section
          _buildStatsRow(isTablet),

          // Filters & Search Bar Section
          _buildFiltersAndSearch(),

          // Reports List
          Expanded(
            child: filteredReports.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.assignment_late_outlined,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No reports found',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : isTablet
                ? GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          mainAxisExtent: 220,
                        ),
                    itemCount: filteredReports.length,
                    itemBuilder: (context, index) {
                      return _buildReportCard(filteredReports[index]);
                    },
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: filteredReports.length,
                    itemBuilder: (context, index) {
                      return _buildReportCard(filteredReports[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(bool isTablet) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double cardWidth = (constraints.maxWidth - (3 * 8)) / 4;
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatCard(
                '2',
                'Reports',
                const Color(0xFFFFEBEE),
                const Color(0xFFD32F2F),
                cardWidth,
              ),
              _buildStatCard(
                '2.0 Ac',
                'Area Damaged',
                const Color(0xFFFFF3E0),
                const Color(0xFFF57C00),
                cardWidth,
              ),
              _buildStatCard(
                '45.5 t',
                'Est. Loss',
                const Color(0xFFE8F5E9),
                const Color(0xFF2E7D32),
                cardWidth,
              ),
              _buildStatCard(
                '1',
                'Pending',
                const Color(0xFFECEFF1),
                const Color(0xFF455A64),
                cardWidth,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
    String count,
    String label,
    Color bgColor,
    Color textColor,
    double width,
  ) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor.withOpacity(0.12), width: 1.2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: textColor.withOpacity(0.8),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersAndSearch() {
    final filters = ['All', 'Reported', 'Verified', 'Submitted'];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        children: [
          // Filter Chips Row
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = filters[index];
                final isSelected = _selectedFilter == filter;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF881B1B)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : Colors.grey.shade300,
                        width: 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      filter == 'All' ? 'All Reports' : filter,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : AppConstants.textDarkNavy,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Search Field
          TextField(
            onChanged: (val) {
              setState(() {
                _searchQuery = val;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search farmer, village, plot...',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13.5),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: Colors.grey.shade400,
                size: 20,
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF881B1B),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(Map<String, dynamic> report) {
    // Elegant dynamic color mapping based on status
    Color statusBgColor = const Color(0xFFFFF3E0);
    Color statusTextColor = const Color(0xFFE65100);
    IconData statusIcon = Icons.flag_rounded;

    if (report['status'] == 'Verified') {
      statusBgColor = const Color(0xFFE8F5E9);
      statusTextColor = const Color(0xFF2E7D32);
      statusIcon = Icons.check_circle_rounded;
    } else if (report['status'] == 'Submitted') {
      statusBgColor = const Color(0xFFE3F2FD);
      statusTextColor = const Color(0xFF1565C0);
      statusIcon = Icons.send_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Farmer Name and Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report['farmerName'],
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppConstants.textDarkNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${report['id']} · ${report['village']} · ${report['totalArea']} Ac total',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 13, color: statusTextColor),
                    const SizedBox(width: 4),
                    Text(
                      report['status'],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Chips Row
          Row(
            children: [
              _buildCategoryChip(
                report['damageType'],
                const Color(0xFFFFEBEE),
                const Color(0xFFC62828),
              ),
              const SizedBox(width: 6),
              _buildCategoryChip(
                report['severity'],
                const Color(0xFFFFF3E0),
                const Color(0xFFEF6C00),
              ),
              if (report['isNDVIValidated']) ...[
                const SizedBox(width: 6),
                _buildCategoryChip(
                  'NDVI Validated',
                  const Color(0xFFE8F5E9),
                  const Color(0xFF2E7D32),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),

          // Damage Metrics & Progress bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Damaged area',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textMutedGrey,
                ),
              ),
              Text(
                '${report['damagedArea']} Ac (${report['damagedPercent']}%) · Est. loss: ${report['estLoss']} t',
                style: const TextStyle(
                  fontSize: 12,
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
              value: report['damagedPercent'] / 100.0,
              minHeight: 6,
              backgroundColor: Colors.grey.shade100,
              valueColor: AlwaysStoppedAnimation<Color>(
                report['severity'] == 'Severe'
                    ? const Color(0xFFC62828)
                    : const Color(0xFFEF6C00),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Divider
          Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
          const SizedBox(height: 10),

          // Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 13,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Damage: ${report['date']}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(
                    Icons.photo_library_outlined,
                    size: 13,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${report['photosCount']} photos',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    Icons.pin_drop_outlined,
                    size: 13,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${report['gpsPoints']} GPS pts',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }
}
