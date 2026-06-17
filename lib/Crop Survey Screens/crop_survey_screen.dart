import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'crop_survey_result.dart';

class CropSurveyScreen extends StatefulWidget {
  const CropSurveyScreen({super.key});

  @override
  State<CropSurveyScreen> createState() => _CropSurveyScreenState();
}

class _CropSurveyScreenState extends State<CropSurveyScreen> {
  // Calendar days mock data
  final List<Map<String, dynamic>> _calendarDays = [
    {'day': 'Sat', 'date': '10', 'status': 'due', 'isSelected': true},
    {'day': 'Sun', 'date': '11', 'status': 'scheduled', 'isSelected': false},
    {'day': 'Mon', 'date': '12', 'status': 'scheduled', 'isSelected': false},
    {'day': 'Tue', 'date': '13', 'status': 'overdue', 'isSelected': false},
    {'day': 'Wed', 'date': '14', 'status': 'due', 'isSelected': false},
    {'day': 'Thu', 'date': '15', 'status': 'scheduled', 'isSelected': false},
    {'day': 'Fri', 'date': '16', 'status': 'due', 'isSelected': false},
  ];

  // Survey fields mock data
  final List<Map<String, dynamic>> _surveyFields = [
    {
      'farmerName': 'Annamalai S',
      'id': 'RSCL-TRY-0071',
      'village': 'Kolianur',
      'variety': 'CoC 671',
      'plantedDate': '10 Mar 2026',
      'age': 61,
      'stages': [
        {
          'name': 'Germination Stage',
          'window': 'Day 20-40',
          'isCompleted': false,
          'scheduledDate': null,
        },
        {
          'name': 'Early Tillering Stage',
          'window': 'Day 50-70',
          'isCompleted': false,
          'scheduledDate': null,
        },
      ],
    },
    {
      'farmerName': 'Palani M',
      'id': 'RSCL-TRY-0114',
      'village': 'Kolianur',
      'variety': 'Co 0238',
      'plantedDate': '10 Jan 2026',
      'age': 120,
      'stages': [
        {
          'name': 'Early Tillering Stage',
          'window': 'Day 50-70',
          'isCompleted': false,
          'scheduledDate': null,
        },
        {
          'name': 'Tillering Stage',
          'window': 'Day 90-110',
          'isCompleted': false,
          'scheduledDate': null,
        },
      ],
    },
  ];

