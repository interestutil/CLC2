import 'dart:async';
import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'scan_page.dart';
import '../utils/auth_helper.dart';
import '../database/repositories/user_repository.dart';

/// Splash screen shown at app startup
class SplashScreen extends StatefulWidget {
  final void Function(ThemeMode) onThemeChanged;

  SplashScreen({required this.onThemeChanged});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    // Wait for splash screen duration
    await Future.delayed(Duration(seconds: 4));
    
    if (!mounted) return;

    // Check if user has stay signed in enabled
    final credentials = await AuthHelper.getSavedCredentials();
    
    if (credentials != null) {
      // Try to authenticate with saved credentials
      final userRepo = UserRepository();
      try {
        final user = await userRepo.authenticateUser(
          credentials['email']!,
          credentials['password']!,
        );
        
        if (user != null && mounted) {
          // Navigate directly to scan page
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ScanPage(
                onThemeChanged: widget.onThemeChanged,
                currentUser: user,
              ),
            ),
          );
          return;
        }
      } catch (e) {
        // If authentication fails, clear credentials and go to login
        await AuthHelper.clearLoginCredentials();
      }
    }
    
    // Navigate to login screen
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              LoginScreen(onThemeChanged: widget.onThemeChanged),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          'Welcome',
          style: TextStyle(fontSize: 36.0, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

