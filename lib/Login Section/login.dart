import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:device_info_plus/device_info_plus.dart';

import '../core/app_colors.dart';
import '../Home Section/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0.0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );
    _animationController.forward();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // ================== DYNAMIC DEVICE & LOCATION HELPERS ==================
  Future<String> _getDeviceId() async {
    final deviceInfoPlugin = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfoPlugin.androidInfo;
        return androidInfo.id; // Unique Android ID
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfoPlugin.iosInfo;
        return iosInfo.identifierForVendor ?? 'unknown_ios';
      }
    } catch (e) {
      debugPrint('Failed to get device info: $e');
    }
    return 'unknown_device';
  }

  Future<Position?> _getLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location services are disabled.');
        return null;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('Location permissions are denied');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permissions are permanently denied.');
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      debugPrint("Error getting location: $e");
      return null;
    }
  }

  // ================== MAIN LOGIN HANDLER (Updated with Real API) ==================
  Future<void> _handleSignIn() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    try {
      var box = Hive.box('authBox');

      // Get location and device ID dynamically
      String lt = '';
      String ln = '';
      Position? position = await _getLocation();
      if (position != null) {
        lt = position.latitude.toString();
        ln = position.longitude.toString();
      }

      String deviceId = await _getDeviceId();

      // Store initial values
      box.put('device_id', deviceId);
      box.put('lt', lt);
      box.put('ln', ln);

      Hive.box('deviceBox').put('device_id', deviceId);
      Hive.box('locationBox').put('latitude', lt);
      Hive.box('locationBox').put('longitude', ln);

      // API Call
      final url = Uri.parse('https://farm-software.vercel.app/');
      final response = await http.post(
        url,
        body: {
          'user_id': username,
          'password': password,
          'lt': lt,
          'ln': ln,
          'device_id': deviceId,
        },
      );

      debugPrint('API Response Code: ${response.statusCode}');
      debugPrint('API Response Body: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        if (responseData['status'] == 'success') {
          final data = responseData['data'];

          // Store user data in Hive (authBox)
          box.put('isLoggedIn', true);
          box.put('logged_in_user_id', data['user_id'].toString());
          box.put('name', data['name'].toString());
          box.put('mobile', data['mobile'].toString());
          box.put('email', data['email'].toString());
          box.put('role_name', data['role_name'].toString());
          box.put('device_id', data['device_id'].toString());
          box.put('id', data['id'] is int ? data['id'] as int : int.parse(data['id'].toString()));
          box.put('latitude',  (data['latitude'] != null && data['latitude'].toString().isNotEmpty) ? data['latitude'].toString() : lt);
          box.put('longitude', (data['longitude'] != null && data['longitude'].toString().isNotEmpty) ? data['longitude'].toString() : ln);

          // Store user data in respective boxes for field_screen
          final int apiId = data['id'] is int ? data['id'] as int : int.parse(data['id'].toString());
          final String finalLat = (data['latitude'] != null && data['latitude'].toString().isNotEmpty) ? data['latitude'].toString() : lt;
          final String finalLng = (data['longitude'] != null && data['longitude'].toString().isNotEmpty) ? data['longitude'].toString() : ln;

          Hive.box('userBox').put('id', apiId);
          Hive.box('locationBox').put('latitude', finalLat);
          Hive.box('locationBox').put('longitude', finalLng);
          Hive.box('deviceBox').put('device_id', data['device_id'].toString());

          if (data['permissions'] != null) {
            List<String> permissionsList = List<String>.from(
              data['permissions'],
            );
            box.put('permissions', permissionsList);
          }

          // Navigate to Home
          if (!mounted) return;
          FocusScope.of(context).unfocus();
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(responseData['message'] ?? 'User ID or password is wrong'),
              backgroundColor: Colors.redAccent,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      } else {
        String errorMsg = 'Failed to connect to the server.';
        if (response.statusCode == 401) {
          errorMsg = 'User ID or password is wrong';
        }
        try {
          final Map<String, dynamic> responseData = json.decode(response.body);
          if (responseData.containsKey('message')) {
            errorMsg = responseData['message'].toString();
          }
        } catch (_) {}

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double maxContentWidth = size.width > 600 ? 500 : size.width;
    final double horizontalPadding = size.width > 600 ? 0 : 24.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Container(
          width: size.width,
          height: size.height,
          decoration: const BoxDecoration(color: Colors.white),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 10),
                            _buildLogoHeader(),
                            const SizedBox(height: 16),
                            _buildLoginCard(context),
                            const SizedBox(height: 32),
                            _buildFooter(),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoHeader() {
    return Column(
      children: [
        Image.asset(
          'assets/logo.png',
          height: 150,
          width: 200,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 10),
        const Text(
          'Farmer Signal',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppConstants.primaryGreenDark,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppConstants.cardBg,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text('Login', style: AppConstants.cardTitleStyle),
            ),
            const SizedBox(height: 28),
            // USERNAME FIELD
            const Text('USERNAME', style: AppConstants.labelStyle),
            const SizedBox(height: 8),
            _buildUsernameField(),
            const SizedBox(height: 20),
            // PASSWORD FIELD
            const Text('PASSWORD', style: AppConstants.labelStyle),
            const SizedBox(height: 8),
            _buildPasswordField(),
            const SizedBox(height: 32),
            // SIGN IN BUTTON
            _buildSignInButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildUsernameField() {
    return TextFormField(
      controller: _usernameController,
      style: AppConstants.inputTextStyle,
      decoration: InputDecoration(
        hintText: 'Enter User-id',
        hintStyle: const TextStyle(
          color: Colors.black38,
          fontSize: 14.5,
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: const Icon(
          Icons.person_outline_rounded,
          color: Colors.black38,
          size: 20,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
          borderSide: const BorderSide(
            color: AppConstants.inputBorder,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
          borderSide: const BorderSide(
            color: AppConstants.inputFocusedBorder,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter username';
        }
        if (value.trim().length < 3) {
          return 'Username must be at least 3 characters';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      style: AppConstants.inputTextStyle,
      decoration: InputDecoration(
        hintText: 'Enter password',
        hintStyle: const TextStyle(
          color: Colors.black38,
          fontSize: 14.5,
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: const Icon(
          Icons.lock_outline_rounded,
          color: Colors.black38,
          size: 20,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: Colors.black38,
            size: 20,
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
          borderSide: const BorderSide(
            color: AppConstants.inputBorder,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
          borderSide: const BorderSide(
            color: AppConstants.inputFocusedBorder,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter password';
        }
        return null;
      },
    );
  }

  Widget _buildSignInButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.primaryGreenDark,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
          ),
          elevation: 2,
        ),
        onPressed: _isLoading ? null : _handleSignIn,
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.login_rounded, size: 20),
                  SizedBox(width: 8),
                  Text('Login', style: AppConstants.buttonTextStyle),
                ],
              ),
      ),
    );
  }

  Widget _buildFooter() {
    return const Text(
      'Farm Signal v1.0 · Secure Login',
      style: AppConstants.footerStyle,
    );
  }
}