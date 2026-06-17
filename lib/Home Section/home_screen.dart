import 'package:farmer_signal/Home%20Section/Field%20Screens/field_screen.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/drawer_screen.dart';
import 'crop_scout_alerts_screen.dart';
import '../Crop Survey Screens/crop_survey_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return FieldScreen();
      case 2:
        return const CropSurveyScreen();
      case 3:
        return CropScoutAlertsScreen(
          onBack: () {
            setState(() {
              _currentIndex = 0;
            });
          },
        );
      default:
        return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildStatusRow(),
          const SizedBox(height: 16),
          _buildCropHealthCard(),
          const SizedBox(height: 16),
          _buildWatchCard(),
          const SizedBox(height: 16),
          _buildMappingProgressCard(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double maxContentWidth = size.width > 600 ? 500 : size.width;

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvoked: (didPop) {
        if (didPop) return;
        setState(() {
          _currentIndex = 0;
        });
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        drawer: const CustomDrawer(),
        appBar: (_currentIndex == 2 || _currentIndex == 3)
            ? null
            : AppBar(
                backgroundColor: AppConstants.primaryGreenDark,
                elevation: 0,
                leading: _currentIndex == 1
                    ? IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () {
                          setState(() {
                            _currentIndex = 0;
                          });
                        },
                      )
                    : Builder(
                        builder: (context) => IconButton(
                          icon: const Icon(Icons.menu, color: Colors.white),
                          onPressed: () {
                            Scaffold.of(context).openDrawer();
                          },
                        ),
                      ),
                title: Text(
                  _currentIndex == 1 ? 'Fields' : 'Farmer Signal',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                actions: _currentIndex == 1
                    ? null
                    : [
                        IconButton(
                          icon: const Icon(
                            Icons.notifications_outlined,
                            color: Colors.white,
                          ),
                          onPressed: () {},
                        ),
                      ],
              ),
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxContentWidth),
            child: _buildBody(),
          ),
        ),
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
        ),
      ),
    );
  }

  Widget _buildStatusRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatusCard(
            '248',
            'TOTAL PLOTS',
            const Color(0xFF0D5E76),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatusCard('11', 'MAPPED', const Color(0xFF088C29)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatusCard('237', 'NOT MAPPED', const Color(0xFFAF1616)),
        ),
      ],
    );
  }

  Widget _buildStatusCard(String count, String label, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            count,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCropHealthCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.eco_outlined,
                    color: AppConstants.primaryGreenDark,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Crop Health',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildHealthBlock(
                  '4',
                  'Good',
                  AppConstants.healthGoodBg,
                  AppConstants.primaryGreenDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildHealthBlock(
                  '3',
                  'Optimal',
                  AppConstants.healthOptimalBg,
                  AppConstants.healthOptimalText,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildHealthBlock(
                  '4',
                  'Need Attention',
                  AppConstants.healthAttentionBg,
                  AppConstants.healthAttentionText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHealthBlock(
    String count,
    String label,
    Color bgColor,
    Color textColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: textColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWatchCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryBrown = isDark ? Colors.amber.shade300 : Colors.brown.shade800;
    final secondaryBrown = isDark
        ? Colors.amber.shade200
        : Colors.brown.shade700;
    final bgBrown = isDark ? const Color(0xFF2C251E) : Colors.brown.shade50;
    final borderBrown = isDark ? Colors.amber.shade800 : Colors.brown.shade200;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Icon(
                  Icons.visibility_outlined,
                  color: secondaryBrown,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'WATCH — NDVI\nDeclining',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: primaryBrown,
                      height: 1.2,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: bgBrown,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: borderBrown, width: 1),
                  ),
                  child: Text(
                    'No. of Fields: 4',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: primaryBrown,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildWatchItem(
            'Annamalai S',
            'RSCL-TRY-0071 · Kolianur · Tillering',
            '0.05',
            '0.56 → 0.51',
          ),
          _buildWatchItem(
            'Ramu S',
            'RSCL-TRY-0127 · Thulasipatti · Early Tiller',
            '0.13',
            '0.51 → 0.38',
          ),
          _buildWatchItem(
            'Krishnan V',
            'RSCL-TRY-0138 · Pudur · Tillering',
            '0.07',
            '0.75 → 0.68',
          ),
          _buildWatchItem(
            'Siva R',
            'RSCL-TRY-0157 · Thulasipatti · Grand Growth',
            '0.06',
            '0.77 → 0.71',
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 15, color: primaryBrown),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Not yet Need Attention — monitor closely. Scout if trend continues.',
                    style: TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w700,
                      color: primaryBrown,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWatchItem(
    String name,
    String sub,
    String drop,
    String transition,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppConstants.watchBorder.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: AppConstants.watchBorder,
                          width: 1.2,
                        ),
                      ),
                      child: const Text(
                        'WATCH',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: AppConstants.watchBorder,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  sub,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color:
                        Theme.of(
                          context,
                        ).textTheme.bodyMedium?.color?.withOpacity(0.7) ??
                        Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.arrow_drop_down,
                    color: AppConstants.statusNotMapped,
                    size: 20,
                  ),
                  Text(
                    drop,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppConstants.statusNotMapped,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                transition,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color:
                      Theme.of(
                        context,
                      ).textTheme.bodyMedium?.color?.withOpacity(0.7) ??
                      Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMappingProgressCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mapping Progress',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              Text(
                '4%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppConstants.statusMapped,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Container(
                height: 8,
                width: 24, // Approximation of 4% width
                decoration: BoxDecoration(
                  color: AppConstants.statusMapped,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
