import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'follow_up_scout_screen.dart';

class CropScoutAlertsScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const CropScoutAlertsScreen({super.key, this.onBack});

  @override
  State<CropScoutAlertsScreen> createState() => _CropScoutAlertsScreenState();
}

class _CropScoutAlertsScreenState extends State<CropScoutAlertsScreen> {
  DateTime _selectedDate = DateTime(2026, 5, 10);

  // Sample static data representing the Crop Scout alerts shown in reference flow
  final List<Map<String, dynamic>> _alerts = [
    {
      'farmer': 'Annamalai S',
      'plotId': 'RSCL-TRY-0071',
      'village': 'Kolianur',
      'area': '2.0 Ac',
      'status': 'Overdue',
      'statusColor': const Color(0xFFD84315),
      'statusBg': const Color(0xFFFBE9E7),
      'followUpText': 'Follow-up due was 10 May 2026 - 0d overdue',
      'followUpBg': const Color(0xFFFFF3E0),
      'followUpTextColor': const Color(0xFFE65100),
      'ndvi': '0.51',
      'issueType': 'Pest',
      'severity': 'Severe',
      'severityColor': const Color(0xFFD84315),
    },
    {
      'farmer': 'Ramu S',
      'plotId': 'RSCL-TRY-0127',
      'village': 'Thulasipatti',
      'area': '1.9 Ac',
      'status': 'Scouted',
      'statusColor': const Color(0xFFF57F17),
      'statusBg': const Color(0xFFFFFDE7),
      'followUpText': 'Follow-up due 17 May 2026 - 7d left',
      'followUpBg': const Color(0xFFE8F5E9),
      'followUpTextColor': const Color(0xFF2E7D32),
      'ndvi': '0.38',
      'issueType': 'Disease',
      'severity': 'Moderate',
      'severityColor': const Color(0xFFF57F17),
    },
    {
      'farmer': 'Muthu P',
      'plotId': 'RSCL-TRY-0145',
      'village': 'Kolianur',
      'area': '3.0 Ac',
      'status': 'Scouted',
      'statusColor': const Color(0xFFF57F17),
      'statusBg': const Color(0xFFFFFDE7),
      'followUpText': 'Follow-up due 21 May 2026 - 11d left',
      'followUpBg': const Color(0xFFE8F5E9),
      'followUpTextColor': const Color(0xFF2E7D32),
      'ndvi': '0.42',
      'issueType': 'Nutrition',
      'severity': 'Low',
      'severityColor': const Color(0xFF558B2F),
    },
    {
      'farmer': 'Arjunan D',
      'plotId': 'RSCL-TRY-0172',
      'village': 'Kolianur',
      'area': '2.6 Ac',
      'status': 'Unattended',
      'statusColor': const Color(0xFFE65100),
      'statusBg': const Color(0xFFFFF3E0),
      'followUpText': 'No scout planned — field needs attention',
      'followUpBg': const Color(0xFFECEFF1),
      'followUpTextColor': const Color(0xFF37474F),
      'ndvi': '0.44',
      'issueType': null,
      'severity': null,
      'severityColor': null,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 700;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBF9),
      appBar: AppBar(
        backgroundColor: AppConstants.primaryGreenDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            if (widget.onBack != null) {
              widget.onBack!();
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Crop Scout Alerts',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              'Need Attention fields · Trichy Division',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        // actions: [
        //   IconButton(
        //     icon: const Icon(Icons.map_outlined, color: Colors.white),
        //     onPressed: () {},
        //   ),
        // ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Responsive layout switcher for Calendar & Summary Counters
              if (isTablet)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: _buildCalendarCard()),
                    const SizedBox(width: 16),
                    Expanded(flex: 4, child: _buildSummaryCounters()),
                  ],
                )
              else ...[
                _buildCalendarCard(),
                const SizedBox(height: 16),
                _buildSummaryCounters(),
              ],
              const SizedBox(height: 20),