  Future<void> _scheduleStage(Map<String, dynamic> stage) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppConstants.primaryGreenDark,
              onPrimary: Colors.white,
              onSurface: AppConstants.textDarkNavy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final formattedDate =
          "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      setState(() {
        stage['scheduledDate'] = formattedDate;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${stage['name']} successfully scheduled for $formattedDate!',
          ),
          backgroundColor: AppConstants.primaryGreenDark,
        ),
      );
    }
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
              'Crop Survey',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Stage-based field monitoring',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? size.width * 0.1 : 16.0,
            vertical: 16.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Calendar Section Card
              _buildCalendarCard(),
              const SizedBox(height: 16),

              // Stats row
              _buildStatsRow(),
              const SizedBox(height: 20),

              // Title: SURVEY FIELDS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'SURVEY FIELDS',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: AppConstants.textDarkNavy,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    '11 fields',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textMutedGrey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // List of fields
              isTablet
                  ? GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            mainAxisExtent: 310,
                          ),
                      itemCount: _surveyFields.length,
                      itemBuilder: (context, index) {
                        return _buildFieldCard(_surveyFields[index]);
                      },
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _surveyFields.length,
                      itemBuilder: (context, index) {
                        return _buildFieldCard(_surveyFields[index]);
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarCard() {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Survey Calendar · May 2026',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: AppConstants.textDarkNavy,
                ),
              ),
              Text(
                'Based on planting dates',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textMutedGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Horizontal calendar list
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _calendarDays.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final dayData = _calendarDays[index];
                final isSelected = dayData['isSelected'];

                Color boxColor = const Color(0xFFF8FAFC);
                Color textColor = AppConstants.textDarkNavy;
                Color borderColor = Colors.grey.shade200;

                if (isSelected) {
                  boxColor = AppConstants.primaryGreenDark;
                  textColor = Colors.white;
                  borderColor = Colors.transparent;
                }

                return Container(
                  width: 48,
                  decoration: BoxDecoration(
                    color: boxColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor, width: 1.2),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        dayData['day'],
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white70
                              : AppConstants.textMutedGrey,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        dayData['date'],
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // Legend Indicators
          Row(
            children: [
              _buildLegendDot(Colors.blue, 'Due'),
              const SizedBox(width: 16),
              _buildLegendDot(Colors.green, 'Scheduled'),
              const SizedBox(width: 16),
              _buildLegendDot(Colors.orange, 'Overdue'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: AppConstants.textDarkNavy,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    final int scheduledCount = _surveyFields
        .expand((f) => f['stages'] as List<Map<String, dynamic>>)
        .where((s) => s['scheduledDate'] != null)
        .length;
    final int unattendedCount = 18 - scheduledCount;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - (3 * 8)) / 4;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStatCard(
              '$unattendedCount',
              'Unattended',
              const Color(0xFFEFEBE9),
              Colors.brown.shade800,
              cardWidth,
            ),
            _buildStatCard(
              '$scheduledCount',
              'Scheduled',
              const Color(0xFFE3F2FD),
              Colors.blue.shade800,
              cardWidth,
            ),
            _buildStatCard(
              '0',
              'Surveyed',
              const Color(0xFFE8F5E9),
              Colors.green.shade800,
              cardWidth,
            ),
            _buildStatCard(
              '0',
              'Overdue',
              const Color(0xFFFFEBEE),
              Colors.red.shade800,
              cardWidth,
            ),
          ],
        );
      },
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
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor.withOpacity(0.12), width: 1.2),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: textColor.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFieldCard(Map<String, dynamic> field) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
          // Header: Farmer Info
          Text(
            field['farmerName'],
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: AppConstants.textDarkNavy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${field['id']} · ${field['village']} · ${field['variety']}',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 12,
                color: Colors.grey.shade400,
              ),
              const SizedBox(width: 4),
              RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                  children: [
                    const TextSpan(text: 'Planted: '),
                    TextSpan(
                      text: '${field['plantedDate']} ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const TextSpan(text: '· Age: '),
                    TextSpan(
                      text: '${field['age']} days',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppConstants.primaryGreenDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Stages list
          ...(field['stages'] as List<Map<String, dynamic>>).map((stage) {
            final isScheduled = stage['scheduledDate'] != null;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isScheduled ? const Color(0xFFE8F5E9) : const Color(0xFFFFF8E1),
                border: Border.all(
                  color: isScheduled ? const Color(0xFFA5D6A7) : const Color(0xFFFFECB3),
                  width: 1.2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isScheduled ? Icons.check_circle_rounded : Icons.access_time_rounded,
                            size: 14,
                            color: isScheduled ? Colors.green.shade800 : Colors.amber.shade800,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            stage['name'],
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w900,
                              color: isScheduled ? Colors.green.shade900 : Colors.amber.shade900,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Window: ${stage['window']}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isScheduled
                              ? Colors.green.shade900.withOpacity(0.8)
                              : Colors.amber.shade900.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: isScheduled
                            ? ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2E7D32),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  elevation: 0,
                                ),
                                icon: const Icon(Icons.check, size: 14),
                                label: Text(
                                  'Scheduled: ${stage['scheduledDate']}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                onPressed: () {},
                              )
                            : OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppConstants.primaryGreenDark,
                                  side: BorderSide(
                                    color: Colors.green.shade200,
                                    width: 1.2,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  backgroundColor: Colors.white,
                                ),
                                icon: const Icon(
                                  Icons.calendar_month_outlined,
                                  size: 14,
                                ),
                                label: const Text(
                                  'Schedule',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                onPressed: () => _scheduleStage(stage),
                              ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.primaryGreenDark,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            elevation: 0,
                          ),
                          icon: const Icon(
                            Icons.assignment_turned_in_outlined,
                            size: 14,
                          ),
                          label: const Text(
                            'Survey Now',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CropSurveyResult(
                                  fieldData: field,
                                  stageData: stage,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
