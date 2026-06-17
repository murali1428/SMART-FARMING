import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class PlotMappedSuccessScreen extends StatelessWidget {
  final String plotId;
  final int gpsPointsCount;
  final double calculatedAreaAcres;

  const PlotMappedSuccessScreen({
    super.key,
    required this.plotId,
    required this.gpsPointsCount,
    required this.calculatedAreaAcres,
  });

  String getFarmerName(String plotId) {
    switch (plotId) {
      case 'RSCL-TRY-0042': return 'Murugan R';
      case 'RSCL-TRY-0063': return 'Rajan P';
      case 'RSCL-TRY-0071': return 'Annamalai S';
      case 'RSCL-TRY-0114': return 'Palani M';
      case 'RSCL-TRY-0127': return 'Ramu S';
      case 'RSCL-TRY-0138': return 'Krishnan V';
      case 'RSCL-TRY-0145': return 'Muthu P';
      default: return 'Murugan R';
    }
  }

  String getVillageName(String plotId) {
    switch (plotId) {
      case 'RSCL-TRY-0042': return 'Kolianur';
      case 'RSCL-TRY-0063': return 'Thulasipatti';
      case 'RSCL-TRY-0071': return 'Kolianur';
      case 'RSCL-TRY-0114': return 'Kolianur';
      case 'RSCL-TRY-0127': return 'Thulasipatti';
      case 'RSCL-TRY-0138': return 'Pudur';
      case 'RSCL-TRY-0145': return 'Kolianur';
      default: return 'Kolianur';
    }
  }

  @override
  Widget build(BuildContext context) {
    final farmerName = getFarmerName(plotId);
    final villageName = getVillageName(plotId);
    
    final now = DateTime.now();
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final minute = now.minute.toString().padLeft(2, '0');
    final syncedTime = 'Today · $hour:$minute $period';

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBF9),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. Checkmark circular icon
                Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(
                        Icons.map_outlined,
                        color: AppConstants.primaryGreenDark,
                        size: 40,
                      ),
                      Positioned(
                        right: 22,
                        bottom: 22,
                        child: Container(
                          padding: const EdgeInsets.all(1.5),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle_rounded,
                            color: AppConstants.primaryGreenDark,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // 2. Title
                const Text(
                  'Plot Mapped Successfully!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textDarkNavy,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 12),
                
                // 3. Subtitle description
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 14.5,
                        color: Colors.grey.shade600,
                        height: 1.4,
                        fontFamily: 'sans-serif',
                      ),
                      children: [
                        const TextSpan(text: 'Boundary polygon and photos for '),
                        TextSpan(
                          text: '$farmerName\'s',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppConstants.textDarkNavy),
                        ),
                        const TextSpan(text: ' plot have been saved and synced to the server.'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                
                // 4. Submission Summary Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9).withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFC8E6C9),
                      width: 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SUBMISSION SUMMARY',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.textMutedGrey,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      _buildSummaryRow('Plot Code', plotId),
                      const SizedBox(height: 12),
                      _buildSummaryRow('Farmer', farmerName),
                      const SizedBox(height: 12),
                      _buildSummaryRow('Village', villageName),
                      const SizedBox(height: 12),
                      _buildSummaryRow('GPS Points', '$gpsPointsCount GPS points'),
                      const SizedBox(height: 12),
                      _buildSummaryRow('Calculated Area', '${calculatedAreaAcres.toStringAsFixed(2)} Ac'),
                      const SizedBox(height: 12),
                      _buildSummaryRow('Photos', '3 photos'),
                      const SizedBox(height: 12),
                      _buildSummaryRow('Synced at', syncedTime),
                    ],
                  ),
                ),
                const SizedBox(height: 48),
                
                // 5. Done Button
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryGreenDark,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'DONE',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppConstants.primaryGreenDark,
            ),
          ),
        ),
      ],
    );
  }
}