              // Title Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.orange,
                        size: 20,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'PENDING SCOUTS',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AppConstants.textDarkNavy,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'All - ${_alerts.length} fields',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textMutedGrey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // List of Alerts (uses responsive grid on tablets, list on phone)
              isTablet ? _buildAlertsGrid() : _buildAlertsList(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarCard() {
    // Generate dates around May 10, 2026
    final baseDate = DateTime(2026, 5, 10);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Scout Calendar - May 2026',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppConstants.textDarkNavy,
                ),
              ),
              Text(
                '15-day window',
                style: TextStyle(
                  fontSize: 12,
                  color: AppConstants.textMutedGrey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Horizontal date scroll
          SizedBox(
            height: 72,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 15,
              itemBuilder: (context, index) {
                final date = baseDate.add(Duration(days: index - 2));
                final isSelected =
                    date.day == _selectedDate.day &&
                    date.month == _selectedDate.month;
                final dayName = _getDayName(date.weekday);

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDate = date;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    width: 52,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF795548) // Elegant brown active day
                          : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dayName,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white70
                                : Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : AppConstants.textDarkNavy,
                          ),
                        ),
                        if (date.day == 10)
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: Colors.orange,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _buildLegendIndicator(Colors.orange, 'Due'),
                  const SizedBox(width: 12),
                  _buildLegendIndicator(Colors.green, 'Scheduled'),
                ],
              ),
              const Text(
                'Tap date to plan',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textMutedGrey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendIndicator(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppConstants.textDarkNavy,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCounters() {
    final counters = [
      {
        'label': 'Unattended',
        'count': '1',
        'color': Colors.orange,
        'bg': const Color(0xFFFFF3E0),
      },
      {
        'label': 'Scheduled',
        'count': '0',
        'color': Colors.blue,
        'bg': const Color(0xFFE3F2FD),
      },
      {
        'label': 'Scouted',
        'count': '2',
        'color': Colors.amber.shade800,
        'bg': const Color(0xFFFFFDE7),
      },
      {
        'label': 'Overdue',
        'count': '1',
        'color': Colors.red,
        'bg': const Color(0xFFFBE9E7),
      },
      {
        'label': 'Closed',
        'count': '0',
        'color': Colors.green,
        'bg': const Color(0xFFE8F5E9),
      },
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: counters.map((c) {
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              color: c['bg'] as Color,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: (c['color'] as Color).withValues(alpha: 0.3),
                width: 1.2,
              ),
            ),
            child: Column(
              children: [
                Text(
                  c['count'] as String,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: c['color'] as Color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  c['label'] as String,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: (c['color'] as Color).withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAlertsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _alerts.length,
      itemBuilder: (context, index) {
        return _buildAlertCard(_alerts[index], false);
      },
    );
  }

  Widget _buildAlertsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _alerts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.35,
      ),
      itemBuilder: (context, index) {
        return _buildAlertCard(_alerts[index], true);
      },
    );
  }

  Widget _buildAlertCard(Map<String, dynamic> alert, bool isGrid) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Name and Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert['farmer'] as String,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textDarkNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${alert['plotId']} - ${alert['village']} - ${alert['area']}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.textMutedGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: alert['statusBg'] as Color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  alert['status'] as String,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: alert['statusColor'] as Color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 2: Follow up banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            width: double.infinity,
            decoration: BoxDecoration(
              color: alert['followUpBg'] as Color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              alert['followUpText'] as String,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: alert['followUpTextColor'] as Color,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Row 3: Metrics details
          Row(
            children: [
              _buildMetricChip(Icons.trending_up, 'NDVI ${alert['ndvi']}'),
              const SizedBox(width: 8),
              if (alert['issueType'] != null)
                _buildMetricChip(
                  Icons.bug_report_outlined,
                  '${alert['issueType']} - ${alert['severity']}',
                  chipColor: alert['severityColor'] as Color?,
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Row 4: Buttons Actions
          Row(
            children: [
              Expanded(child: _buildActionBtn(alert)),
              const SizedBox(width: 10),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppConstants.primaryGreenDark.withValues(
                      alpha: 0.25,
                    ),
                  ),
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.map_outlined,
                    color: AppConstants.primaryGreenDark,
                    size: 20,
                  ),
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricChip(IconData icon, String text, {Color? chipColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: chipColor ?? AppConstants.primaryGreenDark,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: chipColor ?? AppConstants.textDarkNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn(Map<String, dynamic> alert) {
    if (alert['status'] == 'Overdue') {
      return ElevatedButton.icon(
        icon: const Icon(Icons.sync_problem, size: 16),
        label: const Text('Follow-up Now'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0D5E76),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () {},
      );
    } else if (alert['status'] == 'Unattended') {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.calendar_month, size: 16),
              label: const Text('Schedule'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppConstants.primaryGreenDark,
                side: const BorderSide(color: AppConstants.primaryGreenDark),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {},
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.eco, size: 16),
              label: const Text('Scout Now'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF795548),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {},
            ),
          ),
        ],
      );
    } else {
      return ElevatedButton.icon(
        icon: const Icon(Icons.rotate_right_sharp, size: 16),
        label: const Text('Follow-up Scout'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.primaryGreenDark,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FollowUpScoutScreen(
                farmerName: alert['farmer'] as String,
                plotId: alert['plotId'] as String,
              ),
            ),
          );
        },
      );
    }
  }

  String _getDayName(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
        return 'Sun';
      default:
        return '';
    }
  }
}
