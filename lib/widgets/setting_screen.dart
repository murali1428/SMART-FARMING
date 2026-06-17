import 'package:flutter/material.dart';
import 'package:adaptive_theme/adaptive_theme.dart';
import '../core/app_colors.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  String _selectedLanguage = 'English'; // English or Tamil

  // Translation helpers
  String _getText(String key) {
    final Map<String, Map<String, String>> translations = {
      'en': {
        'settings': 'Settings',
        'themeMode': 'Theme Mode',
        'darkMode': 'Dark Mode',
        'lightMode': 'Light Mode',
        'language': 'App Language',
        'notification': 'Push Notifications',
        'syncData': 'Data Sync Settings',
        'syncNow': 'Sync Now',
        'aboutApp': 'About Farmer Signal',
        'version': 'Version 1.0.0',
        'support': 'Help & Support',
        'english': 'English',
        'tamil': 'தமிழ்',
      },
      'ta': {
        'settings': 'அமைப்புகள்',
        'themeMode': 'தீம் பயன்முறை',
        'darkMode': 'இருண்ட பயன்முறை',
        'lightMode': 'ஒளி பயன்முறை',
        'language': 'பயன்பாட்டு மொழி',
        'notification': 'புஷ் அறிவிப்புகள்',
        'syncData': 'தரவு ஒத்திசைவு',
        'syncNow': 'ஒத்திசை',
        'aboutApp': 'உழவர் சமிக்ஞை பற்றி',
        'version': 'பதிப்பு 1.0.0',
        'support': 'உதவி மற்றும் ஆதரவு',
        'english': 'English',
        'tamil': 'தமிழ்',
      },
    };
    final langCode = _selectedLanguage == 'English' ? 'en' : 'ta';
    return translations[langCode]?[key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = AdaptiveTheme.of(context).mode.isDark;

    // Responsive widths capped at 600px for larger displays
    final double contentWidth = size.width > 600 ? 550 : size.width;
    final double paddingValue = size.width > 600 ? 24 : 16;

    // Local theme overrides based on mode toggle state

    final Color currentScaffoldBg = isDark
        ? const Color(0xFF121212)
        : Colors.grey.shade50;
    final Color currentCardBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color currentTextColor = isDark
        ? Colors.white
        : AppConstants.textDarkNavy;
    final Color currentSubtitleColor = isDark
        ? Colors.white70
        : AppConstants.textMutedGrey;

    return Scaffold(
      backgroundColor: currentScaffoldBg,
      appBar: AppBar(
        title: Text(
          _getText('settings'),
          style: TextStyle(
            color: isDark ? Colors.white : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: AppConstants.primaryGreenDark,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 2,
      ),
      body: SingleChildScrollView(
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            width: contentWidth,
            padding: EdgeInsets.symmetric(
              horizontal: paddingValue,
              vertical: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Theme Setting Card
                _buildSectionCard(
                  title: _getText('themeMode'),
                  isDark: isDark,
                  cardBg: currentCardBg,
                  textColor: currentTextColor,
                  child: SwitchListTile(
                    activeThumbColor: AppConstants.primaryGreenLight,
                    contentPadding: EdgeInsets.zero,
                    secondary: Icon(
                      isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: isDark ? Colors.amberAccent : Colors.orange,
                    ),
                    title: Text(
                      isDark ? _getText('darkMode') : _getText('lightMode'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: currentTextColor,
                      ),
                    ),
                    value: isDark,
                    onChanged: (bool value) {
                      if (value) {
                        AdaptiveTheme.of(context).setDark();
                      } else {
                        AdaptiveTheme.of(context).setLight();
                      }
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // Language Switcher Card
                _buildSectionCard(
                  title: _getText('language'),
                  isDark: isDark,
                  cardBg: currentCardBg,
                  textColor: currentTextColor,
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        activeColor: AppConstants.primaryGreenLight,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          _getText('english'),
                          style: TextStyle(
                            fontSize: 15,
                            color: currentTextColor,
                            fontWeight: _selectedLanguage == 'English'
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        value: 'English',
                        groupValue: _selectedLanguage,
                        onChanged: (String? value) {
                          if (value != null) {
                            setState(() {
                              _selectedLanguage = value;
                            });
                          }
                        },
                      ),
                      const Divider(height: 1),
                      RadioListTile<String>(
                        activeColor: AppConstants.primaryGreenLight,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          _getText('tamil'),
                          style: TextStyle(
                            fontSize: 15,
                            color: currentTextColor,
                            fontWeight: _selectedLanguage == 'Tamil'
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        value: 'Tamil',
                        groupValue: _selectedLanguage,
                        onChanged: (String? value) {
                          if (value != null) {
                            setState(() {
                              _selectedLanguage = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // About Section
                _buildSectionCard(
                  title: _getText('aboutApp'),
                  isDark: isDark,
                  cardBg: currentCardBg,
                  textColor: currentTextColor,
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.info_outline_rounded,
                          color: Colors.teal,
                        ),
                        title: Text(
                          _getText('version'),
                          style: TextStyle(
                            fontSize: 15,
                            color: currentTextColor,
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.help_outline_rounded,
                          color: Colors.orangeAccent,
                        ),
                        title: Text(
                          _getText('support'),
                          style: TextStyle(
                            fontSize: 15,
                            color: currentTextColor,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'Farmer Signal © 2026',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: currentSubtitleColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
    required bool isDark,
    required Color cardBg,
    required Color textColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppConstants.primaryGreenLight,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
